from lib import *
import random
random.seed(2)
w("discpush.bin","H",[min(65535,max(0,round(2048*(4096/math.sqrt((i+.5)*16384)-1)))) for i in range(1025)])
w("rodpull.bin","h",[max(-8000,round(2048*(1-4096/math.sqrt((i+.5)*32768)))) for i in range(2049)])
w("ballpush.bin","H",[min(65535,round(256*24*256/math.sqrt((i+.5)*32768))) for i in range(1153)])
t=[]
for y in range(64):          # two bricks, one above the other: rows 0-31 and 32-63
    for x in range(64):
        k=y//32; v=y%32; e=x<3 or x>60 or v<3 or v>28; hole=v in range(12,20) and any(abs(x-c)<5 for c in (16,32,48))
        s=.62+.16*random.random()+(.16 if x<3 or v<3 else -.22 if e else 0)-(.34 if hole else 0)-.10*v/32
        t.append(1+k*32+max(0,min(31,int(s*31))))
for y in range(64): t+=[65+y]*64
raw("brick.bin",t)
P=[(0,0,0)]+[ramp([(0,(50,14,14)),(.6,(196,78,46)),(1,(255,170,120))],i/31) for i in range(32)]+[ramp([(0,(56,30,14)),(.6,(214,140,70)),(1,(255,222,160))],i/31) for i in range(32)]+[ramp([(0,(26,8,20)),(.5,(120,44,36)),(1,(250,164,110))],i/63) for i in range(64)]
pal("brickpal.bin",P); g=[(0,(24,52,96)),(.5,(96,150,180)),(.845,(196,214,200)),(.85,(110,96,84)),(1,(52,40,44))]; grad("wallgrad.bin",g,P[1:4])
def ball(n,r):
    o=[]
    for y in range(n):
        q=[]
        for x in range(n):
            u,v=(x-(n-1)/2)/r,(y-(n-1)/2)/r; d=u*u+v*v
            if d>=1: q.append(0); continue
            z=math.sqrt(1-d); l=max(0,-.45*u-.6*v+.66*z); s=max(0,2*l*z-.66)**20; q.append(1+min(62,int((.06+.5*l)*50+s*40)))
        o.append(q)
    return tiles8(o,n,n)
raw("ironball.bin",ball(32,15.6)+ball(8,3.2))
