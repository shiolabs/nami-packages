#!/bin/sh
# What a package is, for CI: build (it builds a program), system (it runs a
# service for the computer: system.nami.yaml) or user (it sets up a
# program for you: user.nami.yaml). usage: ci/kind.sh <name>
f=packages/$1/package.nami.yaml
if grep -Eq '^(source|install|extends):' "$f"; then echo build
elif grep -q '^services:' "$f" && ! grep -q 'per-person: true' "$f"; then echo system
else echo user
fi
