# Contact sheets for reference videos: N frames per sheet with timestamps.
# python make_sheets.py <out_dir> <video>...    (uses the ffmpeg bundled with imageio-ffmpeg)
import sys, os, re, subprocess, tempfile, glob
import imageio_ffmpeg
from PIL import Image, ImageDraw

FF = imageio_ffmpeg.get_ffmpeg_exe()
out_dir = sys.argv[1]
os.makedirs(out_dir, exist_ok=True)

def duration(p):
    r = subprocess.run([FF, "-i", p], capture_output=True, text=True)
    m = re.search(r"Duration: (\d+):(\d+):([\d.]+)", r.stderr)
    return int(m[1]) * 3600 + int(m[2]) * 60 + float(m[3]) if m else 0

for i, p in enumerate(sys.argv[2:], 1):
    d = duration(p)
    n = 20 if d > 12 else 16
    cols = 5 if n == 20 else 4
    tmp = tempfile.mkdtemp()
    times = [d * (k + 0.5) / n for k in range(n)]
    tiles = []
    for k, t in enumerate(times):
        f = os.path.join(tmp, f"{k:02d}.jpg")
        subprocess.run([FF, "-v", "error", "-ss", f"{t:.2f}", "-i", p, "-frames:v", "1", "-vf", "scale=360:-2", "-y", f])
        if os.path.exists(f):
            im = Image.open(f).convert("RGB"); ImageDraw.Draw(im).text((6, 6), f"{t:.1f}s", fill=(255, 255, 0))
            tiles.append(im)
    if not tiles: print("FAIL", p); continue
    w, h = tiles[0].size
    rows = (len(tiles) + cols - 1) // cols
    sheet = Image.new("RGB", (w * cols, h * rows))
    for k, im in enumerate(tiles): sheet.paste(im.resize((w, h)), ((k % cols) * w, (k // cols) * h))
    name = os.path.join(out_dir, f"ref{i:02d}.jpg")
    sheet.save(name, quality=82)
    print(i, os.path.basename(p), f"{d:.1f}s", tiles[0].size, name)
