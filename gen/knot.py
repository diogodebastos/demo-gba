# a (2,3) knot as a tube of 52 x 6 corners, and the room it mirrors
from lib import *
NS,NT=52,6
def c(t): r=2+math.cos(3*t); return (r*math.cos(2*t),r*math.sin(2*t),1.55*math.sin(3*t))
sub=lambda a,b:tuple(x-y for x,y in zip(a,b)); dot=lambda a,b:sum(x*y for x,y in zip(a,b))
cross=lambda a,b:(a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0])
def nm(a): l=math.sqrt(dot(a,a)); return tuple(x/l for x in a)
v=[]; TUBE=.62; K=2040/(3+TUBE)
for i in range(NS):
    t=i*2*math.pi/NS; p=c(t); T=nm(sub(c(t+.01),c(t-.01))); N=nm(cross(T,nm(sub(p,(0,0,0))) if 1 else 0)); B=cross(T,N)
    for j in range(NT):
        a=j*2*math.pi/NT; n=tuple(N[k]*math.cos(a)+B[k]*math.sin(a) for k in range(3))
        v+=[round((p[k]+TUBE*n[k])*K) for k in range(3)]+[round(n[k]*1838) for k in range(3)]
w("knotpts.bin","h",v)
q=[]
for i in range(NS):
    for j in range(NT):
        a=lambda i,j:((i%NS)*NT+j%NT)*12; q+=[a(i,j),a(i,j+1),a(i+1,j+1),a(i+1,j)]
w("knotquads.bin","H",q)
w("persp.bin","I",[round(65536*70/2048*5200/(5200+(i*16-2048))) for i in range(256)])
RP=[(0,(255,255,255)),(.10,(196,226,255)),(.40,(58,104,208)),(.49,(222,240,255)),(.515,(255,250,235)),(.53,(38,16,30)),(.64,(120,42,34)),(.82,(242,142,58)),(1,(255,226,150))]
img=[]
for y in range(64):
    for x in range(64):
        f=(y+3*math.sin(x*.16+.6)+1.2*math.sin(x*.41))/63; i=1+max(0,min(239,round(f*239)))
        for sx,sy,r in ((20,13,6.5),(47,20,3.2)):
            d=math.hypot(x-sx,y-sy)
            if d<r: i=241+min(14,int((1-d/r)*22))
        img.append(i)
raw("chrome.bin",img); P=[(0,0,0)]+[ramp(RP,i/239) for i in range(240)]+[mix((150,190,255),(255,255,255),.3+i/14) for i in range(15)]
pal("chromepal.bin",P); grad("knotgrad.bin",[(0,(10,8,30)),(.5,(44,24,84)),(.8,(120,44,96)),(1,(214,96,84))],P[1:4])
