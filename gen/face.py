# the living face: a net over the picture made by sculpt/export.c, how it stretches for every expression, and what he feels when
from lib import *
D=os.path.join(OUT,"..","gen","data",""); T=open(D+"face_tex.bin","rb").read(); Z=struct.unpack("<20480h",open(D+"face_z.bin","rb").read())
C=63.5; EX,EY=17.86,80.95; HW=11.9
def my(x): x=min(18.4,abs(x))*.0126; return (1.06-(-.427-.012*math.exp(-x*x*900)+.008*math.exp(-(x-.07)**2*300)+.42*x*x))/.0126
MY=117.5
cols=[0,6,11.6,17.86,24.1,29.7,38,50,63.5]; cols=[-c for c in cols[:0:-1]]+cols; NC=len(cols)
def lid(x): k=max(0,1-((abs(x)-EX)/HW)**2); return k
def urow(x):
    a=abs(x)
    return EY-(a-EX)*.10*(5.9<a<29.8)-6.05*lid(x)**.75-.1 if 5.9<a<29.8 else 80 if a<6 else 77
def lrow(x):
    a=abs(x)
    return EY-(a-EX)*.10+3.95*lid(x)+.1 if 5.9<a<29.8 else 84 if a<6 else 84
rows=[lambda x,y=y:y for y in (0,14,28,42,54,62.5,69.5)]+[urow,lrow]+[lambda x,y=y:y for y in (92,100,107,113)]+[my]*2+[lambda x,y=y:y for y in (123.5,131,140,149,160)]
NR=len(rows); U,L,M1,M2=7,8,13,14; P=[(x,rows[j](x)) for j in range(NR) for x in cols]
def zat(x,y):
    best=None
    for r in range(0,40):
        for dy in range(-r,r+1):
            for dx in (range(-r,r+1) if abs(dy)==r else (-r,r)):
                px,py=int(round(x+C+dx)),int(round(y-.5+dy))
                if 0<=px<128 and 0<=py<160 and Z[py*128+px]!=0x7fff:
                    d=dx*dx+dy*dy
                    if best is None or d<best[0]: best=(d,Z[py*128+px]/16)
        if best: return best[1]
    return 0
zz=[min(14,zat(x,y)) for x,y in P]
for _ in range(4):            # calm depths at the rim, or the outline tears when he turns
    q=zz[:]
    for j in range(NR):
        for i in range(NC):
            x,y=P[j*NC+i]
            if abs(x)<37 and y<136: continue
            n=[q[b*NC+a] for a,b in ((i-1,j),(i+1,j),(i,j-1),(i,j+1)) if 0<=a<NC and 0<=b<NR]; zz[j*NC+i]=.5*q[j*NC+i]+.5*sum(n)/len(n); w("facerest.bin","i",[int(v*2048) for (x,y),z in zip(P,zz) for v in (x,y-130,z-12)])
bump=lambda d,r:max(0,1-(d/r)**2)**2 if abs(d)<r else 0
def shape(f):                 # f(row, x, y) -> dx dy dz in pixels
    o=[]
    for j in range(NR):
        for i in range(NC):
            x,y=P[j*NC+i]; d=[max(-127,min(127,round(8*v))) for v in f(j,x,y)]
            if any(d): o+=[(j*NC+i)*12,*d]
    return o
corner=lambda x,y,rx=17,ry=20:math.exp(-((abs(x)-18)/rx)**2-((y-MY)/ry)**2)
def jaw(j,x,y):
    a=abs(x)
    if j<M1 and y<100: return 0,0,0
    if j<=M1: e=.4*min(1,(a/17.86)**2)*max(0,1-max(0,a-17.86)/35)*(1 if j==M1 else .35 if j==12 else .12); return 0,11*e,2.0*e*(j==M1)
    e=max(.4,1-.6*(a/17.86)**2) if j==M2 and a<=17.9 else .4*max(0,1-(a-17.86)/35) if j==M2 else 1
    if j>M2: e=(1 if y<148 else .92 if y<155 else .6)*math.exp(-(a/44)**4)
    return 0,11*e,2.0*e
S=1 if True else 0
def smile(j,x,y):
    s=(x>0)-(x<0); c=corner(x,y); cheek=math.exp(-((abs(x)-24)/14)**2-((y-98)/10)**2); lo=bump(abs(x)-EX,11) if j==L else 0
    if j in(U,L) : cheek=0
    return s*4.6*c,-4.6*c-2.6*cheek-1.3*lo,1.5*c-1.0*cheek
