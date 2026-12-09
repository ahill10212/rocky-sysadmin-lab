#!/usr/bin/env python3
"""log_triage.py - count error-type lines in a log and show the top messages.

Usage: log_triage.py [FILE]   (reads stdin if no FILE)
Exit codes: 0 = no matches, 1 = matches found, 2 = input error
"""
import re
import sys
from collections import Counter

PATTERN = re.compile(r"error|fail|denied|critical", re.IGNORECASE)


def main():
    try:
        src = open(sys.argv[1], encoding="utf-8", errors="replace") if len(sys.argv) > 1 else sys.stdin
    except OSError as e:
        print(f"input error: {e}", file=sys.stderr)
        return 2

    total = 0
    hits = Counter()
    with src:
        for line in src:
            total += 1
            if PATTERN.search(line):
                # drop the timestamp/host part so the same message groups together
                msg = line.split(": ", 1)[-1].strip()
                hits[msg] += 1

    matched = sum(hits.values())
    print(f"lines read: {total}, matched: {matched}")
    for msg, count in hits.most_common(5):
        print(f"{count:5d}  {msg[:100]}")
    return 1 if matched else 0


if __name__ == "__main__":
    sys.exit(main())
