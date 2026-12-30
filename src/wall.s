@ 24 bricks and a wrecking ball. A brick is two heavy discs on a stiff rod; discs push each other, the ball and the floor.
.include "src/gba.inc"
.equ BR,24
.equ s_p,shared               @ 48 x {x y, x y one step ago}, 8 bits fraction
.equ s_tex,shared+768         @ brick, then a ramp of light: 2 x 4096
.equ s_ball,s_tex+8192        @ x y, angle
.equ s_c,s_ball+16            @ corners of the brick being drawn: 4 front, 4 back (x y words)
.equ FLOOR,(136-8)*256
.equ PIVX,120
rom
.global wall_init,wall_draw
wall_init:
 stmfd sp!,{r4-r8,lr}
 ldr r0,=brick
 ldr r1,=s_tex
 mov r2,#8192
 bl copy
 ldr r0,=brickpal
 ldr r1,=PAL
 mov r2,#512
 bl copy
 ldr r0,=clothballpal
 ldr r1,=PAL+0x200
 mov r2,#0x1C0
 bl copy
 ldr r0,=ironball
 ldr r1,=VRAM+0x14800
 ldr r2,=1024+64
 bl copy
 ldr r0,=wallgrad
 bl setgrad
 @ six rows of four, every second row shifted by half a brick
 ldr r0,=s_p
 ldr r2,=FLOOR
 mov r5,#0
1: ldr r1,=(120-56)*256
 tst r5,#1
 addne r1,r1,#16*256
 mov r4,#8
 cmp r5,#1
2: mov r3,r1
 mov r6,r2
 stmia r0!,{r1,r2}
 stmia r0!,{r1,r2}
 add r1,r1,#16*256
 subs r4,r4,#1
 bne 2b
 sub r2,r2,#16*256
 add r5,r5,#1
 cmp r5,#BR/4
 bne 1b
 ldmfd sp!,{r4-r8,lr}
 bx lr
wall_draw:
 stmfd sp!,{r4-r11,lr}
 mov r11,r0
 @ the ball on its chain: swings wider and wider
 mov r0,r11,lsl #2
 add r0,r0,r11
 add r0,r0,#256
 bl sincos
 cmp r11,#70
 movlt r2,#190
 movge r2,#205
 mul r0,r2,r0
 mov r0,r0,asr #14            @ angle
 bl sincos
 mov r2,#118
 mul r4,r0,r2
 mov r4,r4,asr #6
 add r4,r4,#PIVX*256
 mul r5,r1,r2
 mov r5,r5,asr #6
 sub r5,r5,#14*256
 ldr r2,=s_ball
 stmia r2,{r4,r5}
 cmp r11,#20                  @ nothing moves before the first hit
 blt 1f
 far tumble
1: far clearpage
 far bricks
 @ ball and chain
 ldr r2,=s_ball
 ldmia r2,{r4,r5}
 ldr r6,=oamsh+40*8
 mov r0,r5,asr #8
 sub r0,r0,#16
 and r0,r0,#0xFF
 orr r0,r0,#0x2000
 strh r0,[r6],#2
 mov r0,r4,asr #8
 sub r0,r0,#16
 mov r0,r0,lsl #23
 mov r0,r0,lsr #23
 orr r0,r0,#0x8000
 strh r0,[r6],#2
 ldr r0,=576
 strh r0,[r6],#4
 mov r7,#1
2: sub r0,r4,#PIVX*256
 mul r1,r0,r7
 mov r1,r1,asr #12            @ sixteen links
 add r1,r1,#PIVX-4
 add r0,r5,#14*256
 mul r2,r0,r7
 mov r2,r2,asr #12
 sub r2,r2,#14+4
 and r2,r2,#0xFF
 orr r2,r2,#0x2000
 strh r2,[r6],#2
 mov r1,r1,lsl #23
 mov r1,r1,lsr #23
 strh r1,[r6],#2
 ldr r0,=576+32
 strh r0,[r6],#4
 add r7,r7,#1
 cmp r7,#15
 bne 2b
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool
bin brick,brick.bin
bin brickpal,brickpal.bin
bin ironball,ironball.bin
bin wallgrad,wallgrad.bin
bin discpush,discpush.bin
bin rodpull,rodpull.bin
bin ballpush,ballpush.bin
iwram
tumble:
 stmfd sp!,{r4-r11,lr}
 ldr r0,=s_p
 mov r1,#BR*2
1: ldmia r0,{r2,r3,r4,r5}
 sub r4,r2,r4
 sub r5,r3,r5
 sub r4,r4,r4,asr #7
 sub r5,r5,r5,asr #7
 add r4,r2,r4
 add r5,r3,r5
 add r5,r5,#84                @ weight
 stmia r0!,{r4,r5}
 stmia r0!,{r2,r3}
 subs r1,r1,#1
 bne 1b
 mov r0,#5
