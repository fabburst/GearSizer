#!/usr/bin/env python3
"""Génère l'icône GearSizer.icns (roue dentée cyan sur fond ardoise, style macOS)."""
import math
import shutil
import subprocess
from pathlib import Path

from PIL import Image, ImageDraw

S = 1024
ROOT = Path(__file__).resolve().parent.parent
ICONSET = ROOT / "Resources" / "GearSizer.iconset"
ICNS = ROOT / "Resources" / "GearSizer.icns"

img = Image.new("RGBA", (S, S), (0, 0, 0, 0))

# --- Fond : rectangle arrondi avec dégradé ardoise (style Big Sur+) ---
inner = 824
margin = (S - inner) // 2
radius = int(inner * 0.2237)

grad = Image.new("RGBA", (inner, inner))
px = grad.load()
top, bottom = (15, 23, 42), (30, 41, 59)
for y in range(inner):
    t = y / (inner - 1)
    color = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3)) + (255,)
    for x in range(inner):
        px[x, y] = color

mask = Image.new("L", (inner, inner), 0)
ImageDraw.Draw(mask).rounded_rectangle([0, 0, inner - 1, inner - 1], radius=radius, fill=255)
img.paste(grad, (margin, margin), mask)

# --- Roue dentée cyan ---
d = ImageDraw.Draw(img)
cx = cy = S // 2
teeth = 12
r_tip, r_root, r_bore, r_hub = 300, 240, 90, 140
accent = (56, 189, 248, 255)  # cyan #38bdf8, couleur principale de l'app

half_tooth = math.radians(360 / teeth * 0.20)
half_gap = math.radians(360 / teeth * 0.30)
for i in range(teeth):
    a0 = i * 2 * math.pi / teeth
    seq = [
        (r_root, a0 - half_gap),
        (r_tip, a0 - half_tooth),
        (r_tip, a0 + half_tooth),
        (r_root, a0 + half_gap),
    ]
    d.polygon([(cx + r * math.cos(a), cy + r * math.sin(a)) for r, a in seq], fill=accent)
d.ellipse([cx - r_root, cy - r_root, cx + r_root, cy + r_root], fill=accent)
# Cercle primitif en pointillés verts (clin d'œil au schéma de l'app)
d.ellipse([cx - 195, cy - 195, cx + 195, cy + 195], outline=(16, 185, 129, 200), width=8)
# Moyeu + alésage
d.ellipse([cx - r_hub, cy - r_hub, cx + r_hub, cy + r_hub], outline=(148, 163, 184, 255), width=16)
d.ellipse([cx - r_bore, cy - r_bore, cx + r_bore, cy + r_bore], fill=(15, 23, 42, 255))

# --- Export iconset + icns ---
ICONSET.mkdir(parents=True, exist_ok=True)
for base in (16, 32, 128, 256, 512):
    for scale, suffix in ((1, ""), (2, "@2x")):
        size = base * scale
        img.resize((size, size), Image.LANCZOS).save(ICONSET / f"icon_{base}x{base}{suffix}.png")

subprocess.run(["iconutil", "-c", "icns", str(ICONSET), "-o", str(ICNS)], check=True)
shutil.rmtree(ICONSET)
print(f"Icône générée : {ICNS}")
