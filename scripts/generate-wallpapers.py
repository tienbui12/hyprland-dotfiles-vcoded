#!/usr/bin/env python3
"""Generate Furina's Fantasia procedural wallpapers (original, license-clean).

Draws a Fontaine opera / ocean scene: deep-navy gradient, a radiant moon-stage
glow, theatrical side curtains, rising water-wave arcs, sparkles, droplets and
the FURINA title. Pure stdlib; no external artwork or fonts required.

Usage:
  python3 scripts/generate-wallpapers.py [--out wallpapers] [--list]
"""
import argparse
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib.canvas import Canvas            # noqa: E402
from lib import palette as P             # noqa: E402

RESOLUTIONS = {
    "1366x768":  (1366, 768),
    "1920x1080": (1920, 1080),
    "2560x1440": (2560, 1440),
    "3440x1440": (3440, 1440),   # ultrawide 21:9
}


def _lerp(a, b, t):
    return P.lerp(a, b, t)


def paint_scene(w, h, seed=7, variant="main"):
    rnd = random.Random(seed + w + h)
    c = Canvas(w, h, P.DEEP_OCEAN)

    # --- sky / water gradient (deep navy top -> midnight -> soft cyan horizon)
    horizon = 0.62
    c.vgrad([
        (0.00, P.DEEP_OCEAN),
        (horizon * 0.55, P.lerp(P.DEEP_OCEAN, P.MIDNIGHT, 0.6)),
        (horizon, P.MIDNIGHT),
        (horizon + 0.02, P.lerp(P.MIDNIGHT, P.FURINA_BLUE, 0.28)),
        (0.80, P.lerp(P.MIDNIGHT, P.FURINA_BLUE, 0.12)),
        (1.00, P.DEEP_OCEAN),
    ])

    mcx, mcy = w * 0.5, h * 0.30          # moon / stage centre (upper-middle)
    mr = min(w, h) * 0.20

    # --- theatrical side curtains (drape shapes) ---
    curtain = P.lerp(P.DEEP_OCEAN, P.MIDNIGHT, 0.35)
    edge = P.lerp(curtain, P.CHAMPAGNE, 0.18)
    cw = w * 0.16
    for side in (0, 1):
        x_edge = 0 if side == 0 else w
        sgn = 1 if side == 0 else -1
        # drape: a series of overlapping arcs narrowing toward the centre
        folds = 6
        for f in range(folds):
            t = f / folds
            fx = x_edge + sgn * (cw * (1.0 - t) * (0.7 + 0.3 * math.sin(t * 3 + side)))
            fr = h * (0.55 - 0.20 * t)
            fy = h * (0.10 + 0.06 * f)
            c.glow(fx, fy, fr, curtain, peak=0.55, power=1.1)
        # gold trim line along the inner edge
        for yy in range(0, int(h * 0.62), 4):
            xx = x_edge + sgn * (cw * 0.42 * (1 + 0.25 * math.sin(yy / h * 9 + side)))
            c.blend(int(xx), yy, edge, 0.5)
            c.blend(int(xx) + sgn * 1, yy, edge, 0.4)

    # --- moon-stage glow ---
    c.glow(mcx, mcy, mr * 2.6, P.lerp(P.FURINA_BLUE, P.SOFT_CYAN, 0.4), peak=0.30, power=2.0)
    c.glow(mcx, mcy, mr * 1.5, P.SKY_BLUE, peak=0.40, power=1.7)
    c.disc(mcx, mcy, mr, P.lerp(P.PEARL_WHITE, P.SOFT_CYAN, 0.3), alpha=0.95, soft=mr * 0.15)
    c.disc(mcx - mr * 0.25, mcy - mr * 0.2, mr * 0.7, P.PEARL_WHITE, alpha=0.5, soft=mr * 0.3)
    # craters (subtle)
    for (ox, oy, r, a) in [(0.3, 0.15, 0.16, 0.06), (-0.1, 0.35, 0.11, 0.05), (0.15, -0.35, 0.09, 0.05)]:
        c.disc(mcx + ox * mr, mcy + oy * mr, r * mr, P.lerp(P.PEARL_WHITE, P.MIDNIGHT, 0.5), alpha=a, soft=r * mr)

    # halo ring
    c.ring(mcx, mcy, mr * 1.35, P.lerp(P.CHAMPAGNE, P.PEARL_WHITE, 0.4), thickness=max(2, mr * 0.02), alpha=0.5)

    # --- rising water-wave arcs (from horizon up toward the moon) ---
    waves = 5
    for i in range(waves):
        t = i / (waves - 1)
        wy = h * (horizon + 0.05 + 0.05 * i)
        amp = h * (0.05 + 0.03 * math.sin(i * 1.7))
        wl = w * (0.16 + 0.02 * i)
        col = _lerp(P.FURINA_BLUE, P.SOFT_CYAN, t)
        alpha = 0.18 + 0.12 * (1 - t)
        for x in range(0, w, 3):
            yy = wy + amp * math.sin(2 * math.pi * (x / wl) + i * 1.3)
            c.blend(x, int(yy), col, alpha)
            c.blend(x, int(yy) + 1, col, alpha * 0.7)

    # reflected moon shimmer on the water
    for x in range(int(mcx - mr * 0.9), int(mcx + mr * 0.9), 4):
        for yy in range(int(h * horizon), int(h * 0.92), 6):
            dx = (x - mcx) / (mr * 0.9)
            a = max(0.0, 1.0 - abs(dx)) * 0.10 * rnd.random()
            c.blend(x, yy, P.SOFT_CYAN, a)

    # --- droplets (bubbles rising) ---
    for _ in range(int(w * h / 26000)):
        x = rnd.uniform(w * 0.18, w * 0.82)
        y = rnd.uniform(h * 0.35, h * 0.95)
        r = rnd.uniform(1.5, max(2, min(w, h) * 0.006))
        c.ring(x, y, r, P.lerp(P.SOFT_CYAN, P.PEARL_WHITE, 0.4), thickness=max(1, r * 0.3), alpha=0.28)

    # --- sparkles / stars ---
    for _ in range(int(w * h / 22000)):
        x = rnd.uniform(0, w)
        y = rnd.uniform(0, h * 0.6)
        r = rnd.uniform(1.5, max(2, min(w, h) * 0.008))
        col = rnd.choice([P.PEARL_WHITE, P.SOFT_CYAN, P.CHAMPAGNE, P.LAVENDER])
        c.star(x, y, r * 2.2, col, alpha=rnd.uniform(0.3, 0.8), points=4, rot=rnd.uniform(0, math.pi))
        c.disc(x, y, r * 0.5, col, alpha=0.7, soft=r * 0.5)

    # --- ornamental diamonds framing the moon (gold + lavender) ---
    for k in range(7):
        ang = -math.pi / 2 + (k - 3) * 0.5
        d = mr * 2.1
        x = mcx + d * math.cos(ang)
        y = mcy + d * 0.8 * math.sin(ang)
        rw = mr * (0.06 + 0.02 * (k % 3))
        col = P.CHAMPAGNE if k % 2 == 0 else P.LAVENDER
        c.diamond(x, y, rw, rw * 1.6, col, alpha=0.6, rot=ang)

    # --- title (placed in the darker lower-third for legibility) ---
    title = "FURINA"
    sub = "FONTAINE'S  FANTASIA"
    th = max(16, int(h * 0.085))         # title cap height
    sh = max(9, int(h * 0.026))          # subtitle cap height
    ty = int(h * 0.72)
    # dark backing plate behind the title block
    c.glow(mcx, ty + th * 0.55, th * 5.0, P.DEEP_OCEAN, peak=0.62, power=1.0)
    c.glow(mcx, ty + th * 0.55, th * 3.0, P.DEEP_OCEAN, peak=0.55, power=1.0)
    # gold rule above the title
    rule_w = th * 3.4
    for x in range(int(mcx - rule_w), int(mcx + rule_w)):
        c.blend(x, ty - int(th * 0.55), P.CHAMPAGNE, 0.7)
        c.blend(x, ty - int(th * 0.55) + 1, P.CHAMPAGNE, 0.5)
    for sgn in (-1, 1):
        c.diamond(mcx + sgn * rule_w, ty - int(th * 0.55), th * 0.10, th * 0.16, P.CHAMPAGNE, alpha=0.9)
    c.text((mcx, ty), title, th, P.PEARL_WHITE, tracking=0.36, weight=max(2, int(th * 0.16)), center=True, alpha=1.0)
    c.text((mcx, ty + th * 1.45), sub, sh, P.CHAMPAGNE, tracking=0.32, weight=max(1, int(sh * 0.14)), center=True, alpha=0.95)
    subw = c_text_width(sub, sh)
    for sgn in (-1, 1):
        dx = mcx + sgn * (subw / 2 + sh * 1.8)
        c.diamond(dx, ty + th * 1.45 + sh * 0.5, sh * 0.28, sh * 0.46, P.CHAMPAGNE, alpha=0.95)

    # --- bottom vignette for panel legibility ---
    c.vgrad_overlay = None
    for yy in range(int(h * 0.90), h):
        a = (yy - h * 0.90) / (h * 0.10) * 0.35
        for x in range(w):
            c.blend(x, yy, P.DEEP_OCEAN, a)

    return c


def c_text_width(s, h):
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from lib import font5
    return font5.text_width(s, h, tracking=0.30)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default="wallpapers")
    ap.add_argument("--res", nargs="*", default=None, help="e.g. 1920x1080")
    ap.add_argument("--list", action="store_true")
    args = ap.parse_args()

    if args.list:
        for k in RESOLUTIONS:
            print(k)
        return

    os.makedirs(args.out, exist_ok=True)
    res = RESOLUTIONS if not args.res else {r: RESOLUTIONS[r] for r in args.res if r in RESOLUTIONS}
    for name, (w, h) in res.items():
        c = paint_scene(w, h)
        png = os.path.join(args.out, f"furina-{name}.png")
        ppm = os.path.join(args.out, f"furina-{name}.ppm")
        c.to_png(png)
        c.to_ppm(ppm)
        print(f"wrote {png} and {ppm} ({w}x{h})")


if __name__ == "__main__":
    main()
