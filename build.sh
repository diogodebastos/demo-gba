#!/bin/sh
# tables -> build/, then assemble. Needs python3 and arm-none-eabi binutils.
# ./build.sh        everything
# ./build.sh asm    only assemble again
# START=3 HOLD=1 OUT=x.gba ./build.sh asm   begin with (and stay on) one scene
set -e
cd "$(dirname "$0")"; mkdir -p build; X=${CROSS:-arm-none-eabi-}; OUT=${OUT:-demo-gba.gba}
if [ "$1" != asm ]; then
 pids=""; for g in gen/[a-z]*.py; do case $g in gen/lib.py) continue;; esac; python3 $g & pids="$pids $!"; done
 for p in $pids; do wait $p; done
fi
D=$(mktemp -d); trap 'rm -rf "$D"' EXIT
o=""; for f in src/*.s; do s=$(basename $f .s); ${X}as -I. ${START:+--defsym START=$START} ${HOLD:+--defsym HOLD=1} -o "$D/$s.o" src/$s.s; o="$o $D/$s.o"; done
${X}ld -T gba.ld --no-warn-rwx-segments -Map "$D/map" -o "$D/rom.elf" $o
${X}objcopy -O binary "$D/rom.elf" "$OUT"
python3 -I tools/header.py "$OUT"
cp "$D/map" build/map.txt; ${X}size -A "$D/rom.elf" | awk '/^\.(text|iwram|bss)/{print $1,$2}'; ls -l "$OUT" | awk '{print $NF,$5}'
