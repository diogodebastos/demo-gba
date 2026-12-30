# shared by all generators: writing tables, colours, the 5 x 7 letters. Plain python3, nothing to install.
import struct,math,os
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),"..","build","")
def w(name,fmt,vals):
    vals=list(vals); open(OUT+name,"wb").write(struct.pack("<%d%s"%(len(vals),fmt),*vals))
def rgb(c): return sum(max(0,min(31,int(round(v*31/255))))<<(5*i) for i,v in enumerate(c))
def mix(a,b,t): t=max(0,min(1,t)); return tuple(x+(y-x)*t for x,y in zip(a,b))
def ramp(stops,t):            # stops: (place, colour) in order
    if t<=stops[0][0]: return stops[0][1]
    for (p,a),(q,b) in zip(stops,stops[1:]):
        if t<=q: return mix(a,b,(t-p)/(q-p))
    return stops[-1][1]
def pal(name,cols,n=256): w(name,"H",[rgb(c) for c in cols]+[0]*(n-len(cols)))
BAYER=[0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5]
def grad(name,stops,rest):    # colour 0 for each of the 160 lines; colours 1-3 travel along. Neighbouring lines dither the 5-bit steps
    v=[]
    for y in range(160):
        c=ramp(stops,y/159); d=(0,2,1,3)[y&3]/4-.375
        v+=[rgb([x+d*8 for x in c])]+[rgb(q) for q in rest]
    v+=v[-4:]; w(name,"H",v)
F="""
A 01110 10001 10001 11111 10001 10001 10001|B 11110 10001 10001 11110 10001 10001 11110|C 01110 10001 10000 10000 10000 10001 01110
D 11110 10001 10001 10001 10001 10001 11110|E 11111 10000 10000 11110 10000 10000 11111|F 11111 10000 10000 11110 10000 10000 10000
G 01110 10001 10000 10111 10001 10001 01110|H 10001 10001 10001 11111 10001 10001 10001|I 01110 00100 00100 00100 00100 00100 01110
J 00111 00010 00010 00010 00010 10010 01100|K 10001 10010 10100 11000 10100 10010 10001|L 10000 10000 10000 10000 10000 10000 11111
M 10001 11011 10101 10101 10001 10001 10001|N 10001 11001 10101 10011 10001 10001 10001|O 01110 10001 10001 10001 10001 10001 01110
P 11110 10001 10001 11110 10000 10000 10000|Q 01110 10001 10001 10001 10101 10010 01101|R 11110 10001 10001 11110 10100 10010 10001
S 01111 10000 10000 01110 00001 00001 11110|T 11111 00100 00100 00100 00100 00100 00100|U 10001 10001 10001 10001 10001 10001 01110
V 10001 10001 10001 10001 10001 01010 00100|W 10001 10001 10001 10101 10101 11011 10001|X 10001 10001 01010 00100 01010 10001 10001
Y 10001 10001 01010 00100 00100 00100 00100|Z 11111 00001 00010 00100 01000 10000 11111|0 01110 10001 10011 10101 11001 10001 01110
1 00100 01100 00100 00100 00100 00100 01110|2 01110 10001 00001 00110 01000 10000 11111|3 11110 00001 00001 01110 00001 00001 11110
4 00010 00110 01010 10010 11111 00010 00010|5 11111 10000 11110 00001 00001 10001 01110|6 00110 01000 10000 11110 10001 10001 01110
7 11111 00001 00010 00100 01000 01000 01000|8 01110 10001 10001 01110 10001 10001 01110|9 01110 10001 10001 01111 00001 00010 01100
. 00000 00000 00000 00000 00000 01100 01100|, 00000 00000 00000 00000 01100 00100 01000|- 00000 00000 00000 11111 00000 00000 00000
! 00100 00100 00100 00100 00100 00000 00100|' 00100 00100 01000 00000 00000 00000 00000|: 00000 01100 01100 00000 01100 01100 00000
"""
FONT={" ":["00000"]*7}
for g in F.strip().replace("\n","|").split("|"): p=g.split(" "); FONT[p[0]]=p[1:]
def lit(ch,x,y): return 0<=x<5 and 0<=y<7 and FONT[ch][y][x]=="1"
def textbits(s): # set of lit cells, 6 columns a letter
    return {(i*6+x,y) for i,c in enumerate(s) for y in range(7) for x in range(5) if lit(c,x,y)}
def tiles8(img,wd,ht):        # list of rows -> 8 x 8 tile order
    return [img[ty+y][tx+x] for ty in range(0,ht,8) for tx in range(0,wd,8) for y in range(8) for x in range(8)]
def pack4(v): return bytes(v[i]|v[i+1]<<4 for i in range(0,len(v),2))
def raw(name,b): open(OUT+name,"wb").write(bytes(b))
