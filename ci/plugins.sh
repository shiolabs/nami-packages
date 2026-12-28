#!/bin/bash
# The plugins for namiOS, all in one user.nami on a computer with nami: applied, and each one's
# files where namiOS looks for them. usage: ci/plugins.sh
set -eu
cd "$(dirname "$0")/.."
export PATH="$HOME/.local/state/nami/profile/bin:/nix/var/nami/profiles/default/bin:/nami/bin:$PATH"
all=$(for p in packages/*/plugin/plugin.nami; do p=${p#packages/}; echo "${p%%/*}"; done)
me=$(mktemp -d)
mkdir "$me/packages"
{ echo "from ./packages import {"; for p in $all; do cp -r "packages/$p" "$me/packages/"; printf '\t%s\n' "$p"; done; printf '}\n\nuser %s {\n\tpackages {\n' "$(id -un)"; for p in $all; do printf '\t\t%s\n' "$p"; done; printf '\t}\n}\n'; } > "$me/user.nami"
nami check "$me/user.nami"
nami apply "$me/user.nami"
for p in $all; do cmp "packages/$p/plugin/plugin.nami" "$HOME/.local/share/nami/plugins/$p/plugin.nami"; echo "  ok   $p"; done
