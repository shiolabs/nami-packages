#!/usr/bin/env python3
# A package's checks, a line each: name, command and what its output has,
# between tabs (newlines and tabs in them turned into spaces).
# usage: checks.py <checks.nami.yaml> [regex of commands to leave out]
import re, sys, yaml
checks = yaml.safe_load(open(sys.argv[1])) or {}
skip = re.compile(sys.argv[2]) if len(sys.argv) > 2 and sys.argv[2] else None
for name, c in checks.items():
    if skip and skip.search(c["run"]):
        continue
    flat = lambda s: str(s).replace("\t", " ").replace("\n", " ")
    print(f"{flat(name)}\t{flat(c['run'])}\t{flat(c['expect'])}")
