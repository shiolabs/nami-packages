#!/bin/sh
# What a package is, for CI: build (it builds a program), system (it runs a
# service for the computer: system.nami) or user (it sets up a program for
# you: user.nami) or desktop (it fills a role of namiOS's desktop). usage: ci/kind.sh <name>
f=packages/$1/package.nami
if grep -Eq '^	(source|install|extends)( |$)' "$f"; then echo build
elif grep -q '^	provides {' "$f"; then echo desktop
elif grep -q '^	services {' "$f" && ! grep -Eq '^	+per-person true' "$f"; then echo system
else echo user
fi
