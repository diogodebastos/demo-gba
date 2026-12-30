@ A curtain of 17 x 13 knots. It hangs from a rail, wind and a ball push it from behind.
.include "src/gba.inc"
.equ W,17
.equ HH,13
.equ REST,10*256
.equ s_p,shared               @ x y z, then x y z one step ago; 24 bytes
.equ s_vtx,shared+W*HH*24     @ 221 x 12
.equ s_tex,s_vtx+W*HH*12      @ 64 x 64
.equ s_ball,s_tex+4096        @ x y z
rom
.global cloth_init,cloth_draw
cloth_init:
 stmfd sp!,{r4-r8,lr}
 ldr r0,=silk
 ldr r1,=s_tex
 mov r2,#4096
 bl copy
 ldr r0,=silkpal
 ldr r1,=PAL
 mov r2,#512
 bl copy
 ldr r0,=clothballpal
 ldr r1,=PAL+0x200
 mov r2,#0x1C0
 bl copy
 ldr r0,=clothball
 ldr r1,=VRAM+0x14800
 mov r2,#4096
 bl copy
 ldr r0,=clothgrad
 bl setgrad
 ldr r0,=s_p
 ldr r2,=-66*256
 mov r5,#0
1: ldr r1,=-74*256
 mov r4,#0
2: tst r4,#1
 moveq r3,#4*256
 mvnne r3,#4*256
 stmia r0!,{r1,r2,r3}
 stmia r0!,{r1,r2,r3}
 add r1,r1,#37*64
 add r4,r4,#1
 cmp r4,#W
 bne 2b
 add r2,r2,#REST
 add r5,r5,#1
 cmp r5,#HH
 bne 1b
 ldr r0,=s_ball
 mov r1,#0
 mov r2,#0
 mov r3,#120*256
 stmia r0,{r1,r2,r3}
 mov r4,#24                   @ let it settle before anyone looks
3: mov r0,#0
 far pull
 subs r4,r4,#1
 bne 3b
 ldmfd sp!,{r4-r8,lr}
 bx lr
