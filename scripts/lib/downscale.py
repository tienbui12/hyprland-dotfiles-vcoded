"""Downscale a PPM to a smaller PNG (box filter) for quick visual inspection."""
import os
import sys
import struct
import zlib

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from preview import load_ppm  # noqa: E402


def downscale_ppm_to_png(ppm_path, png_path, max_w=420):
    w, h, px = load_ppm(ppm_path)
    scale = max(1, w // max_w)
    nw, nh = w // scale, h // scale
    out = bytearray(nw * nh * 3)
    for y in range(nh):
        for x in range(nw):
            r = g = b = 0
            cnt = 0
            for dy in range(scale):
                for dx in range(scale):
                    sx, sy = x * scale + dx, y * scale + dy
                    if sx < w and sy < h:
                        i = (sy * w + sx) * 3
                        r += px[i]; g += px[i + 1]; b += px[i + 2]
                        cnt += 1
            o = (y * nw + x) * 3
            out[o] = r // cnt; out[o + 1] = g // cnt; out[o + 2] = b // cnt

    def chunk(typ, data):
        c = struct.pack('>I', len(data)) + typ + data
        c += struct.pack('>I', zlib.crc32(typ + data) & 0xffffffff)
        return c

    raw = bytearray()
    for y in range(nh):
        raw.append(0)
        raw += out[y * nw * 3:(y + 1) * nw * 3]
    png = b'\x89PNG\r\n\x1a\n'
    png += chunk(b'IHDR', struct.pack('>IIBBBBB', nw, nh, 8, 2, 0, 0, 0))
    png += chunk(b'IDAT', zlib.compress(bytes(raw), 9))
    png += chunk(b'IEND', b'')
    with open(png_path, 'wb') as f:
        f.write(png)
    return png_path, nw, nh


if __name__ == "__main__":
    src = sys.argv[1]
    dst = sys.argv[2] if len(sys.argv) > 2 else "/tmp/preview.png"
    mw = int(sys.argv[3]) if len(sys.argv) > 3 else 420
    p, w, h = downscale_ppm_to_png(src, dst, mw)
    print(f"{p} ({w}x{h})")
