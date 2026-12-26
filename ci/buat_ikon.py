"""Membuat logo transparan (sudut membulat) + ikon peluncur Android dari ci/logo_sumber.jpg.
Hasil: assets/logo_ruang_belajar.webp dan ci/ikon/*. Dijalankan manual saat logo berganti."""
import pathlib, numpy as np
from PIL import Image, ImageDraw
R = pathlib.Path(__file__).resolve().parent.parent
src = Image.open(R / "ci/logo_sumber.jpg").convert("RGB")
n = src.size[0]
SS = 4
m = Image.new("L", (n * SS, n * SS), 0)
ImageDraw.Draw(m).rounded_rectangle((4 * SS, 4 * SS, (n - 5) * SS, (n - 5) * SS), radius=326 * SS, fill=255)
m = m.resize((n, n), Image.LANCZOS)
logo = src.copy(); logo.putalpha(m)
bbox = logo.getbbox(); logo = logo.crop(bbox)
sq = max(logo.size); canvas = Image.new("RGBA", (sq, sq), (0, 0, 0, 0)); canvas.paste(logo, ((sq - logo.size[0]) // 2, (sq - logo.size[1]) // 2)); logo = canvas
logo.resize((640, 640), Image.LANCZOS).save(R / "assets/logo_ruang_belajar.webp", quality=88, method=6)
out = R / "ci/ikon"
for d, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
    p = out / f"mipmap-{d}"; p.mkdir(parents=True, exist_ok=True)
    logo.resize((px, px), Image.LANCZOS).save(p / "ic_launcher.png", optimize=True)
for d, px in {"mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324, "xxxhdpi": 432}.items():
    p = out / f"mipmap-{d}"; p.mkdir(parents=True, exist_ok=True)
    c = Image.new("RGBA", (px, px), (0, 0, 0, 0)); s = int(px * 0.70)
    c.paste(logo.resize((s, s), Image.LANCZOS), ((px - s) // 2, (px - s) // 2))
    c.save(p / "ic_launcher_foreground.png", optimize=True)
a = np.array(src); r, g, b = a[600, 40]; print("warna tepi: #%02X%02X%02X" % (r, g, b))
(out / "warna.txt").write_text("#%02X%02X%02X" % (r, g, b))

