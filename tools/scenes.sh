#!/bin/sh
# tools/scenes.sh fire sea ..: one ROM per scene, run side by side; pictures in build/scenes.png, one row a scene, and what a picture costs
cd "$(dirname "$0")/.."; C=${CORE:-$HOME/Library/Application Support/RetroArch/cores/mgba_libretro.dylib}; mkdir -p build/sc; rm -f build/sc/*.ppm
ALL=$(sed -n 's/^ \.word \([a-z]*\)_init.*/\1/p' src/main.s); L=""
for n in "$@"; do k=0; for a in $ALL; do [ $a = $n ] && break; k=$((k+1)); done
 (START=$k HOLD=1 OUT=build/sc/$n.gba ./build.sh asm >/dev/null && tools/run "$C" build/sc/$n.gba ${N:-420} -m -p build/sc/$n -s ${S:-45,130,230,330} > build/sc/$n.txt
  awk -v n=$n '$6>0&&$2>$6+4{if($4!=p){c++;s+=$7*64;if($7*64>m)m=$7*64};p=$4;f++}END{printf "%-7s pictures/s %.1f  cycles %d / %d\n",n,c/f*59.73,s/c,m}' build/sc/$n.txt) & done; wait
for n in "$@"; do L="$L $(ls build/sc/$n*.ppm)"; done; python3 tools/sheet.py build/scenes.png ${COLS:-4} ${SC:-1} $L
