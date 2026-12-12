# Flame relief mask for the awakened armour (run with normal Python + Pillow): python flame_mask.py
import math, os
HERE = os.path.dirname(os.path.abspath(__file__))
FLAME_IMG = os.path.join(HERE, 'textures', 'flame_mask.png'); os.makedirs(os.path.dirname(FLAME_IMG), exist_ok=True)
def make_flame_mask():
    """Flame-tongue relief mask (white = raised), drawn in the hand's back-of-hand / bracer projection (Y, Z)."""
    from PIL import Image, ImageDraw, ImageFilter
    W = 1024; im = Image.new("L", (W, W), 0); d = ImageDraw.Draw(im)
    def tongue(x0, y0, h, w, lean, flip=1):
        # a curling flame tongue: wide base, S-curved, sharp tip (polygon from two bezier-ish edges)
        pts_l, pts_r = [], []
        for i in range(25):
            t = i / 24.0
            cx = x0 + flip * (lean * math.sin(t * math.pi * 0.9) * w + 0.6 * w * t * t)
            wid = w * (1 - t) ** 0.8 * (0.55 + 0.45 * math.cos(t * math.pi * 0.5))
            y = y0 - h * t
            pts_l.append((cx - wid, y)); pts_r.append((cx + wid * 0.6, y))
        d.polygon(pts_l + list(reversed(pts_r)), fill=255)
    # the image covers object Y in [-0.6, 0.6] (u) and Z in [-1.2, 1.2] (v, up)
    def P(y, z): return ((y + 0.6) / 1.2 * W, (1.2 - z) / 2.4 * W)
    for (y, z, h, w, lean, fl) in ((-0.22, -0.62, 0.34, 0.09, 0.8, 1), (0.22, -0.62, 0.34, 0.09, 0.8, -1),     # hand back, beside the dial
                                    (-0.3, 0.12, 0.62, 0.12, 0.9, 1), (0.0, 0.12, 0.78, 0.13, 0.6, -1), (0.3, 0.12, 0.62, 0.12, 0.9, -1)):  # bracer
        x0, y0 = P(y, z); tongue(x0, y0, h / 2.4 * W, w / 1.2 * W, lean, fl)
    im = im.filter(ImageFilter.GaussianBlur(3)); im.save(FLAME_IMG)

make_flame_mask()
print('wrote', FLAME_IMG)
