# the pool floor: tiles, two batteries, and light that ripples add on top
from lib import *
W,HT=240,184; TL,CU,GR=1,25,41     # teal 24, copper 16, grey 22
img=[[0]*W for _ in range(HT)]
import random; random.seed(3)
tone={}
for y in range(HT):
    for x in range(W):
        tx,ty=x//12,y//12; t=tone.setdefault((tx,ty),random.random()); g=x%12==0 or y%12==0; e=x%12==1 or y%12==1
        k=.42+.2*t+(.14 if e else 0)-(.3 if g else 0)+.12*math.sin(x*.021+1)*math.sin(y*.03); img[y][x]=TL+max(0,min(23,int(k*24)))
def battery(cx,cy,flip):
    L,R=78,17; word=textbits("GBA"if flip else"DEMO")
    for y in range(cy-R-6,cy+R+9):
        for x in range(cx-L-8,cx+L+14):
            u=(x-cx)*(-1 if flip else 1); v=y-cy
            inside=abs(v)<=R and -L<=u<=L or abs(v)<=6 and L<u<=L+6
            if not inside:
                a,b=(x-5-cx)*(-1 if flip else 1),y-6-cy
                if (abs(b)<=R and -L<=a<=L) and 0<=y<HT and 0<=x<W: img[y][x]=TL+max(0,(img[y][x]-TL)//2) if img[y][x]<CU else img[y][x]
                continue
            s=math.sqrt(max(0,1-(v/(R+.5))**2)) if u<=L else math.sqrt(max(0,1-(v/6.5)**2)); lt=max(0,min(1,.18+.6*s+(.35 if -10<v<-6 else 0)-.018*v))
            if u>L-2 or u<-L+3: c=GR+int(lt*21)
            elif u>30: c=CU+int(lt*15.9)
            else: c=GR+int(lt*8)
            if -L+3<=u<=30:
                wd=len("GBA" if flip else "DEMO")*6-1; a=(x-cx+(-20 if flip else 22)+wd*3//2+0)//3; b=(v+10)//3
                if (a,b) in word: c=GR+12+int(lt*9.9)
            img[y][x]=c
battery(84,66,False); battery(156,118,True)
raw("pool.bin",[c for r in img for c in r])
B=[(0,0,0)]+[ramp([(0,(4,40,70)),(.5,(20,140,160)),(1,(150,236,226))],i/23) for i in range(24)]+[ramp([(0,(60,20,10)),(.6,(224,120,50)),(1,(255,226,160))],i/15) for i in range(16)]+[ramp([(0,(8,8,16)),(1,(245,245,250))],i/21) for i in range(22)]
B+=[(0,0,0)]*(64-len(B)); P=[]
for k in range(4): P+=[(0,0,0)]+[mix(c,(0,20,50),.38) if k==0 else mix(c,(235,255,255),(0,0,.24,.62)[k]) for c in B[1:]]
pal("poolpal.bin",P)
v=[]
for i in range(256):
    s=i-256 if i>127 else i; b=0 if s<-5 else 1 if s<4 else 2 if s<11 else 3; v.append(b*0x4040)
w("waterlut.bin","H",v)
