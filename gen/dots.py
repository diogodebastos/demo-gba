from lib import *
import random
random.seed(5); N=2048; S=[]
g=random.gauss; u=random.random
def gal():                    # spiral
    for i in range(N):
        if i%5==0: r=abs(g(0,11)); a=u()*6.283; yield r*math.cos(a),g(0,7),r*math.sin(a)
        else: r=12+76*u()**.8; a=r*.062+(i%2)*math.pi+g(0,.17); yield r*math.cos(a),g(0,2.2),r*math.sin(a)
def bat():                    # a battery, of course
    for i in range(N):
        a=u()*6.283; k=i%16
        if k<11: h=-56+104*u(); h=round(h/4)*4 if k<6 else (14 if k<9 else -54); yield 27*math.cos(a),-h,27*math.sin(a)
        elif k<14: r=27*math.sqrt(u()); yield r*math.cos(a),(56 if k==11 else -50),r*math.sin(a)
        else: yield 10*math.cos(a),-50-10*u(),10*math.sin(a)
def knot():
    for i in range(N):
        t=u()*6.283; r=2+math.cos(3*t); a=u()*6.283; q=.42; yield (r+q*math.cos(a))*math.cos(2*t)*25,(r+q*math.cos(a))*math.sin(2*t)*25,(math.sin(3*t)+q*math.sin(a))*25
def word():                   # two lines, or the letters are too small for dots of 2 x 2 pixels
    b=sorted([(x,y) for x,y in textbits("DEMO")]+[(x+3,y+9) for x,y in textbits("GBA")])
    for i in range(N): x,y=b[i%len(b)]; k=i//len(b); yield (x+(k%4+.5)/4-11.5)*7.6,(y+(k//4%4+.5)/4-8)*7.0,(-5,5)[k//8%2]
o=[]
for f in (gal,bat,knot,word):
    p=list(f()); random.shuffle(p)
    for x,y,z in p: o+=[max(-92,min(92,round(c))) for c in (x,y,z)]+[0]
w("shapes.bin","b",o)
v=[]
for i in range(384):
    z=i-192; near=max(0,min(1,.68-z/190)); v.append((4+int(near*59))<<24|round(4096*230/max(60,230+z)))
w("dotpersp.bin","I",v)
P=[(0,0,0)]*4+[ramp([(0,(40,30,110)),(.35,(150,50,160)),(.65,(255,120,90)),(.85,(255,214,120)),(1,(255,255,240))],i/59) for i in range(60)]
pal("dotpal.bin",P); grad("dotgrad.bin",[(0,(4,4,16)),(.6,(16,10,44)),(1,(52,20,70))],P[1:4])
