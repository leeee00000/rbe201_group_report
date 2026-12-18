"""Generate vector English figures directly from Mingxi's archived CSV tables."""
import argparse
import csv
from pathlib import Path

import matplotlib as mpl
mpl.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

ROOT = Path(__file__).resolve().parent
TEAL, ORANGE, NAVY, RED, BLUE = '#00796D', '#CF6400', '#142F45', '#AF2F48', '#476784'
GRID, PALE = '#E2EBF2', '#C4D7E4'
mpl.rcParams.update({
    'font.family': 'DejaVu Sans', 'font.size': 8.5, 'pdf.fonttype': 42,
    'text.color': NAVY, 'axes.labelcolor': NAVY, 'axes.labelsize': 8.5,
    'xtick.labelsize': 8, 'ytick.labelsize': 8, 'legend.fontsize': 8,
    'xtick.color': BLUE, 'ytick.color': BLUE, 'axes.edgecolor': '#B9CDDB',
    'axes.spines.right': False, 'axes.spines.top': False, 'axes.linewidth': .55,
    'axes.axisbelow': True, 'xtick.major.pad': 2.5, 'ytick.major.pad': 2,
    'xtick.major.size': 2, 'ytick.major.size': 2, 'legend.frameon': False,
    'grid.color': GRID, 'grid.linewidth': .6, 'axes.labelpad': 3,
})


def read(path):
    with path.open(encoding='utf-8-sig', newline='') as fh:
        return list(csv.DictReader(fh))


def col(rows, key):
    return np.array([float(r[key]) if r[key] else np.nan for r in rows])


def save(fig, output, name):
    output.mkdir(exist_ok=True, parents=True)
    fig.canvas.draw()
    canvas = fig.canvas.get_renderer()
    page = fig.bbox.expanded(1.0001, 1.0001)
    for artist in fig.findobj(mpl.text.Text):
        if not artist.get_visible() or not artist.get_text().strip():
            continue
        bounds = artist.get_window_extent(canvas)
        if not page.contains(bounds.x0, bounds.y0) or not page.contains(bounds.x1, bounds.y1):
            raise ValueError(f'Out of frame in {name}: {artist.get_text()}')
    fig.savefig(output / (name+'-en.pdf'), metadata={'Title':name, 'CreationDate':None})
    plt.close(fig)


def title(fig, x, y, s):
    fig.text(x, y, s, va='top', ha='left', weight='bold', fontsize=9.2)


def climate(source, output):
    rows = read(source / '06_实车验证/data/R6h/climate_r6h.csv')
    assert len(rows) == 85
    x, y = col(rows, 'map_x_mm'), col(rows, 'map_y_mm')
    ok = np.array([r['status']=='ok' for r in rows])
    assert ok.sum() == 78 and np.isfinite(x[ok]).all() and np.isfinite(y[ok]).all()
    fig = plt.figure(figsize=(7.5,3.75))
    title(fig, .093, .979, 'A   R6h sample locations')
    ax = fig.add_axes([.093,.559,.828,.349])
    ax.set(xlim=(-335,6520), ylim=(1680,-410), yticks=[0,500,1000,1500],
           xticks=np.arange(0,6001,1000), xlabel='Map X (mm)', ylabel='Map Y (mm)')
    ax.grid()
    ax.plot(x[ok],y[ok],lw=1.5,color='#C1D0DB',zorder=1)
    for key, style, color, label, count in [
            ('run','o',TEAL,'Live',44),('rechecked','^',ORANGE,'Stationary review',32),
            ('offline_timing_bridge','x',RED,'Offline',2)]:
        mask = np.array([r['location_source']==key for r in rows])
        assert mask.sum()==count
        ax.scatter(x[mask],y[mask],s=17 if style!='x' else 21,marker=style,color=color,
                   linewidths=1.3 if style=='x' else .25,label=f'{label} ({count})',zorder=3)
    ax.legend(ncol=3,loc='lower right',bbox_to_anchor=(1.012,1.078),
              handlelength=1.2,columnspacing=.95,handletextpad=.25,borderaxespad=0)
    for r in rows:
        if not r['station']:
            continue
        xx, yy = float(r['map_x_mm']),float(r['map_y_mm'])
        ax.scatter(xx,yy,s=44,edgecolors=NAVY,facecolors='none',linewidth=.7,zorder=4)
        ax.annotate(r['station'],(xx,yy),xytext=(0,8.8 if yy<500 else -10.5),
                    textcoords='offset points',weight='bold',ha='center',va='center',fontsize=8)
    title(fig, .093, .457, 'B   Temperature and humidity')
    bottom = fig.add_axes([.093,.114,.828,.277])
    right = bottom.twinx()
    t = col(rows,'board_t')
    t -= t[0]
    temp, rh = col(rows,'temperature_c'), col(rows,'rh_pct')
    bottom.set(xlim=(-3,204),ylim=(13.74,14.64),xticks=np.arange(0,201,25),
               yticks=[13.8,14.0,14.2,14.4,14.6],xlabel='Time since first sample (s)')
    right.set(ylim=(57.58,59.37), yticks=[58,58.5,59])
    bottom.set_ylabel('Temperature (°C)',color=TEAL)
    right.set_ylabel('Humidity (% RH)',color=BLUE)
    right.spines['right'].set_visible(True)
    bottom.tick_params(axis='y',colors=TEAL)
    bottom.grid()
    bottom.plot(t,temp,'-o',color=TEAL,lw=.8,ms=2.9)
    right.plot(t,rh,'-s',color=BLUE,lw=.8,ms=2.5)
    bottom.scatter(t[~ok],np.full((~ok).sum(),.055),marker='x',
                   transform=bottom.get_xaxis_transform(),s=15,color=RED,
                   linewidths=1.2,label='Failed readings (7)')
    bottom.legend(loc='lower right',bbox_to_anchor=(1.008,1.043),handlelength=1.2,
                  handletextpad=.25,borderaxespad=0)
    save(fig,output,'climate')


