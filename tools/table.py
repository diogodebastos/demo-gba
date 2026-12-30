# the scene list as main.s has it: name, first frame, frames. Run it to get frame numbers for look.sh (two a scene)
import os
def table():
    a=0; o=[]
    for l in open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"..","src","main.s")):
        if l.startswith(" .word ") and "_init," in l: n=int(l.split(",")[3]); o.append((l.split()[1].split("_")[0],a,n)); a+=n
    return o,a
if __name__=="__main__":
    import sys
    T,n=table(); r=int(sys.argv[1]) if len(sys.argv)>1 else 1
    print(",".join(str((r-1)*n+a+int(k*f)) for _,a,f in T for k in (.36,.74)))
