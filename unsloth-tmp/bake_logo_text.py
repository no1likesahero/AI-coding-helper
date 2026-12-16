"""Bake 'Toolwisz' glyph outlines from Ink Free into assets/logo.svg as vector paths."""
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SVG = ROOT / "assets" / "logo.svg"
TEXT = "Toolwisz"
FONT = r"C:\Windows\Fonts\Inkfree.ttf"

font = TTFont(FONT)
upem = font["head"].unitsPerEm
glyph_set = font.getGlyphSet()
cmap = font.getBestCmap()

SIZE = 100.0  # px; Ink Free runs small at 72, scaled up to match hat width
s = SIZE / upem

# measure total advance
advances = []
for ch in TEXT:
    gname = cmap[ord(ch)]
    advances.append(glyph_set[gname].width)
total = sum(advances) * s

# shrink to fit inside 512-wide viewBox with margins
MAXW = 460.0
if total > MAXW:
    s *= MAXW / total
    total = MAXW

BASELINE = 392.0
TX = (512.0 - total) / 2.0

parts = []
x = TX
for ch, adv in zip(TEXT, advances):
    gname = cmap[ord(ch)]
    pen = SVGPathPen(glyph_set)
    glyph_set[gname].draw(pen)
    d = pen.getCommands()
    if d.strip():
        parts.append('<path transform="translate(%.2f %.2f) scale(%.6f %.6f)" d="%s"/>'
                     % (x, BASELINE, s, -s, d))
    x += adv * s

# Drop shadow: duplicate paths offset +3,+3 in black at 35% opacity, behind main text
shadow = '<g fill="#000000" fill-opacity="0.35" transform="translate(3 3)" aria-hidden="true">' + "".join(parts) + "</g>"
group = shadow + '<g fill="#CC5500" aria-hidden="true">' + "".join(parts) + "</g>"

svg = SVG.read_text(encoding="utf-8")
new_svg = re.sub(r"<text[\s\S]*?</text>", group, svg, count=1)
assert new_svg != svg, "no <text> element found to replace"
SVG.write_text(new_svg, encoding="utf-8")
print("baked", len(parts), "glyphs; scale=%.6f total_width=%.1f" % (s, total))
print("svg bytes:", len(new_svg))
