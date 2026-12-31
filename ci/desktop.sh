#!/bin/sh
# Each package that fills a role of namiOS's desktop, in a system.nami as its README says:
# nami check finds no problems. usage: ci/desktop.sh
set -eu
cd "$(dirname "$0")/.."
export PATH="$HOME/.local/state/nami/profile/bin:/nix/var/nami/profiles/default/bin:/nami/bin:$PATH"
at=$(mktemp -d)
mkdir "$at/packages"
for f in packages/*/; do
  name=$(basename "$f")
  [ "$(sh ci/kind.sh "$name")" = desktop ] || continue
  cp -r "$f" "$at/packages/$name"
  role=$(for r in shell compositor lock-screen notifications; do grep -Eq "^		$r( |$)" "$f/package.nami" && echo "$r" && break; done)
  printf 'from nami import {\n\tnamios-base\n\tnamios-desktop\n}\nfrom ./packages import %s\n\nsystem {\n\tdesktop namios-desktop {\n\t\t%s %s\n\t}\n\tpackages {\n\t\tnamios-base\n\t}\n}\n' "$name" "$role" "$name" > "$at/system.nami"
  echo "== $name ($role)"
  nami check "$at/system.nami"
done
