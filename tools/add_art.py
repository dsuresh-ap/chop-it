#!/usr/bin/env python3
"""Checks one SVG against docs/ART.md and installs it. Usage: add_art.py NAME FILE.svg"""
import json, re, sys
import xml.etree.ElementTree as ET
from pathlib import Path

ALLOWED = {"svg", "g", "defs", "path", "circle", "ellipse", "rect", "line", "polygon", "polyline",
           "linearGradient", "radialGradient", "stop", "title"}
SIZES = {"food_": (400, 300), "piece_": (160, 160), "card_": (400, 320), "guest_": (400, 420)}
ROOT = Path(__file__).resolve().parent.parent


def expected(name):
    for prefix, size in SIZES.items():
        if name.startswith(prefix):
            return size
    for line in (ROOT / "docs/ART.md").read_text().splitlines():
        if f"`{name}`" in line and (m := re.search(r"\| (\d+)x(\d+) \|", line)):
            return int(m[1]), int(m[2])
    sys.exit(f"{name} is not in docs/ART.md")


name, source = sys.argv[1], Path(sys.argv[2])
text = source.read_text()
root = ET.fromstring(text)
problems = []
for element in root.iter():
    tag = element.tag.split("}")[-1]
    if tag not in ALLOWED:
        problems.append(f"<{tag}> is not allowed")
    problems += [f'{a}="..." is not allowed' for a in element.attrib if a in ("style", "class", "filter", "mask", "clip-path")]
w, h = expected(name)
if root.get("viewBox", "").split() != ["0", "0", str(w), str(h)] or (root.get("width"), root.get("height")) != (str(w), str(h)):
    problems.append(f"width, height and viewBox must be {w}x{h}")
if re.search(r"#(fff|ffffff|000|000000)\b", text, re.I):
    problems.append("pure white or black")
if problems:
    sys.exit(f"{name}: " + "; ".join(sorted(set(problems))))

folder = ROOT / "chopit iOS/Art.xcassets" / f"{name}.imageset"
folder.mkdir(parents=True, exist_ok=True)
(folder / f"{name}.svg").write_text(text)
(folder / "Contents.json").write_text(json.dumps({
    "images": [{"idiom": "universal", "filename": f"{name}.svg"}],
    "info": {"author": "xcode", "version": 1},
    "properties": {"preserves-vector-representation": True}}, indent=2) + "\n")
print("installed", name)
