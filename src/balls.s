@ Two chrome balls over a turning floor. Every mirrored floor pixel is looked up live, 60 pictures a second.
.include "src/gba.inc"
.equ HOR,56
.equ H,90
.equ s_tiles,shared           @ 2 x 4096
.equ s_ball,shared+8192       @ per ball: 0 X, 4 Y (world, 8 bits fraction), 8 height above rest, 12 depth, 16 screen x, 20 screen y, 24 zoom (256 = 1)
.equ s_lines,shared+8192+64   @ 2 x 161 x 16 bytes: scale and origin of the floor in every line
.equ s_which,shared+8192+64+5152
rom
.global balls_init,balls_draw
balls_init:
 stmfd sp!,{r4-r11,lr}
 ldr r0,=s_which              @ other scenes leave their data here
 mov r1,#0
 str r1,[r0]
 str r1,[r0,#4]
 ldr r9,=G
 ldr r0,=0x3441               @ mode 1, BG2, sprites, 1D, a window
 str r0,[r9,#g_disp]
 mov r10,#IO
 ldr r0,=0xE880|3             @ 8-bit tiles, map at 0x4000, 128 x 128, wraps
 strh r0,[r10,#0x0C]
 mov r8,#HOR
 bl checker
 ldr r0,=ballpal
 ldr r1,=PAL+0x200
 mov r2,#0x1E0
 bl copy
 ldr r0,=shadowtiles
 ldr r1,=VRAM+0x12000
 mov r2,#1024
 bl copy
 ldr r0,=titletiles
 ldr r1,=VRAM+0x12800
 mov r2,#3072
 bl copy
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool

@ a floor of squares below line r8, everything else left alone
.global checker
checker:
 @ window 0: the floor only exists below the horizon
 mov r0,#240
 strh r0,[r10,#0x40]
 mov r0,#160
 orr r0,r0,r8,lsl #8
 strh r0,[r10,#0x44]
 mov r0,#0
 strh r0,[r10,#0x42]
 strh r0,[r10,#0x46]
 mov r0,#0x34
 strh r0,[r10,#0x48]
 mov r0,#0x30
 strh r0,[r10,#0x4A]
 @ two tiles and a map of 8 x 8 tile squares
 ldr r1,=VRAM
 ldr r0,=0x01010101
 mov r2,#16
1: str r0,[r1],#4
 subs r2,r2,#1
 bne 1b
 add r0,r0,r0
 mov r2,#16
1: str r0,[r1],#4
 subs r2,r2,#1
 bne 1b
 ldr r1,=VRAM+0x4000
 mov r3,#0
2: mov r2,#0
3: eor r0,r2,r3
 tst r0,#8
 moveq r0,#0
 ldrne r0,=0x0101
 strh r0,[r1],#2
 add r2,r2,#2
 cmp r2,#128
 bne 3b
 add r3,r3,#1
 cmp r3,#128
 bne 2b
 bx lr
.pool

balls_draw:
 stmfd sp!,{r4-r11,lr}
 mov r11,r0                   @ time
 @ camera: turns, circles
 mov r0,r11,lsr #1
 add r0,r0,r11,lsr #2
 bl sincos
 mov r4,r0,asr #2             @ 4096 = 1
 mov r5,r1,asr #2
 @ it looks at the origin from 228 away: camera = -228 forward, forward = (s,-c)
 mov r0,#228
 mul r6,r4,r0
 rsb r6,r6,#0
 mul r7,r5,r0                 @ 12 bits fraction
 add r6,r6,r11,lsl #12        @ and everything drifts over the floor
 stmfd sp!,{r6,r7}
 ldr r9,=s_ball
 mov r10,#0
ball:
 mov r0,r11,lsl #2
 add r0,r0,r10,lsl #9
 bl sincos
 mov r6,#78
 mul r2,r0,r6                 @ relative to the origin, 14 bits
 mul r3,r1,r6
 mov r2,r2,asr #6             @ 8 bits
 mov r3,r3,asr #6
 @ depth = 228 + p.forward, side = p.right
 mul r6,r2,r4
 mul r7,r3,r5
 sub r6,r6,r7
 mov r6,r6,asr #12
 add r6,r6,#228*256           @ depth, 8 bits
 mul r7,r2,r5
 mla r7,r3,r4,r7
 mov r7,r7,asr #12            @ side, 8 bits
 add r2,r2,r11,lsl #8
 str r2,[r9]
 str r3,[r9,#4]
 str r6,[r9,#12]
 mov r8,r7
 @ bounce
 mov r0,r11,lsl #3
 add r0,r0,r11,lsl #1
 add r0,r0,r10,lsl #7
 add r0,r0,r10,lsl #8
 mov r0,r0,lsl #23            @ half turns only: always up
 mov r0,r0,lsr #23
 bl sincos
 mov r2,#46
 mul r0,r2,r0
 mov r0,r0,asr #14
 str r0,[r9,#8]
 @ zoom = 160 x 40 / (32 x depth), in 1/256
 ldr r1,=recip
 mov r2,r6,lsr #8
 ldr r1,[r1,r2,lsl #2]        @ 65536 / depth
 mov r3,#200
 mul r2,r1,r3
 mov r2,r2,lsr #8
 str r2,[r9,#24]
 mov r2,r8,asr #4
 mul r3,r2,r1
 mov r3,r3,asr #10
 mov r2,#10
 mul r2,r3,r2
 mov r2,r2,asr #6
 add r2,r2,#120
 str r2,[r9,#16]
 rsb r0,r0,#H-40
 mov r2,#160
 mul r2,r0,r2
 mul r3,r2,r1
 mov r3,r3,asr #16
 add r3,r3,#HOR
 str r3,[r9,#20]
 @ y of the shadow
 mov r2,#H*160
 mul r3,r2,r1
 mov r3,r3,lsr #16
 add r3,r3,#HOR
 str r3,[r9,#28]
 @ the live part
 stmfd sp!,{r4,r5}
 ldr r0,=s_tiles
 add r0,r0,r10,lsl #12
 ldr r1,[r9,#8]
 mov r1,r1,lsl #6             @ 64 x (rest + bounce) / rest
 mov r2,#0x660                @ / 40
 add r2,r2,#6
 mul r1,r2,r1
 mov r1,r1,lsr #16
 add r1,r1,#64
 mul r2,r5,r1
 mov r2,r2,asr #12            @ cos x height
 mul r3,r4,r1
 mov r3,r3,asr #12            @ sin x height
 ldr r6,[r9]
 ldr r7,[r9,#4]
 mov r7,r7,asr #1
 mov r7,r7,lsl #16
 mov r6,r6,asr #1
 mov r6,r6,lsl #16
 add r1,r6,r7,lsr #16
 far reflect
 ldmfd sp!,{r4,r5}
 add r9,r9,#32
 add r10,r10,#1
 cmp r10,#2
 bne ball
 @ floor
 ldmfd sp!,{r6,r7}
 ldr r0,=s_which
 ldr r1,[r0]
 eor r1,r1,#1
 str r1,[r0]
 ldr r0,=s_lines
 mov r2,#161*16
 mla r0,r1,r2,r0
 far floorlines
 @ sprites: 32 shadows, 40 balls, 30-32 title
 ldr r8,=oamsh
 ldr r9,=s_ball
 ldr r0,[r9,#12]
 ldr r1,[r9,#44]
 cmp r0,r1
 movgt r10,#1                 @ nearer one first in the list
 movle r10,#0
 mov r7,#0
4: add r6,r9,r10,lsl #5
 add r5,r8,r7,lsl #3
 add r5,r5,#40*8
 @ turn/zoom numbers of set r7
 ldr r0,[r6,#24]
 ldr r1,=recip
 ldr r1,[r1,r0,lsl #2]        @ 65536/zoom = step
 add r2,r8,r7,lsl #5
 mov r3,#0
 strh r1,[r2,#6]
 strh r3,[r2,#14]
 strh r3,[r2,#22]
 strh r1,[r2,#30]
 @ shadow numbers: set r7+2. wider and thinner when the ball is high
 ldr r3,[r6,#8]
 add r3,r3,#128
 mul r4,r1,r3
 mov r4,r4,lsr #7
 mov r3,#0
 strh r4,[r2,#64+6]
 strh r3,[r2,#64+14]
 strh r3,[r2,#64+22]
 strh r4,[r2,#64+30]
 @ ball
 ldr r0,[r6,#20]
 sub r0,r0,#64
 and r0,r0,#0xFF
 orr r0,r0,#0x2300            @ 256 colours, zoomed, double box
 strh r0,[r5]
 ldr r0,[r6,#16]
 sub r1,r0,#64
 mov r1,r1,lsl #23
 mov r1,r1,lsr #23
 orr r1,r1,#0xC000
 orr r1,r1,r7,lsl #9
 strh r1,[r5,#2]
 mov r2,r10,lsl #7
 strh r2,[r5,#4]
 @ shadow
 ldr r0,[r6,#28]
 sub r0,r0,#32
 and r0,r0,#0xFF
 orr r0,r0,#0x4700            @ see-through, wide
 @ see-through sprites ignore the fade, so they only exist while the picture is fully lit
 cmp r11,#24
 movlt r0,#0x200
 ldr r2,=576-20
 cmp r11,r2
 movge r0,#0x200
 strh r0,[r5,#32]
 ldr r0,[r6,#16]
 sub r1,r0,#64
 mov r1,r1,lsl #23
 mov r1,r1,lsr #23
 orr r1,r1,#0xC000
 add r2,r7,#2
 orr r1,r1,r2,lsl #9
 strh r1,[r5,#34]
 ldr r2,=0xD100
 strh r2,[r5,#36]
 eor r10,r10,#1
 add r7,r7,#1
 cmp r7,#2
 bne 4b
 @ title: three 64 x 32 pieces drop in and leave to the top
 add r5,r8,#30*8
 mov r7,#0
5: subs r0,r11,#30
 sub r0,r0,r7,lsl #2
 rsb r0,r0,#24                @ on its way in
 cmp r0,#0
 movlt r0,#0
 mul r1,r0,r0
 mov r1,r1,lsr #3
 rsb r1,r1,#10
 ldr r0,=250
 add r0,r0,r7,lsl #2
 subs r0,r11,r0
 movlt r0,#0
 mul r2,r0,r0
 sub r1,r1,r2,lsr #3
 cmn r1,#40
 mov r2,#0x200
 blt 6f
 cmp r11,#30
 blt 6f
 and r1,r1,#0xFF
 orr r2,r1,#0x4000
6: strh r2,[r5],#2
 mov r1,#24
 add r1,r1,r7,lsl #6
 orr r1,r1,#0xC000
 strh r1,[r5],#2
 ldr r1,=0xE140
 add r1,r1,r7,lsl #5
 strh r1,[r5],#4
 add r7,r7,#1
 cmp r7,#3
 bne 5b
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool
bin ballpal,ballpal.bin
bin mirror,mirror.bin
bin mirrorshade,mirrorshade.bin
bin shadowtiles,shadow.bin
bin titletiles,title.bin
bin ballgrad,ballgrad.bin

iwram
@ r0 tiles, r1 place under the ball (X<<16 + Y, 8192 a square), r2 cos x height, r3 sin x height
@ table: right<<16 - forward for every pixel, for a ball at rest; shade: 0 outside, below 128 a sky colour, above a floor shade
reflect:
 stmfd sp!,{r4-r11,lr}
 ldr r4,=mirror
 ldr r5,=mirrorshade
 mov r6,#1024
1: ldr r7,[r5],#4             @ four shades at once
 cmp r7,#0
 beq 5f
 mov r12,#0
 .irp k,0,8,16,24
 mov r8,r7,lsl #24-\k
 movs r8,r8,lsr #24
 ldr r9,[r4],#4
 tst r8,#0x80
 beq 2f
 mov r10,r9,asr #16
 sub r10,r10,r9,lsl #16       @ the same arrow, turned a quarter
 mla r11,r9,r2,r1
 mla r11,r10,r3,r11
 eor r11,r11,r11,lsl #16      @ which square: one bit of X against one of Y
 tst r11,#1<<29
 addne r8,r8,#32
2: orr r12,r12,r8,lsl #\k
 .endr
 str r12,[r0],#4
 subs r6,r6,#1
 bne 1b
 b 6f
5: str r7,[r0],#4
 add r4,r4,#16
 subs r6,r6,#1
 bne 1b
6: ldmfd sp!,{r4-r11,lr}
 bx lr
.pool
@ r0 table, r4 sin r5 cos (4096), r6 r7 camera (12 bits)
floorlines:
 stmfd sp!,{r8-r11,lr}
 add r0,r0,#HOR*16
 mov r8,#1
 ldr r9,=recip
1: ldr r1,[r9,r8,lsl #2]
 mov r2,#H
 mul r1,r2,r1                 @ world per pixel, 16 bits
 mov r1,r1,lsr #4             @ 12 bits
 mov r2,r1,asr #4
 mul r3,r2,r5
 mov r3,r3,asr #12            @ PA, 8 bits
 mul r12,r2,r4
 mov r12,r12,asr #12          @ PC
 strh r3,[r0],#2
 mov r11,#0
 strh r11,[r0],#2
 strh r12,[r0],#2
 strh r11,[r0],#2
 @ origin = camera + 160 scale forward - 120 scale right
 mov r2,r1,asr #2             @ 10 bits
 mul r10,r2,r4
 mul r11,r2,r5
 mov r10,r10,asr #12          @ scale x sin, 10 bits
 mov r11,r11,asr #12
 mov r2,#40                   @ x 160 / 4 -> 8 bits
 mul r3,r10,r2
 mov r2,#30
 mul r12,r11,r2
 sub r3,r3,r12
 add r3,r3,r6,asr #4
 str r3,[r0],#4
 mov r2,#40
 mul r3,r11,r2
 mov r2,#30
 mul r12,r10,r2
 add r3,r3,r12
 rsb r3,r3,r7,asr #4
 str r3,[r0],#4
 add r8,r8,#1
 cmp r8,#161-HOR
 bne 1b
 ldmfd sp!,{r8-r11,lr}
 bx lr
.pool
.global balls_hook
balls_hook:                   @ r0 = new picture
 stmfd sp!,{r8,lr}
 mov r10,#IO
 mov r1,#0
 strh r1,[r10,#0xBA]
 strh r1,[r10,#0xDE]
 ldr r1,=s_which
 ldr r2,[r1]
 cmp r0,#0
 strne r2,[r1,#4]
 ldreq r2,[r1,#4]
 ldr r1,=s_lines
 mov r3,#161*16
 mla r1,r2,r3,r1
 add r2,r10,#0x20
 ldmia r1!,{r4-r7}
 stmia r2,{r4-r7}
 str r1,[r10,#0xB0]
 str r2,[r10,#0xB4]
 ldr r3,=0xA6600004
 str r3,[r10,#0xB8]
 ldr r1,=ballgrad
 mov r2,#PAL
 ldmia r1!,{r4,r5}
 stmia r2,{r4,r5}
 str r1,[r10,#0xD4]
 str r2,[r10,#0xD8]
 ldr r3,=0xA6600002
 str r3,[r10,#0xDC]
 cmp r0,#0
 beq 2f
 ldr r0,=s_tiles
 ldr r1,=VRAM+0x10000
 mov r2,#128
1: .rept 2
 ldmia r0!,{r3-r8,r11,r12}
 stmia r1!,{r3-r8,r11,r12}
 .endr
 subs r2,r2,#1
 bne 1b
2: ldmfd sp!,{r8,pc}
.pool
