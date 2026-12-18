import numpy as np,cv2
a=np.genfromtxt('axles.csv',delimiter=',',skip_header=1)
for i in range(4):
 x=a[i::4]
 print(i,len(x),x[:,2:4].max(axis=0),np.ptp(x[:,4:],axis=0))
print(np.loadtxt("forward-speed.csv",delimiter=",",skiprows=1)[:10,1])
