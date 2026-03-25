from PIL import Image
import os

images = [
    (r"assets/images/programs/soul-1.jpg", 1500*1024),
    (r"assets/images/programs/career-1.jpg", 1500*1024),
    (r"assets/images/programs/entrepreneur-1.jpg", 1500*1024),
    (r"assets/images/programs/relationships-1.jpg", 1500*1024),
]

os.makedirs('assets/images/programs', exist_ok=True)

def optimize(path, target_size):
    try:
        img = Image.open(path)
    except Exception as e:
        print(f"ERROR opening {path}: {e}")
        return False

    # Convert to RGB for JPEG
    if img.mode in ("RGBA", "LA"):
        background = Image.new("RGB", img.size, (255,255,255))
        background.paste(img, mask=img.split()[3])
        img = background
    else:
        img = img.convert('RGB')

    # initial resize if very large
    max_width = 1920
    if img.width > max_width:
        wpercent = (max_width/float(img.width))
        hsize = int((float(img.height)*float(wpercent)))
        img = img.resize((max_width, hsize), Image.LANCZOS)

    quality = 85
    tmp_path = path + '.opt'
    while True:
        try:
            img.save(tmp_path, 'JPEG', quality=quality, optimize=True)
        except Exception as e:
            print(f"ERROR saving {tmp_path}: {e}")
            return False
        size = os.path.getsize(tmp_path)
        print(f"Tried quality={quality} -> {size/1024:.1f} KB for {path}")
        if size <= target_size or quality <= 30:
            break
        quality -= 5

    # If still too big, downscale and retry
    attempts = 0
    while os.path.getsize(tmp_path) > target_size and attempts < 6:
        attempts += 1
        new_width = int(img.width * 0.9)
        if new_width < 400:
            break
        wpercent = (new_width/float(img.width))
        hsize = int((float(img.height)*float(wpercent)))
        img = img.resize((new_width, hsize), Image.LANCZOS)
        quality = max(30, quality - 5)
        try:
            img.save(tmp_path, 'JPEG', quality=quality, optimize=True)
        except Exception as e:
            print(f"ERROR saving on downscale {tmp_path}: {e}")
            return False
        print(f"Downscale attempt {attempts}: width={new_width}, quality={quality}, size={os.path.getsize(tmp_path)/1024:.1f} KB")

    # Replace original
    try:
        os.replace(tmp_path, path)
    except Exception as e:
        print(f"ERROR replacing file {path}: {e}")
        return False

    final_size = os.path.getsize(path)
    print(f"Final: {path} -> {final_size/1024:.1f} KB")
    return True

if __name__ == '__main__':
    for p, target in images:
        if not os.path.exists(p):
            print(f"File not found, skipped: {p}")
            continue
        optimize(p, target)
