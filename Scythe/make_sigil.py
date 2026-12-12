# Draws the scythe's medallion symbol (our own design) as textures, the Mjolnir way:
# the symbol lives in an emissive map, with a colour map underneath. Run with normal Python (needs Pillow).
# Out: textures/sigil_color.png, textures/sigil_emit.png (1024 px)
import math, os
from PIL import Image, ImageDraw, ImageFilter, ImageChops

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "textures"); os.makedirs(OUT, exist_ok=True)
N = 1024; c = N / 2

def lines_layer(width):
    """The symbol: an inverted crescent cradling a long blade stroke, crossed by two hooked strokes, three dots."""
    im = Image.new("L", (N, N), 0); d = ImageDraw.Draw(im)
    R = N * 0.40
    d.ellipse([c - R, c - R, c + R, c + R], outline=255, width=max(4, width // 2))              # outer ring
    # crescent: a thick arc open at the top
    r1 = N * 0.25
    d.arc([c - r1, c - r1 + 40, c + r1, c + r1 + 40], 200 - 180 + 20, 160 + 180 - 20 - 180, fill=255, width=width)
    d.arc([c - r1, c - r1 + 40, c + r1, c + r1 + 40], 20, 160, fill=255, width=width)
    # vertical blade stroke with pointed ends
    L = N * 0.33; w = width * 0.9
    d.polygon([(c, c - L), (c + w, c - L * 0.55), (c + w * 0.6, c + L * 0.55), (c, c + L), (c - w * 0.6, c + L * 0.55), (c - w, c - L * 0.55)], fill=255)
    # two hooked cross strokes (like a scythe's snath crossing the blade)
    for s in (+1, -1):
        pts = []
        for k in range(14):
            t = k / 13; a = math.radians(-35 + 70 * t)
            pts.append((c + s * (N * 0.05 + N * 0.20 * t), c - N * 0.05 - N * 0.10 * math.sin(math.pi * t) + N * 0.12 * t))
        d.line(pts, fill=255, width=int(width * 0.7), joint="curve")
        tx, ty = pts[-1]; d.polygon([(tx, ty - width), (tx + s * width * 1.8, ty + width * 0.4), (tx, ty + width * 0.6)], fill=255)
    for k in (-1, 0, 1):                                                                          # three dots
        x = c + k * N * 0.09; y = c + N * 0.31 - abs(k) * N * 0.03; r = width * 0.55
        d.ellipse([x - r, y - r, x + r, y + r], fill=255)
    return im

core = lines_layer(26)
glow = core.filter(ImageFilter.GaussianBlur(18))
emit = ImageChops.add(core, glow.point(lambda v: int(v * 0.8)))
# colour map: dark crimson disc with a radial falloff, the symbol pale pink on top
yy, xx = [i for i in range(N)], None
col = Image.new("RGB", (N, N))
px = col.load()
for y in range(N):
    for x in range(N):
        r = math.hypot(x - c, y - c) / (N / 2)
        k = max(0.0, 1 - r)
        px[x, y] = (int(40 + 70 * k), int(2 + 4 * k), int(10 + 14 * k))
pink = Image.new("RGB", (N, N), (255, 200, 220))
col = Image.composite(pink, col, core)
col.save(os.path.join(OUT, "sigil_color.png"))
Image.merge("RGB", (emit, emit.point(lambda v: int(v * 0.25)), emit.point(lambda v: int(v * 0.45)))).save(os.path.join(OUT, "sigil_emit.png"))
print("ok", OUT)
