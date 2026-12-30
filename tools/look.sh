#!/bin/sh
# whole run: pictures into build/sheet.png, sound into build/a.wav, engine numbers into build/log.txt
cd "$(dirname "$0")/.."; C=${CORE:-$HOME/Library/Application Support/RetroArch/cores/mgba_libretro.dylib}
mkdir -p build/shots; rm -f build/shots/a*.ppm
tools/run "$C" ${ROM:-demo-gba.gba} ${N:-$(($(python3 tools/table.py | sed "s/.*,//")+200))} -m -p build/shots/a -s ${S:-$(python3 tools/table.py)} -a build/a.wav > build/log.txt
python3 tools/sheet.py build/sheet.png ${COLS:-6} ${SC:-1} build/shots/a*.ppm
