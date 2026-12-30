from lib import *
S=46; C=22.5
ins=lambda i,j: math.hypot(i-C,j-C)<=22.2 and 0<i<S-1 and 0<j<S-1
raw("winedisc.bin",[int(ins(i,j)) for j in range(S) for i in range(S)]+[0]*4)
v=[]
for x in range(44):
    r=[j for j in range(S) if ins(x+1,j)]; v+=[max(r),min(r)]
raw("winerim.bin",v)
def rad(y):                   # inside of the bowl
    if y<28 or y>118: return -1
    if y>=72: return 44*math.sqrt(max(0,1-((y-72)/46.5)**2))
    return 44-7*((72-y)/44)**1.7
E_=[[0]*240 for _ in range(160)]; F=[[0]*240 for _ in range(160)]
def put(x,y,t):               # glass: 1-60, brightness
    if 0<=x<240 and 0<=y<160: i=1+max(0,min(59,int(t*59+((x+y)&1)*.5))); E_[y][x]=i; F[y][x]=i
for y in range(160):
    for x in range(240):
        d=abs(x-119.5); r=rad(y)
        if r>0:
            if r-.4<=d<=r+2.2: put(x,y,.35+.5*(x<120)*(1-abs(y-60)/70)+.12)
            elif d<r:
                u=(x-119.5)/r; hl=math.exp(-((u+.72)/.045)**2)*(1 if 36<y<100 else 0)+.55*math.exp(-((u-.80)/.03)**2)*(1 if 44<y<92 else 0)
                if hl>.35: put(x,y,.45+.5*hl)
                if y>=40:
                    z=math.sqrt(max(0,1-u*u)); q=.16+.34*z*(1-(y-50)/90)+.30*math.exp(-((u-.45)/.25)**2)*max(0,(y-70)/48)+(.55*hl if hl>.15 else 0)
                    F[y][x]=100+max(0,min(63,int(q*63+((x+y)&1)*.5)))
        elif 118<y<=137 and d<=2.6+max(0,(124-y))*.7+max(0,(y-133))*1.6: put(x,y,.35+.55*math.exp(-((x-118)/1.3)**2))
        if y>=134:
            e=((x-119.5)/30)**2+((y-140)/5.5)**2
            if e<=1: put(x,y,.22+.55*(e>.80)*(y>139)+.25*math.exp(-((x-104)/7)**2))
for x in range(240):          # rim, an ellipse
    for y in range(18,42):
        e=((x-119.5)/38.6)**2+((y-29)/7.5)**2
        if .86<e<1.07 : put(x,y,.55+.4*math.exp(-((x-96)/9)**2)-(.2 if y<29 else 0))
raw("glass.bin",[c for r in E_ for c in r]); raw("glassfull.bin",[c for r in F for c in r])
P=[(0,0,0)]*256
for i in range(60): P[1+i]=ramp([(0,(60,56,84)),(.5,(150,160,190)),(1,(255,255,255))],i/59)
for i in range(64): P[100+i]=ramp([(0,(18,0,10)),(.4,(96,4,26)),(.75,(190,24,40)),(1,(255,170,150))],i/63)
for i in range(64): P[176+i]=ramp([(0,(48,0,16)),(.3,(120,8,34)),(.6,(196,40,56)),(.82,(255,140,120)),(1,(255,244,230))],i/63)
pal("winepal.bin",P); grad("winegrad.bin",[(0,(34,26,48)),(.6,(92,60,72)),(.86,(164,104,84)),(.87,(92,52,40)),(1,(44,24,26))],P[1:4])
