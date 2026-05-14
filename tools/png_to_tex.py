"""
Minimal PNG -> KTEX (Klei Texture) converter for Don't Starve Together mods.

Produces an uncompressed 32-bit-per-pixel KTEX file (no DXT compression — pixelformat=4)
plus an accompanying single-element XML atlas. No external tools required; only Pillow.

Use this when you don't have ktools / TEXTool / DST Mod Tools installed and just need
a working inventory icon or modicon. For Workshop-grade compression, prefer real ktools
or TEXTool which produce DXT5 (~6x smaller).

Usage:
    python tools/png_to_tex.py <png>  --name modicon  --out .              --size 256
    python tools/png_to_tex.py <png>  --name ttea     --out images/inventoryimages  --size 64

Emits <name>.tex and <name>.xml in the output directory.
"""

from __future__ import annotations

import argparse
import os
import struct
import sys

try:
    from PIL import Image
except ImportError:
    sys.stderr.write("Pillow is required: pip install Pillow\n")
    raise SystemExit(2)


# ---------------------------------------------------------------------------
# KTEX header (8 bytes total: 4-byte 'KTEX' magic + 4-byte bit-packed info)
# ---------------------------------------------------------------------------
#   bits 0-3   (4)  platform     0 = default / PC
#   bits 4-8   (5)  pixelformat  0=DXT1, 1=DXT3, 2=DXT5, 4=ARGB-uncompressed, 7=BGRA
#   bits 9-12  (4)  texturetype  1 = 2D
#   bits 13-17 (5)  nummips
#   bits 18-19 (2)  flags        in vanilla often 3; 0 works for mods
#   bits 20-31 (12) fill         always 0xFFF
#
# Each mipmap then has a 10-byte header (uint16 width, uint16 height,
# uint16 pitch, uint32 datasize), followed by all mipmap data in order.

def pack_header(platform: int = 0, pixelformat: int = 4, texturetype: int = 1,
                nummips: int = 1, flags: int = 0, fill: int = 0xFFF) -> int:
    return (
        (platform    & 0xF)   <<  0
      | (pixelformat & 0x1F)  <<  4
      | (texturetype & 0xF)   <<  9
      | (nummips     & 0x1F)  << 13
      | (flags       & 0x3)   << 18
      | (fill        & 0xFFF) << 20
    )


def png_to_tex(png_path: str, tex_path: str, size: int | None = None) -> int:
    """Encode a PNG into uncompressed BGRA KTEX. Returns bytes written."""
    img = Image.open(png_path).convert("RGBA")
    if size is not None:
        img = img.resize((size, size), Image.LANCZOS)

    width, height = img.size

    # DST KTEX expects bottom-up raster order (like classic DDS).
    img = img.transpose(Image.FLIP_TOP_BOTTOM)

    # DST reads pixelformat=4 as a straight R,G,B,A byte stream.
    # Pillow already produces that order — no channel swap needed.
    data = img.tobytes()

    pitch    = width * 4
    datasize = len(data)
    info     = pack_header(pixelformat=4, nummips=1, flags=0)

    with open(tex_path, "wb") as f:
        f.write(b"KTEX")
        f.write(struct.pack("<I", info))
        # Single-mip descriptor:
        f.write(struct.pack("<HHHI", width, height, pitch, datasize))
        f.write(data)

    return 8 + 10 + datasize


def write_atlas_xml(xml_path: str, tex_basename: str) -> None:
    """Single-element atlas pointing at the whole texture.

    The image flip in png_to_tex means the bottom of the file is the visual top,
    so the element UVs invert v (v1=1, v2=0) to read the image right-side-up.
    """
    body = (
        '<Atlas>\n'
        f'    <Texture filename="{tex_basename}.tex" />\n'
        '    <Elements>\n'
        f'        <Element name="{tex_basename}.tex" u1="0.0" u2="1.0" v1="1.0" v2="0.0" />\n'
        '    </Elements>\n'
        '</Atlas>\n'
    )
    with open(xml_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(body)


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("png", help="Source PNG file")
    p.add_argument("--name", required=True,
                   help="Base name for the output .tex / .xml (e.g. modicon, ttea, ttea_leaf)")
    p.add_argument("--out", default=".",
                   help="Output directory (default: current dir)")
    p.add_argument("--size", type=int,
                   help="Resize source to NxN before encoding (e.g. 64 for inventory icons, 256 for modicon)")
    args = p.parse_args()

    os.makedirs(args.out, exist_ok=True)
    tex_path = os.path.join(args.out, args.name + ".tex")
    xml_path = os.path.join(args.out, args.name + ".xml")

    written = png_to_tex(args.png, tex_path, args.size)
    write_atlas_xml(xml_path, args.name)

    print(f"wrote {tex_path}  ({os.path.getsize(tex_path)} bytes)")
    print(f"wrote {xml_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
