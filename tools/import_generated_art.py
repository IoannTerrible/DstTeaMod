"""
Batch-import user-generated tea artwork from images/<name>.png into the
inventoryimages tree at 64x64. Run once when a new batch lands; the
autocompiler picks up the resized PNGs and rebuilds .tex/.xml.

Mapping: filename in images/ -> ttea_<variant>.png in images/inventoryimages/.
Update IMPORT_MAP when more art arrives.
"""
from __future__ import annotations

import os
import sys

try:
    from PIL import Image
except ImportError:
    sys.stderr.write("Pillow is required: pip install Pillow\n")
    raise SystemExit(2)

# Source art lives in art_sources/ (NOT images/) so the Klei autocompiler — which
# walks images/ recursively — doesn't try to atlas the full-resolution originals
# as inventory icons. images/ is autocompiler territory; art_sources/ is human-
# managed staging.
REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
SRC  = os.path.join(REPO, "art_sources")
DST  = os.path.join(REPO, "images", "inventoryimages")
SIZE = 64

# Source filename -> destination variant prefab (extension implicit, both .png).
IMPORT_MAP = {
    "meat.png":         "ttea_meat",
    "MosnterMeat.png":  "ttea_monster",
    "FishTea.png":      "ttea_fish",
    "honey.png":        "ttea_honey",
    "carrot.png":       "ttea_carrot",
    "berry.png":        "ttea_berries",
    "dragon.png":       "ttea_dragonfruit",
    "pumpking.png":     "ttea_pumpkin",
    "durian.png":       "ttea_durian",
    "Mushtree.png":     "ttea_mushtree",
    "slurper.png":      "ttea_slurper",
    "GlowBerry.png":    "ttea_glowberry",
}


def main() -> int:
    if not os.path.isdir(DST):
        os.makedirs(DST, exist_ok=True)

    imported, missing = 0, []
    for src_name, prefab in IMPORT_MAP.items():
        src_path = os.path.join(SRC, src_name)
        dst_path = os.path.join(DST, prefab + ".png")
        if not os.path.exists(src_path):
            missing.append(src_name)
            continue
        with Image.open(src_path) as im:
            im = im.convert("RGBA")
            resized = im.resize((SIZE, SIZE), Image.LANCZOS)
            resized.save(dst_path, "PNG")
            print(f"  {src_name:<22} -> inventoryimages/{prefab}.png  ({im.size[0]}x{im.size[1]} -> {SIZE}x{SIZE})")
        imported += 1

    print(f"\nimported {imported}/{len(IMPORT_MAP)} variants.")
    if missing:
        print("missing source files:")
        for m in missing:
            print(f"  - {m}")
    return 0 if not missing else 1


if __name__ == "__main__":
    raise SystemExit(main())
