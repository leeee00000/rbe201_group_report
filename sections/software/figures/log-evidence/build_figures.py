"""Run with Python 3 and Pillow. Source images remain byte-for-byte intact."""
import csv
import hashlib
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

base = Path(__file__).resolve().parent
out = base / "composites"
out.mkdir(exist_ok=True)
with (base / "index.csv").open(encoding="utf-8-sig") as stream:
    rows = list(csv.DictReader(stream))

def photo(row):
    path = base / "originals" / row["run_id"] / Path(row["zip_path"]).name
    assert hashlib.sha256(path.read_bytes()).hexdigest() == row["sha256"]
    with Image.open(path) as source:
        im = source.convert("RGB")
    assert im.size == (320, 240)
    if row["image_type"] == "raw":
        im = im.transpose(Image.Transpose.ROTATE_180)
    return im

def font(size):
    for name in ("arialbd.ttf", "DejaVuSans-Bold.ttf"):
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            pass
    return ImageFont.load_default(size=size)

ink, accent = "#122c3b", "#006861"
def write(im, x, y, msg, size, colour=ink, anchor="lm"):
    ImageDraw.Draw(im).text((x, y), msg, font=font(size), fill=colour, anchor=anchor)

def save(im, path):
    im.save(path, quality=96, subsampling=0, optimize=True)

plate = Image.new("RGB", (650, 4 * 278 - 8), "white")
for j in range(4):
    raw, debug = rows[2*j:2*j+2]
    assert raw["frame_id"] == debug["frame_id"]
    y = j * 278
    write(plate, 1, y+14, f"{'abcd'[j]}   #{raw['frame_id']}", 21)
    write(plate, 330, y+14, raw["kind"], 21, accent)
    plate.paste(photo(raw), (0, y+30))
    plate.paste(photo(debug), (330, y+30))
save(plate, out / "F01.jpg")

for group in ("F02", "F03", "F04", "F05"):
    raw = [r for r in rows if r["figure_id"] == group and r["image_type"] == "raw"]
    assert len(raw) == 4
    times = [float(r["captured_at_s"]) for r in raw]
    assert times == sorted(times)
    plate = Image.new("RGB", (1310, 292), "white")
    for j, row in enumerate(raw):
        x = j * 330
        plate.paste(photo(row), (x, 0))
        write(plate, x+2, 265, "#"+row["frame_id"], 32)
        write(plate, x+318, 265, f"+{times[j]-times[0]:.3f} s", 31, accent, "rm")
    save(plate, out / (group+".jpg"))

# Review sheet. Each horizontal pair contains the same exposure.
unique = list(dict.fromkeys(r["frame_id"] for r in rows))
sheet = Image.new("RGB", (3*460, 6*215), "#eff3f4")
for j, fid in enumerate(unique):
    x, y = 10+460*(j%3), 215*(j//3)
    matches = [r for r in rows if r["frame_id"] == fid]
    raw, debug = matches[:2]
    write(sheet, x, y+21, "#"+fid+"   "+raw["kind"], 22)
    write(sheet, x+438, y+21, " / ".join(dict.fromkeys(r["figure_id"] for r in matches)), 18, accent, "rm")
    for col, item in enumerate((raw, debug)):
        sheet.paste(photo(item).resize((216,162), Image.Resampling.LANCZOS), (x+col*222, y+42))
save(sheet, base / "contact-sheet.jpg")
