from lib import *
w("sin.bin","h",[round(16384*math.sin(i*math.pi/512)) for i in range(1280)])
w("recip.bin","I",[65536]+[65536//n for n in range(1,4096)])
t=[]
for c in range(32,96):
    ch=chr(c); ch=ch if ch in FONT else " "
    t+=[1+y//4 if lit(ch,x-1,y) else 3 if lit(ch,x-2,y-1) or lit(ch,x-2,y) or lit(ch,x-1,y-1) else 0 for y in range(8) for x in range(8)]
raw("font.bin",pack4(t))
pal("fontpal.bin",[(0,0,0),(255,255,255),(255,214,130),(16,12,34)],16)
