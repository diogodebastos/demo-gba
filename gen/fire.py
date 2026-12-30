from lib import *
P=[(0,0,0)]+[ramp([(0,(6,2,8)),(.14,(60,6,14)),(.32,(170,28,8)),(.52,(246,104,14)),(.72,(255,196,58)),(.9,(255,246,170)),(1,(255,255,240))],i/254) for i in range(255)]
pal("firepal.bin",P)
b=[]
for y in range(64):          # 7 rings x 16 directions; their colours are made live
    r=[]
    for x in range(64):
        u,v=(x-31.5)/25.5,(y-31.5)/25.5; q=math.hypot(u,v)
        r.append(0 if q>1 else 1+min(6,int(q**1.5*7))*16+int(math.atan2(u,-v)/(2*math.pi)*16+16.5+((x+y)%2-.5)*.5)%16)
    b.append(r)
raw("fireball.bin",tiles8(b,64,64))
