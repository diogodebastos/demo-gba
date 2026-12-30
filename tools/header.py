# cartridge header: name, fixed byte, checksum; the logo comes from gbafix if it is installed
import sys,shutil,subprocess,os
p=sys.argv[1]; fix=shutil.which("gbafix") or "/opt/devkitpro/tools/bin/gbafix"
if not os.path.exists(fix): sys.exit("gbafix not found: the ROM runs in most emulators, but a real GBA wants the logo")
subprocess.run([fix,p,"-tDEMO GBA","-c2DGE","-m00","-r1"],check=True,stdout=subprocess.DEVNULL)
