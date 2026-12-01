"""Furina's Fantasia - shared palette & drawing helpers for asset generation.

Single source of truth for the art-directed palette (mirrors shell/themes/FurinaTheme.qml
and config/settings.lua). Used by the wallpaper generator and tests.
"""
import math

# --- The Furina palette -------------------------------------------------
DEEP_OCEAN   = (0x14, 0x24, 0x3B)   # #14243B
MIDNIGHT     = (0x19, 0x2C, 0x49)   # #192C49
FURINA_BLUE  = (0x74, 0xB9, 0xE8)   # #74B9E8
SKY_BLUE     = (0xA9, 0xD8, 0xF5)   # #A9D8F5
SOFT_CYAN    = (0xB9, 0xF0, 0xF4)   # #B9F0F4
PEARL_WHITE  = (0xF5, 0xF6, 0xFA)   # #F5F6FA
CHAMPAGNE    = (0xDC, 0xC1, 0x8A)   # #DCC18A
LAVENDER     = (0xC8, 0xB9, 0xE8)   # #C8B9E8
SOFT_PINK    = (0xF0, 0xC9, 0xD8)   # #F0C9D8

FONT_DIR = "/usr/share/fonts"


def lerp(a, b, t):
    t = max(0.0, min(1.0, t))
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3))


def vgrad(w, h, top, bottom, stops=None):
    """Vertical gradient. stops: optional list of (pos0..1, color)."""
    from PIL import Image
    img = Image.new("RGB", (w, h))
    px = img.load()
    if stops is None:
        stops = [(0.0, top), (1.0, bottom)]
    for y in range(h):
        t = y / max(1, h - 1)
        # find segment
        c = stops[-1][1]
        for i in range(len(stops) - 1):
            p0, c0 = stops[i]
            p1, c1 = stops[i + 1]
            if p0 <= t <= p1:
                c = lerp(c0, c1, (t - p0) / max(1e-6, p1 - p0))
                break
        for x in range(w):
            px[x, y] = c
    return img


def radial_glow(size, color, hardness=0.0):
    """A soft radial glow RGBA image (0..255 alpha falloff)."""
    from PIL import Image
    s = size
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    px = img.load()
    c = (s - 1) / 2.0
    for y in range(s):
        for x in range(s):
            d = math.hypot(x - c, y - c) / c
            if d <= 1.0:
                a = max(0.0, 1.0 - d)
                if hardness > 0:
                    a = a * min(1.0, (1.0 - d) / max(1e-6, 1.0 - hardness))
                a = a ** 1.6
                px[x, y] = (color[0], color[1], color[2], int(255 * a))
    return img


def font(size, bold=False, italic=False, serif=True):
    """Best available font. Prefers DejaVu (full Vietnamese + CJK-adjacent Latin),
    falls back to Pillow's built-in bitmap font."""
    from PIL import ImageFont
    candidates = []
    d = FONT_DIR
    if serif:
        if bold and italic:
            candidates += [f"{d}/truetype/dejavu/DejaVuSerif-BoldItalic.ttf"]
        if bold:
            candidates += [f"{d}/truetype/dejavu/DejaVuSerif-Bold.ttf"]
        if italic:
            candidates += [f"{d}/truetype/dejavu/DejaVuSerif-Italic.ttf"]
        candidates += [f"{d}/truetype/dejavu/DejaVuSerif.ttf"]
    # sans fallbacks
    if bold:
        candidates += [f"{d}/truetype/dejavu/DejaVuSans-Bold.ttf"]
    candidates += [f"{d}/truetype/dejavu/DejaVuSans.ttf"]
    for path in candidates:
        try:
            return ImageFont.truetype(path, size)
        except Exception:
            continue
    return ImageFont.load_default()


def measure(draw, text, fnt):
    b = draw.textbbox((0, 0), text, font=fnt)
    return b[2] - b[0], b[3] - b[1]
