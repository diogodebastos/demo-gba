from lib import *
W,H=17,13; REST=2560
w("stretch.bin","h",[max(-6000,round(2048*(1-REST/math.sqrt((i+.5)*16384)))) for i in range(1600)])
w("pushout.bin","H",[min(65535,round(256*34/math.sqrt(i+.5))) for i in range(34*34+1)])
q=[]
for j in range(H-1):
    for i in range(W-1): a=lambda i,j:(j*W+i)*12; q+=[a(i,j),a(i+1,j),a(i+1,j+1),a(i,j+1)]
w("clothquads.bin","H",q)
# rows = light, columns = place across the cloth
band=lambda x:2 if x%16 in(0,1) else 1 if x%16 in(7,8,9,10) else 0
raw("silk.bin",[1+band(x)*64+y for y in range(64) for x in range(64)])
P=[(0,0,0)]
for a,b,c,d in (((30,0,24),(168,10,44),(250,70,70),(255,226,206)),((40,14,20),(196,96,30),(255,196,84),(255,252,220)),((40,30,50),(170,140,150),(250,240,224),(255,255,255))):
    P+=[ramp([(0,a),(.42,b),(.72,c),(1,d)],i/63) for i in range(64)]
pal("silkpal.bin",P); grad("clothgrad.bin",[(0,(8,26,40)),(.55,(18,74,92)),(1,(120,170,150))],P[1:4])
b=[]
for y in range(64):
    r=[]
    for x in range(64):
        u,v=(x-31.5)/31,(y-31.5)/31; q2=u*u+v*v
        if q2>=1: r.append(0); continue
        z=math.sqrt(1-q2); l=max(0,-.45*u-.6*v+.66*z); s=max(0,2*l*z-.66)**22; r.append(1+min(62,int((.1+.72*l)*56+s*40)))
    b.append(r)
raw("clothball.bin",tiles8(b,64,64)); pal("clothballpal.bin",[(0,0,0)]+[ramp([(0,(10,14,40)),(.6,(70,120,220)),(.85,(170,214,255)),(1,(255,255,255))],i/62) for i in range(63)],224)
