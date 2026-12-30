# DEMO GBA
A demo for a stock Game Boy Advance, written in ARM assembly. Fifteen scenes in 128 seconds, then it starts again. It plays itself; the buttons do nothing.

Inspired by [IMPOSSIBLE](https://github.com/Kodoque1/super-demo), which does this for the Super Nintendo. No code or data is shared with it: the Easter Island heads and the man are my own models, not scans.

**To watch it:** open [`demo-gba.gba`](demo-gba.gba) in a GBA emulator such as mGBA, with the sound on.

| | | |
|:---:|:---:|:---:|
| ![chrome balls](docs/balls.gif)<br>Chrome balls | ![Easter Island head under two lamps](docs/marble.gif)<br>Easter Island by lamplight | ![fire](docs/fire.gif)<br>Fire |
| ![sea](docs/sea.gif)<br>Open sea | ![landscape](docs/land.gif)<br>Landscape | ![wine](docs/wine.gif)<br>Wine |
| ![water](docs/water.gif)<br>Water | ![stone face pulling expressions](docs/face.gif)<br>A stone with feelings | ![silk](docs/cloth.gif)<br>Silk |
| ![wrecking ball](docs/wall.gif)<br>Wrecking ball | ![chrome knot](docs/knot.gif)<br>Chrome knot | ![Easter Island head with long hair](docs/hair.gif)<br>The same stone, with hair |
| ![stone giant](docs/stone.gif)<br>Stone giant | ![running man](docs/man.gif)<br>The man who learned to run | ![dots](docs/dots.gif)<br>Dots |

The GIFs show 15 pictures a second; the console shows up to 60.

## What is live and what is not
| scene | what the console works out live | what was worked out beforehand | new pictures a second |
|---|---|---|---|
| Chrome balls | which floor square every mirrored pixel sees, for two bouncing balls and a turning camera; the floor, line by line | where each ball pixel's mirrored ray points, its shade, the mirrored sky | 60 |
| Lamplight | all 239 colours, mixed anew from two moving lamps | the picture, and how each of its 239 kinds of pixel answers to 128 lamp places, shadows included | 60 |
| Fire | a flow on 30 x 20 cells with buoyancy, swirl and pressure, which carries a 120 x 72 picture of heat around a ball | the fire's colours | 20 |
| Open sea | six waves summed at 64 x 64 places, then seen from a low flight | the shape of one crest | 20 |
| Landscape | 120 rays of 96 steps over a 256 x 256 map, near to far | the map, its light and shadows | 30 |
| Wine | height and speed of about 1500 columns, pushed by the walls of the moving glass | the glass | 30 |
| Water | height and speed of 120 x 60 cells; every cell bends and brightens the picture under it | the pool floor | 30 |
| Stone with feelings | fifteen springs pull a net of 340 knots through ten expressions and turn the head; about 500 triangles | the picture of the face, how far each expression pulls each knot, the list of moods | 20 |
| Silk | 221 knots, 412 threads pulled three times a picture, wind, a ball pushing from behind; light and 384 filled triangles | square roots as tables | 20 |
| Wrecking ball | 24 bricks that push each other, the ball and the floor | the ball's swing is a formula: the bricks do not slow it down | 26 |
| Chrome knot | 312 corners turned, 624 triangles sorted, stripped of their back sides and filled with a mirrored room | the shape, the painted room | 29 |
| Stone with hair | 16 locks of 11 knots that fall, blow and slide off skull, jaw and shoulders; their shine; 320 triangles | the head under the hair: 24 pictures from left to right | 20 |
| Stone giant | 3072 chips turned, lit, sorted and laid down from back to front | where the chips sit | 30 |
| Running man | 13 weights, 12 sticks and 11 muscles, 120 steps a second; a controller of 30 numbers keeps him upright | the 30 numbers, and when each ball is thrown | 60 |
| Dots | 2048 dots, each on its own spring, turned and drawn in depth colours | the four shapes | 30 |

The sound is mixed live too: seven sampled voices in stereo at 18157 Hz, about 15 % of the processor.

What the captions do not say:
- The runner was trained on a computer, by trial and error, in a C copy of the console's arithmetic. On the console he only uses what he learned. He takes two balls in his stride; when the heavy one hits, his muscles are switched off on purpose.
- The balls' rays are worked out for a ball seen straight on, so the mirror image is slightly off when a ball is at the side or bounces high. The balls do not mirror each other. The console scales them as sprites.
- The head under the lamps never turns; only its light moves. The face is one picture stretched over a net, so it cannot turn far.
- Bricks are two discs on a rod each, so their corners can dip into each other. Locks of hair do not feel each other, and the silk does not feel itself.
- The landscape is drawn two pixels wide, the dots are 2 x 2 pixels.
- Triangles are sorted whole, by depth, so a few can swap where things fold tightly.

## Checked
In the mGBA core, without a window:
- two full rounds: no vertical blank missed, picture rates as in the table, no clipping in the sound
- the runner on the console matches the C model he was trained in, to the last bit, in all 571 pictures drawn

Not tried on a real console yet.

## Build
`./build.sh` needs python3 (nothing to install for it), `arm-none-eabi` binutils and `gbafix` for the cartridge header. `./build.sh asm` only assembles again. `START=8 HOLD=1 OUT=silk.gba ./build.sh asm` makes a ROM that stays on one scene; scenes count from 0.

Tests need any libretro GBA core and a C compiler: `cc -O2 -w -o tools/run tools/run.c`, then with `CORE=path/to/core`
- `N=15600 tools/look.sh` runs two rounds and writes pictures, sound and engine numbers to `build/`; `python3 tools/check.py` turns the numbers into picture rates and cycles, `python3 tools/sound.py` checks level and balance
- `tools/scenes.sh fire sea` runs single scenes side by side
- `python3 tools/checkman.py` compares the runner with his model
- `tools/gifs.sh` records the GIFs above

The sculptures and the runner's training are only needed if you want to change them; their results are in the repository.
- `cc -O3 -w -o build/export sculpt/export.c -lm`, then `build/export marble` (or `moai`, `face`, `poses`) writes `gen/data/`; `build/export look` draws a large preview of the head
- `cc -O3 -w -o build/train motion/train.c -lm`, then `build/train 1 200` prints a score and the 30 numbers for `motion/man.txt`; `motion/throws.c` looks for the three throws

## Where things are
- `src/main.s` boot, scene list, vertical blank; `src/sound.s` mixer and score player; `src/tri.s` triangle filler and depth sorting
- one file per scene in `src/` (assembly) and most in `gen/` (tables); `gen/sound.py` instruments and the tune
- `sculpt/` the stone heads as distance fields; `motion/` the runner's body, training and throws

## Licence
[MIT](LICENSE)
