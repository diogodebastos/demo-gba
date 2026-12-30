# PPM pictures -> one PNG: sheet.py out.png columns scale a.ppm b.ppm ...
import sys,zlib,struct
out,cols,sc=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); ims=[]
for f in sys.argv[4:]: b=open(f,"rb").read(); h,d=b.split(b"\n",1); _,W,H,_=h.split(); W,H=int(W),int(H); ims.append(d)
rows=[]
for k in range(0,len(ims),cols):
    g=ims[k:k+cols]; g+=[bytes(W*H*3)]*(cols-len(g))
    for y in range(H):
        r=b"".join(b"".join(m[(y*W+x)*3:(y*W+x)*3+3]*sc for x in range(W)) for m in g); rows+=[b"\0"+r]*sc
c=lambda t,d:struct.pack(">I",len(d))+t+d+struct.pack(">I",zlib.crc32(t+d))
open(out,"wb").write(b"\x89PNG\r\n\x1a\n"+c(b"IHDR",struct.pack(">IIBBBBB",W*cols*sc,len(rows),8,2,0,0,0))+c(b"IDAT",zlib.compress(b"".join(rows),6))+c(b"IEND",b""))
