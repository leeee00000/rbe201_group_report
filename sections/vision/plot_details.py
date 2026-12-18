"""Reproduce the English panel layouts, pairwise motion, latency and wait charts.
Run from this directory with the path to Mingxi's folder 14 as the argument.
"""
from pathlib import Path as P
import csv,sys,numpy as np,pymupdf as f
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.font_manager import FontProperties
v=P(__file__).resolve().parent
m=P(sys.argv[1])
def panelset(name,wh,rows):
 doc=f.open()
 page=doc.new_page(width=wh[0],height=wh[1])
 img=f.open(v/(name+'.png'))
 ref=f.open('pdf',img.convert_to_pdf())
 rect=ref[0].rect
 sx=rect.width/({'phase':1984,'handoff':1570,'night':1500,'fork':1562}[name])
 for src,target,title,y,fs in rows:
  page.show_pdf_page(f.Rect(target),ref,0,clip=f.Rect([z*sx for z in src]))
  labelwidth=f.get_text_length(title,fontname='hebo',fontsize=fs)
  page.insert_text(((target[0]+target[2]-labelwidth)/2,y),title,fontname='hebo',fontsize=fs,color=(.08,.21,.33))
 doc.save(v/(name+'-en.pdf'),garbage=4,deflate=True)
def grid(name,b1,b2,W,h,t,names,fs=10):
 rows=[]
 for j,(a,b) in enumerate(b2):
  for i,(x,y) in enumerate(b1[j]):
   w=W/3; u=j*(h+t)+t
   rows.append(((x,a,y,b),(w*i+2,u,w*(i+1)-2,u+h),names[3*j+i],u-4,fs))
 panelset(name,(W,(h+t)*len(b2)),rows)
grid('phase',[[(193,568),(835,1210),(1477,1852)],[(191,568),(760,1283),(1402,1925)]],[(236,554),(753,1036)],465,103,18,['Floor at F176','Exclusion mask','Floor texture','Filtered texture','Fixed peak at zero','Shift after filtering'],13)
grid('night',[[(21,500),(511,990),(1001,1480)]]*3,[(50,409),(451,810),(852,1211)],450,109,20,['P6','P9','P19','Normalised','Normalised','Normalised','54 rows','13 rows','1 row'],13)
grid('handoff',[[(21,523),(534,1036),(1048,1550)]],[(49,425)],495,121,19,['F1361   +81.9 mm','F1364   +47.2 mm','F1367   +26.0 mm'],12)
# Include the original F261 projected floor panel beside a replot of the measured profile.
profile=list(csv.DictReader((m/'04_暗光增强/data/fork_profile.csv').open(encoding='utf-8-sig')))
teal='#067e77';dark='#173d56';orange='#ce6528';blue='#4168ac'
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':10,'axes.spines.top':False,'axes.spines.right':False,'axes.labelcolor':dark,'text.color':dark,'xtick.color':dark,'ytick.color':dark,'axes.axisbelow':True,'grid.color':'#dbe7ea','grid.linewidth':.6,'legend.frameon':False,'pdf.fonttype':42})
fig,ax=plt.subplots(figsize=(4.7,2.5),layout='constrained')
ax.plot([float(x['x_mm']) for x in profile],[float(x['level']) for x in profile],color=dark);ax.axvspan(-34,32,color='#dcefe9');ax.set_xlabel('Lateral position (mm)');ax.set_ylabel('Grey level');ax.axhline(111,ls='--',lw=1,c=orange)
ax.set_xlim(-100,100);ax.set_ylim(0,220);ax.annotate('Bright slit at 120',(-21,120),xytext=(-7,188),arrowprops={'arrowstyle':'->','color':orange},color=orange)
ax.text(40,97,'Cutoff 111',fontsize=9,color=orange);ax.text(0,20,'66 mm',ha='center',color=teal)
import io
pdf=io.BytesIO();fig.savefig(pdf,format='pdf');plt.close()
profile=f.open('pdf',pdf.getvalue());doc=f.open();page=doc.new_page(width=553,height=186)
im=f.open(v/'fork.png');src=f.open('pdf',im.convert_to_pdf())
z=src[0].rect.width/1562
page.show_pdf_page(f.Rect(0,17,198,184),src,0,clip=f.Rect([x*z for x in (101,54,598,484)]))
page.insert_text((27,12),'F261    Floor projection',fontname='hebo',fontsize=12,color=(.08,.21,.33))
page.show_pdf_page(f.Rect(201,1,552,185),profile,0)
doc.save(v/'fork-en.pdf',garbage=4,deflate=True)
win=list(csv.DictReader((m/'06_实车验证/fig/R6h_windows.csv').open(encoding='utf-8-sig')))
times=np.array([float(x['t_verified'])-float(x['t_hold']) for x in win if x['t_verified']])
print(len(times),np.percentile(times,[50,95]))
for lang in ['en','zh']:
 zh=lang=='zh'
 def trans(a,b):return b if zh else a
 font=FontProperties(family='Microsoft YaHei' if zh else 'DejaVu Sans',size=10)
 fig,ax=plt.subplots(figsize=(8,1.85),layout='constrained')
 ax.grid(axis='y')
 med=np.median(times)
 ax.axhline(med,ls='--',color=dark,lw=.8)
 for k,t in enumerate(times):
  rr=win[k]['reason']
  c=teal if rr.startswith('vo') else (blue if rr.startswith('late') else orange)
  ax.plot([k+1,k+1],[2.4,t],lw=3.7,color=c,solid_capstyle='butt')
 ax.set_ylim(2.4,5.24);ax.set_yticks([2.5,3,3.5,4,4.5,5]);ax.set_xlim(.2,39);ax.set_xticks([1,5,10,15,20,25,30,35,38])
 ax.set_ylabel(trans('Wait (s)','等待时间（秒）'),fontproperties=font)
 ax.set_xlabel(trans('Check number in R6h','R6h 复核序号'),fontproperties=font)
 from matplotlib.patches import Patch
 ax.legend(handles=[Patch(color=c,label=l) for c,l in [(blue,trans('Late result','计算结果晚到')),(teal,trans('Floor motion','地板运动待确认')),(orange,trans('Geometry','几何冲突'))]],ncol=3,prop=font,loc='upper left',bbox_to_anchor=(0,1.12))
 ax.text(38,4.96,trans('38   Unresolved','第 38 次未确认'),va='center',ha='right',fontproperties=font,color='#943637')
 ax.text(38,2.68,'×',ha='center',color='#943637',fontsize=18)
 fig.savefig(v/('wait-'+lang+'.pdf'));plt.close()


