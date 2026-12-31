#!/bin/bash
# Test one package on a computer with nami (GitHub's runners): apply it from
# its folder, then run its checks.nami. A check passes when
# a line of its command's output matches its expect: (grep -E).
#   build, user: in a user.nami of their own, as you; checks as you.
#   system: in /etc/nami/system.nami, with sudo; checks as root.
# usage: ci/check.sh <name> [regex of checks' commands to leave out]
set -u
cd "$(dirname "$0")/.."
name=$1 skip=${2:-}
kind=$(sh ci/kind.sh "$name")
# GitHub's runners have a proxy of their own on port 443, so there a package's web server on it
# can't start: the checks that ask for it are left out, and the rest run.
if [ -z "$skip" ] && grep -q ':443:' "packages/$name/checks.nami" 2>/dev/null && command -v ss >/dev/null && ss -Hltn 'sport = :443' | grep -q .; then
  skip='caddy|:443:|:80:'
  echo "port 443 is taken on this computer: not checked: $skip"
fi
# Traefik doesn't start at all without its HTTPS port: it gets another one, and every check runs.
https=
if [ "$name" = traefik ] && command -v ss >/dev/null && ss -Hltn 'sport = :443' | grep -q .; then
  https=8443
  echo "port 443 is taken on this computer: HTTPS on $https"
fi
echo "== $name ($kind)"
# apply, passing when the catalog has no build of the package for this kind of computer: there's
# nothing to test then.
applied() {
  local log; log=$(mktemp)
  "$@" 2>&1 | tee "$log"
  [ "${PIPESTATUS[0]}" = 0 ] && return 0
  if grep -qE "^error: $name isn't ready-built for .*: cache\.nixos\.org has no [a-z0-9_]+-linux build" "$log"; then
    echo "not checked: no build of $name for $(uname -m)"
    exit 0
  fi
  exit 1
}
export PATH="$HOME/.local/state/nami/profile/bin:/nix/var/nami/profiles/default/bin:/nami/bin:$PATH"
if [ "$kind" = system ]; then
  sudo mkdir -p /etc/nami/packages
  sudo rm -rf "/etc/nami/packages/$name"
  sudo cp -r "packages/$name" /etc/nami/packages/
  [ -z "$https" ] || sudo sed -i "s/address \":443\"/address \":$https\"/" "/etc/nami/packages/$name/package.nami"
  printf 'from ./packages import %s\n\nsystem {\n\tpackages {\n\t\t%s\n\t}\n}\n' "$name" "$name" | sudo tee /etc/nami/system.nami >/dev/null
  applied sudo env NAMI_TEST=1 "$(command -v nami)" apply
  as() { sudo env PATH="$PATH" timeout 900 bash -c "$1"; }
else
  me=$(mktemp -d)
  mkdir -p "$me/packages"
  cp -r "packages/$name" "$me/packages/"
  printf 'from ./packages import %s\n\nuser %s {\n\tpackages {\n\t\t%s\n\t}\n}\n' "$name" "$(id -un)" "$name" > "$me/user.nami"
  applied nami apply "$me/user.nami"
  as() { (cd ~ && timeout 900 bash -c "$1"); }
fi
fails=0
while IFS=$'\t' read -r check run expect; do
  out=$(as "$run" 2>&1)
  if printf '%s\n' "$out" | grep -qE -- "$expect"; then
    echo "  ok   $check"
  else
    echo "  FAIL $check"
    printf '%s\n' "$out" | tail -15 | sed 's/^/       | /'
    fails=$((fails + 1))
  fi
done < <(nami config get --json --file "packages/$name/checks.nami" | python3 ci/checks.py "$skip")
if [ "$fails" != 0 ]; then
  # What its services said, to see why.
  if [ "$kind" = system ] && command -v journalctl >/dev/null; then
    for unit in $(nami config get --json --file "packages/$name/package.nami" | python3 -c 'import json, sys
for s in json.load(sys.stdin).get("services", []):
    n = s if isinstance(s, str) else next(iter(s))
    print(n if "." in n else n + ".service")'); do
      echo "-- $unit"
      sudo systemctl status --no-pager "$unit" 2>&1 | head -5
      sudo journalctl -u "$unit" -b --no-pager 2>&1 | tail -40
    done
  fi
  echo "$fails failed"
  exit 1
fi
