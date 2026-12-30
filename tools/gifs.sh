#!/bin/sh
# one GIF a scene into docs/, all at once: every fourth frame (15 a second), from the frame given to the frame given
cd "$(dirname "$0")/.."; C=${CORE:-$HOME/Library/Application Support/RetroArch/cores/mgba_libretro.dylib}; mkdir -p build/g docs; cc -O2 -w -o build/gif tools/gif.c
ALL=$(sed -n 's/^ \.word \([a-z]*\)_init.*/\1/p' src/main.s)
shot(){ k=0; for a in $ALL; do [ $a = $1 ] && break; k=$((k+1)); done; rm -f build/g/$1*.ppm
 START=$k HOLD=1 OUT=build/g/$1.gba ./build.sh asm >/dev/null; tools/run "$C" build/g/$1.gba $(($3+5)) -p build/g/$1 -s $(seq -s, $2 4 $3 | sed 's/,$//'); build/gif docs/$1.gif 7 build/g/$1*.ppm; rm -f build/g/$1*.ppm; }
W=${1:-all}
for l in balls,130,340 marble,70,280 fire,150,330 sea,70,250 land,100,330 wine,100,310 water,90,290 face,140,480 cloth,150,360 wall,40,260 knot,80,280 hair,190,470 stone,80,290 man,250,500 dots,130,420; do
 n=${l%%,*}; r=${l#*,}; [ $W = all ] || [ $W = $n ] || continue; shot $n ${r%,*} ${r#*,} &
done; wait; ls -l docs/*.gif | awk '{s+=$5;print $NF,$5}END{print "together",s}'
