#!/usr/bin/env python3
"""
anonymize.py - scrub identifiers from logs before sharing them.

Reads from stdin (or from files given as arguments) and writes sanitised text
to stdout. The input is never modified.

Usage:
    type run.log | python anonymize.py > run.safe.log      (Windows cmd)
    Get-Content run.log | python anonymize.py | Set-Content run.safe.log
    python anonymize.py run.log other.log                  (files -> stdout)
    python anonymize.py --show                             (print active rules)
    python anonymize.py --report < run.log                 (counts, no output)
    python anonymize.py --extra <PROJECT_DIR>=<PROJECT_DIR> --extra 41.12.34.56=<IP>

Exit codes: 0 ok - 1 read/write error - 2 bad arguments.
"""
from __future__ import annotations

import argparse
import getpass
import os
import re
import socket
import sys

# Placeholder tokens used across Toolwisz docs. Keep in sync with the README.
USERNAME = "<USERNAME>"
HOSTNAME = "<HOSTNAME>"
SRC_DIR = "<SRC_DIR>"
IP = "<IP>"
EMAIL = "<EMAIL>"
GUID = "<GUID>"


def discovered_values() -> list[tuple[str, str]]:
    """(value, placeholder) pairs detected on this machine, without being told."""
    users: set[str] = set()
    hosts: set[str] = set()
    try:
        auto = getpass.getuser()
    except Exception:                     # no username in env (services, sandboxes)
        auto = None
    for v in (os.environ.get("USERNAME"), os.environ.get("USER"),
              os.environ.get("LOGNAME"), auto):
        if v and len(v) >= 3:
            users.add(v)
    hn = socket.gethostname()
    if hn and len(hn) >= 3:
        hosts |= {hn, hn.split(".")[0], hn.lower()}
    up = os.environ.get("USERPROFILE")     # e.g. C:\Users\someone
    if up and os.sep in up:
        users.add(os.path.basename(up.rstrip("\\")))

    pairs = [(v, USERNAME) for v in users] + [(v, HOSTNAME) for v in hosts]
    return sorted(pairs, key=lambda p: len(p[0]), reverse=True)


def build_rules(extra: list[str], include_net: bool) -> list[tuple[str, str]]:
    rules: list[tuple[str, str]] = list(discovered_values())
    for pat in (r"(?<=/home/)[A-Za-z0-9._-]+",
                r"(?<=/Users/)[A-Za-z0-9._-]+",
                r"(?<=C:\\Users\\)[A-Za-z0-9._-]+",
                r"(?<=home\\)[A-Za-z0-9._-]+"):
        rules.append((pat, USERNAME))
    if include_net:
        rules.append((rf"\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{{2,}}\b", EMAIL))
        rules.append((r"\b(?:\d{1,3}\.){3}\d{1,3}\b", IP))
        rules.append((r"\b[0-9a-fA-F]{8}(?:-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}\b", GUID))
    for spec in extra:
        if "=" not in spec:
            raise SystemExit(f"--extra expects NAME=PLACEHOLDER, got: {spec!r}")
        name, repl = spec.split("=", 1)
        rules.append((name, repl))
    # Longest first: "/home/alice/.config" must match before "/home/<x>"
    rules.sort(key=lambda r: len(r[0]), reverse=True)
    return rules


def main() -> int:
    p = argparse.ArgumentParser(add_help=True, description=__doc__.split("\n")[1])
    p.add_argument("files", nargs="*", help="files to sanitise (default: stdin)")
    p.add_argument("--extra", action="append", default=[],
                   metavar="NAME=PLACEHOLDER", help="add a literal replacement rule")
    p.add_argument("--no-net", action="store_true",
                   help="do not scrub emails, IPv4 addresses or GUIDs")
    p.add_argument("--show", action="store_true", help="print active rules and exit")
    p.add_argument("--report", action="store_true",
                   help="print replacement counts to stderr instead of sanitised text")
    a = p.parse_args()

    try:
        rules = build_rules(a.extra, include_net=not a.no_net)
    except SystemExit as e:
        print(e, file=sys.stderr)
        return 2

    # Rules may be literal strings or regex (lookbehind) - try regex, fall back to literal.
    compiled = []
    for pat, rep in rules:
        try:
            compiled.append((re.compile(pat), rep))
        except re.error:
            compiled.append((re.compile(re.escape(pat)), rep))

    if a.show:
        print("Active rules (longest match first):")
        for rx, rep in compiled:
            print(f"  {rx.pattern!r:70} -> {rep}")
        return 0

    counts: dict[str, int] = {rep: 0 for _, rep in compiled}

    def scrub(text: str) -> str:
        for rx, rep in compiled:
            counts[rep] += len(rx.findall(text))
            text = rx.sub(rep, text)
        return text

    try:
        if a.files:
            for path in a.files:
                with open(path, encoding="utf-8", errors="replace") as fh:
                    sys.stdout.write(scrub(fh.read()))
        else:
            sys.stdout.write(scrub(sys.stdin.read()))
    except OSError as e:
        print(f"error: {e}", file=sys.stderr)
        return 1

    if a.report:
        print("Replacements by placeholder:", file=sys.stderr)
        for rep, n in sorted(counts.items(), key=lambda kv: -kv[1]):
            if n:
                print(f"  {rep:20} {n}", file=sys.stderr)
        if not any(counts.values()):
            print("  (nothing matched)", file=sys.stderr)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
