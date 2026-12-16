"""Rasterize assets/logo.svg geometry to PNG using PIL (no cairosvg needed)."""
from PIL import Image, ImageDraw, ImageFont

S = 2  # supersample scale
W, H = 512 * S, 420 * S

def cubic(p0, p1, p2, p3, n=32):
    pts = []
    for i in range(n + 1):
        t = i / n
        mt = 1 - t
        x = mt**3*p0[0] + 3*mt*mt*t*p1[0] + 3*mt*t*t*p2[0] + t**3*p3[0]
        y = mt**3*p0[1] + 3*mt*mt*t*p1[1] + 3*mt*t*t*p2[1] + t**3*p3[1]
        pts.append((x * S, y * S))
    return pts

def fill_poly(draw, segs, start, color):
    pts = [ (start[0]*S, start[1]*S) ]
    cur = start
    for seg in segs:
        pts += cubic(cur, seg[0], seg[1], seg[2], 32)
        cur = seg[2]
    draw.polygon(pts, fill=color)

BRIM   = [((28,224),(70,208),(110,218)), ((170,232),(342,232),(402,218)), ((442,208),(484,224),(484,250)), ((484,282),(400,316),(256,316)), ((112,316),(28,282),(28,250))]
BRIMHI = [((120,258),(392,258),(452,244)), ((452,258),(380,284),(256,284)), ((132,284),(60,258),(60,244))]
CROWN  = [((142,150),(178,92),(256,92)), ((334,92),(370,150),(364,236)), ((310,252),(202,252),(148,236))]
CREASE = [((224,118),(288,118),(308,100)), ((296,92),(216,92),(204,100))]
BAND   = [((202,230),(310,230),(364,214))]

def render(bg, text_color, out):
    img = Image.new("RGB", (W, H), bg)
    d = ImageDraw.Draw(img)
    fill_poly(d, BRIM,   (28,250),  "#6F4E2E")
    fill_poly(d, BRIMHI, (60,244),  "#8B5E34")
    fill_poly(d, CROWN,  (148,236), "#8B5E34")
    fill_poly(d, CREASE, (204,100), "#6F4E2E")
    # crease side lines (stroke)
    for seg in ([(180,170),(186,210),(192,232)], [(332,170),(326,210),(320,232)]):
        pts = [(180*S,120*S)] + cubic((180,120), seg[0], seg[1], seg[2]) if seg[0][0]==180 else [(332*S,120*S)] + cubic((332,120), seg[0], seg[1], seg[2])
        d.line(pts, fill="#6F4E2E", width=int(8*S), joint="curve")
    # band: cubic then line to (364,236) then cubic back
    pts = [(148*S,214*S)] + cubic((148,214),(202,230),(310,230),(364,214)) + [(364*S,236*S)] + cubic((364,236),(310,252),(202,252),(148,236))
    d.polygon(pts, fill="#4A3018")
    # text
    font = None
    import os
    fonts_dir = os.path.join(os.environ.get("WINDIR", r"C:\Windows"), "Fonts")
    for name in (os.path.join(fonts_dir, "Inkfree.ttf"),
                 os.path.join(fonts_dir, "Gabriola.ttf"),
                 os.path.join(fonts_dir, "arialbd.ttf"),
                 os.path.join(fonts_dir, "arial.ttf"),
                 "arialbd.ttf", "arial.ttf"):
        try:
            font = ImageFont.truetype(name, 100*S)
            break
        except OSError:
            continue
    if font is None:
        font = ImageFont.load_default()
    # SVG y=392 is the baseline; anchor 'ms' = middle-horizontal, baseline
    # drop shadow: black at 35% alpha, offset +3,+3 (matches baked SVG)
    overlay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    od = ImageDraw.Draw(overlay)
    od.text((W/2 + 3*S, 392*S + 3*S), "Toolwisz", font=font, fill=(0, 0, 0, 90), anchor="ms")
    img = Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB")
    d = ImageDraw.Draw(img)
    d.text((W/2, 392*S), "Toolwisz", font=font, fill=text_color, anchor="ms")
    img.save(out)
    print("saved", out)


def make_compare():
    """Side-by-side: plain vs black outline vs drop shadow, light + dark."""
    from PIL import ImageFont as IF
    cw, ch = 1000, 620
    img = Image.new("RGB", (cw, ch), "#ffffff")
    d = ImageDraw.Draw(img)
    font = None
    import os
    fd = os.path.join(os.environ.get("WINDIR", r"C:\Windows"), "Fonts")
    font = IF.truetype(os.path.join(fd, "Inkfree.ttf"), 90)
    label = IF.truetype(os.path.join(fd, "arialbd.ttf"), 22)
    variants = [("plain", {}), ("black outline", {"stroke_width": 5, "stroke_fill": "#000000"}),
                ("drop shadow", None)]
    for row, bg in enumerate(("#ffffff", "#0d1117")):
        y0 = 40 + row * 300
        d.rectangle([0, y0 - 20, cw, y0 + 260], fill=bg)
        for col, (name, kw) in enumerate(variants):
            x = 60 + col * 330
            d.text((x, y0), name, font=label, fill="#888888")
            pos = (x + 140, y0 + 150)
            if kw is None:  # drop shadow
                ov = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
                od = ImageDraw.Draw(ov)
                od.text((pos[0] + 3, pos[1] + 3), "Toolwisz", font=font, fill=(0, 0, 0, 90), anchor="mm")
                img2 = Image.alpha_composite(img.convert("RGBA"), ov).convert("RGB")
                img.paste(img2, (0, 0))
                d = ImageDraw.Draw(img)
            d.text(pos, "Toolwisz", font=font, fill="#CC5500", anchor="mm", **(kw or {}))
    img.save("logo-compare-treatments.png")
    print("saved logo-compare-treatments.png")

render("#ffffff", "#CC5500", "logo-preview-light.png")
render("#0d1117", "#CC5500", "logo-preview-dark.png")
make_compare()
