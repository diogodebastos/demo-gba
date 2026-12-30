# reads build/log.txt: per round and scene, new pictures a second and what a picture costs (sound included)
from table import table
R=[list(map(int,l.split())) for l in open("build/log.txt")]; T,n=table()
print("round scene   pictures/s   slowest gap   cycles a picture: mean / worst (of 280896 a frame)")
for rd in range(R[-1][1]//n+1):
  for s,(nm,st,ln) in enumerate(T):
    a=rd*n+st; r=[x for x in R[a:a+ln+40] if a<=x[1]<a+ln and x[2]==s and x[5]>=a and x[1]>x[5]+2]
    if len(r)<30: continue
    ch=[i for i in range(1,len(r)) if r[i][3]!=r[i-1][3]]; g=[b-a for a,b in zip(ch,ch[1:])]; c=[r[i][6]*64 for i in ch]
    print("%d     %-7s %6.1f %12d frames (%d of %d pictures)   %d / %d   dark at the start %d frames   sound done by line %d"%(rd+1,nm,(r[-1][3]-r[0][3])/(len(r)-1)*59.727,max(g),g.count(max(g)),len(g),sum(c)/len(c),max(c),r[0][5]-a,max(x[4] for x in r)))
sk=[(a[0],a[1:3],b[1:3]) for a,b in zip(R[10:],R[11:]) if b[1]!=a[1]+1]; print("vertical blanks missed:",len(sk),sk)
