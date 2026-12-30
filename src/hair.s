@ Long hair: 16 locks of 11 knots on a turning stone head. The knots fall, keep their distance, and slide off skull, jaw and shoulders.
.include "src/gba.inc"
.include "build/hair.inc"
.equ s_p,shared               @ x y z, x y z one step ago. 8 bits of fraction
.equ s_vtx,s_p+NL*NN*24       @ two a knot
.equ s_tex,s_vtx+NL*NN*24
.equ s_ph,s_tex+4096          @ phase of the head's turn, last time, wind, pose
.equ s_ball,s_ph+16           @ middle of the skull, jaw and shoulders
.equ e_pin,EW                 @ where the roots are now
.equ e_back,EW+0x400          @ quads behind the head
.equ e_front,EW+0x1000        @ and in front
.equ CX,120
.equ CY,89
rom
.global hair_init,hair_draw
hair_init:
 stmfd sp!,{r4-r8,lr}
 ldr r0,=hairtex
 ldr r1,=s_tex
 mov r2,#4096
 bl copy
 ldr r0,=hairpal
 ldr r1,=PAL
 mov r2,#512
 bl copy
 ldr r0,=hairgrad
 bl setgrad
 ldr r1,=s_ph
 mov r2,#16
 bl zero
 ldr r0,=hairrest
 ldr r1,=s_p
 ldr r2,=NL*NN
1: ldmia r0!,{r3,r4,r5}
 stmia r1!,{r3,r4,r5}
 stmia r1!,{r3,r4,r5}
 subs r2,r2,#1
 bne 1b
 ldmfd sp!,{r4-r8,lr}
 bx lr
