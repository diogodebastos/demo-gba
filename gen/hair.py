# long hair: where the locks grow, how they hang at rest, what a strand looks like. The turning head comes from sculpt/export.c
from lib import *
import random
random.seed(9); D=os.path.join(OUT,"..","gen","data",""); U=56; NN=11; REST=10
raw("hairhead.bin",open(D+"poses.bin","rb").read())
SPH=[((0,-16,6),36),((0,10,-2),31),((0,101,14),42)]   # skull, jaw, shoulders, in pixels, y down
pins=[]
for s in (-1,1):
    for az,el in ((62,42),(80,20)):   # beside the forehead, combed back
        a,e=math.radians(az),math.radians(el); x,y,z=s*.575*math.sin(a)*math.cos(e),.31+.61*math.sin(e),.14-.71*math.cos(a)*math.cos(e); pins.append(((x,y,z),(x+s*.07,y+.05,z+.16)))
    for f in (4,28,54):
        a=math.radians(f); x,y,z=s*.05,.30+.63*math.cos(a),.13+.74*math.sin(a); b=math.radians(20)
        pins.append(((x,y,z),(s*.22,.30+.66*math.cos(a)*math.cos(b),.16+.76*math.sin(a))))
    for f in (104,133,163):
        a=math.radians(f); x,y,z=s*.58*math.sin(a),.30+.16,.13-.71*math.cos(a); pins.append(((x,y,z),(x*1.17,y-.12,.13+(z-.13)*1.17)))
pins=[[(p[0]*U,-p[1]*U,p[2]*U) for p in q] for q in pins]; NL=len(pins)
N=[]
for a,b in pins:
    s=1 if b[0]>0 else -1; q=[a,b]
    for i in range(2,NN): q.append((s*min(44,abs(b[0])+i*7),b[1]+max(0,i-3)*10,b[2]*.9+random.uniform(-1,1)))
    N.append([list(p) for p in q])
O=[[p[:] for p in q] for q in N]
for step in range(400):
    for l,q in enumerate(N):
        for i,p in enumerate(q):
            for k in range(3): v=(p[k]-O[l][i][k])*.9; O[l][i][k]=p[k]; p[k]+=v+(.35 if k==1 else 0)
        for it in range(4):
            for i in range(NN-1):
                a,b=q[i],q[i+1]; d=[b[k]-a[k] for k in range(3)]; L=math.sqrt(sum(v*v for v in d))+1e-9; e=.5*(1-REST/L)
                for k in range(3): a[k]+=d[k]*e; b[k]-=d[k]*e
            q[0][:]=pins[l][0]; q[1][:]=pins[l][1]
            for p in q[2:]:
                for c,r in SPH:
                    d=[p[k]-c[k] for k in range(3)]; L=math.sqrt(sum(v*v for v in d))+1e-9
                    if L<r:
                        for k in range(3): p[k]=c[k]+d[k]*r/L
w("hairpins.bin","i",[int(v*256) for q in pins for p in q for v in p]); w("hairrest.bin","i",[int(v*256) for q in N for p in q for v in p])
w("hairball.bin","H",[min(65535,round(16384/math.sqrt(i+.5))) for i in range(42*42+1)])
# strands: rows = light, four locks of 16 columns side by side
tex=[0]*4096
for l in range(4):
    st=[random.uniform(-.16,.10) for _ in range(16)]
    for x in range(16):
        e=abs(x-7.5)/8; k=st[x]-.42*max(0,e-.45)**1.0+(.05 if 4<x<9 else 0)
        for y in range(64): tex[y*64+l*16+x]=171+max(0,min(49,int(49*((y/63)*(1+k*.9)+k*.35)+(x*7+y)%3/3)))
raw("hairtex.bin",tex)
w("hairshine.bin","H",[int(1024*min(63,9+22*math.sqrt(max(0,1-(i/64)**2))+30*max(0,1-(i/64)**2)**5)) for i in range(65)])
pl=[(0,0,0)]*256
for b,n,st in ((1,100,[(0,(74,28,28)),(1,(255,218,188))]),(101,30,[(0,(104,34,40)),(1,(238,142,132))]),(131,20,[(0,(90,84,100)),(1,(255,255,255))]),(151,20,[(0,(14,12,18)),(1,(96,172,190))]),
             (171,50,[(0,(16,5,8)),(.35,(92,34,18)),(.7,(172,86,40)),(1,(246,176,104))]),(221,20,[(0,(24,10,40)),(1,(170,110,200))])):
    for i in range(n): pl[b+i]=ramp(st,i/(n-1))
pal("hairpal.bin",pl); grad("hairgrad.bin",[(0,(52,40,84)),(.55,(150,90,120)),(1,(240,180,150))],pl[1:4])
wd=[2 if i==0 else 6 if i==1 else 8 if i<8 else (7,5,2)[i-8] for i in range(NN)]
w("hairnear.bin","B",[max(0,min(255,round(2*(128+(5-.95*math.sqrt(r*r-x*x) if x<r else 8))))) for r in (35,16) for x in range(128)])
open(OUT+"hair.inc","w").write(".equ NL,%d\n.equ NN,%d\n"%(NL,NN)); w("hairwidth.bin","I",wd)
