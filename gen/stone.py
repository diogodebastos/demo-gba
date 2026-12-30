from lib import *
P=[(0,0,0)]*4+[ramp([(0,(24,20,40)),(.45,(110,92,96)),(.8,(206,184,156)),(1,(255,244,210))],i/59) for i in range(60)]+[ramp([(0,(18,30,34)),(.5,(88,104,60)),(1,(222,226,140))],i/59) for i in range(60)]
pal("stonepal.bin",P); grad("stonegrad.bin",[(0,(26,60,110)),(.5,(120,160,190)),(.8,(250,214,170)),(.805,(70,96,60)),(1,(28,46,36))],P[1:4])
# lamps and film curve of the marble scene
w("tone.bin","B",[min(31,round(31*(1-math.exp(-1.75*(i/255)**1.12)))) for i in range(512)])
def lamp(b):
    o=[]
    for y in range(32):
        r=[]
        for x in range(32):
            d=math.hypot(x-15.5,y-15.5); q=1.25*math.exp(-d*d/16)+.45*math.exp(-d/5); q+=(((x*5+y*3)%8)/8-.5)*.10; r.append(0 if q<.10 or d>15 else b+min(14,int(q*14)))
        o.append(r)
    return tiles8(o,32,32)
raw("lamps.bin",lamp(1)+lamp(16)); pal("lamppal.bin",[(0,0,0)]+[ramp([(0,(40,16,4)),(.5,(255,150,50)),(1,(255,255,230))],i/14) for i in range(15)]+[ramp([(0,(4,16,46)),(.5,(70,140,255)),(1,(235,250,255))],i/14) for i in range(16)],32)
