@ 2048 dots, each on its own spring. Four shapes; every change starts with a bang.
.include "src/gba.inc"
.equ DOTS,EW                  @ x y z and speeds, six halfwords
.equ COUNT,2048
rom
.global dots_init,dots_draw
dots_init:
 stmfd sp!,{r4,lr}
 ldr r0,=DOTS
 ldr r2,=COUNT
 mov r1,#0
1: str r1,[r0],#4
 str r1,[r0],#4
 str r1,[r0],#4
 subs r2,r2,#1
 bne 1b
 ldr r0,=dotpal
 ldr r1,=PAL
 mov r2,#512
 bl copy
 ldr r0,=dotgrad
 bl setgrad
 mov r0,#0
 ldr r1,=lastshape
 mvn r0,#0
 str r0,[r1]
 ldmfd sp!,{r4,lr}
 bx lr
dots_draw:
 stmfd sp!,{r4-r11,lr}
 mov r11,r0
 far clearpage
 mov r9,#0                    @ which shape: 144 frames each
 mov r1,r11
1: subs r1,r1,#144
 addpl r9,r9,#1
 bpl 1b
 ldr r1,=lastshape
 ldr r2,[r1]
 str r9,[r1]
 mov r10,#0
 cmp r2,r9
 beq 2f
 ldr r0,=DOTS                 @ bang: every dot gets a random kick
 ldr r3,=COUNT
 ldr r4,=0x9E3779B1
 mov r5,r9
3: mul r6,r4,r5
 add r5,r6,r3
 eor r5,r5,r5,lsr #15
 mov r7,r5,asr #21            @ +-1024
 strh r7,[r0,#6]
 mov r7,r5,lsl #9
 mov r7,r7,asr #21
 strh r7,[r0,#8]
 mov r7,r5,lsl #20
 mov r7,r7,asr #21
 strh r7,[r0,#10]
 add r0,r0,#12
 subs r3,r3,#1
 bne 3b
2: cmp r9,#3
 beq 4f
 mov r0,r11,lsl #2
 bl sincos
 b 5f
4: mov r0,r11,lsl #3          @ the last one only nods, so it can be read
 bl sincos
 mov r0,r0,asr #2
 mov r1,#16384
 sub r1,r1,#500
5: mov r4,r0,asr #2
 mov r5,r1,asr #2
 cmp r9,#3
 mov r0,r11,lsl #1
 moveq r0,#0
 add r0,r0,#40
 bl sincos
 cmp r9,#3
 moveq r0,#0
 moveq r1,#16384
 mov r0,r0,asr #3             @ lean a little, back and forth
 mov r6,r0
 ldr r7,=4000
 ldr r8,=shapes
 add r8,r8,r9,lsl #13
 far springs
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool
.section .bss
lastshape: .space 4
bin shapes,shapes.bin
bin dotpal,dotpal.bin
bin dotgrad,dotgrad.bin
bin dotpersp,dotpersp.bin
iwram
@ r4 r5 sin cos about y, r6 r7 sin cos about x (12 bits), r8 shape
springs:
 stmfd sp!,{r4-r11,lr}
 str r4,d_s
 str r5,d_c
 str r6,d_s+8
 str r7,d_s+12
 ldr r0,=DOTS
 ldr r1,=COUNT
1: ldmia r0,{r2,r3,r4}        @ y:x  vx:z  vz:vy
 ldr r5,[r8],#4               @ where it wants to be: x y z, 8 bits each
 str r1,d_n
 @ x
 mov r9,r2,lsl #16
 mov r9,r9,asr #16
 mov r6,r3,asr #16
 mov r7,r5,lsl #24
 rsb r7,r9,r7,asr #16
 add r6,r6,r7,asr #5
 sub r6,r6,r6,asr #3
 add r9,r9,r6
 @ y
 mov r10,r2,asr #16
 mov r11,r4,lsl #16
 mov r11,r11,asr #16
 mov r7,r5,lsl #16
 mov r7,r7,asr #24
 rsb r7,r10,r7,lsl #8
 add r11,r11,r7,asr #5
 sub r11,r11,r11,asr #3
 add r10,r10,r11
 @ z
 mov r12,r3,lsl #16
 mov r12,r12,asr #16
 mov r14,r4,asr #16
 mov r7,r5,lsl #8
 mov r7,r7,asr #24
 rsb r7,r12,r7,lsl #8
 add r14,r14,r7,asr #5
 sub r14,r14,r14,asr #3
 add r12,r12,r14
 strh r9,[r0],#2
 strh r10,[r0],#2
 strh r12,[r0],#2
 strh r6,[r0],#2
 strh r11,[r0],#2
 strh r14,[r0],#2
 @ turn
 mov r9,r9,asr #4
 mov r10,r10,asr #4
 mov r12,r12,asr #4
 adr r6,d_s
 ldmia r6,{r1,r2,r3,r4}
 mul r6,r9,r2
 mla r6,r12,r1,r6             @ x
 mul r7,r12,r2
 mul r14,r9,r1
 sub r7,r7,r14
 mov r7,r7,asr #12            @ z
 mul r9,r10,r4
 mul r14,r7,r3
 sub r9,r9,r14                @ y
 mul r14,r7,r4
 mla r14,r10,r3,r14           @ z
 mov r14,r14,asr #16          @ +-128 or more
 add r14,r14,#192
 cmp r14,#384
 bhs 2f
 ldr r7,=dotpersp
 ldr r7,[r7,r14,lsl #2]       @ colour<<24 | zoom
 mov r6,r6,asr #12
 mov r9,r9,asr #12
 mov r12,r7,lsl #8
 mov r12,r12,lsr #8
 mul r10,r6,r12
 mov r10,r10,asr #16
 add r10,r10,#120
 mul r11,r9,r12
 mov r11,r11,asr #16
 add r11,r11,#74
 cmp r10,#239
 bhs 2f
 cmp r11,#159
 bhs 2f
 ldr r3,=G
 ldr r3,[r3,#g_back]
 rsb r11,r11,r11,lsl #4
 add r3,r3,r11,lsl #4
 bic r10,r10,#1
 add r3,r3,r10
 mov r7,r7,lsr #24
 orr r7,r7,r7,lsl #8
 strh r7,[r3]
 strh r7,[r3,#240]
2: ldr r1,d_n
 subs r1,r1,#1
 bne 1b
 ldmfd sp!,{r4-r11,lr}
 bx lr
d_s: .word 0
d_c: .word 0,0,0
d_n: .word 0
.pool
