#!/usr/bin/env python3
"""Generate a self-drawn placeholder app icon (1024x1024 PNG).

Stdlib only (zlib + struct); no Pillow dependency on the runner. The icon is
a plain dark placeholder with no Minecraft/Mojang/Microsoft logo, block
texture, character, or copyrighted artwork.
"""
import os
import struct
import zlib

SIZE = 1024
BG = (11, 16, 32)
OUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "Resources", "icon")
OUT_PNG = os.path.join(OUT_DIR, "AppIcon-1024.png")


def _chunk(tag: bytes, data: bytes) -> bytes:
    body = tag + data
    return struct.pack(">I", len(data)) + body + struct.pack(">I", zlib.crc32(body) & 0xFFFFFFFF)


def write_png(path: str, width: int, height: int, rgb: tuple[int, int, int]) -> None:
    row = bytes([0]) + bytes(rgb) * width
    raw = row * height
    ihdr = struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)
    png = (
        b"\x89PNG\r\n\x1a\n"
        + _chunk(b"IHDR", ihdr)
        + _chunk(b"IDAT", zlib.compress(raw, 9))
        + _chunk(b"IEND", b"")
    )
    with open(path, "wb") as fh:
        fh.write(png)


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    write_png(OUT_PNG, SIZE, SIZE, BG)
    print(f"wrote {os.path.abspath(OUT_PNG)}")


if __name__ == "__main__":
    main()
