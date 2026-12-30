# what every pixel of a chrome ball sees: a floor place (looked up live) or a bit of sky (known already)
from lib import *
SKY=[(0,(255,178,96)),(.10,(255,120,96)),(.28,(178,62,128)),(.6,(62,34,120)),(1,(14,12,52))]
FAR=(214,120,108); A=(250,236,206); B=(38,22,92); R=40.0
def norm(v): l=math.sqrt(sum(x*x for x in v)); return tuple(x/l for x in v)
V=norm((0,-.22,1)); SUN=norm((-.55,.62,-.5))
def ray(px,py):               # pixel -> normal, mirrored ray; x right, y up, z away from the eye
    x=(px-31.5)/31.6; y=-(py-31.5)/31.6; q=x*x+y*y
    if q>=1: return None
    z=-math.sqrt(1-q); n=(x,y*math.cos(.2)-z*math.sin(-.2)*-1,z*math.cos(.2)+y*math.sin(-.2)*-1); n=norm(n)
    d=sum(a*b for a,b in zip(V,n)); return n,tuple(v-2*d*a for v,a in zip(V,n)),d
def hit(n,r):
    t=(R+R*n[1])/max(.015,-r[1]); return R*n[0]+r[0]*t,R*n[2]+r[2]*t
M=[[0]*64 for _ in range(64)]; S=[[0]*64 for _ in range(64)]
for py in range(64):
    for px in range(64):
        g=ray(px,py)
        if not g: continue
        n,r,d=g; spec=max(0,sum(a*b for a,b in zip(r,SUN)))
        if r[1]>-.015:
            e=max(0,r[1]); i=1+round(math.sqrt(e)*99)
            if spec>.93: i=101+min(26,int((spec-.93)/.07*40))
            S[py][px]=i; continue
        u,v=hit(n,r); g2=ray(px+.7,py) or ray(px-.7,py); g3=ray(px,py+.7) or ray(px,py-.7); fp=0
        for q in (g2,g3):
            if q and q[1][1]<-.015: a,b=hit(q[0],q[1]); fp=max(fp,abs(a-u)/.7,abs(b-v)/.7)
            else: fp=99
        fade=min(3,max(0,int((fp/64-.18)*7)))                       # squares too small to see melt together
        light=1-.45*max(0,(1-abs(d))-.55)/.45
        dist=math.hypot(u,v)
        if dist<R*1.15: light*=.35+.65*(dist/(R*1.15))**2          # its own shadow
        S[py][px]=0x80|fade<<3|min(7,int(light*7.99))
        cl=lambda q:max(-32000,min(32000,round(q*2)))
        M[py][px]=((cl(u)<<16)-cl(v))&0xffffffff
w("mirror.bin","I",tiles8(M,64,64)); raw("mirrorshade.bin",tiles8(S,64,64))
P=[(0,0,0)]+[ramp(SKY,(i/99)**2) for i in range(100)]+[mix(ramp(SKY,.5),(255,255,255),.25+i/26) for i in range(27)]
for c in (A,B):
    for f in range(4):
        for s in range(8): P.append(tuple(x*(.12+.88*s/7) for x in mix(c,FAR,f/3)))
P+=[(0,0,0)]*(208-len(P)); P+=[(0,0,0)]*16
P+=[(0,0,0),(20,8,40)]+[ramp([(0,(255,250,220)),(.45,(255,196,90)),(.5,(150,40,90)),(1,(255,130,110))],i/13) for i in range(14)]
pal("ballpal.bin",P[:240],240)
sh=[[1 if math.hypot((x-31.5)/31,(y-15.5)/11)<1 else 0 for x in range(64)] for y in range(32)]
raw("shadow.bin",pack4(tiles8(sh,64,32)))
# title: 192 x 32, letters 4 wide x 4, bevelled by a colour per line
bits=textbits("DEMO GBA"); T=[[0]*192 for _ in range(32)]; X0=(192-47*4)//2
on=lambda x,y:((x-X0)//4,(y-1)//4) in bits and x>=X0 and y>=1
for y in range(32):
    for x in range(192):
        if on(x,y): T[y][x]=2+min(13,y*14//29)
        elif any(on(x-a,y-b) for a in range(-1,3) for b in range(-1,3)): T[y][x]=1
raw("title.bin",b"".join(pack4(tiles8([r[k*64:k*64+64] for r in T],64,32)) for k in range(3)))
# sky above line 56, floor colours sinking into the haze below
v=[]
for y in range(161):
    y=min(y,159); s=ramp(SKY,max(0,(56-y)/56)); k=max(0,min(1,1-(y-56)/34))**1.5 if y>=56 else 1; d=(0,2,1,3)[y&3]*2-3
    v+=[rgb([x+d for x in s]),rgb([x+d for x in mix(A,FAR,k)]),rgb([x+d for x in mix(B,FAR,k)]),0]
w("ballgrad.bin","H",v)
