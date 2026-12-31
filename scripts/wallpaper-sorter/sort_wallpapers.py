#!/usr/bin/env python3

import argparse
import shutil
from pathlib import Path

from PIL import Image

SOURCE = Path.home() / "Pictures/Wallpapers"
DESTINATION = (
    Path.home()
    / "Dev/dotfile/quickshell/assets/wallpapers"
)

# Exact palettes from your Quickshell Themes.qml
PALETTES = {
    "nord": [
        "#2E3440", "#3B4252", "#D8DEE9",
        "#ECEFF4", "#4C566A"
    ],
    "rose-pine": [
        "#E3E1E6", "#595269", "#B781D1",
        "#312441", "#9893A5"
    ],
    "everforest": [
        "#333C43", "#3A454A", "#A7C080",
        "#D3C6AA", "#83C092"
    ],
    "anime": [
        "#17152B", "#29244A", "#B58CFF",
        "#FFD6A5", "#72DDF7"
    ],
    "gruvbox-material": [
        "#282828", "#32302F", "#A9B665",
        "#D8A657", "#EA6962"
    ],
    "catppuccin": [
        "#1E1E2E", "#313244", "#B4BEFE",
        "#F5C2E7", "#89B4FA"
    ],
}


def rgb_to_lab(rgb):
    def linearize(value):
        value /= 255
        return (
            ((value + 0.055) / 1.055) ** 2.4
            if value > 0.04045
            else value / 12.92
        )

    r, g, b = [linearize(v) for v in rgb]

    x = (0.4124564*r + 0.3575761*g + 0.1804375*b) / 0.95047
    y = (0.2126729*r + 0.7151522*g + 0.0721750*b)
    z = (0.0193339*r + 0.1191920*g + 0.9503041*b) / 1.08883

    def transform(v):
        return v ** (1/3) if v > 0.008856 else 7.787*v + 16/116

    fx, fy, fz = map(transform, (x, y, z))

    return (
        116*fy - 16,
        500*(fx - fy),
        200*(fy - fz)
    )


LAB_PALETTES = {
    theme: [rgb_to_lab(tuple(
        int(color[i:i+2], 16)
        for i in (1, 3, 5)
    )) for color in colors]
    for theme, colors in PALETTES.items()
}


def distance(a, b):
    return sum((x-y)**2 for x, y in zip(a, b)) ** 0.5


def classify(path):
    with Image.open(path) as image:
        image = image.convert("RGB")
        image.thumbnail((300, 300))

        colors = image.quantize(
            colors=12,
            method=Image.Quantize.MEDIANCUT
        ).convert("RGB")

        palette = colors.getcolors(300 * 300)

    if not palette:
        raise ValueError("Could not analyze image colors")

    total = sum(count for count, _ in palette)
    dominant = [
        (count / total, rgb_to_lab(rgb))
        for count, rgb in palette
    ]

    scores = {}

    for theme, theme_colors in LAB_PALETTES.items():
        score = sum(
            weight * min(
                distance(color, target)
                for target in theme_colors
            )
            for weight, color in dominant
        )
        scores[theme] = score

    return min(scores, key=scores.get), scores


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--copy",
        action="store_true",
        help="Actually copy wallpapers; otherwise preview only"
    )
    args = parser.parse_args()

    extensions = {".jpg", ".jpeg", ".png", ".webp"}

    files = sorted(
        p for p in SOURCE.iterdir()
        if p.is_file() and p.suffix.lower() in extensions
    )

    if not files:
        print(f"No wallpapers found in {SOURCE}")
        return

    print("Wallpaper sorting preview\n")

    for source in files:
        try:
            theme, scores = classify(source)
            destination = DESTINATION / theme / source.name

            print(f"{source.name} -> {theme}")

            if args.copy:
                destination.parent.mkdir(
                    parents=True, exist_ok=True
                )

                if destination.exists():
                    print("  SKIPPED: destination already exists")
                    continue

                shutil.copy2(source, destination)
                print("  COPIED")

        except Exception as error:
            print(f"ERROR: {source.name}: {error}")

    if not args.copy:
        print("\nPreview only. No files were copied.")
        print("Run with --copy to apply the assignments.")


if __name__ == "__main__":
    main()
