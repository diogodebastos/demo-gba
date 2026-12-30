#!/usr/bin/env python3
# does the runner on the console move exactly like the C model he was trained in? Compares every weight in every picture of one round
import subprocess,os,sys
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),".."))
core=os.environ.get("CORE",os.path.expanduser("~/Library/Application Support/RetroArch/cores/mgba_libretro.dylib"))
names=[l.split()[1].split("_")[0] for l in open("src/main.s") if l.startswith(" .word ") and "_init," in l]
subprocess.run(["./build.sh","asm"],env=dict(os.environ,START=str(names.index("man")),HOLD="1",OUT="build/man.gba"),check=True,stdout=subprocess.DEVNULL)
subprocess.run(["cc","-O2","-w","-o","build/model","motion/model.c"],check=True)
want=[list(map(int,l.split())) for l in subprocess.run(["build/model"],capture_output=True,text=True).stdout.splitlines()]
got=[];last=None
for l in subprocess.run(["tools/run",core,"build/man.gba","580","-w","0x3f800","64"],capture_output=True,text=True).stdout.splitlines():
    v=l.split()
    if len(v)!=66: continue
    v=list(map(int,v))
    if any(v[2:]) and v[2:]!=last: last=v[2:]; got.append(last)
ok=0
for i,(a,b) in enumerate(zip(want,got)):
    if a!=b:
        d=[j for j in range(64) if a[j]!=b[j]]; print("picture",i,"differs, first at weight",d[0]//4,"xypq"[d[0]%4],"model",a[d[0]],"console",b[d[0]],"(%d values differ)"%len(d)); break
    ok+=1
print("identical pictures:",ok,"of",len(want),"- console drew",len(got)); sys.exit(ok<560)
