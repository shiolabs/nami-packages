#!/bin/bash
# The components for namiOS (component.nami, or plugin.nami for nami before 0.52), all in one user.nami on a computer with nami: applied, and each one's
# files where namiOS looks for them. The designs (design.nami) too. usage: ci/plugins.sh
set -eu
cd "$(dirname "$0")/.."
export PATH="$HOME/.local/state/nami/profile/bin:/nix/var/nami/profiles/default/bin:/nami/bin:$PATH"
all=$(for p in packages/*/plugin/plugin.nami packages/*/component/component.nami packages/*/design.nami; do p=${p#packages/}; echo "${p%%/*}"; done)
me=$(mktemp -d)
mkdir "$me/packages"
{ echo "from ./packages import {"; for p in $all; do cp -r "packages/$p" "$me/packages/"; printf '\t%s\n' "$p"; done; printf '}\n\nuser %s {\n\tpackages {\n' "$(id -un)"; for p in $all; do printf '\t\t%s\n' "$p"; done; printf '\t}\n}\n'; } > "$me/user.nami"
nami check "$me/user.nami"
nami apply "$me/user.nami"
for p in $all; do
  if [ -e "packages/$p/design.nami" ]; then
    nami check "packages/$p/design.nami"
    cmp "packages/$p/design.nami" "$HOME/.local/share/nami/designs/$p.nami"; echo "  ok   $p"; continue
  fi
  k=component; [ -e "packages/$p/component" ] || k=plugin
  cmp "packages/$p/$k/$k.nami" "$HOME/.local/share/nami/${k}s/$p/$k.nami"; echo "  ok   $p"
done
