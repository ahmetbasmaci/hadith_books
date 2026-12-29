#!/usr/bin/env python3
"""Generate clean branded LaunchScreen logo assets for Android and iOS."""

from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
LOGO_PATH = ROOT / "assets" / "images" / "app_logo.png"


def resize_logo(src: Image.Image, size: int) -> Image.Image:
    im = src.copy().convert("RGBA")
    im.thumbnail((size, size), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    x = (size - im.width) // 2
    y = (size - im.height) // 2
    canvas.paste(im, (x, y), im)
    return canvas


def main() -> None:
    if not LOGO_PATH.exists():
        raise FileNotFoundError(f"Missing logo at {LOGO_PATH}")
    src = Image.open(LOGO_PATH).convert("RGBA")

    # Android drawable densities
    android_sizes = {
        "drawable-mdpi": 96,
        "drawable-hdpi": 144,
        "drawable-xhdpi": 192,
        "drawable-xxhdpi": 288,
        "drawable-xxxhdpi": 384,
    }
    res_dir = ROOT / "android" / "app" / "src" / "main" / "res"
    for folder, px in android_sizes.items():
        out_dir = res_dir / folder
        out_dir.mkdir(parents=True, exist_ok=True)
        out_path = out_dir / "launch_logo.png"
        resize_logo(src, px).save(out_path, format="PNG")
        print(f"Saved {out_path} ({px}x{px})")

    # iOS LaunchImage.imageset
    ios_sizes = {
        "LaunchImage.png": 140,
        "LaunchImage@2x.png": 280,
        "LaunchImage@3x.png": 420,
    }
    ios_dir = ROOT / "ios" / "Runner" / "Assets.xcassets" / "LaunchImage.imageset"
    ios_dir.mkdir(parents=True, exist_ok=True)
    for filename, px in ios_sizes.items():
        out_path = ios_dir / filename
        resize_logo(src, px).save(out_path, format="PNG")
        print(f"Saved {out_path} ({px}x{px})")


if __name__ == "__main__":
    main()