cloth_draw:
 stmfd sp!,{r4-r11,lr}
 mov r11,r0
 @ the ball swings behind the cloth and comes forward
 add r0,r11,r11,lsl #1
 bl sincos
 mov r4,#58*2
 mul r4,r0,r4
 mov r4,r4,asr #7
 mov r0,r11,lsl #2
 add r0,r0,r11
 bl sincos
 mov r5,#22*2
 mul r5,r0,r5
 mov r5,r5,asr #7
 add r5,r5,#6*256
 mov r0,r11,lsl #2
 add r0,r0,#512
 bl sincos
 mov r6,#36
 mul r6,r1,r6
 mov r6,r6,asr #6
 rsb r6,r6,#14*256
 cmp r11,#70                  @ later
 rsblt r7,r11,#70
 addlt r6,r6,r7,lsl #8
 ldr r7,=s_ball
 stmia r7,{r4,r5,r6}
 mov r0,r11
 far pull
 far clearpage
 far light
 ldr r0,=s_vtx
 ldr r1,=clothquads
 mov r2,#192
 mov r3,#0
 ldr r9,=s_tex
 far quads
 @ ball
 ldr r0,=s_ball
 ldmia r0,{r4,r5,r6}
 add r1,r6,#256*256           @ depth 256 + z
 ldr r3,=recip
 mov r1,r1,asr #8
 ldr r3,[r3,r1,lsl #2]        @ 65536/depth; zoom = 256/depth
 mov r0,r4,asr #4
 mul r7,r0,r3
 add r7,r7,#1<<11
 mov r7,r7,asr #12
 mov r0,r5,asr #4
 mul r8,r0,r3
 mov r8,r8,asr #12
 ldr r2,=oamsh
 strh r1,[r2,#6]              @ step = depth (256 = 1)
 mov r0,#0
 strh r0,[r2,#14]
 strh r0,[r2,#22]
 strh r1,[r2,#30]
 add r2,r2,#40*8
 add r8,r8,#76-64
 and r8,r8,#0xFF
 orr r8,r8,#0x2300
 strh r8,[r2]
 add r7,r7,#120-64
 mov r7,r7,lsl #23
 mov r7,r7,lsr #23
 orr r7,r7,#0xC000
 strh r7,[r2,#2]
 ldr r0,=0x0400|576
 strh r0,[r2,#4]
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool
bin silk,silk.bin
bin silkpal,silkpal.bin
bin clothquads,clothquads.bin
bin clothgrad,clothgrad.bin
bin clothball,clothball.bin
bin clothballpal,clothballpal.bin
bin stretch,stretch.bin
bin pushout,pushout.bin

iwram
.macro thread                 @ r0 and r1 are the two knots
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
 ldrsh r12,[r2,r12]           @ half of (1 - rest / length), 12 bits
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
.endm
pull:                         @ r0 time
 stmfd sp!,{r4-r11,lr}
 str r0,c_time
 @ fly on, fall, wind
 ldr r0,=s_p
 mov r1,#0
 ldr r2,=sintab
1: ldmia r0,{r3-r8}
 sub r6,r3,r6
 sub r7,r4,r7
 sub r8,r5,r8
 sub r6,r6,r6,asr #5
 sub r7,r7,r7,asr #5
 sub r8,r8,r8,asr #5
 ldr r9,c_time
 mov r9,r9,lsl #3
 add r9,r9,r1,lsl #5
 mov r9,r9,lsl #22
 add r9,r2,r9,lsr #21
 bic r9,r9,#1
 ldrsh r9,[r9]
 add r10,r3,r6
 add r11,r4,r7
 add r12,r5,r8
 add r11,r11,#44              @ weight
 sub r12,r12,r9,asr #9
 stmia r0!,{r10,r11,r12}
 stmia r0!,{r3,r4,r5}
 add r1,r1,#1
 cmp r1,#W*HH
 bne 1b
 mov r3,#3
again:
 str r3,c_n
 ldr r2,=stretch
 ldr r14,=1599
 @ across
 ldr r0,=s_p
 mov r3,#HH
2: str r3,c_a
 mov r3,#W-1
3: str r3,c_b
 add r1,r0,#24
 thread
 add r0,r0,#24
 ldr r3,c_b
 subs r3,r3,#1
 bne 3b
 add r0,r0,#24
 ldr r3,c_a
 subs r3,r3,#1
 bne 2b
 @ down
 ldr r0,=s_p
 mov r3,#W*(HH-1)
4: str r3,c_b
 add r1,r0,#W*24
 thread
 add r0,r0,#24
 ldr r3,c_b
 subs r3,r3,#1
 bne 4b
 @ the ball keeps its place
 ldr r0,=s_p
 ldr r1,=s_ball
 ldmia r1,{r9,r10,r11}
 mov r1,#W*HH
 ldr r2,=34*34*4
 ldr r14,=pushout
5: ldmia r0,{r3,r4,r5}
 sub r6,r3,r9
 sub r7,r4,r10
 sub r8,r5,r11
 mul r12,r6,r6
 mla r12,r7,r7,r12
 cmp r12,r2,lsl #14
 bhs 6f
 cmp r8,#0                    @ always round the front
 rsbgt r8,r8,#0
 mla r12,r8,r8,r12
 cmp r12,r2,lsl #14
 bhs 6f
 mov r12,r12,lsr #16
 mov r12,r12,lsl #1
 ldrh r12,[r14,r12]           @ radius / distance, 8 bits
 mul r6,r12,r6
 mul r7,r12,r7
 mul r8,r12,r8
 add r3,r9,r6,asr #8
 add r4,r10,r7,asr #8
 add r5,r11,r8,asr #8
 stmia r0,{r3,r4,r5}
6: add r0,r0,#24
 subs r1,r1,#1
 bne 5b
 @ the rail holds every fourth knot
 ldr r0,=s_p
 ldr r3,=-74*256
 ldr r4,=-66*256
 mov r5,#0
 mov r1,#5
7: stmia r0,{r3,r4,r5}
 add r0,r0,#96
 add r3,r3,#37*256
 subs r1,r1,#1
 bne 7b
 ldr r3,c_n
 subs r3,r3,#1
 bne again
 ldmfd sp!,{r4-r11,lr}
 bx lr
c_time: .word 0
c_n: .word 0
c_a: .word 0
c_b: .word 0
.pool
@ screen place and light of every knot
light:
 stmfd sp!,{r4-r11,lr}
 ldr r0,=s_p
 ldr r1,=s_vtx
 mov r2,#0                    @ row
1: mov r3,#0                  @ column
2: cmp r3,#0
 subne r4,r0,#24
 moveq r4,r0
 cmp r3,#W-1
 addne r5,r0,#24
 moveq r5,r0
 stmfd sp!,{r1,r2,r3}
 ldmia r4,{r6,r7,r8}
 ldmia r5,{r9,r10,r11}
 sub r6,r9,r6
 sub r7,r10,r7
 sub r8,r11,r8
 cmp r2,#0
 subne r4,r0,#W*24
 moveq r4,r0
 cmp r2,#HH-1
 addne r5,r0,#W*24
 moveq r5,r0
 ldmia r4,{r9,r10,r11}
 ldmia r5,{r2,r3,r4}
 sub r9,r2,r9
 sub r10,r3,r10
 sub r11,r4,r11
 mov r6,r6,asr #4
 mov r7,r7,asr #4
 mov r8,r8,asr #4
 mov r9,r9,asr #4
 mov r10,r10,asr #4
 mov r11,r11,asr #4
 @ across x down, towards the eye
 mul r2,r7,r11
 mul r3,r8,r10
 sub r2,r2,r3                 @ x
 mul r3,r6,r10
 mul r4,r7,r9
 sub r3,r3,r4                 @ z, positive = facing us
 mul r4,r8,r9
 mul r5,r6,r11
 sub r4,r4,r5                 @ y
 add r5,r3,r3,lsl #1          @ lamp up left: 3 z + 5 x + 2 y
 add r5,r5,r2,lsl #2
 add r5,r5,r2
 add r5,r5,r4,lsl #1
 add r5,r5,r5,lsr #31
 mov r5,r5,asr #3
 ldmfd sp!,{r1,r2,r3}
 mov r4,r5,asr #1             @ 102400 = straight on, flat
 add r5,r5,r4
 mov r5,r5,asr #1
 cmp r5,#61440
 movgt r5,#61440
 cmp r5,#2048
 movlt r5,#2048
 mov r4,#3840
 mul r4,r3,r4
 add r4,r4,#1024
 orr r5,r5,r4,lsl #16
 str r5,[r1,#4]
 ldmia r0,{r6,r7,r8}
 add r8,r8,#256*256
 mov r9,r8,asr #8             @ depth 256 + z
 sub r10,r9,#128
 cmp r10,#0
 movlt r10,#0
 cmp r10,#255
 movgt r10,#255
 str r10,[r1,#8]
 ldr r10,=recip
 ldr r10,[r10,r9,lsl #2]
 mov r6,r6,asr #4
 mov r7,r7,asr #4
 mul r11,r6,r10
 mov r11,r11,asr #12
 add r11,r11,#120
 mul r12,r7,r10
 mov r12,r12,asr #12
 add r12,r12,#76
 cmp r11,#0
 movlt r11,#0
 cmp r11,#239
 movgt r11,#239
 cmp r12,#0
 movlt r12,#0
 cmp r12,#159
 movgt r12,#159
 orr r11,r11,r12,lsl #16
 str r11,[r1],#12
 add r0,r0,#24
 add r3,r3,#1
 cmp r3,#W
 bne 2b
 add r2,r2,#1
 cmp r2,#HH
 bne 1b
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool
