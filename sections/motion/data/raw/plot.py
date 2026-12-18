import numpy as np, matplotlib as mpl, matplotlib.pyplot as plt
mpl.rcParams.update({'font.family':'DejaVu Sans','font.size':10,'pdf.fonttype':42,'axes.spines.top':False,'axes.spines.right':False})
a=np.loadtxt('poses.csv',delimiter=',',skiprows=1)
t=a[:,0]
assert len(t)==126 and np.allclose(np.diff(t),.04)
dp=a[:,1:4]-a[0,1:4]
p=dp@(-a[0,7:10])
q=dp@a[0,4:7]
v=np.diff(p)/np.diff(t)
tm=(t[1:]+t[:-1])/2
yaw=np.degrees(np.arctan2(-a[:,7:10]@a[0,4:7],a[:,7:10]@a[0,7:10]))
assert np.unique(p).size==126
np.savetxt('trajectory.csv',np.c_[t,p,q,dp[:,2],yaw],fmt='%.9f',delimiter=',',header='time_s,forward_m,lateral_m,vertical_down_m,yaw_deg',comments='')
np.savetxt('forward-speed.csv',np.c_[tm,v,t[:-1],t[1:]],fmt='%.9f',delimiter=',',header='midpoint_s,forward_speed_m_s,interval_start_s,interval_end_s',comments='')
print(p[-1],q[-1],yaw[-1],p[-1]/5,v[tm>=1].mean())
fig,ax=plt.subplots(figsize=(7.2,3.55))
fig.subplots_adjust(left=.13,right=.96,top=.79,bottom=.24)
ax.set(xlim=(0,5),ylim=(-.02,.265),xlabel='Time (s)',ylabel='Forward speed (m/s)')
ax.set_yticks(np.arange(0,.26,.05))
ax.grid(axis='y',lw=.6,color='#d7e0e6')
ax.set_axisbelow(True)
ax.plot(tm,v,lw=1.6,color='#006a76')
ax.axhline(p[-1]/5,ls='--',color='#b45a23',lw=1.1)
ax.text(4.91,.188,'5 s mean   %.3f m/s'%(p[-1]/5),ha='right',va='top',color='#934918')
fig.text(.13,.90,'Chassis forward speed',fontsize=15,weight='bold',color='#193447')
fig.text(.13,.83,'SOLIDWORKS Motion Analysis    /    Four wheel drives at 60 rpm    /    25 frames per second',fontsize=8.5,color='#405768')
fig.text(.13,.036,'Interval averages from chassis origin displacement projected onto the initial forward axis.',fontsize=8.3,color='#405768')
fig.savefig('forward-speed.png',dpi=220)
fig.savefig('forward-speed.pdf')

