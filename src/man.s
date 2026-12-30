@ A man of 13 weights, 12 sticks and 11 muscles, 120 steps a second. 30 times a second (every fourth step) a learned controller sets his joints.
@ motion/man.h computes the same numbers; tools/checkman.py compares them.
.include "src/gba.inc"
.equ NP,13
.equ NA,16
.equ HOR,104
.equ GROUND,136<<12
.equ s_p,shared               @ 16 x {x y, x y one step ago}, 12 bits fraction
.equ s_a,s_p+256              @ 16 x push
.equ s_e,s_a+128              @ last error of every joint
.equ s_t,s_e+44               @ where every joint should go
.equ s_ph,s_t+44
.equ s_on,s_ph+4
.equ s_step,s_on+4
.equ s_cam,s_step+4           @ left edge of the picture in the world, pixels
.equ s_which,s_cam+4
.equ s_lines,shared+1024
.equ o_x,0
.equ HEAD,0
.equ NECK,16
.equ HIP,32
rom
.global man_init,man_draw,man_hook
man_init:
 stmfd sp!,{r4-r11,lr}
 ldr r1,=shared
 ldr r2,=1024
 bl zero
 ldr r9,=G
 ldr r0,=0x3541               @ mode 1, BG0 hills, BG2 floor, sprites, a window
 str r0,[r9,#g_disp]
 mov r10,#IO
 ldr r0,=0xE883
 strh r0,[r10,#0x0C]
 ldr r0,=0x188A
 strh r0,[r10,#0x08]
 mov r0,#0
 strh r0,[r10,#0x12]
 mov r8,#HOR
 bl checker
 mov r0,#0x35
 strh r0,[r10,#0x48]
 mov r0,#0x31
 strh r0,[r10,#0x4A]
 ldr r0,=hills
 ldr r1,=VRAM+0x8000
 mov r2,#0x4000
 bl copy
 ldr r1,=VRAM+0xC000+5*64     @ 32 x 8 tiles, one after the other
 mov r2,#0
1: strh r2,[r1],#2
 add r2,r2,#1
 cmp r2,#256
 bne 1b
 ldr r0,=hillpal
 ldr r1,=PAL
 mov r2,#512
 bl copy
 ldr r0,=manpal
 ldr r1,=PAL+0x200
 mov r2,#0x1E0
 bl copy
 ldr r0,=manparts
 ldr r1,=VRAM+0x10000
 mov r2,#160*32
 bl copy
 ldr r0,=shadowtiles
 ldr r1,=VRAM+0x12000
 mov r2,#1024
 bl copy
 ldr r0,=manstart
 ldr r1,=s_p
 mov r2,#256
 bl copy
 ldr r0,=s_on
 mov r1,#1
 str r1,[r0]
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool

fou:                          @ r3 numbers, r1 how many (3 or 5), r2 phase -> r0. a + b cos + c sin + d cos 2 + e sin 2
 stmfd sp!,{r4-r7,lr}
 mov r5,r1
 mov r6,r2
 ldr r4,[r3],#4
 mov r4,r4,lsl #12
1: mov r0,r6
 bl sincos
 mov r1,r1,asr #2
 mov r0,r0,asr #2
 ldr r7,[r3],#4
 mla r4,r7,r1,r4
 ldr r7,[r3],#4
 mla r4,r7,r0,r4
 mov r6,r6,lsl #1
 subs r5,r5,#2
 cmp r5,#1
 bgt 1b
 mov r0,r4,asr #12
 ldmfd sp!,{r4-r7,lr}
 bx lr

targets:
 stmfd sp!,{r4-r11,lr}
 ldr r11,=mannum
 ldr r10,=s_p
 ldr r0,[r10,#NECK]
 ldr r1,[r10,#HIP]
 sub r4,r0,r1
 mov r4,r4,asr #8             @ lean
 ldr r2,[r10,#NECK+8]
 ldr r3,[r10,#HIP+8]
 sub r2,r0,r2
 sub r3,r1,r3
 sub r5,r2,r3
 mov r5,r5,asr #2             @ its change
 mov r6,r3,asr #2             @ speed
 ldr r0,[r11,#19*4]
 sub r7,r4,r0                 @ lean - wanted
 ldr r0,[r11,#20*4]
 mul r8,r7,r0
 mov r8,r8,asr #6
 ldr r0,[r11,#21*4]
 mul r1,r5,r0
 add r8,r8,r1,asr #8          @ for the leg on the ground
 ldr r0,[r11,#23*4]
 sub r0,r6,r0
 ldr r1,[r11,#22*4]
 mul r2,r0,r1
 mov r9,r2,asr #8
 ldr r1,[r11,#24*4]
 mul r2,r4,r1
 add r9,r9,r2,asr #6          @ for the leg in the air
 ldr r10,=s_t
 ldr r0,[r11,#28*4]
 str r0,[r10],#4
 mov r6,#0
2: ldr r0,=s_ph
 ldr r0,[r0]
 mov r5,r0,asr #8
 add r5,r5,r6,lsl #9
 add r3,r11,#1*4
 mov r1,#5
 mov r2,r5
 bl fou
 mov r4,r0
 ldr r0,[r11,#29*4]
 add r0,r0,r5
 bl sincos
 cmp r0,#0
 addgt r4,r4,r9
 suble r4,r4,r8
 stmfd sp!,{r0}
 cmp r4,#300
 movgt r4,#300
 cmn r4,#300
 ldrlt r4,=-300
 str r4,[r10],#4              @ hip
 add r3,r11,#6*4
 mov r1,#5
 mov r2,r5
 bl fou
 cmn r0,#12
 mvngt r0,#11
 cmn r0,#420
 ldrlt r0,=-420
 str r0,[r10],#4              @ knee
 add r3,r11,#11*4
 mov r1,#3
 mov r2,r5
 bl fou
 ldmfd sp!,{r1}
 cmp r1,#0
 bgt 3f
 ldr r1,[r11,#25*4]
 mul r2,r7,r1
 add r0,r0,r2,asr #6
3: cmp r0,#120
 movgt r0,#120
 cmn r0,#120
 mvnlt r0,#119
 add r0,r0,#256
 str r0,[r10],#4              @ foot
 add r6,r6,#1
 cmp r6,#2
 bne 2b
 mov r6,#0
4: ldr r0,=s_ph
 ldr r0,[r0]
 mov r5,r0,asr #8
 add r5,r5,r6,lsl #9
 add r5,r5,#512
 add r3,r11,#14*4
 mov r1,#3
 mov r2,r5
 bl fou
 str r0,[r10],#4              @ shoulder
 mov r0,r5
 bl sincos
 mov r1,r1,asr #2
 ldr r2,[r11,#18*4]
 mul r3,r1,r2
 ldr r0,[r11,#17*4]
 add r0,r0,r3,asr #12
 cmp r0,#10
 movlt r0,#10
 str r0,[r10],#4              @ elbow
 add r6,r6,#1
 cmp r6,#2
 bne 4b
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool

man_draw:
 stmfd sp!,{r4-r11,lr}
 mov r11,r0
 mov r10,#2
1: ldr r9,=s_step
 ldr r8,[r9]
 @ is it time for a ball?
 ldr r7,=throws
 mov r6,#3
2: ldmia r7!,{r0-r5}          @ ball, step, dx dy, vx vy
 cmp r1,r8
 bne 3f
 ldr r12,=s_p
 ldr r1,[r12,#HIP]
 add r2,r1,r2,lsl #12
 ldr r1,[r12,#HIP+4]
 add r3,r1,r3,lsl #12
 add r12,r12,#NP*16
 add r12,r12,r0,lsl #4
 str r2,[r12]
 str r3,[r12,#4]
 sub r2,r2,r4
 sub r3,r3,r5
 str r2,[r12,#8]
 str r3,[r12,#12]
3: subs r6,r6,#1
 bne 2b
 ldr r0,[r7]                  @ the last one switches him off
 cmp r0,r8
 ldreq r1,=s_on
 moveq r0,#0
 streq r0,[r1]
 tst r8,#3
 bleq targets
 far manstep
 ldr r9,=s_step
 ldr r0,[r9]
 add r0,r0,#1
 str r0,[r9]
 subs r10,r10,#1
 bne 1b
 .ifdef HOLD
 ldr r0,=s_p                  @ for the checker
 ldr r1,=EW+0x3F800
 mov r2,#256
 bl copy
 .endif
 @ camera
 ldr r0,=s_p
 ldr r0,[r0,#HIP]
 mov r0,r0,asr #12
 sub r0,r0,#100
 ldr r1,=s_cam
 str r0,[r1]
 mov r10,r0
 @ floor: one world pixel is one pixel in the line he runs on
 ldr r0,=s_which
 ldr r1,[r0]
 eor r1,r1,#1
 str r1,[r0]
 ldr r0,=s_lines
 mov r2,#161*16
 mla r0,r1,r2,r0
 add r0,r0,#HOR*16
 ldr r3,=recip
 mov r4,#1
4: ldr r5,[r3,r4,lsl #2]
 mov r6,r5,lsl #5
 mov r6,r6,lsr #8             @ 32 / line, 8 bits
 strh r6,[r0],#2
 mov r7,#0
 strh r7,[r0],#2
 strh r7,[r0],#2
 strh r7,[r0],#2
 add r7,r10,#120
 mov r7,r7,lsl #8
 mov r8,#120
 mul r9,r6,r8
 sub r7,r7,r9
 str r7,[r0],#4
 mov r7,r6,lsl #6
 rsb r7,r7,#0
 str r7,[r0],#4
 add r4,r4,#1
 cmp r4,#161-HOR
 bne 4b
 @ ---- sprites: 13-17 balls, 20-31 limbs, near ones first, then shadows
 ldr r9,=oamsh
 ldr r8,=limbs
 mov r7,#0
5: ldmia r8!,{r0,r1,r2}       @ a | b<<8 | kind bits, 65536 / length, tile and colours
 ldr r12,=s_p
 and r3,r0,#0xFF
 add r3,r12,r3
 mov r4,r0,lsr #8
 and r4,r4,#0xFF
 add r4,r12,r4
 ldmia r3,{r5,r6}
 ldmia r4,{r3,r4}
 sub r12,r3,r5                @ along the limb
 sub lr,r4,r6
 add r5,r5,r3
 add r6,r6,r4
 mov r12,r12,asr #4
 mov lr,lr,asr #4
 mul r3,r12,r1
 mul r4,lr,r1
 mov r3,r3,asr #16            @ cos, sin, 8 bits
 mov r4,r4,asr #16
 add r12,r9,r7,lsl #5
 strh r3,[r12,#6]
 strh r4,[r12,#14]
 rsb r4,r4,#0
 strh r4,[r12,#22]
 strh r3,[r12,#30]
 mov r5,r5,asr #13            @ middle
 sub r5,r5,r10
 mov r6,r6,asr #13
 add r12,r9,#(40+3)*8
 add r12,r12,r7,lsl #3
 tst r0,#1<<16                @ the wide one: trunk
 moveq r3,#32
 movne r3,#64
 sub r5,r5,r3
 mov r5,r5,lsl #23
 mov r5,r5,lsr #23
 sub r6,r6,#32
 and r6,r6,#0xFF
 orr r6,r6,#0x300
 orrne r6,r6,#0x4000
 orreq r5,r5,#0x8000
 orrne r5,r5,#0xC000
 orr r5,r5,r7,lsl #9
 strh r6,[r12]
 strh r5,[r12,#2]
 strh r2,[r12,#4]
 add r7,r7,#1
 cmp r7,#12
 bne 5b
 @ balls and shadows
 mov r1,#256
 mov r3,#0
 add r12,r9,#12*32            @ zoom 12: 1:1, 13: shadow of the man
 strh r1,[r12,#6]
 strh r3,[r12,#14]
 strh r3,[r12,#22]
 strh r1,[r12,#30]
 add r12,r12,#32
 mov r1,#400
 strh r1,[r12,#6]
 strh r3,[r12,#14]
 strh r3,[r12,#22]
 mov r1,#640
 strh r1,[r12,#30]
 ldr r12,=s_p+NP*16
 mov r7,#0
6: ldmia r12,{r0,r1}
 add r12,r12,#16
 mov r0,r0,asr #12
 mov r1,r1,asr #12
 sub r0,r0,r10
 add r4,r9,#40*8
 add r4,r4,r7,lsl #3
 mov r2,#0x200
 add r5,r0,#16
 cmp r5,#272
 bhs 7f
 sub r1,r1,#16
 cmn r1,#30
 blt 7f
 cmp r1,#159
 bgt 7f
 and r2,r1,#0xFF
7: strh r2,[r4]
 sub r5,r0,#16
 mov r5,r5,lsl #23
 mov r5,r5,lsr #23
 orr r5,r5,#0x8000
 strh r5,[r4,#2]
 ldr r5,=0x7080               @ light balls red, the heavy one iron
 cmp r7,#2
 ldreq r5,=0x8080
 strh r5,[r4,#4]
 @ its shadow
 add r4,r4,#(17)*8
 cmp r2,#0x200
 beq 8f
 ldr r2,=0x4700|(137-32)
 cmp r11,#24
 movlt r2,#0x200
 ldr r6,=576-20
 cmp r11,r6
 movge r2,#0x200
8: strh r2,[r4]
 sub r5,r0,#64
 mov r5,r5,lsl #23
 mov r5,r5,lsr #23
 orr r5,r5,#0xC000
 orr r5,r5,#13<<9
 strh r5,[r4,#2]
 ldr r5,=0xD100
 strh r5,[r4,#4]
 add r7,r7,#1
 cmp r7,#3
 bne 6b
 @ his own
 add r4,r9,#(40+16)*8
 ldr r2,=0x4700|(137-32)
 cmp r11,#24
 movlt r2,#0x200
 ldr r6,=576-20
 cmp r11,r6
 movge r2,#0x200
 strh r2,[r4]
 ldr r12,=s_p
 ldr r0,[r12,#HIP]
 mov r0,r0,asr #12
 sub r0,r0,r10
 sub r5,r0,#64
 mov r5,r5,lsl #23
 mov r5,r5,lsr #23
 orr r5,r5,#0xC000
 orr r5,r5,#13<<9
 strh r5,[r4,#2]
 ldr r5,=0xD100
 strh r5,[r4,#4]
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool
.section .rodata
.align 2
.include "build/man.inc"
bin manparts,manparts.bin
bin manpal,manpal.bin
bin hills,hills.bin
bin hillpal,hillpal.bin
bin mangrad,mangrad.bin

iwram
man_hook:
 stmfd sp!,{r8,lr}
 mov r10,#IO
 mov r1,#0
 strh r1,[r10,#0xBA]
 strh r1,[r10,#0xDE]
 ldr r1,=s_which
 ldr r2,[r1]
 ldr r3,=s_cam
 ldr r3,[r3]
 mov r3,r3,asr #3
 strh r3,[r10,#0x10]          @ hills far away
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
 ldr r1,=mangrad
 mov r2,#PAL
 ldmia r1!,{r4,r5}
 stmia r2,{r4,r5}
 str r1,[r10,#0xD4]
 str r2,[r10,#0xD8]
 ldr r3,=0xA6600002
 str r3,[r10,#0xDC]
 ldmfd sp!,{r8,pc}
.pool
manstep:
 stmfd sp!,{r4-r11,lr}
 ldr r0,=s_a
 mov r1,#0
 mov r2,#32
1: str r1,[r0],#4
 subs r2,r2,#1
 bne 1b
 ldr r0,=s_on
 ldr r0,[r0]
 cmp r0,#0
 beq fly
 @ ---- muscles
 ldr r0,=joints
 mov r1,#0
muscle:
 str r1,j_n
 ldmia r0!,{r1,r2,r3,r4,r5}   @ a b c d, 1/length a-b, 1/length c-d, 1/both, strongest
 str r0,j_next
 str r2,j_ra
 str r3,j_rb
 str r4,j_rr
 str r5,j_max
 ldr r12,=s_p
 and r2,r1,#0xFF
 mov r3,r1,lsr #8
 and r3,r3,#0xFF
 mov r4,r1,lsr #16
 and r4,r4,#0xFF
 mov r5,r1,lsr #24
 ldr r6,=s_a                  @ remember where the pushes go
 add r7,r6,r2,lsr #1
 str r7,j_a
 add r7,r6,r3,lsr #1
 str r7,j_b
 add r7,r6,r4,lsr #1
 str r7,j_c
 add r7,r6,r5,lsr #1
 str r7,j_d
 add r2,r12,r2
 add r3,r12,r3
 add r4,r12,r4
 add r5,r12,r5
 ldmia r2,{r6,r7}
 ldmia r3,{r8,r9}
 sub r6,r8,r6
 sub r7,r9,r7
 ldmia r4,{r8,r9}
 ldmia r5,{r10,r11}
 sub r8,r10,r8
 sub r9,r11,r9
 mov r6,r6,asr #4             @ parent
 mov r7,r7,asr #4
 mov r8,r8,asr #4             @ child
 mov r9,r9,asr #4
 ldr r1,j_n
 ldr r0,=s_t
 ldr r0,[r0,r1,lsl #2]
 ldr r2,=sintab
 mov r0,r0,lsl #22
 add r0,r2,r0,lsr #21
 bic r0,r0,#1
 add r2,r0,#512
 ldrsh r0,[r0]
 ldrsh r2,[r2]
 mov r0,r0,asr #4             @ sin, cos, 10 bits
 mov r2,r2,asr #4
 mul r3,r6,r2
 mla r3,r7,r0,r3
 mov r3,r3,asr #10            @ the parent, turned to where the child should be
 mul r4,r7,r2
 mul r5,r6,r0
 sub r4,r4,r5
 mov r4,r4,asr #10
 mul r5,r8,r3
 mla r5,r9,r4,r5              @ along
 mul r10,r8,r4
 mul r11,r9,r3
 sub r10,r10,r11
 mov r10,r10,asr #8
 ldr r11,j_rr
 mul r12,r10,r11
 mov r10,r12,asr #12          @ sine of the error, 4096 = 1
 cmp r5,#0
 bge 2f
 cmp r10,#0
 mov r10,#4096
 rsblt r10,r10,#0
2: ldr r0,=s_e
 ldr r2,[r0,r1,lsl #2]
 str r10,[r0,r1,lsl #2]
 sub r2,r10,r2
 ldr r0,=mannum
 ldr r3,[r0,#26*4]
 ldr r4,[r0,#27*4]
 mul r5,r10,r3
 mul r11,r2,r4
 mov r5,r5,asr #8
 add r5,r5,r11,asr #4         @ pull
 ldr r3,j_max
 cmp r5,r3
 movgt r5,r3
 cmn r5,r3
 rsblt r5,r3,#0
 ldr r2,j_ra
 ldr r3,j_rb
 mul r10,r5,r3
 mov r10,r10,asr #16          @ on the child
 mul r11,r5,r2
 mov r11,r11,asr #16          @ on the parent
 rsb r9,r9,#0
 mul r0,r9,r3
 mov r0,r0,asr #16
 mul r1,r8,r3
 mov r1,r1,asr #16            @ across the child
 mul r8,r0,r10
 mul r9,r1,r10
 rsb r7,r7,#0
 mul r0,r7,r2
 mov r0,r0,asr #16
 mul r1,r6,r2
 mov r1,r1,asr #16
 mul r6,r0,r11
 mul r7,r1,r11
 .macro push at,x,y,op
 ldr r12,\at
 ldmia r12,{r0,r1}
 \op r0,r0,\x
 \op r1,r1,\y
 stmia r12,{r0,r1}
 .endm
 push j_d,r8,r9,add
 push j_c,r8,r9,sub
 push j_b,r6,r7,sub
 push j_a,r6,r7,add
 ldr r0,j_next
 ldr r1,j_n
 add r1,r1,#1
 cmp r1,#11
 bne muscle
fly:
 ldr r0,=s_p
 ldr r1,=s_a
 ldr r2,=lightness
 mov r3,#NA
1: ldmia r0,{r4,r5,r6,r7}
 sub r6,r4,r6
 sub r7,r5,r7
 sub r6,r6,r6,asr #9
 sub r7,r7,r7,asr #9
 ldmia r1!,{r8,r9}
 ldr r10,[r2],#4
 mov r8,r8,asr #4
 mov r9,r9,asr #4
 mul r11,r8,r10
 mul r12,r9,r10
 add r6,r6,r4
 add r6,r6,r11,asr #8
 add r7,r7,r5
 add r7,r7,r12,asr #8
 add r7,r7,#124
 stmia r0!,{r6,r7}
 stmia r0!,{r4,r5}
 subs r3,r3,#1
 bne 1b
 @ ---- sticks and ground, four times
 mov r0,#4
hold:
 str r0,j_n
 ldr r12,=sticks
 mov r0,#12
2: str r0,j_a
 ldmia r12!,{r0,r1,r2,r3}     @ a | b<<16, length^2 (12 bits), 32768 / length^2, share of a
 ldr r11,=s_p
 add r4,r11,r0,lsr #16
 mov r0,r0,lsl #16
 add r11,r11,r0,lsr #16
 bl pull
 ldr r0,j_a
 subs r0,r0,#1
 bne 2b
 ldr r0,=s_p
 mov r1,#NA
 ldr r2,=GROUND
3: ldr r3,[r0,#4]
 cmp r1,#3                    @ balls are round
 suble r4,r2,#7<<12
 movgt r4,r2
 cmp r3,r4
 ble 4f
 str r4,[r0,#4]
 cmp r1,#3
 ble 4f
 ldr r3,[r0]
 ldr r4,[r0,#8]
 sub r4,r3,r4
 sub r3,r3,r4,asr #1
 str r3,[r0]
4: add r0,r0,#16
 subs r1,r1,#1
 bne 3b
 ldr r0,j_n
 subs r0,r0,#1
 bne hold
 @ ---- balls against him
 mov r0,#0
5: str r0,j_n
 ldr r4,=s_p+NP*16
 add r4,r4,r0,lsl #4
 ldr r5,=s_p
 ldr r1,[r4]
 ldr r2,[r5,#HIP]
 subs r1,r1,r2
 rsbmi r1,r1,#0
 cmp r1,#60<<12
 bge 7f
 mov r1,#0
6: str r1,j_b
 str r4,j_c
 ldr r11,=s_p
 add r11,r11,r1,lsl #4
 ldmia r11,{r5,r6}
 ldmia r4,{r7,r8}
 sub r7,r7,r5
 sub r8,r8,r6
 add r5,r7,#12<<12
 sub r5,r5,#1
 ldr r6,=(24<<12)-1
 cmp r5,r6
 bhs 8f
 add r5,r8,#12<<12
 sub r5,r5,#1
 cmp r5,r6
 bhs 8f
 mov r9,r7,asr #6
 mov r10,r8,asr #6
 mul r2,r9,r9
 mla r2,r10,r10,r2
 cmp r2,#144*4096
 bge 8f
 ldr r0,=ballshare
 ldr r3,j_n
 add r0,r0,r3,lsl #6
 ldr r3,[r0,r1,lsl #2]
 mov r1,#144*4096
 mov r2,#32768/144
 bl pull
8: ldr r1,j_b
 ldr r4,j_c
 add r1,r1,#1
 cmp r1,#NP
 bne 6b
7: ldr r0,j_n
 add r0,r0,#1
 cmp r0,#3
 bne 5b
 ldr r0,=s_ph
 ldr r1,[r0]
 ldr r2,=mannum
 ldr r2,[r2]
 add r1,r1,r2
 str r1,[r0]
 ldmfd sp!,{r4-r11,lr}
 bx lr
j_n: .word 0
j_next: .word 0
j_ra: .word 0
j_rb: .word 0
j_rr: .word 0
j_max: .word 0
j_a: .word 0
j_b: .word 0
j_c: .word 0
j_d: .word 0
.pool
pull:                         @ r11 r4 the two ends, r1 length^2, r2 its inverse, r3 share of the first
 ldmia r11,{r5,r6}
 ldmia r4,{r7,r8}
 sub r9,r7,r5
 sub r10,r8,r6
 mov r0,r9,asr #6
 mul r7,r0,r0
 mov r0,r10,asr #6
 mla r7,r0,r0,r7
 sub r7,r7,r1
 mov r7,r7,asr #4
 mul r0,r7,r2
 mov r0,r0,asr #12
 cmp r0,#1600
 movgt r0,#1600
 cmn r0,#1600
 ldrlt r0,=-1600
 mul r7,r0,r3
 mov r7,r7,asr #8             @ of the first
 sub r0,r0,r7                 @ of the second
 mov r9,r9,asr #4
 mov r10,r10,asr #4
 mul r1,r9,r7
 mul r2,r10,r7
 add r5,r5,r1,asr #8
 add r6,r6,r2,asr #8
 stmia r11,{r5,r6}
 ldmia r4,{r7,r8}
 mul r1,r9,r0
 mul r2,r10,r0
 sub r7,r7,r1,asr #8
 sub r8,r8,r2,asr #8
 stmia r4,{r7,r8}
 bx lr
.pool
