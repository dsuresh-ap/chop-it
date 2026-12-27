#!/usr/bin/env python3
"""Checks store/listing.md against App Store Connect's length limits."""
import re, sys
from pathlib import Path

LIMITS = {"Name": 30, "Subtitle": 30, "Promotional text": 170, "Description": 4000, "Keywords": 100, "Notes for review": 4000}
IN_BYTES = {"Keywords", "Notes for review"}

text = (Path(__file__).parent.parent / "store/listing.md").read_text()
fields = {name: body.strip() for name, body in re.findall(r"^## (.+)\n((?:(?!^## ).*\n?)*)", text, re.M)}
ok = True
for name, limit in LIMITS.items():
    size = len(fields[name].encode()) if name in IN_BYTES else len(fields[name])
    ok &= 0 < size <= limit
    print(f"{'ok ' if 0 < size <= limit else 'BAD'} {name}: {size} of {limit}")
words = fields["Keywords"].split(",")
name_words = set(re.findall(r"\w+", (fields["Name"] + " " + fields["Subtitle"]).lower()))
for word in words:
    if len(word) <= 2 or word in name_words or words.count(word) > 1:
        ok = False
        print(f"BAD keyword: {word}")
sys.exit(not ok)