def sad(j,x,y):
    s=(x>0)-(x<0); c=corner(x,y,11,12); mid=bump(x,14)*math.exp(-((y-122)/9)**2) if y>108 else 0
    return -s*.8*c,4.2*c-1.6*mid,0
def pucker(j,x,y):
    r=math.exp(-(x/24)**4-((y-MY)/15)**2); return -x*.42*r,(-(y-MY)*.12+(-1.6 if j==M1 else 1.6 if j==M2 else 0)*bump(x,17.8))*r,-6*r
def lids(sg):
    def f(j,x,y):
        if x*sg<=0: return 0,0,0
        k=lid(x); g=(lrow(x)-urow(x)-.3)*(k>0.01)
        return (0,g*(1 if j==U else .55 if j==6 else .12 if j==5 else 0),0)
    return f
def browup(j,x,y): return 0,-5.5*{3:.3,4:.7,5:1,6:.75,7:.12}.get(j,0)*math.exp(-((abs(x)-18)/20)**4),0
def furrow(j,x,y):
    k={3:.15,4:.5,5:1,6:.9,7:.2}.get(j,0)*math.exp(-((abs(x)-7)/13)**2); s=(x>0)-(x<0); return -s*2.4*k,5*k,0
def lipup(j,x,y): return 0,-3.6*bump(x,17.8)*{M1:1,12:.85,11:.5,10:.2}.get(j,0),0
def sadbrow(j,x,y): k={4:.6,5:1,6:.8,7:.1}.get(j,0); return 0,k*(-5*math.exp(-((abs(x)-6)/9)**2)+2.6*math.exp(-((abs(x)-28)/9)**2)),0
SH=dict(jaw=jaw,smile=smile,sad=sad,pucker=pucker,lidl=lids(-1),lidr=lids(1),browup=browup,furrow=furrow,lipup=lipup,sadbrow=sadbrow)
o=[]
for f in SH.values(): e=shape(f); o+=[len(e)//4]+e
w("faceshapes.bin","h",o+[0]*(len(o)&1))
# which cells to draw
cells=[]
for j in range(NR-1):
    for i in range(NC-1):
        if j==M1: continue
        xm=(cols[i]+cols[i+1])/2
        if j==U and 5.9<abs(xm)<29.8: continue
        x0,x1=int(cols[i]+C),int(cols[i+1]+C); y0=int(min(rows[j](cols[i]),rows[j](cols[i+1]))); y1=int(max(rows[j+1](cols[i]),rows[j+1](cols[i+1])))
        if not any(T[y*128+x] for y in range(max(0,y0),min(160,y1+1)) for x in range(max(0,x0),min(128,x1+1))): continue
        a=j*NC+i; cells.append((a,a+1,a+1+NC,a+NC))
base=NR*NC; ext=[]; TX={-1:(160,24),1:(160,24)}; MO=(160,80)
def add(js,idx,cx,cy,tu,tv,gz):
    k=base+len(ext)
    for j in js:
        for i in idx: ext.append(((j*NC+i)*12,int((tu-cx)*2048),int((tv-cy+130)*2048) if gz!=2 else int((tv-cy+130)*2048),gz if gz!=2 else 2|int((cols[i]+tu)*256)<<16))
    n=len(idx)
    for i in range(n-1): cells.append((k+i,k+i+1,k+n+i+1,k+n+i))
m=NC//2
add((U,L),range(m-5,m),-EX,EY,*TX[-1],1); add((U,L),range(m+1,m+6),EX,EY,*TX[1],1); add((M1,M2),range(m-3,m+4),0,MY,*MO,2)
w("facecells.bin","H",[v*12 for c in cells for v in c]); w("faceext.bin","I",[v&0xffffffff for e in ext for v in e])
w("faceuv.bin","I",[int(max(0,min(127.9,x+C+.5))*256)<<16|int(min(159.9,y)*256) for x,y in P])
open(OUT+"face.inc","w").write(".equ NV,%d\n.equ NCELL,%d\n.equ NEXT,%d\n.equ NS,%d\n"%(base,len(cells),len(ext),len(SH)+5))
# the picture, 256 wide: face on the left, eye and inside of the mouth on the right
t=[bytearray(256) for _ in range(160)]
for y in range(160): t[y][:128]=T[y*128:y*128+128]
for x in range(128):           # skin over the painted eyes, the real ones lie underneath; the lashes above stay
    u=x+.5-C
    if 5<abs(u)<30.5:
        k=max(-29.6,min(29.6,u)) if abs(u)>6 else math.copysign(6,u); a,b=int(urow(k)+.2),int(lrow(k)+1.6)
        for y in range(a,b): t[y][x]=T[(b+1)*128+x] if y>a else T[(a-1)*128+x]
for y in range(48):
    for x in range(64):
        u,v=x-32+.5,y-24+.5; g=math.hypot(u,v); v+=1; e=1.02-.022*abs(u)-.07*max(0,-v-1.5)
        c=131+int(max(0,min(19,e*19)))
        if g<5.7: c=151 if g<2.5 else 151+int(3 if g>4.8 else 8+7*max(0,min(1,(v+4)/7)))
        if math.hypot(u+1.9,v+2.2)<1.3: c=150
        t[y][128+x]=c
for y in range(48,120):
    for x in range(64):
        u,v=x-32+.5,y-80+.5; c=241
        if -7<v<2.0-abs(u)*.03 and abs(u)<14: c=131+int(max(0,min(19,15-abs(u)*.55-(4 if abs((u+20)%4.4-2.2)>1.75 else 0)-max(0,-v)*.6)))
        elif 7.5-bump(u,13)*3.0<v: c=101+int(max(0,min(18,13-abs(u)*.7)))
        if abs(u)>15: c=int(107-(abs(u)-15)*1.5)
        t[y][128+x]=c
raw("facetex.bin",b"".join(t))
pl=[(0,0,0)]*256
for b,n,p,q in ((1,100,(74,28,28),(255,218,188)),(101,30,(104,34,40),(238,142,132)),(131,20,(90,84,100),(255,255,255)),(151,20,(14,12,18),(96,172,190)),(171,50,(22,10,10),(206,124,66)),(221,20,(20,30,70),(110,150,230))):
    for i in range(n): pl[b+i]=mix(p,q,i/(n-1))
for i in range(241,256): pl[i]=(40,8,14)
pal("facepal.bin",pl); grad("facegrad.bin",[(0,(16,40,62)),(.6,(44,110,122)),(1,(140,190,170))],pl[1:4])
# springs: stiffness, damping (of 256) ; feelings: frame, then where every spring wants to be
N=list(SH)+["yaw","pitch","roll","gx","gy"]
K=dict(jaw=(20,70),smile=(9,44),sad=(9,44),pucker=(14,60),lidl=(70,140),lidr=(70,140),browup=(13,52),furrow=(13,52),lipup=(12,52),sadbrow=(9,44),yaw=(5,34),pitch=(6,36),roll=(5,34),gx=(80,150),gy=(80,150))
w("facespring.bin","H",[v for n in N for v in K[n]])
F=[(0,{}),(40,dict(gx=-3,yaw=0)),(60,dict(gx=-2.4,yaw=-52)),(100,dict(gx=3,yaw=-40)),(112,dict(gx=2,yaw=50,roll=-6)),
 (150,dict(gx=0,yaw=8,smile=256,lipup=40)),(192,dict(smile=300,lipup=250,jaw=90,pitch=-12,roll=14,lidl=70,lidr=70)),
 (240,dict(browup=270,lidl=-90,lidr=-90,jaw=250,pucker=90,pitch=-8)),(288,dict(furrow=270,sad=170,lidl=70,lidr=70,pitch=16,yaw=-14)),
 (318,dict(furrow=290,sad=60,lipup=250,jaw=60,lidl=60,lidr=60,pitch=20,yaw=16)),(350,dict(sadbrow=260,sad=280,lidl=80,lidr=80,pitch=22,roll=-14,gy=2.5)),
 (400,dict(sadbrow=200,sad=120,gy=-2,gx=1,pitch=4)),(432,dict(smile=200,browup=120,yaw=-26,gx=1.5)),(456,dict(smile=280,lidr=256,browup=60,yaw=-30,roll=16,lipup=120,jaw=40)),
 (482,dict(smile=240,yaw=-10,roll=4)),(496,dict(pucker=280,yaw=0,jaw=50,browup=100)),(522,dict(smile=300,lipup=230,jaw=110,pitch=-8))]
blinks=[48,104,146,236,284,346,396,430,494]; ks=[]
for f,d in F: ks.append((f,d))
for b in blinks:
    d=[q for f,q in F if f<=b][-1]; e=[q for f,q in F if f<=b+5][-1]; ks=[k for k in ks if not b<=k[0]<b+5]+[(b,dict(d,lidl=270,lidr=270)),(b+5,e)]
ks.sort(key=lambda k:k[0]); v=[]
for f,d in ks: v+=[f]+[int(round(d.get(n,0)*(256 if n in("gx","gy") else 8 if n in("yaw","pitch","roll") else 1))) for n in N]
w("facefeel.bin","h",v+[9999]+[0]*len(N))
