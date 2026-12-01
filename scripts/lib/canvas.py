"""Minimal stdlib RGB canvas with PNG/PPM export (no Pillow required).

Implements just enough for procedural wallpapers: vertical gradients, radial
glows, filled discs/stars, and stroke text (via lib.font5). Stores pixels as a
bytearray; composites simple alpha shapes.
"""
import math
import struct
import zlib


class Canvas:
    def __init__(self, w, h, color=(0, 0, 0)):
        self.w = w
        self.h = h
        self.px = bytearray(w * h * 3)
        r, g, b = color
        row = bytes([r, g, b]) * w
        for y in range(h):
            self.px[y * w * 3:(y + 1) * w * 3] = row

    # -- pixel ops -------------------------------------------------------
    def set(self, x, y, rgb):
        if 0 <= x < self.w and 0 <= y < self.h:
            i = (y * self.w + x) * 3
            self.px[i:i + 3] = bytes((rgb[0], rgb[1], rgb[2]))

    def blend(self, x, y, rgb, a):
        """Alpha-blend rgb over pixel (x,y). a in 0..1."""
        if 0 <= x < self.w and 0 <= y < self.h and a > 0:
            i = (y * self.w + x) * 3
            ia = 1.0 - a
            self.px[i] = int(self.px[i] * ia + rgb[0] * a)
            self.px[i + 1] = int(self.px[i + 1] * ia + rgb[1] * a)
            self.px[i + 2] = int(self.px[i + 2] * ia + rgb[2] * a)

    # -- shapes ----------------------------------------------------------
    def vgrad(self, stops):
        """stops: list of (pos 0..1, (r,g,b)) sorted by pos."""
        w, h = self.w, self.h
        for y in range(h):
            t = y / max(1, h - 1)
            c = stops[-1][1]
            for i in range(len(stops) - 1):
                p0, c0 = stops[i]
                p1, c1 = stops[i + 1]
                if p0 <= t <= p1:
                    f = (t - p0) / max(1e-6, p1 - p0)
                    c = (int(c0[0] + (c1[0] - c0[0]) * f),
                         int(c0[1] + (c1[1] - c0[1]) * f),
                         int(c0[2] + (c1[2] - c0[2]) * f))
                    break
            row = bytes(c) * w
            self.px[y * w * 3:(y + 1) * w * 3] = row

    def glow(self, cx, cy, radius, color, peak=1.0, power=1.6):
        """Soft radial additive-ish glow blended onto existing pixels."""
        r = int(radius)
        x0, x1 = max(0, int(cx - r)), min(self.w, int(cx + r) + 1)
        y0, y1 = max(0, int(cy - r)), min(self.h, int(cy + r) + 1)
        for y in range(y0, y1):
            for x in range(x0, x1):
                d = math.hypot(x - cx, y - cy) / radius
                if d <= 1.0:
                    a = max(0.0, 1.0 - d) ** power * peak
                    self.blend(x, y, color, a)

    def disc(self, cx, cy, radius, color, alpha=1.0, soft=0.0):
        r = int(radius + soft)
        x0, x1 = max(0, int(cx - r)), min(self.w, int(cx + r) + 1)
        y0, y1 = max(0, int(cy - r)), min(self.h, int(cy + r) + 1)
        for y in range(y0, y1):
            for x in range(x0, x1):
                d = math.hypot(x - cx, y - cy)
                if d <= radius:
                    a = alpha
                    if soft > 0 and d > radius - soft:
                        a = alpha * (radius - d) / soft
                    self.blend(x, y, color, a)

    def ring(self, cx, cy, radius, color, thickness=2.0, alpha=1.0):
        r = int(radius + thickness)
        x0, x1 = max(0, int(cx - r)), min(self.w, int(cx + r) + 1)
        y0, y1 = max(0, int(cy - r)), min(self.h, int(cy + r) + 1)
        half = thickness / 2.0
        for y in range(y0, y1):
            for x in range(x0, x1):
                d = abs(math.hypot(x - cx, y - cy) - radius)
                if d <= half:
                    self.blend(x, y, color, alpha * (1.0 - d / max(half, 1e-6)))

    def star(self, cx, cy, radius, color, alpha=1.0, points=4, rot=0.0):
        """Sparkle/diamond star."""
        verts = []
        for i in range(points * 2):
            ang = rot + math.pi * i / points
            rr = radius if i % 2 == 0 else radius * 0.18
            verts.append((cx + rr * math.cos(ang), cy + rr * math.sin(ang)))
        self._poly(verts, color, alpha)

    def diamond(self, cx, cy, rw, rh, color, alpha=1.0, rot=0.0):
        base = [(0, -rh), (rw, 0), (0, rh), (-rw, 0)]
        ca, sa = math.cos(rot), math.sin(rot)
        verts = [(cx + x * ca - y * sa, cy + x * sa + y * ca) for x, y in base]
        self._poly(verts, color, alpha)

    def _poly(self, verts, color, alpha):
        ys = [v[1] for v in verts]
        xs = [v[0] for v in verts]
        y0, y1 = int(max(0, min(ys))), int(min(self.h - 1, max(ys))) + 1
        n = len(verts)
        for y in range(y0, y1 + 1):
            # find x-intersections of scanline y+0.5 with polygon edges
            nodes = []
            for i in range(n):
                x1, yy1 = verts[i]
                x2, yy2 = verts[(i + 1) % n]
                if (yy1 < y + 0.5 and yy2 >= y + 0.5) or (yy2 < y + 0.5 and yy1 >= y + 0.5):
                    if yy2 != yy1:
                        nodes.append(x1 + (y + 0.5 - yy1) / (yy2 - yy1) * (x2 - x1))
            nodes.sort()
            for k in range(0, len(nodes) - 1, 2):
                xa, xb = nodes[k], nodes[k + 1]
                for x in range(int(max(0, xa)), int(min(self.w, xb)) + 1):
                    self.blend(x, y, color, alpha)

    # -- stroke text -----------------------------------------------------
    def text(self, xy, s, h, color, tracking=0.22, weight=None, center=False, alpha=1.0):
        from . import font5
        wpx = font5.text_width(s, h, tracking)
        x, y = xy
        if center:
            x -= wpx / 2.0
        if weight is None:
            weight = max(1, int(round(h * 0.11)))
        half = weight / 2.0
        cx = x
        for ch in s:
            if ch == ' ':
                cx += 0.5 * h
                continue
            base, marks = font5._norm(ch)
            strokes = list(font5._G.get(base, []))
            for mk in marks:
                strokes += font5._MARKS.get(mk, [])
            for st in strokes:
                pts = [(cx + gx * font5.W * h, y + (1.0 - gy) * h) for gx, gy in st]
                self._stroke(pts, weight, color, alpha)
            cx += (font5.W + 0.22) * h
        return wpx

    def _stroke(self, pts, width, color, alpha):
        half = max(1, int(round(width / 2.0)))
        for i in range(len(pts) - 1):
            x1, y1 = pts[i]
            x2, y2 = pts[i + 1]
            steps = int(max(abs(x2 - x1), abs(y2 - y1), 1))
            for s in range(steps + 1):
                t = s / steps
                x = x1 + (x2 - x1) * t
                y = y1 + (y2 - y1) * t
                for dy in range(-half, half + 1):
                    for dx in range(-half, half + 1):
                        if dx * dx + dy * dy <= half * half:
                            self.blend(int(x) + dx, int(y) + dy, color, alpha)

    # -- export ----------------------------------------------------------
    def to_png(self, path):
        raw = bytearray()
        w = self.w
        for y in range(self.h):
            raw.append(0)  # filter type 0
            raw += self.px[y * w * 3:(y + 1) * w * 3]

        def chunk(typ, data):
            c = struct.pack('>I', len(data)) + typ + data
            c += struct.pack('>I', zlib.crc32(typ + data) & 0xffffffff)
            return c

        png = b'\x89PNG\r\n\x1a\n'
        png += chunk(b'IHDR', struct.pack('>IIBBBBB', self.w, self.h, 8, 2, 0, 0, 0))
        png += chunk(b'IDAT', zlib.compress(bytes(raw), 9))
        png += chunk(b'IEND', b'')
        with open(path, 'wb') as f:
            f.write(png)
        return path

    def to_ppm(self, path):
        with open(path, 'wb') as f:
            f.write(b'P6\n%d %d\n255\n' % (self.w, self.h))
            f.write(bytes(self.px))
        return path
