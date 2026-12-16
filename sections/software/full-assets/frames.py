"""Recreate V01 and V02 with OpenCV, then V03 with PyAV and Pillow."""
import subprocess
import sys
import csv
import hashlib
from pathlib import Path
import cv2

base = Path(__file__).resolve().parent
field = base.parent / "figures" / "field-console"
out = field / "derived" / "turns"
out.mkdir(parents=True, exist_ok=True)
shots = [
    ("V01-acute-turn.mp4", 395, [0, 91, 208, 279]),
    ("V02-right-angle-turn.mp4", 575, [8, 75, 124, 214]),
]
index = base / "frames.csv"
retained = []
if index.exists():
    with index.open(newline="", encoding="utf-8-sig") as old:
        retained = [row for row in csv.reader(old) if row and row[0].startswith("V03-")]
with (base / "frames.tmp").open("w", newline="", encoding="utf-8") as f:
    writer = csv.writer(f, lineterminator="\n")
    writer.writerow("source sha256 frame0 pts_s x y width height file".split())
    for name, x, picks in shots:
        src = field / "originals" / name
        digest = hashlib.sha256(src.read_bytes()).hexdigest()
        cap = cv2.VideoCapture(str(src))
        assert cap.isOpened() and cap.get(cv2.CAP_PROP_FPS) == 30
        i = 0
        while True:
            ok, frame = cap.read()
            if not ok:
                break
            if i in picks:
                assert frame.shape[:2] == (1080, 2560)
                stamp = cap.get(cv2.CAP_PROP_POS_MSEC)/1000
                assert abs(stamp-i/30) < .001
                file = f"{name[:3]}-{picks.index(i)+1}.jpg"
                if not cv2.imwrite(str(out / file), frame[60:1020, x:x+1540],
                                   [cv2.IMWRITE_JPEG_QUALITY, 87]):
                    raise IOError(file)
                writer.writerow([name, digest, i, f"{stamp:.6f}", x, 60, 1540, 960, file])
            i += 1
        cap.release()
        assert i > max(picks)
        print(name, i, "frames")

    writer.writerows(retained)
(base / "frames.tmp").replace(index)
subprocess.run([sys.executable, str(base / "extract_v03.py")], check=True)