again:
 str r0,w_n
 @ disc against disc
 ldr r0,=s_p
 mov r12,#0
2: add r1,r0,#16
 tst r12,#1                   @ not against the other half of the same brick
 addeq r1,r1,#16
 ldr r11,=s_p+BR*2*16
 ldmia r0,{r2,r3}
3: cmp r1,r11
 bhs 5f
 ldr r4,[r1],#16
 sub r4,r4,r2
 add r5,r4,#4096
 cmp r5,#8192
 bhs 3b
 ldr r5,[r1,#-12]
 sub r5,r5,r3
 add r6,r5,#4096
 cmp r6,#8192
 bhs 3b
 mul r6,r4,r4
 mla r6,r5,r5,r6
 movs r6,r6,lsr #14
 cmpne r6,#1024
 bhs 3b
 ldr r7,=discpush
 mov r6,r6,lsl #1
 ldrh r6,[r7,r6]              @ half of (width / distance - 1), 12 bits
 mul r7,r6,r4
 mul r8,r6,r5
 mov r7,r7,asr #12
 mov r8,r8,asr #12
 sub r2,r2,r7
 sub r3,r3,r8
 ldr r4,[r1,#-16]
 ldr r5,[r1,#-12]
 add r4,r4,r7
 add r5,r5,r8
 str r4,[r1,#-16]
 str r5,[r1,#-12]
 @ rubbing: both take a little of each other's speed
 ldr r6,[r0,#8]
 ldr r7,[r1,#-8]
 sub r8,r2,r6
 sub r9,r4,r7
 sub r8,r8,r9
 mov r8,r8,asr #4
 add r6,r6,r8
 sub r7,r7,r8
 str r6,[r0,#8]
 str r7,[r1,#-8]
 ldr r6,[r0,#12]
 ldr r7,[r1,#-4]
 sub r8,r3,r6
 sub r9,r5,r7
 sub r8,r8,r9
 mov r8,r8,asr #4
 add r6,r6,r8
 sub r7,r7,r8
 str r6,[r0,#12]
 str r7,[r1,#-4]
 b 3b
5: stmia r0,{r2,r3}
 add r0,r0,#16
 add r12,r12,#1
 cmp r12,#BR*2-1
 bne 2b
 @ rods
 ldr r0,=s_p
 mov r1,#BR
 ldr r12,=rodpull
6: ldmia r0,{r2,r3}
 add r11,r0,#16
 ldmia r11,{r4,r5}
 sub r6,r4,r2
 sub r7,r5,r3
 mul r8,r6,r6
 mla r8,r7,r7,r8
 mov r8,r8,lsr #15
 cmp r8,#2048
 movhs r8,#2048
 subhs r8,r8,#1
 mov r8,r8,lsl #1
 ldrsh r8,[r12,r8]
 mul r9,r8,r6
 mul r10,r8,r7
 add r2,r2,r9,asr #12
 add r3,r3,r10,asr #12
 sub r4,r4,r9,asr #12
 sub r5,r5,r10,asr #12
 stmia r0,{r2,r3}
 stmia r11,{r4,r5}
 add r0,r0,#32
 subs r1,r1,#1
 bne 6b
 @ ball, floor, sides
 ldr r0,=s_p
 ldr r1,=s_ball
 ldmia r1,{r10,r11}
 mov r1,#BR*2
 ldr r12,=ballpush
7: ldmia r0,{r2,r3,r4}
 sub r6,r2,r10
 sub r7,r3,r11
 mul r8,r6,r6
 mla r8,r7,r7,r8
 mov r8,r8,lsr #15
 cmp r8,#1152                 @ 24 pixels
 bhs 8f
 mov r8,r8,lsl #1
 ldrh r8,[r12,r8]
 mul r6,r8,r6
 mul r7,r8,r7
 add r2,r10,r6,asr #8
 add r3,r11,r7,asr #8
8: ldr r5,=FLOOR
 cmp r3,r5
 ble 9f
 mov r3,r5
 sub r6,r2,r4
 add r4,r4,r6,asr #2
9: cmn r3,#60*256               @ a ceiling out of sight: further up the squares below would not fit in 32 bits
 mvnlt r3,#60*256
 cmp r2,#12*256
 movlt r2,#12*256
 cmp r2,#220*256
 movgt r2,#220*256
 stmia r0,{r2,r3,r4}
 add r0,r0,#16
 subs r1,r1,#1
 bne 7b
 ldr r0,w_n
 subs r0,r0,#1
 bne again
 ldmfd sp!,{r4-r11,lr}
 bx lr
w_n: .word 0
.pool
@ all visible sides first, then all fronts: the fronts lie in one plane before everything else
bricks:
 stmfd sp!,{r4-r11,lr}
 mov r0,#0
1: str r0,b_pass
 mov r0,#0
2: str r0,b_i
 ldr r1,=s_p
 add r1,r1,r0,lsl #5
 ldmia r1,{r2,r3}
 add r1,r1,#16
 ldmia r1,{r4,r5}
 sub r6,r4,r2                 @ along
 sub r7,r5,r3
 sub r2,r2,r6,asr #1
 sub r3,r3,r7,asr #1
 add r4,r4,r6,asr #1
 add r5,r5,r7,asr #1
 mov r6,r6,asr #1             @ across = (-r7, r6)
 mov r7,r7,asr #1
 ldr r12,=s_c
 add r8,r2,r7
 sub r9,r3,r6
 stmia r12!,{r8,r9}
 add r8,r4,r7
 sub r9,r5,r6
 stmia r12!,{r8,r9}
 sub r8,r4,r7
 add r9,r5,r6
 stmia r12!,{r8,r9}
 sub r8,r2,r7
 add r9,r3,r6
 stmia r12!,{r8,r9}
 @ to the screen, and the back corners up and to the right
 ldr r12,=s_c
 mov r10,#4
3: ldmia r12,{r8,r9}
 add r8,r8,#128
 add r9,r9,#128
 mov r8,r8,asr #8
 mov r9,r9,asr #8
 add r6,r8,#11
 sub r7,r9,#8
 .irp q,r8,r9,r6,r7
 cmp \q,#0
 movlt \q,#0
 .endr
 cmp r6,#239
 movgt r6,#239
 cmp r8,#239
 movgt r8,#239
 cmp r7,#159
 movgt r7,#159
 cmp r9,#159
 movgt r9,#159
 orr r8,r8,r9,lsl #16
 orr r6,r6,r7,lsl #16
 str r6,[r12,#32]
 str r8,[r12],#8
 subs r10,r10,#1
 bne 3b
 ldr r0,b_pass
 cmp r0,#0
 beq sides
 ldr r12,=s_c
 ldr r3,[r12]
 ldr r5,[r12,#8]
 ldr r7,[r12,#16]
 ldr r9,=s_tex
 ldr r4,=0x04000400
 ldr r6,=0xF8000400
 ldr r8,=0xF8007800
 ldr r0,b_i                   @ two kinds of brick, one under the other in the picture
 tst r0,#1
 addne r4,r4,#0x8000
 addne r6,r6,#0x8000
 addne r8,r8,#0x8000
 bl tri
 ldr r12,=s_c
 ldr r3,[r12]
 ldr r5,[r12,#16]
 ldr r7,[r12,#24]
 ldr r8,=0x04007800
 ldr r6,=0xF8007800
 ldr r0,b_i
 tst r0,#1
 addne r6,r6,#0x8000
 addne r8,r8,#0x8000
 bl tri
 b nextbrick
sides:
 mov r11,#0
4: ldr r12,=s_c
 ldr r3,[r12,r11,lsl #3]
 add r0,r11,#1
 and r0,r0,#3
 ldr r5,[r12,r0,lsl #3]
 @ does this side look up or right? outward = (dy, -dx)
 sub r1,r5,r3
 mov r2,r1,lsl #16
 mov r2,r2,asr #16            @ dx
 sub r1,r1,r2
 mov r1,r1,asr #16            @ dy
 mov r4,#11
 mul r6,r1,r4
 add r6,r6,r2,lsl #3          @ 11 dy + 8 dx
 cmp r6,#0
 ble 5f
 @ light from above left: more when it looks up
 mov r4,r2,lsl #10
 sub r4,r4,r1,lsl #8
 add r4,r4,#0x5000
 cmp r4,#0x800
 movlt r4,#0x800
 cmp r4,#0xF800
 movgt r4,#0xF800
 orr r4,r4,#0x20000000
 mov r6,r4
 mov r8,r4
 add r12,r12,#32
 ldr r7,[r12,r0,lsl #3]
 ldr r9,=s_tex+4096
 stmfd sp!,{r3,r4,r7,r11}
 bl tri
 ldmfd sp!,{r3,r4,r7,r11}
 ldr r12,=s_c+32
 mov r5,r7
 ldr r7,[r12,r11,lsl #3]
 mov r6,r4
 mov r8,r4
 stmfd sp!,{r11}
 bl tri
 ldmfd sp!,{r11}
5: add r11,r11,#1
 cmp r11,#4
 bne 4b
nextbrick:
 ldr r0,b_i
 add r0,r0,#1
 cmp r0,#BR
 bne 2b
 ldr r0,b_pass
 add r0,r0,#1
 cmp r0,#2
 bne 1b
 ldmfd sp!,{r4-r11,lr}
 bx lr
b_pass: .word 0
b_i: .word 0
.pool
