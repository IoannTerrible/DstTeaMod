"""
End-to-end asset build for TTeaMod.

Pipeline:
    1. Resize source PNGs (icon.png, tealeaf.png) into the layout
       Klei's autocompiler.exe expects:
           icon.png     -> images/inventoryimages/ttea.png        (64x64)
           tealeaf.png  -> images/inventoryimages/ttea_leaf.png   (64x64)
           icon.png     -> images/modicon/modicon.png             (256x256)
    2. Invoke autocompiler.exe from Don't Starve Mod Tools (Steam App 245850).
       It walks images/ recursively and produces .tex (DXT5 + full mip pyramid)
       and .xml (single-element atlas) next to each source PNG.
    3. Move the modicon artefacts back to the repo root (where modinfo.lua
       expects them: icon = "modicon.tex", icon_atlas = "modicon.xml").
    4. Remove the staging directory images/modicon/.

Run after editing icon.png or tealeaf.png:
    python tools/build_assets.py

Fallback (no Mod Tools installed):
    python tools/png_to_tex.py icon.png    --name modicon   --out .                       --size 256
    python tools/png_to_tex.py icon.png    --name ttea      --out images/inventoryimages  --size 64
    python tools/png_to_tex.py tealeaf.png --name ttea_leaf --out images/inventoryimages  --size 64
The fallback writes uncompressed BGRA KTEX, ~6x larger than autocompiler's DXT5.
"""

from __future__ import annotations

import os
import shutil
import subprocess
import sys

try:
    from PIL import Image
except ImportError:
    sys.stderr.write("Pillow is required: pip install Pillow\n")
    raise SystemExit(2)

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))

RESIZE_JOBS = [
    # Inventory icons (Klei `png` compiler, scans images/)
    ("icon.png",    "images/inventoryimages/ttea.png",       64),
    ("tealeaf.png", "images/inventoryimages/ttea_leaf.png",  64),
    # Mod tile / Workshop preview (staged inside images/ for the autocompiler,
    # moved back to repo root after the build — see move_modicon()).
    ("icon.png",    "images/modicon/modicon.png",            256),
    # World-model sprite for the tea cup on the ground.
    # Source for Spriter build exported/ttea/ttea.scml -> anim/ttea.zip.
    ("icon.png",    "exported/ttea/ttea/ttea-0.png",         192),
    # World-model sprite for the tea leaf on the ground.
    # Source for Spriter build exported/ttea_leaf/ttea_leaf.scml -> anim/ttea_leaf.zip.
    ("tealeaf.png", "exported/ttea_leaf/ttea_leaf/ttea_leaf-0.png", 160),
]

AUTOCOMPILER_CANDIDATES = [
    r"C:\Program Files (x86)\Steam\steamapps\common\Don't Starve Mod Tools\mod_tools\autocompiler.exe",
    r"C:\Program Files\Steam\steamapps\common\Don't Starve Mod Tools\mod_tools\autocompiler.exe",
    r"D:\SteamLibrary\steamapps\common\Don't Starve Mod Tools\mod_tools\autocompiler.exe",
    r"E:\SteamLibrary\steamapps\common\Don't Starve Mod Tools\mod_tools\autocompiler.exe",
    r"D:\Steam\steamapps\common\Don't Starve Mod Tools\mod_tools\autocompiler.exe",
]


def find_autocompiler() -> str | None:
    for p in AUTOCOMPILER_CANDIDATES:
        if os.path.exists(p):
            return p
    return None


def resize_sources() -> None:
    for src, dst, size in RESIZE_JOBS:
        src_path = os.path.join(REPO, src)
        dst_path = os.path.join(REPO, dst)
        if not os.path.exists(src_path):
            sys.stderr.write(f"missing source: {src_path}\n")
            raise SystemExit(1)
        if size % 4 != 0:
            sys.stderr.write(f"size {size} not divisible by 4 (autocompiler requires this)\n")
            raise SystemExit(1)
        os.makedirs(os.path.dirname(dst_path), exist_ok=True)
        with Image.open(src_path) as im:
            im = im.convert("RGBA")
            resized = im.resize((size, size), Image.LANCZOS)
            resized.save(dst_path, "PNG")
            print(f"resize: {src} ({im.size[0]}x{im.size[1]}) -> {dst} ({size}x{size})")


def run_autocompiler(exe: str) -> int:
    workdir = os.path.dirname(exe)
    print(f"autocompiler: {exe}")
    # autocompiler.exe writes its progress to stderr; capture & echo both streams.
    p = subprocess.run([exe], cwd=workdir, capture_output=True, text=True)
    if p.stdout:
        print(p.stdout, end="")
    if p.stderr:
        print(p.stderr, end="", file=sys.stderr)
    return p.returncode


def move_modicon() -> None:
    staged_dir = os.path.join(REPO, "images", "modicon")
    for ext in ("tex", "xml"):
        src = os.path.join(staged_dir, f"modicon.{ext}")
        dst = os.path.join(REPO, f"modicon.{ext}")
        if os.path.exists(src):
            shutil.move(src, dst)
            print(f"move: images/modicon/modicon.{ext} -> modicon.{ext}")


def cleanup_staging() -> None:
    staged_dir = os.path.join(REPO, "images", "modicon")
    if os.path.exists(staged_dir):
        shutil.rmtree(staged_dir)
        print(f"clean: removed images/modicon/")


def main() -> int:
    exe = find_autocompiler()
    if exe is None:
        sys.stderr.write(
            "ERROR: Don't Starve Mod Tools not found.\n"
            "  Install via Steam: App ID 245850 (Don't Starve Mod Tools)\n"
            "  Or use the fallback: python tools/png_to_tex.py ...\n"
        )
        return 1

    resize_sources()
    rc = run_autocompiler(exe)
    if rc != 0:
        sys.stderr.write(f"autocompiler exited with code {rc}\n")
        return rc
    move_modicon()
    cleanup_staging()
    print("done.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
