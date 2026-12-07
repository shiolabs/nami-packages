#!/bin/bash
# Test one recipe on a computer with nami (GitHub's runners): apply it the
# way its README says, then run its checks.nami.yaml. A check passes when
# a line of its command's output matches its expect: (grep -E).
#   build, user: in a user.nami.yaml of their own, as you; checks as you.
#   system: in /etc/nami/system.nami.yaml, with sudo; checks as root.
# Before 0.24.2, nami set up a package's services and /etc files only on
# namiOS, and elsewhere installed the program alone. So with such a nami,
# off namiOS, a system recipe's package.nami.yaml is also listed as a set,
# which applies everywhere: the computer then runs it as namiOS does.
# usage: ci/check.sh <name> [regex of checks' commands to leave out]
set -u
cd "$(dirname "$0")/.."
name=$1 skip=${2:-}
kind=$(sh ci/kind.sh "$name")
echo "== $name ($kind)"
export PATH="$HOME/.local/state/nami/profile/bin:/nix/var/nami/profiles/default/bin:/nami/bin:$PATH"
if [ "$kind" = system ]; then
  sudo mkdir -p /etc/nami/packages
  sudo rm -rf "/etc/nami/packages/$name"
  sudo cp -r "packages/$name" /etc/nami/packages/
  set_line=
  version=$(nami --version | awk '{print $2}')
  if [ ! -e /run/booted-system/activate ] && [ "$(printf '%s\n0.24.2\n' "$version" | sort -V | head -1)" != 0.24.2 ]; then
    set_line="  - ./packages/$name/package.nami.yaml"
  fi
  printf 'packages:\n  - ./packages/%s\n%s\n' "$name" "$set_line" | sudo tee /etc/nami/system.nami.yaml >/dev/null
  sudo env NAMI_TEST=1 "$(command -v nami)" apply || exit 1
  as() { sudo env PATH="$PATH" timeout 900 bash -c "$1"; }
else
  me=$(mktemp -d)
  mkdir -p "$me/packages"
  cp -r "packages/$name" "$me/packages/"
  printf 'packages:\n  - ./packages/%s\n' "$name" > "$me/user.nami.yaml"
  nami apply "$me/user.nami.yaml" || exit 1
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
done < <(python3 ci/checks.py "packages/$name/checks.nami.yaml" "$skip")
if [ "$fails" != 0 ]; then
  # What its services said, to see why.
  if [ "$kind" = system ] && command -v journalctl >/dev/null; then
    for unit in $(python3 -c 'import sys, yaml
for s in (yaml.safe_load(open(sys.argv[1])) or {}).get("services", []):
    n = s if isinstance(s, str) else next(iter(s))
    print(n if "." in n else n + ".service")' "packages/$name/package.nami.yaml"); do
      echo "-- $unit"
      sudo systemctl status --no-pager "$unit" 2>&1 | head -5
      sudo journalctl -u "$unit" -b --no-pager 2>&1 | tail -40
    done
  fi
  echo "$fails failed"
  exit 1
fi
