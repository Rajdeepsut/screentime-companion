"""Generate the ScreenTime Companion launcher icon assets.

This is a development utility, not an app dependency. It requires Pillow:

    python -m pip install pillow
    python tool/generate_app_icons.py

The generated PNGs are committed so contributors do not need Pillow simply to
build the app.
"""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
RES = ROOT / "android" / "app" / "src" / "main" / "res"
DOCS = ROOT / "docs" / "images"

MASTER = 2048
SCALE = MASTER / 1024


def _mix(a: tuple[int, int, int], b: tuple[int, int, int], t: float) -> tuple[int, int, int]:
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def _add_colour(img: Image.Image, colour: tuple[int, int, int]) -> Image.Image:
    """Convert a single-channel mask to a coloured RGBA image."""
    colour_layer = Image.new("RGBA", img.size, (*colour, 0))
    colour_layer.putalpha(img)
    return colour_layer


def _bar_layer(
    size: int,
    box: tuple[int, int, int, int],
    top: tuple[int, int, int],
    bottom: tuple[int, int, int],
    radius: int,
) -> Image.Image:
    """Draw a vertical rounded bar with a soft vertical gradient."""
    width = box[2] - box[0]
    height = box[3] - box[1]
    bar = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    gradient = Image.new("RGBA", (1, height))
    for y in range(height):
        t = y / max(1, height - 1)
        gradient.putpixel((0, y), (*_mix(top, bottom, t), 255))
    gradient = gradient.resize((width, height))
    mask = Image.new("L", (width, height), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, width - 1, height - 1),
        radius=radius,
        fill=255,
    )
    bar.paste(gradient, (0, 0), mask)
    return bar


def build_master(round_icon: bool = False) -> Image.Image:
    size = MASTER
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))

    # A restrained diagonal gradient: deep navy with a violet corner.
    background = Image.new("RGBA", (size, size))
    bg_draw = ImageDraw.Draw(background)
    start = (43, 34, 91)
    end = (7, 11, 23)
    for index in range(size * 2):
        t = index / (size * 2 - 1)
        colour = _mix(start, end, t)
        bg_draw.line([(index, 0), (0, index)], fill=(*colour, 255))

    # Soft violet halo behind the mark.
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow)
    glow_draw.ellipse(
        (
            int(size * 0.53),
            int(size * -0.10),
            int(size * 1.16),
            int(size * 0.56),
        ),
        fill=(123, 92, 255, 100),
    )
    glow = glow.filter(ImageFilter.GaussianBlur(radius=int(size * 0.09)))
    background = Image.alpha_composite(background, glow)

    # Three ascending usage bars.
    baseline = int(750 * SCALE)
    bar_width = int(126 * SCALE)
    gap = int(58 * SCALE)
    total_width = bar_width * 3 + gap * 2
    start_x = (size - total_width) // 2
    height_units = [205, 335, 470]
    bar_colours = [
        ((91, 185, 255), (39, 103, 237)),
        ((170, 145, 255), (101, 70, 240)),
        ((255, 255, 255), (186, 201, 255)),
    ]

    bars = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    for index, units in enumerate(height_units):
        height = int(units * SCALE)
        x = start_x + index * (bar_width + gap)
        box = (x, baseline - height, x + bar_width, baseline)
        bar = _bar_layer(
            size,
            box,
            bar_colours[index][0],
            bar_colours[index][1],
            radius=bar_width // 2,
        )
        bars.alpha_composite(bar, (box[0], box[1]))

    # A subtle floor shadow makes the icon feel physical without being noisy.
    shadow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).ellipse(
        (
            start_x - int(24 * SCALE),
            baseline - int(10 * SCALE),
            start_x + total_width + int(24 * SCALE),
            baseline + int(45 * SCALE),
        ),
        fill=(0, 0, 0, 95),
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(radius=int(28 * SCALE)))

    device_art = Image.alpha_composite(background, shadow)
    device_art = Image.alpha_composite(device_art, bars)

    if round_icon:
        mask = Image.new("L", (size, size), 0)
        ImageDraw.Draw(mask).ellipse((0, 0, size - 1, size - 1), fill=255)
    else:
        mask = Image.new("L", (size, size), 0)
        ImageDraw.Draw(mask).rounded_rectangle(
            (0, 0, size - 1, size - 1),
            radius=int(230 * SCALE),
            fill=255,
        )

    canvas.paste(device_art, (0, 0), mask)

    # Hairline inner edge gives the icon a polished rim on light backgrounds.
    rim = ImageDraw.Draw(canvas)
    if round_icon:
        rim.ellipse(
            (4, 4, size - 5, size - 5),
            outline=(255, 255, 255, 45),
            width=max(2, int(3 * SCALE)),
        )
    else:
        rim.rounded_rectangle(
            (4, 4, size - 5, size - 5),
            radius=int(228 * SCALE),
            outline=(255, 255, 255, 45),
            width=max(2, int(3 * SCALE)),
        )

    return canvas


def main() -> None:
    DOCS.mkdir(parents=True, exist_ok=True)

    square_master = build_master()
    round_master = build_master(round_icon=True)

    square = square_master.resize((1024, 1024), Image.Resampling.LANCZOS)
    square.save(DOCS / "app-icon.png", optimize=True)

    densities = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }

    for folder, pixels in densities.items():
        destination = RES / folder
        destination.mkdir(parents=True, exist_ok=True)

        icon = square_master.resize(
            (pixels, pixels),
            Image.Resampling.LANCZOS,
        )
        icon.save(destination / "ic_launcher.png", optimize=True)

        round_icon = round_master.resize(
            (pixels, pixels),
            Image.Resampling.LANCZOS,
        )
        round_icon.save(destination / "ic_launcher_round.png", optimize=True)

    print(f"Generated launcher icons in {RES}")
    print(f"Generated source artwork at {DOCS / 'app-icon.png'}")


if __name__ == "__main__":
    main()