hair_draw:
 stmfd sp!,{r4-r11,lr}
 mov r11,r0
 ldr r10,=s_ph
 ldr r1,[r10,#4]
 str r11,[r10,#4]
 sub r1,r11,r1
 cmp r1,#6
 movgt r1,#6
 mov r2,#4                    @ how fast he turns
 cmp r11,#170
 movgt r2,#13
 ldr r3,=330
 cmp r11,r3
 movgt r2,#3
 ldr r3,=490
 cmp r11,r3
 movgt r2,#14
 ldr r0,[r10]
 mla r0,r1,r2,r0
 str r0,[r10]
 bl sincos
 mov r1,#23
 mul r0,r1,r0
 mov r0,r0,asr #15
 add r9,r0,#12                @ pose 0-23
 cmp r9,#23
 movgt r9,#23
 str r9,[r10,#12]
 @ a gust from the side while he looks around slowly
 mov r0,#0
 ldr r1,=340
 subs r1,r11,r1
 bmi 1f
 cmp r1,#140
 bgt 1f
 mov r0,r1,lsl #3
 add r0,r0,r1,lsl #2
 mov r2,r1
 bl sincos
 mov r0,#62
1: str r0,[r10,#8]
 @ yaw of that pose in 1024 a turn: (pose - 11.5) * 0.85 / 11.5 rad = * 12.046
 mov r0,r9,lsl #1
 sub r0,r0,#23
 ldr r1,=1542
 mul r0,r1,r0
 mov r0,r0,asr #8
 bl sincos
 mov r4,r0,asr #2             @ 12 bits
 mov r5,r1,asr #2
 ldr r6,=hairpins
 ldr r7,=e_pin
 mov r8,#NL*2
2: ldmia r6!,{r0,r1,r2}       @ x' = x cos + z sin undone: the pose looks from the side, so the points turn the other way
 mul r3,r0,r5
 mul r12,r2,r4
 sub r3,r3,r12
 mov r3,r3,asr #12
 mul r12,r2,r5
 mla r12,r0,r4,r12
 mov r2,r12,asr #12
 stmia r7!,{r3}
 stmia r7!,{r1,r2}
 subs r8,r8,#1
 bne 2b
 ldr r6,=hairballs
 ldr r7,=s_ball
 mov r8,#3
3: ldmia r6!,{r0,r1,r2}
 mul r3,r2,r4
 mov r3,r3,asr #12
 rsb r3,r3,#0
 mul r12,r2,r5
 mov r2,r12,asr #12
 stmia r7!,{r3}
 stmia r7!,{r1,r2}
 subs r8,r8,#1
 bne 3b
 far hairfall
 far ribbons
 far clearpage
 ldr r0,=s_vtx
 ldr r1,=e_back
 ldr r2,=n_back
 ldr r2,[r2]
 mov r3,#0
 ldr r9,=s_tex
 cmp r2,#0
 beq 4f
 far quads
4: far headblit
 ldr r0,=s_vtx
 ldr r1,=e_front
 ldr r2,=n_front
 ldr r2,[r2]
 mov r3,#0
 ldr r9,=s_tex
 cmp r2,#0
 beq 5f
 far quads
5: ldmfd sp!,{r4-r11,lr}
 bx lr
.pool
.section .rodata
.align 2
hairballs: .word 0,-24*256,5*256, 0,12*256,2*256, 0,92*256,3*256
bin hairhead,hairhead.bin
bin hairpins,hairpins.bin
bin hairrest,hairrest.bin
bin hairnear,hairnear.bin
bin hairball,hairball.bin
bin hairtex,hairtex.bin
bin hairshine,hairshine.bin
bin hairwidth,hairwidth.bin
bin hairpal,hairpal.bin
bin hairgrad,hairgrad.bin

iwram
hairfall:
 stmfd sp!,{r4-r11,lr}
 ldr r0,=s_p
 mov r1,#NL*NN
 ldr r2,=s_ph
 ldr r2,[r2,#8]
1: ldmia r0,{r3-r8}
 sub r6,r3,r6
 sub r7,r4,r7
 sub r8,r5,r8
 sub r6,r6,r6,asr #4
 sub r7,r7,r7,asr #4
 sub r8,r8,r8,asr #4
 add r9,r3,r6
 add r10,r4,r7
 add r11,r5,r8
 add r10,r10,#100
 and r12,r1,#15               @ no two locks catch the wind alike
 add r12,r12,#8
 mul r12,r2,r12
 add r9,r9,r12,asr #3
 sub r10,r10,r12,asr #5
 stmia r0!,{r9,r10,r11}
 stmia r0!,{r3,r4,r5}
 subs r1,r1,#1
 bne 1b
 mov r3,#3
again:
 str r3,c_n
 @ ---- keep the distance, from the root to the tip
 ldr r0,=s_p
 ldr r2,=stretch
 ldr r14,=1599
 mov r3,#NL
2: str r3,c_a
 mov r3,#NN-1
3: str r3,c_b
 add r1,r0,#24
 ldmia r0,{r3,r4,r5}
 ldmia r1,{r6,r7,r8}
 sub r9,r6,r3
 sub r10,r7,r4
 sub r11,r8,r5
 mul r12,r9,r9
 mla r12,r10,r10,r12
 mla r12,r11,r11,r12
 mov r12,r12,lsr #14
 cmp r12,r14
 movhs r12,r14
 mov r12,r12,lsl #1
 ldrsh r12,[r2,r12]
 mul r9,r12,r9
 mul r10,r12,r10
 mul r11,r12,r11
 add r3,r3,r9,asr #12
 add r4,r4,r10,asr #12
 add r5,r5,r11,asr #12
 sub r6,r6,r9,asr #12
 sub r7,r7,r10,asr #12
 sub r8,r8,r11,asr #12
 stmia r0,{r3,r4,r5}
 stmia r1,{r6,r7,r8}
 mov r0,r1
 ldr r3,c_b
 subs r3,r3,#1
 bne 3b
 add r0,r0,#24
 ldr r3,c_a
 subs r3,r3,#1
 bne 2b
 @ ---- roots stay on the head
 ldr r0,=s_p
 ldr r1,=e_pin
 mov r2,#NL
4: ldmia r1!,{r3-r8}
 stmia r0,{r3,r4,r5}
 add r0,r0,#24
 stmia r0,{r6,r7,r8}
 add r0,r0,#(NN-1)*24
 subs r2,r2,#1
 bne 4b
 @ ---- three round things nobody can enter
 mov r3,#0
5: str r3,c_a
 ldr r1,=s_ball
 add r1,r1,r3,lsl #3
 add r1,r1,r3,lsl #2
 ldmia r1,{r9,r10,r11}
 adr r1,radii
 ldr r14,[r1,r3,lsl #2]
 mul r2,r14,r14               @ r^2 in pixels
 ldr r0,=s_p
 mov r1,#NL*NN
6: ldmia r0,{r3,r4,r5}
 sub r6,r3,r9
 sub r7,r4,r10
 sub r8,r5,r11
 mul r12,r7,r7
 mla r12,r6,r6,r12
 cmp r12,r2,lsl #16
 bhs 7f
 mla r12,r8,r8,r12
 cmp r12,r2,lsl #16
 bhs 7f
 ldr r3,=hairball
 mov r12,r12,lsr #16
 mov r12,r12,lsl #1
 ldrh r12,[r3,r12]
 mul r3,r12,r14
 mov r12,r3,lsr #6            @ radius / distance, 8 bits
 mul r3,r12,r6
 mul r4,r12,r7
 mul r5,r12,r8
 add r3,r9,r3,asr #8
 add r4,r10,r4,asr #8
 add r5,r11,r5,asr #8
 stmia r0,{r3,r4,r5}
 add r12,r0,#12               @ and the skin holds it back a little
 ldmia r12,{r6,r7,r8}
 sub r3,r3,r6
 sub r4,r4,r7
 sub r5,r5,r8
 add r6,r6,r3,asr #4
 add r7,r7,r4,asr #4
 add r8,r8,r5,asr #4
 stmia r12,{r6,r7,r8}
7: add r0,r0,#24
 subs r1,r1,#1
 bne 6b
 ldr r3,c_a
 add r3,r3,#1
 cmp r3,#3
 bne 5b
 ldr r3,c_n
 subs r3,r3,#1
 bne again
 ldmfd sp!,{r4-r11,lr}
 bx lr
radii: .word 30,30,42
c_n: .word 0
c_a: .word 0
c_b: .word 0
n_back: .word 0
n_front: .word 0
.pool
@ every knot becomes two corners, across the way the lock runs; bright where it lies across the light
ribbons:
 stmfd sp!,{r4-r11,lr}
 ldr r0,=s_p
 ldr r1,=s_vtx
 mov r2,#0                    @ lock
1: str r2,c_a
 mov r3,#0                    @ knot
2: str r3,c_b
 cmp r3,#0
 subne r4,r0,#24
 moveq r4,r0
 cmp r3,#NN-1
 addne r5,r0,#24
 moveq r5,r0
 ldmia r4,{r6,r7,r8}
 ldmia r5,{r9,r10,r11}
 subs r6,r9,r6
 rsbmi r9,r6,#0
 movpl r9,r6
 subs r7,r10,r7
 rsbmi r10,r7,#0
 movpl r10,r7
 sub r8,r11,r8
 @ light: lamp above and in front, t = along . (0, .62, -.78)
 mov r12,#159
 mul r4,r7,r12
 mov r12,#200
 mul r5,r8,r12
 sub r4,r4,r5
 cmp r4,#0
 rsblt r4,r4,#0
 cmp r3,#0
 cmpne r3,#NN-1
 moveq r4,r4,lsl #1
 mov r4,r4,lsr #14            @ 20 pixels = 5120 -> 64 and a bit
 mov r12,#13
 mul r5,r4,r12
 mov r4,r5,lsr #4
 cmp r4,#64
 movgt r4,#64
 ldr r12,=hairshine
 mov r4,r4,lsl #1
 ldrh r14,[r12,r4]
 @ length on the screen, roughly
 cmp r9,r10
 addgt r9,r9,r10,lsr #1
 addle r9,r10,r9,lsr #1
 mov r9,r9,lsr #3
 cmp r9,#24
 movlt r9,#24
 ldr r12,=recip
 ldr r9,[r12,r9,lsl #2]       @ 65536 / (32 length)
 ldr r12,=hairwidth
 ldr r12,[r12,r3,lsl #2]
 mul r9,r12,r9
 mov r6,r6,asr #3
 mov r7,r7,asr #3
 mul r5,r7,r9
 mul r12,r6,r9
 mov r6,r5,asr #8             @ across: -y, x, 8 bits
 rsb r6,r6,#0
 mov r7,r12,asr #8
 ldmia r0,{r8,r9,r10}
 mov r10,r10,asr #8
 add r10,r10,#128
 cmp r10,#0
 movlt r10,#0
 cmp r10,#255
 movgt r10,#255
 add r8,r8,#CX*256
 add r9,r9,#CY*256
 and r11,r2,#3
 mov r11,r11,lsl #14
 orr r11,r14,r11,lsl #16
 orr r11,r11,#0x02000000      @ a hair inside the lock's 16 columns
 mov r14,#2
3: add r4,r8,r6
 add r5,r9,r7
 movs r4,r4,asr #8
 movmi r4,#0
 cmp r4,#239
 movgt r4,#239
 movs r5,r5,asr #8
 movmi r5,#0
 cmp r5,#159
 movgt r5,#159
 orr r4,r4,r5,lsl #16
 str r4,[r1],#4
 str r11,[r1],#4
 str r10,[r1],#4
 rsb r6,r6,#0
 rsb r7,r7,#0
 add r11,r11,#0x3C000000
 subs r14,r14,#1
 bne 3b
 add r0,r0,#24
 add r3,r3,#1
 cmp r3,#NN
 bne 2b
 add r2,r2,#1
 cmp r2,#NL
 bne 1b
 @ ---- which quads go behind the head
 ldr r0,=s_vtx
 mov r1,#0                    @ offset of the first corner
 ldr r4,=e_back
 ldr r5,=e_front
 mov r2,#NL
4: mov r3,#NN-1
5: add r6,r0,r1
 ldr r7,[r6,#8]
 ldr r8,[r6,#32]
 add r7,r7,r8
 ldr r9,[r6]                  @ in front only where it is nearer than the round of the face, or of the neck
 mov r10,r9,lsr #16
 mov r9,r9,lsl #16
 mov r9,r9,lsr #16
 subs r9,r9,#CX
 rsbmi r9,r9,#0
 cmp r10,#CY+42
 addgt r9,r9,#128
 ldr r10,=hairnear
 ldrb r9,[r10,r9]
 cmp r7,r9
 movgt r8,r4
 movle r8,r5
 strh r1,[r8],#2
 add r6,r1,#12
 strh r6,[r8],#2
 add r6,r1,#36
 strh r6,[r8],#2
 add r6,r1,#24
 strh r6,[r8],#2
 movgt r4,r8
 movle r5,r8
 add r1,r1,#24
 subs r3,r3,#1
 bne 5b
 add r1,r1,#24
 subs r2,r2,#1
 bne 4b
 ldr r0,=e_back
 sub r4,r4,r0
 mov r4,r4,lsr #3
 str r4,n_back
 ldr r0,=e_front
 sub r5,r5,r0
 mov r5,r5,lsr #3
 str r5,n_front
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool
headblit:
 stmfd sp!,{r4-r11,lr}
 ldr r0,=s_ph
 ldr r0,[r0,#12]
 mov r1,#96*128
 mul r2,r0,r1
 ldr r0,=hairhead
 add r0,r0,r2
 ldr r1,=G
 ldr r1,[r1,#g_back]
 ldr r2,=32*240+CX-48
 add r1,r1,r2
 mov r2,#128
1: mov r3,#24
2: ldr r4,[r0],#4
 cmp r4,#0
 beq 5f
 mov r5,r4,lsl #16
 mov r5,r5,lsr #16
 mov r6,r4,lsr #16
 tst r5,#0xFF
 tstne r5,#0xFF00
 beq 6f
3: strh r5,[r1]
4: tst r6,#0xFF
 tstne r6,#0xFF00
 beq 7f
8: strh r6,[r1,#2]
5: add r1,r1,#4
 subs r3,r3,#1
 bne 2b
 add r1,r1,#144
 subs r2,r2,#1
 bne 1b
 ldmfd sp!,{r4-r11,lr}
 bx lr
6: cmp r5,#0
 beq 4b
 ldrh r7,[r1]
 tst r5,#0xFF
 andeq r7,r7,#0xFF
 andne r7,r7,#0xFF00
 orr r5,r5,r7
 b 3b
7: cmp r6,#0
 beq 5b
 ldrh r7,[r1,#2]
 tst r6,#0xFF
 andeq r7,r7,#0xFF
 andne r7,r7,#0xFF00
 orr r6,r6,r7
 b 8b
.pool
