# Dense frame burst: python make_burst.py <video> <t0> <t1> <fps> <out.jpg> [crop w:h:x:y]
import sys, os, subprocess, tempfile, glob
import imageio_ffmpeg
from PIL import Image, ImageDraw
FF = imageio_ffmpeg.get_ffmpeg_exe()
v, t0, t1, fps, out = sys.argv[1], float(sys.argv[2]), float(sys.argv[3]), float(sys.argv[4]), sys.argv[5]
crop = sys.argv[6] if len(sys.argv) > 6 else None
tmp = tempfile.mkdtemp()
vf = (f"crop={crop}," if crop else "") + f"fps={fps},scale=320:-2"
subprocess.run([FF, "-v", "error", "-ss", str(t0), "-t", str(t1 - t0), "-i", v, "-vf", vf, os.path.join(tmp, "%03d.jpg")])
fs = sorted(glob.glob(os.path.join(tmp, "*.jpg")))
ims = []
for k, f in enumerate(fs):
    im = Image.open(f).convert("RGB"); ImageDraw.Draw(im).text((4, 4), f"{t0 + k / fps:.2f}", fill=(255, 255, 0)); ims.append(im)
cols = 6; w, h = ims[0].size; rows = (len(ims) + cols - 1) // cols
sheet = Image.new("RGB", (w * cols, h * rows))
for k, im in enumerate(ims): sheet.paste(im, ((k % cols) * w, (k // cols) * h))
sheet.save(out, quality=85); print(out, len(ims), (w, h))
