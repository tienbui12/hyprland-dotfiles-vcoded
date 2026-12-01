# Wallpapers

The wallpapers in this directory are **procedurally generated, original artwork**
created by `scripts/generate-wallpapers.py` at install time. They depict an
abstract "Fontaine opera over water" scene (stage-curtain drapes, a moonlit
stage glow, rising water-wave arcs, sparkles and the FURINA title) using the
project palette. No third-party or copyrighted artwork is committed.

## Why generated art?

Furina de Fontaine is © COGNOSPHERE (HoYoverse). Distributing official art or
most fan art in a repository would violate copyright, so this project ships
**original, license-clean** generative wallpapers instead. See
[../docs/ASSETS.md](../docs/ASSETS.md) for how to use your own lawfully-licensed
Furina artwork.

## Regenerating

```bash
# All resolutions (1366x768, 1920x1080, 2560x1440, 3440x1440):
python3 scripts/generate-wallpapers.py --out wallpapers

# A single resolution:
python3 scripts/generate-wallpapers.py --res 1920x1080 --out wallpapers
```

Outputs: `furina-<WxH>.png` (plus a `.ppm` used by the test suite).

## Using your own artwork

Drop a 16:9 (or ultrawide) image into this folder and point
`hypr/hyprpaper.conf` at it. Prefer artwork you created, official assets you are
permitted to use, or fan art with explicit redistribution permission — and keep
the artist's credit.

## Files

| File                  | Resolution | Notes                          |
|-----------------------|-----------|--------------------------------|
| `furina-1366x768.png` | 1366×768  | low-res laptops                |
| `furina-1920x1080.png`| 1920×1080 | primary / lock screen          |
| `furina-2560x1440.png`| 2560×1440 | 1440p                          |
| `furina-3440x1440.png`| 3440×1440 | ultrawide 21:9                 |
| `furina-lock.png`     | 1920×1080 | darker lock-screen variant     |
