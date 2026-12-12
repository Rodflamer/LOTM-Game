# Jester symbol for the scythe's medallion lens (2026-11-18). Our own drawing in the style of the user's third reference
# (a bold jester-hat emblem): two curled hat points, a diamond above, a long spike below with two side points, two bells.
# Chosen because a bold symmetric silhouette reads best on a small round lens and matches the scythe's spiky look.
# Out: textures/jester_color.png, textures/jester_emit.png (1024 px), same layout as the old sigil (colour + emissive).
import math, os
from PIL import Image, ImageDraw, ImageFilter, ImageChops

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "textures"); os.makedirs(OUT, exist_ok=True)
N = 1024; SS = 3; M = N * SS; c = M / 2

def P(x, y): return (x * SS, y * SS)
def quad(p0, p1, p2, n=24):
    return [((1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t * t * p2[0], (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t * t * p2[1])
            for t in (k / n for k in range(n + 1))]
def mirror(pts): return [(N - x, y) for x, y in pts]

def cubic(p0, p1, p2, p3, n=40):
    return [tuple((1 - t) ** 3 * p0[j] + 3 * (1 - t) ** 2 * t * p1[j] + 3 * (1 - t) * t * t * p2[j] + t ** 3 * p3[j] for j in range(2))
            for t in (k / n for k in range(n + 1))]

def emblem():
    """v2 (more detailed): tapered cubic curves, the two hat points CROSS at the centre like the reference, engraved
    centre lines on every point, an inlaid diamond, bells hung on fine cords with slits, and a filigree ring."""
    fill = Image.new("L", (M, M), 0); d = ImageDraw.Draw(fill)
    eng = Image.new("L", (M, M), 0); e = ImageDraw.Draw(eng)            # engraved (dark) lines cut into the fill
    W = lambda w: int(w * SS)
    # hat point (left half drawn from the RIGHT of centre, so the two points cross in an X)
    horn = cubic((560, 640), (470, 330), (250, 230), (118, 600)) + [(104, 662)] + cubic((150, 600), (250, 360), (420, 420), (500, 700))
    horn_spine = cubic((532, 650), (450, 360), (250, 300), (130, 610), 30)
    for pts, spine in ((horn, horn_spine), (mirror(horn), mirror(horn_spine))):
        d.polygon([P(*p) for p in pts], fill=255)
        e.line([P(*p) for p in spine[3:-3]], fill=255, width=W(9), joint="curve")
    # body: narrow waist, long spike, engraved spine
    body = [(474, 600), (512, 560), (550, 600), (546, 690), (528, 760), (512, 975), (496, 760), (478, 690)]
    d.polygon([P(*p) for p in body], fill=255)
    e.line([P(512, 620), P(512, 900)], fill=255, width=W(7))
    # side points flaring from the waist, each with its own engraved line
    side = cubic((490, 660), (440, 700), (390, 770), (322, 900)) + cubic((322, 900), (400, 810), (452, 770), (504, 760))
    side_sp = cubic((492, 700), (440, 740), (390, 800), (345, 870), 20)
    for pts, spine in ((side, side_sp), (mirror(side), mirror(side_sp))):
        d.polygon([P(*p) for p in pts], fill=255)
        e.line([P(*p) for p in spine[2:-3]], fill=255, width=W(6), joint="curve")
    # diamond with an engraved inner diamond and a centre jewel
    D = [(512, 120), (580, 285), (512, 440), (444, 285)]
    d.polygon([P(*p) for p in D], fill=255)
    inner = [(512 + (x - 512) * 0.62, 283 + (y - 283) * 0.62) for x, y in D]
    e.line([P(*p) for p in inner + [inner[0]]], fill=255, width=W(8))
    d.ellipse([P(498, 269), P(526, 297)], fill=255)
    # bells: a fine cord from each hat tip, a round bell with a slit and a sound hole
    for sx in (1, -1):
        tip = (104, 662) if sx == 1 else (N - 104, 662)
        bx = 128 if sx == 1 else N - 128; by = 780; r = 40
        d.line([P(*tip), P(bx, by - r)], fill=255, width=W(7))
        d.ellipse([P(bx - r, by - r), P(bx + r, by + r)], fill=255)
        e.line([P(bx - r * 0.8, by + 6), P(bx + r * 0.8, by + 6)], fill=255, width=W(7))
        e.ellipse([P(bx - 7, by + 16), P(bx + 7, by + 30)], fill=255)
    # filigree ring: a fine circle with four small diamonds and dotted beads between them
    R = 470
    d.ellipse([P(512 - R, 512 - R), P(512 + R, 512 + R)], outline=255, width=W(8))
    for k in range(4):
        a = math.pi / 2 * k + math.pi / 4
        cx, cy = 512 + R * math.cos(a), 512 + R * math.sin(a); s = 26
        d.polygon([P(cx, cy - s), P(cx + s * 0.7, cy), P(cx, cy + s), P(cx - s * 0.7, cy)], fill=255)
    for k in range(32):
        a = 2 * math.pi * k / 32
        if any(abs((a - (math.pi / 2 * j + math.pi / 4) + math.pi) % (2 * math.pi) - math.pi) < 0.12 for j in range(4)): continue
        cx, cy = 512 + (R - 26) * math.cos(a), 512 + (R - 26) * math.sin(a)
        d.ellipse([P(cx - 5, cy - 5), P(cx + 5, cy + 5)], fill=255)
    im = ImageChops.subtract(fill, eng)
    # shrink so the whole emblem sits inside the part of the lens the ring leaves visible
    k = 0.72; small = im.resize((int(M * k), int(M * k)), Image.LANCZOS)
    out = Image.new("L", (M, M), 0); off = int(M * (1 - k) / 2); out.paste(small, (off, off))
    return out.resize((N, N), Image.LANCZOS)

core = emblem()
glow = core.filter(ImageFilter.GaussianBlur(10))
emit = ImageChops.add(core, glow.point(lambda v: int(v * 0.8)))
col = Image.new("RGB", (N, N)); px = col.load(); cc = N / 2
for y in range(N):
    for x in range(N):
        k = max(0.0, 1 - math.hypot(x - cc, y - cc) / cc)
        px[x, y] = (int(40 + 70 * k), int(2 + 4 * k), int(10 + 14 * k))
col = Image.composite(Image.new("RGB", (N, N), (255, 200, 220)), col, core)
col.save(os.path.join(OUT, "jester_color.png"))
Image.merge("RGB", (emit, emit.point(lambda v: int(v * 0.25)), emit.point(lambda v: int(v * 0.45)))).save(os.path.join(OUT, "jester_emit.png"))
prev = Image.new("RGB", (820, 400)); prev.paste(col.resize((400, 400)), (0, 0)); prev.paste(Image.open(os.path.join(OUT, "jester_emit.png")).resize((400, 400)), (420, 0))
prev.save(os.path.join(OUT, "_jester_preview.png")); print("ok")
