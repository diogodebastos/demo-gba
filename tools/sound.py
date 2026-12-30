# level, balance and clipping of build/a.wav, one line per four bars
import array,math
b=open("build/a.wav","rb").read(); r=int.from_bytes(b[24:28],"little"); d=array.array("h",b[44:]); L,R=d[0::2],d[1::2]; pk=max(max(d),-min(d)); n=int(r*96/59.7275)
print("rate",r,"seconds %.1f"%(len(L)/r),"peak",pk)
for k in range(0,int(len(L)/n),4):
    s,t=L[k*n:k*n+n],R[k*n:k*n+n]
    if len(s)<n: break
    print("bar %2d  left %5d  right %5d  offset %5d  samples at the peak %d"%(k,math.sqrt(sum(x*x for x in s)/n),math.sqrt(sum(x*x for x in t)/n),sum(s)/n,s.count(pk)+s.count(-pk)))
