"""
Generates 64x64 placeholder PNGs for every tea variant + ttea_seed + wx78module_ttea.
Drop them into images/inventoryimages/ so autocompiler turns them into .tex/.xml.

Each placeholder is a flat coloured square with a 1-2 letter label baked in.
Replace with real artwork when ready and re-run tools/build_assets.py — the
file paths stay the same.

Mirror the TEA_VARIANTS registry in modmain.lua: 20 surface variants + 5
cave-exclusive variants (registered via RegisterTeaVariant()).
"""
from __future__ import annotations

import os
import sys

try:
    from PIL import Image, ImageDraw, ImageFont
except ImportError:
    sys.stderr.write("Pillow is required: pip install Pillow\n")
    raise SystemExit(2)

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT  = os.path.join(REPO, "images", "inventoryimages")

# Cup tint + 1-2 letter label for each tea variant. Mirrors TEA_VARIANTS in modmain.lua.
PLACEHOLDERS = [
    # (prefab,                 (R, G, B),       label)
    ("ttea_meat",         (180,  60,  60), "M"),
    ("ttea_monster",      (120,  60, 140), "MM"),
    ("ttea_fish",         ( 80, 130, 180), "F"),
    ("ttea_honey",        (210, 160,  40), "H"),
    ("ttea_carrot",       (220, 120,  50), "Cr"),
    ("ttea_berries",      (170,  50,  90), "B"),
    ("ttea_butter",       (230, 210, 130), "Bt"),
    ("ttea_dragonfruit",  (230,  90, 130), "Df"),
    ("ttea_pumpkin",      (220, 130,  50), "Pk"),
    ("ttea_durian",       (170, 170,  50), "Du"),
    ("ttea_eggplant",     ( 90,  50, 130), "Ep"),
    ("ttea_corn",         (230, 210,  60), "Co"),
    ("ttea_mushroom",     (170,  50,  50), "Sh"),
    ("ttea_garlic",       (220, 210, 180), "Ga"),
    ("ttea_pomegranate",  (180,  40,  60), "Pg"),
    ("ttea_egg",          (230, 220, 170), "E"),
    ("ttea_cactus",       ( 80, 140,  70), "Ca"),
    ("ttea_kelp",         ( 60, 120,  90), "Kp"),
    ("ttea_mandrake",     (200, 230, 140), "Mn"),
    ("ttea_lichen",       (130, 140,  90), "Li"),

    # Cave-exclusive variants (added in [Unreleased]; ingredients only spawn underground)
    ("ttea_glowberry",     ( 50,  90, 200), "Gb"),
    ("ttea_slurper",       ( 70,  40,  90), "Sl"),
    ("ttea_mushtree",      (150, 210, 140), "Mt"),
    ("ttea_bluemushroom",  (120, 170, 230), "Bm"),
    ("ttea_greenmushroom", (130, 150,  70), "Gm"),

    # Non-tea placeholders
    ("ttea_seed",         (130, 110,  60), "S"),
    ("wx78module_ttea",   ( 70, 110,  90), "CT"),
]


def render(prefab: str, rgb: tuple[int, int, int], label: str) -> None:
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, prefab + ".png")
    bmp = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    draw = ImageDraw.Draw(bmp)
    draw.rectangle((2, 2, 61, 61), fill=rgb + (255,), outline=(40, 40, 40, 255), width=2)
    try:
        font = ImageFont.truetype("seguibl.ttf", 28)
    except OSError:
        try:
            font = ImageFont.truetype("arialbd.ttf", 28)
        except OSError:
            font = ImageFont.load_default()
    bbox = draw.textbbox((0, 0), label, font=font)
    tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
    draw.text(((64 - tw) // 2 - bbox[0], (64 - th) // 2 - bbox[1]),
              label, fill=(255, 255, 255, 230), font=font)
    bmp.save(path, "PNG")
    print(f"  wrote {os.path.relpath(path, REPO)}  ({rgb}, '{label}')")


def main() -> int:
    print(f"Writing {len(PLACEHOLDERS)} placeholders to {os.path.relpath(OUT, REPO)}/")
    for prefab, rgb, label in PLACEHOLDERS:
        render(prefab, rgb, label)
    print("done.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
