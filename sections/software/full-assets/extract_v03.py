"""Run with Python, PyAV 19.1 and Pillow 13. Use the original MP4 on yi."""
import csv
import hashlib
from pathlib import Path
import sys
from fractions import Fraction

import av
from PIL import Image

HERE = Path(__file__).resolve().parent
BASE = HERE.parent / 'figures' / 'field-console'
src = Path(sys.argv[1]) if len(sys.argv) > 1 else BASE / 'originals/V03-right-angle-recovery.mp4'
blob = src.read_bytes()
sha = hashlib.sha1(b'blob %d\0' % len(blob) + blob).hexdigest()
if sha != '970bf77e4e69831aaa52513ed7b959f3d6a47bfb':
    raise ValueError('Use V03 from yi at 24dbb94')
# Frame index (zero-based), left, top, Chinese and English panel titles.
shots = {
    102: (715, 195, '斜对出口', 'Oblique'),
    186: (655, 200, '短距调整', 'Adjust'),
    237: (655, 75, '接近出线', 'Approach'),
    306: (675, 95, '车头转正', 'Align'),
    384: (765, 180, '沿线驶离', 'Depart'),
}
out = BASE / 'derived/turns'
out.mkdir(parents=True, exist_ok=True)
rows = []
with av.open(str(src)) as video:
    stream = video.streams.video[0]
    assert (stream.width, stream.height, stream.average_rate) == (2560, 1080, 30)
    assert stream.time_base == Fraction(1, 30)
    for n, frame in enumerate(video.decode(stream)):
        assert frame.pts == n and frame.time_base == stream.time_base
        if n not in shots:
            continue
        x, y, zh, en = shots[n]
        path = out / f'V03-{n:03d}.jpg'
        im = frame.to_image().crop((x, y, x+960, y+900))
        im.resize((512, 480), Image.Resampling.LANCZOS).save(path, quality=92, subsampling=0)
        rows.append(['V03', n, frame.pts, str(frame.time_base), f'{float(frame.pts*frame.time_base):.2f}',
                     x, y, 960, 900, zh, en, path.relative_to(HERE.parent).as_posix(),
                     hashlib.sha256(path.read_bytes()).hexdigest()])
    assert n + 1 == 429 and len(rows) == len(shots)
# Retain any other clips already in the same index. Refuse a schema mismatch.
header = ['clip','frame_zero','pts','time_base','seconds','left','top','width','height','zh','en','file','sha256']
index = HERE / 'frames.csv'
other = []
if index.exists():
    with index.open(encoding='utf-8-sig', newline='') as f:
        reader = csv.reader(f)
        if next(reader, []) != header:
            raise ValueError('Different frames.csv schema. Merge V03 rows by field name.')
        other = [row for row in reader if row and row[0] != 'V03']
with index.open('w', encoding='utf-8', newline='') as f:
    csv.writer(f, lineterminator='\n').writerows([header, *other, *rows])
