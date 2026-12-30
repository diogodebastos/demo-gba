from lib import *
w("crest.bin","B",[round(50*((1+math.sin(i*math.pi/128))/2)**1.5) for i in range(256)])
z=24.0; v=[]; K=120
for st,n in ((1,40),(2,32),(4,40)):
    for i in range(n): v.append(int(K/z/8*65536)&~255|min(4,int(max(0,z-60)/200*5.2))*24); z+=st
v.append(0); w("seasteps.bin","I",v)
HAZE=(236,150,120); P=[(0,0,0)]
for tint in range(2):
    for hz in range(5):
        for i in range(24):
            t=i/23; c=ramp([(0,(6,18,46)),(.35,(14,56,92)),(.62,(40,120,140)),(.85,(150,186,186)),(1,(250,240,226))],t)
            if tint: c=mix(c,ramp([(0,(60,24,40)),(.35,(200,92,50)),(.6,(255,184,90)),(1,(255,255,230))],t),.75)
            P.append(mix(c,(255,190,120) if tint else HAZE,(hz/5)**1.2*.8))
pal("seapal.bin",P); grad("seagrad.bin",[(0,(40,38,104)),(.2,(150,74,120)),(.38,(255,164,104)),(1,(236,150,120))],P[1:4])
s=[[0 if math.hypot(x-31.5,y-31.5)>21 else 1+min(30,y//2) for x in range(64)] for y in range(64)]
raw("seasun.bin",tiles8(s,64,64)); pal("seasunpal.bin",[(0,0,0)]+[ramp([(0,(255,250,210)),(1,(255,120,80))],i/30) for i in range(31)],224)