def data(x):
 return list(csv.DictReader((m/'03_视觉里程计/data'/x).open(encoding='utf-8-sig')))
teal='#067e77';dark='#173d56';orange='#ce6528';blue='#4168ac'
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':10,'axes.spines.top':False,'axes.spines.right':False,'axes.spines.bottom':False,'axes.spines.left':False,'axes.labelcolor':dark,'text.color':dark,'xtick.color':dark,'ytick.color':dark,'axes.axisbelow':True,'grid.color':'#dbe7ea','axes.grid':True,'grid.linewidth':.6,'legend.frameon':False,'pdf.fonttype':42})
a=[r for r in data('motion.csv') if r['clip']=='d07turn01']
y=[r for r in data('d07_timeline.csv') if 160<=int(r['fid'])<=198]
x=[int(r['fid']) for r in y]; ref=[float(r['yaw'] or 0) for r in y]
est=np.cumsum([0]+[float(r['value']) for r in a]);print('yaw',len(x),est[-1],ref[-1])
fig,axs=plt.subplots(2,1,figsize=(8.05,4.14),height_ratios=[1.6,1],sharex=True,layout='constrained')
ax=axs[0];ax.plot(x,ref,'--',c=blue,label='On-board estimate',lw=2);ax.plot(x,est,c=teal,lw=2,label='Replay after filtering');ax.scatter([198],[.0084],c=orange,zorder=4)
ax.annotate('Unfiltered endpoint  0.008°',(198,0),xytext=(195,7),ha='right',color=orange,arrowprops={'arrowstyle':'-','color':orange})
ax.set_ylabel('Left turn (°)');ax.set_ylim(-5,78);ax.legend(loc='upper left')
ax=axs[1];ax.bar(x[1:],np.diff(ref),color='#b9cde6',label='On board');ax.plot(x[1:],np.diff(est),c=teal,marker='.',lw=1.5,label='Replay');ax.set_ylabel('Step (°)');ax.set_xlabel('Camera frame in D07');ax.set_xticks([160,165,170,175,180,183,188,193,198]);ax.set_xlim(159.7,199.4)
for ax in axs:ax.axvspan(181.5,183.5,color='#e49c42',alpha=.17)
plt.savefig(v/'turn-en.pdf');plt.close()
fig,axs=plt.subplots(1,2,figsize=(8.25,3.3),layout='constrained',width_ratios=[1.35,1])
for j,f in enumerate(['first_board.csv','measured.csv']):
 d=[r for r in data(f) if r['clip']=='multi01'];t=np.array([float(r['age_ms']) for r in d]);x=np.array([int(r['fid']) for r in d]);c=[orange,teal][j];lab=['First replay','Repeat'][j]
 print(f,len(t),sum(t>45),t.max())
 axs[0].plot(x,t,color=c,lw=1.6,label=lab)
 s=np.sort(t);axs[1].step(s,np.arange(1,len(t)+1)/len(t)*100,where='post',color=c,lw=1.6)
ax=axs[0];ax.set_xlim(130,204);ax.set_ylim(-10,950);ax.set_ylabel('Result age (ms)');ax.set_xlabel('Frame in multi01');ax.legend(loc='upper right');ax.annotate('F142   845 ms',(142,845),xytext=(150,860),color=orange)
ax=axs[1];ax.axvline(45,c=dark,ls='--',lw=1);ax.set_xlim(0,900);ax.set_ylim(80,101);ax.set_xlabel('Result age (ms)');ax.set_ylabel('Cumulative share (%)');ax.text(70,82,'45 ms')
plt.savefig(v/'latency-en.pdf');plt.close()
