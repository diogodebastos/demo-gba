# the man's constants (same as motion/man.h), his parts as sprites, and the land he runs through
from lib import *
import random,re
random.seed(4); here=os.path.join(OUT,"..",""); H=open(here+"motion/man.h").read()
arr=lambda n:[int(eval(v)) for v in re.search(r"\b%s\[N\w\]=\{([^}]*)\}"%n,H).group(1).split(",")]
LEN,IM,JLA,JLB,STR,SA,SB,X,Y=[arr(n) for n in "LEN IM JLA JLB STR SA SB X Y".split()]
JT=[[int(v) for v in g.split(",")] for g in re.findall(r"\{(\d+,\d+,\d+,\d+)\}",re.search(r"JT\[NJ\]=(.*);",H).group(1))]
K=open(here+"motion/man.txt").read().split(); T=open(here+"motion/throws.txt").read().split()
o="mannum: .word "+",".join(K)+"\nthrows: .word "+",".join(T)+"\nlightness: .word "+",".join(map(str,IM))+"\njoints:\n"
for (a,b,c,d),la,lb,s in zip(JT,JLA,JLB,STR): o+=" .word %d,%d,%d,%d,%d\n"%(a*16|b*16<<8|c*16<<16|d*16<<24,65536//la,65536//lb,65536//(la*lb),s*64)
o+="sticks:\n"
for a,b,l in zip(SA,SB,LEN): o+=" .word %d,%d,%d,%d\n"%(a*16|b*16<<16,l*l*4096,32768//(l*l),IM[a]*256//(IM[a]+IM[b]))
o+="ballshare:\n"
for b in range(3): o+=" .word "+",".join(str(IM[a]*256//(IM[a]+IM[13+b])) for a in range(13))+",0,0,0\n"
G=136<<12; px=[(x+60)<<12 for x in X]; py=[G+((y+4)<<12) for y in Y]
o+="manstart:\n"+"".join(" .word %d,%d,%d,%d\n"%(x,y,x-3072,y) for x,y in zip(px,py))+"".join(" .word %d,%d,%d,%d\n"%((-(1000+i*40)*4096,G)*2) for i in (13,14,15))
HEAD,NECK,HIP,KL,AL,TL,KR,AR,TR,EL,HL,ER,HR=range(13); TILE=dict(thigh=0,shin=16,foot=32,upper=48,fore=64,head=80,trunk=96)
o+="limbs:\n"
for a,b,k,far in ((ER,HR,"fore",0),(NECK,ER,"upper",0),(AR,TR,"foot",0),(KR,AR,"shin",0),(HIP,KR,"thigh",0),(NECK,HEAD,"head",0),(NECK,HIP,"trunk",0),(AL,TL,"foot",1),(KL,AL,"shin",1),(HIP,KL,"thigh",1),(EL,HL,"fore",1),(NECK,EL,"upper",1)):
    l=[L for p,q,L in zip(SA,SB,LEN) if {p,q}=={a,b}][0]; bank={"thigh":0,"shin":1,"foot":2,"upper":3,"fore":1,"head":4,"trunk":3}[k]
    o+=" .word %d,%d,%d\n"%(a*16|b*16<<8|(1<<16 if k=="trunk" else 0),65536//l,TILE[k]|(bank+(8 if 0 else 0)+(9 if far else 0))<<12 if bank<4 else TILE[k]|bank<<12)
open(OUT+"man.inc","w").write(o)
def part(w_,h,L,ra,rb,f):     # a limb from -L/2 to L/2, thickness ra to rb; f(along 0-1, across -1..1, light) -> colour
    r=[]
    for y in range(h):
        q=[]
        for x in range(w_):
            u=x-(w_-1)/2; v=y-(h-1)/2; t=max(0,min(1,(u+L/2)/L)); rr=ra+(rb-ra)*t; d=math.hypot(u-(t*L-L/2),v)/rr
            q.append(0 if d>1.0 else f(t,v/rr,math.sqrt(max(0,1-d*d)),u,v))
        r.append(q)
    return pack4(tiles8(r,w_,h))
sh=lambda b,n:lambda t,v,l,u,w:b+min(n-1,int(l*n*.999))
sock=lambda t,v,l,u,w:(8 if t>.8 else 1)+min(6,int(l*6.99))
shorts=lambda t,v,l,u,w:(1 if t<.62 else 8)+min(6,int(l*6.99))
shirt=lambda t,v,l,u,w:(1 if t<.55 else 8)+min(6,int(l*6.99))
def headf(t,v,l,u,w):         # u: up, w: the way he looks
    if u>3.2 or w<-3.2 and u>-3: return 1+min(4,int(l*5))
    if 2.5<w<5 and .5<u<2.3: return 15
    return 7+min(7,int(l*8))
def head():
    r=[]
    for y in range(32):
        q=[]
        for x in range(32):
            u=x-15.5; w=y-15.5; a=u-3.5; d=math.hypot(a/8.6,w/7.4); nose=math.hypot((a+.8)/2.2,(w-7)/2.0); neck=abs(w+.5)<3.2 and -9<u<0
            if d<1: q.append(headf(0,0,math.sqrt(1-d*d),a,w))
            elif nose<1: q.append(12)
            elif neck: q.append(8+int(2*(1-abs(w+.5)/3.2)))
            else: q.append(0)
        r.append(q)
    return pack4(tiles8(r,32,32))
def ball(r):
    q=[[0 if math.hypot(x-15.5,y-15.5)>r else 1+min(13,int(14*(max(0,(-.5*(x-15.5)-.6*(y-15.5))/r*.8+.62*math.sqrt(max(0,1-((x-15.5)**2+(y-15.5)**2)/r/r)))))) for x in range(32)] for y in range(32)]
    return pack4(tiles8(q,32,32))
raw("manparts.bin",part(32,32,20,6.2,4.8,shorts)+part(32,32,20,4.8,3.1,sock)+part(32,32,9,3.3,2.7,sh(1,14))+part(32,32,14,4.6,3.7,shirt)+part(32,32,13,3.6,2.8,sh(1,7))+head()+part(64,32,25,8.6,7.2,sh(1,7))+ball(7.8)+ball(7.8)[:0]+bytes(512))
def bank(a,b,k=1): f=lambda s,n,i:mix((0,0,0),ramp([(0,mix(s,(20,0,30),.62)),(.6,s),(1,mix(s,(255,255,255),.35))],i/(n-1)),k); return [(0,0,0)]+[f(a,7,i) for i in range(7)]+[f(b,7,i) for i in range(7)]+[(20,16,24)]
SKIN=(214,148,108); SH=(30,44,120); WH=(236,236,240); RED=(226,58,44); HAIRC=(70,40,24)
near=[bank(SH,SKIN),bank(SKIN,WH),[(0,0,0)]+[ramp([(0,(70,60,40)),(1,(255,240,120))],i/13) for i in range(14)]+[(0,0,0)],bank(RED,SKIN)]
hd=[(0,0,0)]+[ramp([(0,(24,12,10)),(1,(128,78,44))],i/4) for i in range(5)]+[(0,0,0)]+[ramp([(0,mix(SKIN,(20,0,30),.6)),(1,mix(SKIN,(255,255,255),.3))],i/7) for i in range(8)]+[(20,16,24)]
rb=[(0,0,0)]+[ramp([(0,(70,30,0)),(.6,(255,150,20)),(1,(255,250,200))],i/13) for i in range(14)]+[(0,0,0)]; ib=[(0,0,0)]+[ramp([(0,(10,12,24)),(.6,(90,100,130)),(1,(240,246,255))],i/13) for i in range(14)]+[(0,0,0)]
far=[[mix(c,(20,14,40),.42) for c in b] for b in near]
B=near+[hd,near[0],near[0],rb,ib]+far+[[(0,0,0)]*16]*2; pal("manpal.bin",[c for b in B[:15] for c in b],240)
# hills: 256 x 64, repeats
def hump(x,s): return sum(math.sin((x*k/256+p)*2*math.pi)*a for k,p,a in s)
F=[(1,.1,9),(3,.4,5),(7,.7,2.2)]; N_=[(2,.6,6),(5,.2,4),(11,.5,1.6)]; img=[[0]*256 for _ in range(64)]
tree=[random.random() for _ in range(256)]
for x in range(256):
    a=22-hump(x,F); b=42-hump(x,N_); t=b-2-6*abs(math.sin(x*.39+3*math.sin(x*2*math.pi/256*3)))*(.5+.5*tree[x//4])
    for y in range(64):
        if y>=t: img[y][x]=48+min(31,int((y-t)*1.1+3*((x*7+y*5)%5)/4))
        elif y>=a: img[y][x]=16+min(31,int((y-a)*.9+((x+y)%2)))
raw("hills.bin",tiles8(img,256,64))
P=[(0,0,0)]*16+[ramp([(0,(150,130,186)),(1,(206,160,176))],i/31) for i in range(32)]+[ramp([(0,(34,58,74)),(.4,(52,96,82)),(1,(120,140,96))],i/31) for i in range(32)]
pal("hillpal.bin",P); v=[]; FARC=(206,170,150)
for y in range(161):
    y=min(y,159); s=ramp([(0,(70,130,206)),(.5,(170,196,220)),(.65,(252,214,186)),(1,(252,214,186))],y/159); k=max(0,min(1,1-(y-104)/22)) if y>=104 else 1; d=(0,2,1,3)[y&3]*2-3
    v+=[rgb([c+d for c in s]),rgb([c+d for c in mix((206,96,66),FARC,k)]),rgb([c+d for c in mix((184,78,56),FARC,k)]),0]
w("mangrad.bin","H",v)
