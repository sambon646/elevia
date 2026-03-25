#!/usr/bin/env python3
import os
from pathlib import Path
from PIL import Image

# Script path: scripts/convert_images_overwrite.py
# Converts images under project_root/assets/images to WebP and overwrites originals (keeps filenames).

QUALITY = 80
SUPPORTED = {'.jpg', '.jpeg', '.png', '.bmp', '.tiff'}

def human_size(n):
    for unit in ['B','KB','MB','GB']:
        if n < 1024.0:
            return f"{n:.2f} {unit}"
        n /= 1024.0
    return f"{n:.2f} TB"


def main():
    script_dir = Path(__file__).resolve().parent
    project_root = script_dir.parent
    images_dir = project_root / 'assets' / 'images'

    if not images_dir.exists():
        print(f"Images directory not found: {images_dir}")
        return 1

    files = [p for p in images_dir.iterdir() if p.is_file() and p.suffix.lower() in SUPPORTED]
    if not files:
        print("No supported image files found in", images_dir)
        return 0

    print(f"Found {len(files)} image(s) to convert in {images_dir}")

    for p in files:
        try:
            orig_size = p.stat().st_size
            with Image.open(p) as im:
                # convert to RGB for formats that may have alpha
                if im.mode in ("RGBA", "LA"):
                    background = Image.new("RGB", im.size, (255,255,255))
                    background.paste(im, mask=im.split()[-1])
                    im2 = background
                else:
                    im2 = im.convert('RGB')

                temp_path = p.with_suffix('.webp.tmp')
                im2.save(temp_path, format='WEBP', quality=QUALITY, method=6)

            new_size = temp_path.stat().st_size
            # overwrite original file content with the WebP file
            temp_path.replace(p)

            print(f"Converted: {p.name} — {human_size(orig_size)} -> {human_size(new_size)} (overwritten)")
        except Exception as e:
            print(f"Failed to convert {p.name}: {e}")
    print("Conversion complete.")
    return 0

if __name__ == '__main__':
    raise SystemExit(main())
