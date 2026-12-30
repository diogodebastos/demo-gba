# instruments and the tune: bars of 16 rows, 6 frames a row
from lib import *
import random
random.seed(1); SR=16777216/924; CYC=64
def loop(cycles,parts):       # parts: (cycles in the loop, loudness, [harmonics])
    n=cycles*CYC; tb=[math.sin(2*math.pi*i/n) for i in range(n)]; s=[0]*n
    for k,g,hs in parts:
        for h,a in hs:
            m=k*h%n; j=(k*37)%n
            for i in range(n): s[i]+=g*a*tb[j]; j=(j+m)%n
    p=max(map(abs,s)); return [v/p for v in s]
saw=lambda n,c=1:[(h,1/h*math.exp(-h*c/n)) for h in range(1,n+1)]
sqr=lambda n:[(h,1/h) for h in range(1,n+1,2)]
u8=lambda s:bytes(max(0,min(255,int(128+v*126))) for v in s)
lead=loop(128,[(128,1,saw(8)),(129,.9,saw(8))]); pluck=loop(8,[(8,1,sqr(9)),(16,.3,sqr(3))]); bass=loop(64,[(64,1,saw(14)),(65,.5,saw(9))])
h=[(1,1),(2,.5),(3,.3),(4,.15)]
minor=loop(64,[(64,1,h),(65,.5,h),(76,.9,h),(96,.8,h),(97,.4,h),(128,.4,h)]); major=loop(64,[(64,1,h),(65,.5,h),(81,.9,h),(96,.8,h),(97,.4,h),(128,.4,h)])
def shot(sec,f): return [f(i/SR) for i in range(int(sec*SR))]+[0]*24
ph=lambda t:2*math.pi*(46*t+150*(1-math.exp(-t*30))/30)
kick=shot(.3,lambda t:math.sin(ph(t))*math.exp(-t*9)*min(1,(.3-t)*30)+.25*(random.random()*2-1)*math.exp(-t*300))
kick=[max(-1,min(1,v*1.3)) for v in kick]
snare=shot(.22,lambda t:.62*(random.random()*2-1)*math.exp(-t*17)+.5*math.sin(2*math.pi*185*t)*math.exp(-t*26))
def noise(sec,k):
    r=[random.random()*2-1 for _ in range(int(sec*SR)+1)]; return [(r[i+1]-r[i])*.5*math.exp(-i/SR*k) for i in range(len(r)-1)]+[0]*24
hat=noise(.05,80); ohat=noise(.22,16)
# name, samples, loops?, loudness, decay a frame, left, right (loudness adds up to less than 256)
I=[("lead",lead,1,38,250,14,9),("echo",lead,1,20,248,3,16),("pluck",pluck,1,30,222,8,14),("bass",bass,1,50,249,12,12),("minor",minor,1,30,253,16,16),("major",major,1,30,253,16,16),
 ("kick",kick,0,64,256,14,14),("snare",snare,0,58,256,13,15),("hat",hat,0,18,256,8,16),("ohat",ohat,0,18,256,8,16)]
o=".global ins_lead,ins_hat\n"; d=""
for nm,s,lp,vol,dec,l,r in I:
    d_=u8(s); raw("i_%s.bin"%nm,d_); n=len(s)
    o+="ins_%s: .word s_%s,%d,0,%d,%d,%d,%d,%d\n"%(nm,nm,0 if lp else 4096,(n if lp else n-8)<<12,(n if lp else 8)<<12,vol<<8,dec,l|r<<16)
    if nm!="echo": d+='s_%s: .incbin "build/i_%s.bin"\n.align 2\n'%(nm,nm)
