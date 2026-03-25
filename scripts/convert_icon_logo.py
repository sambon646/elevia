#!/usr/bin/env python3
from pathlib import Path
from PIL import Image

p = Path(__file__).resolve().parent.parent / 'assets' / 'icons' / 'logo.jpeg'
if not p.exists():
    print('logo.jpeg not found at', p)
    raise SystemExit(1)

out = p.with_suffix('.webp')
with Image.open(p) as im:
    if im.mode in ('RGBA','LA'):
        background = Image.new('RGB', im.size, (255,255,255))
        background.paste(im, mask=im.split()[-1])
        im2 = background
    else:
        im2 = im.convert('RGB')
    im2.save(out, format='WEBP', quality=80, method=6)
print('Converted', p.name, '->', out.name)
