# 256 x 256 island world that repeats, with baked light and shadows
from lib import *
import random
random.seed(11); N=256
def noise(p):
    g=[[random.random() for _ in range(p)] for _ in range(p)]; s=N//p; sm=[(i/s)**2*(3-2*i/s) for i in range(s)]
    o=[]
    for y in range(N):
        a,b=g[y//s],g[(y//s+1)%p]; ty=sm[y%s]; row=[]
        for x in range(N):
            i=x//s; j=(i+1)%p; t=sm[x%s]; row.append((a[i]*(1-t)+a[j]*t)*(1-ty)+(b[i]*(1-t)+b[j]*t)*ty)
        o.append(row)
    return o
base,mid,o3,o4,o5=noise(4),noise(8),noise(16),noise(32),noise(64)
H=[[0]*N for _ in range(N)]
for y in range(N):
    for x in range(N):
        b=.55*base[y][x]+.45*mid[y][x]; r=1-abs(2*mid[y][x]-1); r2=1-abs(2*o3[y][x]-1); r3=1-abs(2*o4[y][x]-1)
        h=b*.62+max(0,b-.38)*(r*.55+r2*.5+r3*.22)*1.1+(o5[y][x]-.5)*.035; H[y][x]=h
q=sorted(v for r in H for v in r); lo,sea,hi=q[0],q[int(N*N*.30)],q[-1]
G=[[60+max(0,(v-sea)/(hi-sea))**1.15*130 for v in r] for r in H]
WATER,SAND,GRASS,ROCK,SNOW=range(5)
C=[[0]*N for _ in range(N)]
for y in range(N):
    for x in range(N):
        h=G[y][x]; dx=G[y][(x+1)%N]-G[y][x-1]; dy=G[(y+1)%N][x]-G[y-1][x]
        l=.62+(-dx*.075-dy*.03)
        for k in range(1,26):                                      # low sun from the left: is something in the way?
            if G[(y-k//3)%N][(x-k)%N]>h+k*.95: l*=.55; break
        slope=math.hypot(dx,dy); n=o5[y][x]*10
        if h<=60: m=WATER; l=.25+min(1,(sea-H[y][x])/(sea-lo)*-1+1)*.6+(o5[y][x]-.5)*.2
        elif h<65: m=SAND
        elif h+n>150: m=SNOW if slope<16 else ROCK
        elif slope>9 or h+n>122: m=ROCK
        else: m=GRASS; l+=(o4[y][x]-.5)*.3
        C[y][x]=1+m*8+max(0,min(7,int(l*8)))
w("landmap.bin","H",[min(255,round(G[y][x]))<<8|C[y][x] for y in range(N) for x in range(N)])
HAZE=(246,186,150)
mats=[[(18,44,96),(96,190,210)],[(120,84,70),(255,226,160)],[(18,44,40),(150,190,74)],[(46,32,52),(206,160,128)],[(96,104,160),(255,252,246)]]
P=[(0,0,0)]
for hz in range(6):
    for a,b in mats: P+=[mix(mix(a,b,i/7),HAZE,(hz/5.6)**1.3) for i in range(8)]
pal("landpal.bin",P)
grad("landgrad.bin",[(0,(52,70,150)),(.18,(150,112,176)),(.36,HAZE),(1,HAZE)],P[1:4])
z=3.0; v=[]; K=84
for st in (1,2,4):
    for i in range(32): hz=min(5,int(max(0,z-50)/178*6)); v.append(int(K/z*256)<<8|hz*40); z+=st
v.append(0); w("landsteps.bin","I",v)
sun=[]; 
for y in range(64):
    r=[]
    for x in range(64):
        d=math.hypot(x-31.5,y-31.5); r.append(0 if d>25 else 1+min(30,int(y/2)) )
    sun.append(r)
raw("sun.bin",tiles8(sun,64,64)); pal("sunpal.bin",[(0,0,0)]+[ramp([(0,(255,252,220)),(.6,(255,214,130)),(1,(255,140,110))],i/30) for i in range(31)],224)
