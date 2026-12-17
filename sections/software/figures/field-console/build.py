"""Run here with Python and Pillow. Boxes use left, top, right, bottom (exclusive)."""
from pathlib import Path
from PIL import Image, ImageOps
import csv
base = Path(__file__).resolve().parent
out = base/'derived'
out.mkdir(exist_ok=True)
boxes = {
'status':(1,48,348,1211,1039),
'nav':(1,48,1076,1211,1632),
'basic':(1,143,2850,1117,4285),
'entry':(1,143,4323,1117,6538),
'search':(1,143,6577,1117,8638),
'pulse':(1,143,8676,1117,10956),
'calibrate':(1,143,10993,1117,11691),
'decision':(1,143,12947,1117,13817),
'segment':(1,155,16840,1100,18204),
'map':(1,198,18208,1061,18784),
'legend':(1,188,18786,1078,19232),
'correct':(1,200,19235,1060,20423),
'readings':(1,143,20790,1117,22818),
'history':(1,143,22856,1117,24888),
'live':(2,141,398,1119,1912),
'track':(3,198,341,1415,1009),
'top':(4,449,425,2669,2435),
'side':(5,324,590,1103,1295),
'ready':(6,46,346,1214,1042),
'pwm':(6,108,2850,1152,4000),
'ir':(6,45,7784,1214,8680),
'test':(7,56,1678,1203,4159),
}
# Global piecewise-linear tone curve. No spatial filtering.
knots=[(0,0),(15,14),(35,59),(60,94),(98,133),(160,182),(210,211),(255,240)]
def tone(x):
    for (a,b),(c,d) in zip(knots,knots[1:]):
        if a<=x<=c:
            return round(b+(x-a)*(d-b)/(c-a))
with (base/'index.csv').open('w',newline='',encoding='utf-8-sig') as f:
    w=csv.writer(f)
    w.writerow(['output','source','left','top','right','bottom','process'])
    for i in range(1,8):
        src=next((base/'originals').glob(f'H{i:02d}-*.jpg'))
        im=ImageOps.exif_transpose(Image.open(src)).convert('RGB')
        for name,(ix,*box) in boxes.items():
            if ix!=i: continue
            tile=im.crop(box)
            if i==3: tile=tile.point([tone(x) for x in range(256)]*3)
            tile.thumbnail((1350,1500) if i in [3,4,5] else (900,1950) if name=="map" else (640,1600),Image.Resampling.LANCZOS)
            tile.save(out/(name+'.jpg'),quality=91,subsampling=0,optimize=True)
            w.writerow([name+'.jpg',src.name,*box,'crop, RGB curve' if i==3 else 'crop, proportional downsample if needed'])
