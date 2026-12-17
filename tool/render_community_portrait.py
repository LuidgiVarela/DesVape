"""Render one community RGBA thumbnail locally. Reads hex from stdin."""

import re
import struct
import sys
import zlib
from getpass import getpass
from pathlib import Path

SIZE = 96
ROW_BYTES = SIZE * 4
HEX_LENGTH = SIZE * ROW_BYTES * 2


def chunk(kind: bytes, payload: bytes) -> bytes:
    data = kind + payload
    return struct.pack(">I", len(payload)) + data + struct.pack(">I", zlib.crc32(data))


if len(sys.argv) != 2 or Path(sys.argv[1]).suffix.lower() != ".png":
    raise SystemExit("Uso: python tool/render_community_portrait.py <arquivo.png>")

hex_pixels = (
    getpass("Cole somente o hex da miniatura e pressione Enter: ")
    if sys.stdin.isatty()
    else sys.stdin.read(HEX_LENGTH + 3).strip()
)
if len(hex_pixels) != HEX_LENGTH or not re.fullmatch(r"[0-9a-fA-F]+", hex_pixels):
    raise SystemExit("A miniatura precisa ter 96 × 96 pixels RGBA em hexadecimal.")

pixels = bytes.fromhex(hex_pixels)
rows = b"".join(
    b"\0" + pixels[offset : offset + ROW_BYTES]
    for offset in range(0, len(pixels), ROW_BYTES)
)
with Path(sys.argv[1]).open("xb") as output:
    output.write(b"\x89PNG\r\n\x1a\n")
    output.write(chunk(b"IHDR", struct.pack(">IIBBBBB", SIZE, SIZE, 8, 6, 0, 0, 0)))
    output.write(chunk(b"IDAT", zlib.compress(rows)))
    output.write(chunk(b"IEND", b""))
