#!/usr/bin/env python3
import os
import shutil
from pathlib import Path
from datetime import datetime

try:
    from PIL import Image
except Exception:
    Image = None

SUPPORTED = {'.jpg', '.jpeg', '.bmp', '.tiff', '.webp', '.png'}


def human_size(n):
    for unit in ['B','KB','MB','GB']:
        if n < 1024.0:
            return f"{n:.2f} {unit}"
        n /= 1024.0
    return f"{n:.2f} TB"


def main():
    if Image is None:
        print('Pillow (PIL) not installed. Please install with: pip install pillow')
        return 2

    script_dir = Path(__file__).resolve().parent
    project_root = script_dir.parent
    images_dir = project_root / 'assets' / 'images'

    if not images_dir.exists():
        print(f'Images directory not found: {images_dir}')
        return 1

    files = [p for p in images_dir.iterdir() if p.is_file() and p.suffix.lower() in SUPPORTED]
    if not files:
        print('No supported image files found in', images_dir)
        return 0

    timestamp = datetime.utcnow().strftime('%Y%m%d%H%M%S')
    backup_dir = project_root / 'assets' / f'images_backup_{timestamp}'
    backup_dir.mkdir(parents=True, exist_ok=True)

    converted = []  # list of (orig_name, new_name)

    print(f'Found {len(files)} image(s) to process in {images_dir}')

    for p in files:
        try:
            orig_name = p.name
            base = p.stem  # name without suffix (for multi-dot names this removes only last)
            orig_size = p.stat().st_size

            # backup original
            shutil.copy2(p, backup_dir / orig_name)

            # open and convert
            with Image.open(p) as im:
                # convert to RGBA if the image has transparency and we want to preserve it, otherwise RGB
                if im.mode in ('RGBA','LA'):
                    out_im = im.convert('RGBA')
                else:
                    out_im = im.convert('RGB')

                new_name = f"{base}.png"
                out_path = images_dir / new_name

                # save PNG
                out_im.save(out_path, format='PNG', optimize=True)

            new_size = out_path.stat().st_size

            # remove original file if its name differs from new (i.e., when original wasn't already png)
            if p.name != new_name:
                try:
                    p.unlink()
                except Exception:
                    pass

            converted.append((orig_name, new_name, orig_size, new_size))
            print(f'Converted: {orig_name} -> {new_name} ({human_size(orig_size)} -> {human_size(new_size)})')

        except Exception as e:
            print(f'Failed to convert {p.name}: {e}')

    # Update references in pubspec.yaml and dart files
    if converted:
        # build a map of replacements
        replace_map = {o: n for (o, n, _, _) in converted}

        # update pubspec.yaml
        pubspec = project_root / 'pubspec.yaml'
        if pubspec.exists():
            text = pubspec.read_text(encoding='utf-8')
            new_text = text
            for o, n in replace_map.items():
                new_text = new_text.replace(o, n)
            if new_text != text:
                backup_pub = project_root / f'pubspec.yaml.bak_{timestamp}'
                shutil.copy2(pubspec, backup_pub)
                pubspec.write_text(new_text, encoding='utf-8')
                print(f'Updated pubspec.yaml with {len(replace_map)} filename replacements (backup at {backup_pub.name})')
            else:
                print('No changes needed in pubspec.yaml')

        # update dart files under lib/
        lib_dir = project_root / 'lib'
        if lib_dir.exists():
            dart_files = list(lib_dir.rglob('*.dart'))
            total_replacements = 0
            for df in dart_files:
                t = df.read_text(encoding='utf-8')
                newt = t
                for o, n in replace_map.items():
                    newt = newt.replace(o, n)
                if newt != t:
                    df.write_text(newt, encoding='utf-8')
                    total_replacements += 1
            print(f'Updated {total_replacements} Dart file(s) with new asset filenames')

    print('All done. Originals are backed up in', str(backup_dir))
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
