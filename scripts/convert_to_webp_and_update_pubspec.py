#!/usr/bin/env python3
import os
import shutil
from pathlib import Path
from datetime import datetime

try:
    from PIL import Image
except Exception:
    Image = None

QUALITY = 80
SUPPORTED = {'.jpg', '.jpeg', '.png', '.bmp', '.tiff'}


def human_size(n):
    for unit in ['B','KB','MB','GB']:
        if n < 1024.0:
            return f"{n:.2f} {unit}"
        n /= 1024.0
    return f"{n:.2f} TB" 


def backup_path(p: Path):
    ts = datetime.now().strftime('%Y%m%d_%H%M%S')
    return p.parent / (p.name + f'.backup_{ts}')


def convert_images(project_root: Path):
    images_dir = project_root / 'assets' / 'images'
    if not images_dir.exists():
        print(f'Images directory not found: {images_dir}')
        return []

    files = [p for p in images_dir.iterdir() if p.is_file() and p.suffix.lower() in SUPPORTED]
    converted = []

    if not files:
        print('No supported image files found to convert.')
        return converted

    # create backup directory
    backup_dir = backup_path(images_dir)
    print(f'Creating backup of images at: {backup_dir}')
    shutil.copytree(images_dir, backup_dir)

    if Image is None:
        print('Pillow not available. Install Pillow and re-run this script.')
        return converted

    for p in files:
        try:
            orig_size = p.stat().st_size
            with Image.open(p) as im:
                if im.mode in ('RGBA','LA'):
                    background = Image.new('RGB', im.size, (255,255,255))
                    background.paste(im, mask=im.split()[-1])
                    im2 = background
                else:
                    im2 = im.convert('RGB')

                out_p = p.with_suffix('.webp')
                im2.save(out_p, format='WEBP', quality=QUALITY, method=6)

            new_size = out_p.stat().st_size
            converted.append((p.name, out_p.name, orig_size, new_size))
            print(f'Converted: {p.name} -> {out_p.name} ({human_size(orig_size)} -> {human_size(new_size)})')
        except Exception as e:
            print(f'Failed to convert {p.name}: {e}')

    return converted


def update_pubspec(project_root: Path, converted):
    pubspec = project_root / 'pubspec.yaml'
    if not pubspec.exists():
        print('pubspec.yaml not found, skipping update.')
        return False

    # backup pubspec
    pub_backup = backup_path(pubspec)
    shutil.copy2(pubspec, pub_backup)
    print(f'Backup of pubspec.yaml created at {pub_backup}')

    text = pubspec.read_text(encoding='utf-8')
    changed = False
    for orig, new, _, _ in converted:
        if orig in text and new not in text:
            text = text.replace(orig, new)
            changed = True
            print(f'Replaced reference: {orig} -> {new}')

    if changed:
        pubspec.write_text(text, encoding='utf-8')
        print('pubspec.yaml updated.')
    else:
        print('No changes made to pubspec.yaml (no matching references found or already updated).')

    return changed


def main():
    script_dir = Path(__file__).resolve().parent
    project_root = script_dir.parent
    converted = convert_images(project_root)
    if not converted:
        print('No conversions performed.')
        return 1

    updated = update_pubspec(project_root, converted)
    print('Done.')
    return 0

if __name__ == '__main__':
    raise SystemExit(main())
