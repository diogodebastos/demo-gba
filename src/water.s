@ A pool seen from above. Every cell has a height and a speed; its slope bends the light coming up from the floor.
.include "src/gba.inc"
.equ ROWS,60
.equ s_h,shared               @ (ROWS + 2) x 120 heights
.equ s_old,shared+0x3B00      @ last row before it changed; ends on a multiple of 256
.equ s_lut,shared+0x3C00      @ slope -> brightness bank
.equ SPEED,EW
.equ FLOOR,EW+0x8000          @ 240 x (120 + 2 x 32)
rom
.global water_init,water_draw
water_init:
 stmfd sp!,{r4,lr}
 ldr r1,=s_h
 ldr r2,=0x4000
 bl zero
 ldr r1,=SPEED
 ldr r2,=ROWS*240
 bl zero
 ldr r0,=pool
 ldr r1,=FLOOR
 ldr r2,=240*184
 bl copy
 ldr r0,=waterlut
 ldr r1,=s_lut
 mov r2,#512
 bl copy
 ldr r0,=poolpal
 ldr r1,=PAL
 mov r2,#512
 bl copy
 ldmfd sp!,{r4,lr}
 bx lr
water_draw:
 stmfd sp!,{r4-r11,lr}
 mov r11,r0
 @ rain
 ldr r3,=G
 ldr r3,[r3,#g_pics]
 tst r3,#7
 bne 1f
 bl random
 mov r4,r0,lsr #25            @ 0-127
 cmp r4,#108
 subhs r4,r4,#64
 add r4,r4,#5
 mov r5,r0,lsl #8
 mov r5,r5,lsr #26            @ 0-63
 cmp r5,#50
 subhs r5,r5,#32
 add r5,r5,#4
 ldr r6,=-400
 bl drop
1: @ a finger writes figures of eight
 mov r0,r11,lsl #2
 add r0,r0,r11
 bl sincos
 mov r4,#46
 mul r4,r0,r4
 mov r4,r4,asr #14
 add r4,r4,#60
 mov r0,r11,lsl #3
 add r0,r0,r11,lsl #1
 bl sincos
 mov r5,#20
 mul r5,r0,r5
 mov r5,r5,asr #14
 add r5,r5,#29
 mvn r6,#47
 bl drop
 far ripple
 ldmfd sp!,{r4-r11,lr}
 bx lr
drop:                         @ r4 x, r5 y, r6 push: a soft 7 x 7 dent
 ldr r0,=s_h+240
 rsb r1,r5,r5,lsl #4
 add r0,r0,r1,lsl #4
 add r0,r0,r4,lsl #1
 sub r0,r0,#3*240
 sub r0,r0,#6
 ldr r1,=dent
 mov r2,#7
1: mov r3,#7
2: ldrb r7,[r1],#1
 mul r8,r6,r7
 ldrsh r7,[r0]
 add r7,r7,r8,asr #4
 strh r7,[r0],#2
 subs r3,r3,#1
 bne 2b
 add r0,r0,#226
 subs r2,r2,#1
 bne 1b
 bx lr
dent: .byte 0,0,1,2,1,0,0, 0,2,6,7,6,2,0, 1,6,11,13,11,6,1, 2,7,13,16,13,7,2, 1,6,11,13,11,6,1, 0,2,6,7,6,2,0, 0,0,1,2,1,0,0
.align 2
.pool
bin pool,pool.bin
bin poolpal,poolpal.bin
bin waterlut,waterlut.bin

iwram
.macro cell
 ldrsh r6,[r0,#2]             @ right
 ldrsh r8,[r0,#240]           @ below
 ldrsh r7,[r9]                @ above, as it was
 strh r5,[r9],#2
 add r10,r4,r6
 add r10,r10,r7
 add r10,r10,r8
 sub r10,r10,r5,lsl #2
 ldrsh r11,[r1]
 sub r11,r11,r11,asr #5
 add r11,r11,r10,asr #2       @ pulled towards the neighbours
 strh r11,[r1],#2
 add r10,r5,r11
 strh r10,[r0],#2
 sub r7,r7,r8                 @ slope down the screen
 sub r10,r4,r6                @ slope across
 mov r4,r5
 mov r5,r6
 mov r7,r7,asr #4
 add r14,r3,r7,lsl #8
 sub r14,r14,r7,lsl #4        @ rows of 240
 add r7,r7,r10,asr #4
 mov r10,r10,asr #4
 bic r10,r10,#1
 add r14,r14,r10
 ldrh r10,[r14]
 ldrh r11,[r14,#240]
 and r7,r7,#0xFF
 mov r7,r7,lsl #1
 ldrh r7,[r12,r7]
 add r10,r10,r7
 add r11,r11,r7
 strh r10,[r2]
 strh r11,[r2,#240]
 add r2,r2,#2
 add r3,r3,#2
.endm
ripple:
 stmfd sp!,{r4-r11,lr}
 ldr r1,=s_old
 mov r2,#60
 mov r3,#0
1: str r3,[r1,#0x10]
 add r1,r1,#4
 subs r2,r2,#1
 bne 1b
 ldr r0,=s_h+240
 ldr r1,=SPEED
 ldr r2,=G
 ldr r2,[r2,#g_back]
 add r2,r2,#20*240
 ldr r3,=FLOOR+32*240
 ldr r12,=s_lut
 mov r4,#ROWS
 str r4,w_rows
row:
 ldr r9,=s_old+0x10
 mov r4,#0
 ldrsh r5,[r0]
2: .rept 4
 cell
 .endr
 tst r9,#0xFF
 bne 2b
 mov r4,#0                    @ the walls stay at rest
 strh r4,[r0,#-2]
 strh r4,[r0,#-240]
 add r2,r2,#240
 add r3,r3,#240
 ldr r4,w_rows
 subs r4,r4,#1
 str r4,w_rows
 bne row
 ldmfd sp!,{r4-r11,lr}
 bx lr
w_rows: .word 0
.pool
