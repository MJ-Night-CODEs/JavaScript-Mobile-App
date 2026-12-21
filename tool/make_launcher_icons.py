"""Draws the Android launcher icons: an emerald ground with a tangerine "JS"
and a cursor bar, matching the app's palette (lib/core/theme/app_theme.dart).

Run from the project root:  python3 tool/make_launcher_icons.py
Needs Pillow and Flutter's bundled Roboto Black (set FLUTTER_ROOT, or the
default ~/develop/flutter is used).
"""

import os
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

EMERALD = (0x0F, 0x5C, 0x45, 255)
TANGERINE = (0xF2, 0x8C, 0x28, 255)
WHITE = (255, 255, 255, 255)
RES = Path("android/app/src/main/res")
FONT = (
    Path(os.environ.get("FLUTTER_ROOT", Path.home() / "develop/flutter"))
    / "bin/cache/artifacts/material_fonts/Roboto-Black.ttf"
)
DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}
SUPERSAMPLE = 4


def draw_mark(size, ink, box):
    """Draws "JS" and the bar on a transparent square of `size` pixels.

    `box` is (left, top, width) of the visible icon area inside the square,
    as fractions, so the adaptive foreground can add Android's outer margin.
    """
    big = size * SUPERSAMPLE
    img = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    left, top, width = (v * big for v in box)

    def at(x, y):
        return left + x * width, top + y * width

    font = ImageFont.truetype(str(FONT), int(width * 0.42))
    text = "JS"
    l, t, r, b = d.textbbox((0, 0), text, font=font)
    cx, cy = at(0.5, 0.45)
    d.text((cx - (l + r) / 2, cy - (t + b) / 2), text, font=font, fill=ink)

    x0, y0 = at(0.36, 0.71)
    x1, y1 = at(0.64, 0.76)
    d.rounded_rectangle((x0, y0, x1, y1), radius=(y1 - y0) / 2, fill=ink)
    return img.resize((size, size), Image.LANCZOS)


def legacy_icon(size):
    big = size * SUPERSAMPLE
    ground = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    ImageDraw.Draw(ground).rounded_rectangle(
        (0, 0, big - 1, big - 1), radius=big * 0.22, fill=EMERALD
    )
    ground = ground.resize((size, size), Image.LANCZOS)
    return Image.alpha_composite(ground, draw_mark(size, TANGERINE, (0, 0, 1)))


def main():
    # Adaptive icons are 108dp with the middle 72dp visible.
    adaptive_box = (18 / 108, 18 / 108, 72 / 108)
    for name, scale in DENSITIES.items():
        folder = RES / f"mipmap-{name}"
        legacy_icon(round(48 * scale)).save(folder / "ic_launcher.png")
        size = round(108 * scale)
        draw_mark(size, TANGERINE, adaptive_box).save(
            folder / "ic_launcher_foreground.png"
        )
        draw_mark(size, WHITE, adaptive_box).save(
            folder / "ic_launcher_monochrome.png"
        )

    # Play Store listing: a full square, the store rounds the corners itself.
    store = Image.new("RGBA", (512, 512), EMERALD)
    store = Image.alpha_composite(store, draw_mark(512, TANGERINE, (0, 0, 1)))
    store.convert("RGB").save("android/app/src/main/ic_launcher-playstore.png")

    (RES / "mipmap-anydpi-v26").mkdir(exist_ok=True)
    (RES / "mipmap-anydpi-v26/ic_launcher.xml").write_text(
        """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />
</adaptive-icon>
"""
    )
    (RES / "values/ic_launcher_background.xml").write_text(
        """<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#0F5C45</color>
</resources>
"""
    )


if __name__ == "__main__":
    main()
