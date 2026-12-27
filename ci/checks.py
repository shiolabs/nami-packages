#!/usr/bin/env python3
# A package's checks, a line each: name, command and what its output has,
# between tabs (newlines and tabs in them turned into spaces).
# usage: nami config get --json --file <checks.nami> | checks.py [regex of commands to leave out]
import json, re, sys
checks = json.load(sys.stdin) or {}
skip = re.compile(sys.argv[1]) if len(sys.argv) > 1 and sys.argv[1] else None
for name, c in checks.items():
    if skip and skip.search(c["run"]):
        continue
    flat = lambda s: str(s).replace("\t", " ").replace("\n", " ")
    print(f"{flat(name)}\t{flat(c['run'])}\t{flat(c['expect'])}")