o=o.replace("s_echo,","s_lead,"); open(OUT+"ins.inc","w").write(o+d)
w("notes.bin","I",[round(440*2**((m-69)/12)*CYC/SR*4096) for m in range(128)])
NN={n:i for i,n in enumerate("C C# D D# E F F# G G# A A# B".split())}
note=lambda s:0 if s=="." else 12*(int(s[-1])+1)+NN[s[:-1]]
KIT={"a":("x...x...x...x...","..o...o...o...o."),"b":("x...s..xx.x.s...","h.o.h.o.h.o.h.oh"),"c":("x..x..x.s..x..x.","h.hhh.hhh.hhh.hh"),"d":("x.......s.......","h...o...h...o..."),"e":("x...s...x.x.s.ss","h.o.h.o.h.o.hhhh"),"-":("................","................"),"z":("x...............","o...............")}
BS={"8":"r.r.o.r.r.r.o.f.","g":"r..r..o.r..r.f.o","l":"r...............","s":"r.....f.r...o...","-":"................"}
def bar(ch,mel,bs,kit,arp):
    rt=NN[ch.rstrip("m")]; mi=ch.endswith("m"); b=36+rt-(12 if rt>7 else 0); p=48+rt-(12 if rt>7 else 0)
    L=[note(x) for x in mel.split()]; assert len(L)==16,mel
    tones=[0,3 if mi else 4,7,12,(15 if mi else 16),12,7,3 if mi else 4]; R=[]
    for i in range(16):
        B={"r":b,"o":b+12,"f":b+7}.get(BS[bs][i],0); a=0
        if arp==1: a=p+12+tones[i%8]
        elif arp==2 and i%2==0: a=p+24+tones[(i//2*3)%8]
        elif arp==3 and i%4!=3: a=p+12+tones[(i%4)*2]
        R.append([L[i],0,a,B,p if i==0 else 0,0 if mi else 1,{"x":1,"s":2}.get(KIT[kit][0][i],0),{"h":1,"o":2}.get(KIT[kit][1][i],0)])
    return R
E_=". . . . . . . . . . . . . . . ."
S={ # one part a scene, as many bars as main.s gives it frames / 96
"balls":[("Am",E_,"l","-",1),("F",E_,"l","d",1),("Am","A4 . . C5 . . E5 . . . D5 . C5 . B4 .","8","b",1),("F","C5 . . A4 . . F5 . . . E5 . C5 . D5 .","8","b",1),("C","E5 . . G5 . . E5 . . . D5 . C5 . G4 .","8","b",1),("G","D5 . . B4 . . G5 . F#5 . G5 . D5 . B4 .","8","e",1)],
"marble":[("Am","E5 . . . . . . . C5 . . . D5 . . .","s","d",3),("F","C5 . . . . . . . A4 . . . C5 . . .","s","d",3),("Dm","D5 . . . . . F5 . A5 . . . G5 . . .","s","d",3),("E","G#5 . . . . . . . B5 . . . E5 . . .","s","e",3)],
"fire":[("Am","A4 . A4 . C5 . A4 . D5 . A4 . E5 . D5 .","8","a",1),("Am","A4 . A4 . C5 . A4 . G5 . E5 . D5 . C5 .","8","b",1),("F","F4 . F4 . A4 . C5 . F5 . E5 . C5 . A4 .","8","b",1),("G","G4 . G4 . B4 . D5 . G5 . F5 . D5 . B4 .","8","b",1),("Dm","D5 . F5 . A5 . F5 . D6 . C6 . A5 . F5 .","8","b",1),("E","E5 . G#5 . B5 . G#5 . E6 . D6 . B5 . G#5 .","8","e",1)],
"sea":[("Dm","F5 . . . . . . . E5 . . . D5 . . .","l","d",3),("A#","D5 . . . . . F5 . A#5 . . . A5 . . .","l","d",3),("F","C6 . . . . . . . A5 . . . F5 . . .","s","d",3),("C","G5 . . . . . E5 . G5 . . . C6 . . .","s","e",3)],
"land":[("Dm","A5 . . . F5 . . . D5 . . E5 . . F5 .","g","c",2),("A#","F5 . . . D5 . . . A#4 . . C5 . . D5 .","g","c",2),("F","A5 . . . C6 . . . A5 . . G5 . . F5 .","g","c",2),("C","G5 . . . E5 . . . C5 . D5 . E5 . G5 .","g","c",2),("Dm","A5 . . . D6 . . . C6 . . A5 . . F5 .","g","c",2),("A","E5 . . . C#5 . . . A5 . G5 . E5 . C#5 .","g","e",2)],
"wine":[("F","A5 . . G5 . . F5 . . . . . C5 . D5 .","s","d",2),("Dm","F5 . . E5 . . D5 . . . . . A4 . C5 .","s","d",2),("Gm","A#5 . . A5 . . G5 . . . . . D5 . F5 .","s","c",2),("C","E5 . . F5 . . G5 . . . A#5 . . . G5 .","s","c",2),("F","C6 . . A5 . . F5 . . . G5 . A5 . C6 .","g","c",2),("E","B5 . . . G#5 . . . E5 . . . G#5 . B5 .","g","e",2)],
"water":[("F","C6 . . . . . . . A5 . . . G5 . . .","s","d",3),("G","B5 . . . . . . . G5 . . . D5 . . .","s","d",3),("F","A5 . . C6 . . F6 . . . E6 . C6 . A5 .","s","d",3),("G","D6 . . B5 . . G5 . A5 . B5 . D6 . G6 .","s","e",3)],
"face":[("C","E5 . E5 . G5 . . . C6 . . . G5 . . .","g","b",3),("Am","E5 . E5 . A5 . . . C6 . . . A5 . . .","g","b",3),("F","F5 . F5 . A5 . . . C6 . D6 . C6 . A5 .","g","b",3),("Dm","D6 . . . C6 . . . A5 . . . F5 . . .","g","d",3),("Am","C6 . . . . . B5 . A5 . . . E5 . . .","s","d",3),("G","B5 . B5 . D6 . . . G6 . . . D6 . B5 .","g","e",3)],
"cloth":[("Am","E6 . . . . . C6 . . . . . A5 . B5 .","s","a",3),("Em","G5 . . . . . B5 . . . . . E5 . G5 .","s","a",3),("F","A5 . . . . . C6 . . . . . F6 . E6 .","s","a",3),("C","E6 . . . . . D6 . C6 . . . G5 . . .","s","a",3),("Dm","F5 . . A5 . . D6 . . . C6 . A5 . F5 .","g","c",3),("E","E5 . . G#5 . . B5 . E6 . D6 . B5 . G#5 .","g","e",3)],
"wall":[("Am","A4 . . . . . . . E5 . . . . . . .","8","a",0),("F","A4 . . . . . . . F5 . . . E5 . . .","8","a",1),("Dm","D5 . . F5 . . A5 . . . G5 . F5 . E5 .","8","b",1),("Am","C5 . . E5 . . A5 . . . G5 . E5 . C5 .","8","b",1),("A#","D5 . . F5 . . A#5 . . . A5 . F5 . D5 .","8","b",1),("E","E5 . . G#5 . . B5 . . . D6 . B5 . G#5 .","8","e",1)],
"knot":[("Am","A5 . E5 . A5 . C6 . B5 . G5 . E5 . G5 .","8","b",1),("Am","A5 . E5 . A5 . E6 . D6 . C6 . B5 . G5 .","8","b",1),("F","F5 . C5 . F5 . A5 . C6 . A5 . F5 . A5 .","8","b",1),("G","G5 . D5 . G5 . B5 . D6 . B5 . G5 . B5 .","8","b",1)],
"hair":[("F","A5 . . . C6 . . . E6 . . . . . D6 .","g","c",2),("G","D6 . . . B5 . . . G5 . . . . . A5 .","g","c",2),("Em","B5 . . . D6 . . . G6 . . . . . F#6 .","g","c",2),("Am","E6 . . . C6 . . . A5 . . . B5 . C6 .","g","c",2),("Dm","D6 . . F6 . . A6 . . . G6 . F6 . D6 .","8","b",2),("G","B5 . . D6 . . G6 . . . F6 . D6 . G6 .","8","e",2)],
"stone":[("Am",E_,"l","-",3),("Am","E5 . . . . . . . . . . . D5 . C5 .","l","z",3),("F","A4 . . . . . . . . . . . C5 . D5 .","l","d",3),("E","E5 . . . . . . . . . G#4 . B4 . E5 .","l","e",3)],
"man":[("C","G5 . E5 . G5 . C6 . B5 . G5 . E5 . D5 .","8","b",1),("G","D5 . G5 . B5 . D6 . C6 . B5 . G5 . D5 .","8","b",1),("Am","E5 . A5 . C6 . E6 . D6 . C6 . A5 . E5 .","8","b",1),("F","F5 . A5 . C6 . F6 . E6 . C6 . A5 . F5 .","8","e",1),("Dm","A5 . F5 . D5 . . . . . . . . . . .","l","z",0),("G",". . . . D5 . . . . . B4 . . . . .","l","-",3)],
"dots":[("F","A5 . . C6 . . F6 . . . E6 . C6 . A5 .","8","b",2),("G","B5 . . D6 . . G6 . . . F6 . D6 . B5 .","8","b",2),("Am","C6 . . E6 . . A6 . . . G6 . E6 . C6 .","8","b",2),("C","G6 . . E6 . . C6 . . . D6 . E6 . G6 .","8","b",2),("F","A6 . . G6 . . F6 . E6 . C6 . A5 . C6 .","8","e",2),("Am","A5 . . . . . . . . . . . . . . .","l","z",0)],}
TB=[(l.split()[1].split("_")[0],int(l.split(",")[3])) for l in open(os.path.join(OUT,"..","src","main.s")) if l.startswith(" .word ") and "_init," in l]
for n,f in TB: assert len(S[n])*96==f,(n,len(S[n]),f)
S=[b for n,_ in TB for b in S[n]]
R=[r for b in S for r in bar(*b)]
for i,r in enumerate(R): r[1]=R[i-3][0] if i>=3 else 0
raw("song.bin",[v for r in R for v in r])