def exit_plot(source, output):
    folder = source / '06_实车验证/fig'
    r2, r3 = read(folder/'R2.csv'),read(folder/'R3f_PC.csv')
    rejoin = next(r for r in r3 if r['state']=='CRUISE')
    assert int(rejoin['fid'])==497 and len(r3)==72 and len(r2)==33
    start = float(rejoin['mm'])
    fig, axes = plt.subplots(3,1,figsize=(7.5,3.75),sharex=True)
    fig.subplots_adjust(left=.099,right=.987,top=.89,bottom=.133,hspace=.14)
    title(fig,.099,.974,'Two left turns measured from the start of correction')
    for idx,(ax,key,label,limits,ticks) in enumerate(zip(
            axes,['x300','heading','u'],['Offset (mm)','Heading (°)','Trim (PWM)'],
            [(-32,36),(-20,-4),(-72,72)],[[-20,0,20],[-16,-12,-8],[-50,0,50]])):
        ax.set(xlim=(-6,430),xticks=np.arange(0,401,50),ylim=limits,yticks=ticks,ylabel=label)
        ax.grid()
        ax.axvspan(start,col(r3,'mm')[-1],color='#E8F5F2',zorder=-1)
        ax.axvline(start,ls='--',color=BLUE,lw=1)
        for data,color,name in [(r2,ORANGE,'R2'),(r3,TEAL,'R3f-PC')]:
            ax.plot(col(data,'mm'),col(data,key),'-o',c=color,ms=2.3,lw=1.28,label=name)
        if idx==0:
            ax.text(start+5,27,'Cruise at F497',color=TEAL,fontsize=8.2,va='center',weight='bold')
            ax.legend(ncol=2,loc='lower right',bbox_to_anchor=(1.005,1.128),handlelength=2.1,
                      columnspacing=1.2,handletextpad=.55,borderaxespad=0)
        else:
            ax.yaxis.set_label_coords(-.078,.5)
    axes[0].yaxis.set_label_coords(-.078,.5)
    axes[-1].set_xlabel('Estimated travel since correction began (mm)')
    save(fig,output,'exit')


def timing(source, output):
    folder = source/'05_异步恢复/fig'
    rows = read(folder/'aligned.csv')
    delays = [r for r in read(folder/'delay.csv') if float(r['delay_ms'])<=45]
    assert len(rows)==477
    samples = [r for r in rows if r['mode']=='straight' and r['projected_mm'] and r['hold_mm']]
    assert len(samples)==360
    fig,(a,b)=plt.subplots(1,2,figsize=(7.5,2.5))
    fig.subplots_adjust(left=.087,right=.989,top=.841,bottom=.192,wspace=.272)
    title(fig,.087,.977,'A   Delayed results in replay')
    title(fig,b.get_position().x0,.977,'B   Straight sections (360 pairs)')
    x = col(delays,'delay_ms')
    counts = [col(delays,k) for k in ['aligned','wait','relocalize']]
    assert (np.sum(counts,axis=0)==477).all()
    a.set(xlim=(0,45),ylim=(0,506),xticks=np.arange(0,46,5),
          ylabel='Decisions',xlabel='Added delay (ms)')
    a.grid()
    a.stackplot(x,*counts,colors=[TEAL,PALE,RED],labels=['Aligned','Waiting','Relocalise'])
    for k in [0,3,4,5,7]:
        a.annotate(str(int(counts[0][k])),(x[k],counts[0][k]),xytext=(2,3),
                   textcoords='offset points',fontsize=7.9,color=NAVY)
    a.legend(loc='center right',bbox_to_anchor=(.985,.585),facecolor='white',frameon=True,
             edgecolor='none',framealpha=.95,handlelength=1.4,handletextpad=.45)
    b.set(xlim=(0,24),ylim=(0,1.046),xticks=[0,5,10,15,20],
          yticks=np.arange(0,1.01,.2),ylabel='Cumulative fraction',
          xlabel='Difference from later estimate (mm)')
    b.grid()
    for k,color,label,median in [('projected_mm',TEAL,'Aligned',1.51),('hold_mm',ORANGE,'Last pose',16.04)]:
        values=np.sort(col(samples,k))
        assert round(np.median(values),2)==median
        b.step(values,np.arange(1,len(values)+1)/len(values),where='post',lw=1.55,color=color,label=label)
    b.legend(loc='lower right',handlelength=1.65,handletextpad=.45)
    save(fig,output,'timing')


if __name__=='__main__':
    ap=argparse.ArgumentParser()
    ap.add_argument('--source',type=Path,required=True)
    ap.add_argument('--output',type=Path,default=ROOT)
    args=ap.parse_args()
    for fn in (climate,exit_plot,timing):
        fn(args.source,args.output)
        print(fn.__name__,'OK')
