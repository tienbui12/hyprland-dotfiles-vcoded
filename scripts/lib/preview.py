"""Render a PPM/PNG as ANSI half-block truecolor for terminal preview."""
import sys
import struct
import zlib


def load_ppm(path):
    with open(path, 'rb') as f:
        data = f.read()
    # parse header: P6\n w h\n 255\n
    parts = data.split(b'\n', 3)
    assert parts[0] == b'P6', "not P6"
    w, h = map(int, parts[1].split())
    px = parts[3]
    return w, h, px


def load_png(path):
    with open(path, 'rb') as f:
        data = f.read()
    pos = 8
    idat = b''
    w = h = None
    bitdepth = colortype = None
    while pos < len(data):
        ln = struct.unpack('>I', data[pos:pos + 4])[0]
        typ = data[pos + 4:pos + 8]
        chunk = data[pos + 8:pos + 8 + ln]
        if typ == b'IHDR':
            w, h, bitdepth, colortype = struct.unpack('>IIBB', chunk[:10])
        elif typ == b'IDAT':
            idat += chunk
        pos += 12 + ln
    raw = zlib.decompress(idat)
    # only support filter 0 / common; unfilter
    channels = {2: 3, 6: 4, 0: 1}[colortype]
    stride = w * channels
    out = bytearray()
    prev = bytearray(stride)
    i = 0
    for y in range(h):
        f = raw[i]; i += 1
        line = bytearray(raw[i:i + stride]); i += stride
        if f == 1:
            for x in range(channels, stride):
                line[x] = (line[x] + line[x - channels]) & 0xff
        elif f == 2:
            for x in range(stride):
                line[x] = (line[x] + prev[x]) & 0xff
        elif f == 3:
            for x in range(stride):
                a = line[x - channels] if x >= channels else 0
                line[x] = (line[x] + ((a + prev[x]) >> 1)) & 0xff
        elif f == 4:
            for x in range(stride):
                a = line[x - channels] if x >= channels else 0
                b = prev[x]
                cc = prev[x - channels] if x >= channels else 0
                p = a + b - cc
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - cc)
                pr = a if (pa <= pb and pa <= pc) else (b if pb <= pc else cc)
                line[x] = (line[x] + pr) & 0xff
        out += line
        prev = line
    # reduce to RGB
    rgb = bytearray(w * h * 3)
    for p in range(w * h):
        rgb[p * 3:p * 3 + 3] = out[p * channels:p * channels + 3]
    return w, h, bytes(rgb)


def preview(path, cols=100):
    if path.endswith('.png'):
        w, h, px = load_png(path)
    else:
        w, h, px = load_ppm(path)
    rows = max(2, int(cols * h / w / 2))
    sx = w / cols
    sy = h / rows
    lines = []
    for r in range(rows):
        line = []
        for cidx in range(cols):
            # top and bottom sample for half block
            def sample(yy):
                x = min(w - 1, int((cidx + 0.5) * sx))
                y = min(h - 1, int(yy))
                i = (y * w + x) * 3
                return px[i], px[i + 1], px[i + 2]
            ty = (r + 0.25) * sy
            by = (r + 0.75) * sy
            tr, tg, tb = sample(ty)
            br, bg, bb = sample(by)
            line.append(f"\x1b[38;2;{tr};{tg};{tb}m\x1b[48;2;{br};{bg};{bb}m\u2580")
        lines.append(''.join(line) + "\x1b[0m")
    return '\n'.join(lines)


if __name__ == '__main__':
    cols = int(sys.argv[2]) if len(sys.argv) > 2 else 100
    print(preview(sys.argv[1], cols))
