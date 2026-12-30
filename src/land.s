@ Flight over a height map, column by column, near to far.
.include "src/gba.inc"
.equ MAP,EW
.equ s_steps,shared           @ 96 words: zoom<<8 | haze
.equ s_cam,shared+512         @ height of the camera, 8 bits fraction
rom
.global land_init,land_draw
land_init:
 stmfd sp!,{r4,lr}
 ldr r0,=landmap
 ldr r1,=MAP
 mov r2,#0x20000
 bl copy
 ldr r0,=landsteps
 ldr r1,=s_steps
 mov r2,#97*4
 bl copy
 ldr r0,=landpal
 ldr r1,=PAL
 mov r2,#512
 bl copy
 ldr r0,=sunpal
 ldr r1,=PAL+0x200
 mov r2,#0x1C0
 bl copy
 ldr r0,=suntiles
 ldr r1,=VRAM+0x14800
 mov r2,#4096
 bl copy
 ldr r0,=landgrad
 bl setgrad
 ldr r0,=s_cam
 mov r1,#170*256
 str r1,[r0]
 ldmfd sp!,{r4,lr}
 bx lr
land_draw:
 stmfd sp!,{r4-r11,lr}
 mov r11,r0
 @ course: a slow snake
 mov r0,r11
 bl sincos
 mov r10,r0,asr #7            @ +-128
 add r10,r10,#40
 mov r0,r10
 bl sincos
 mov r4,r0                    @ sin, cos of the heading
 mov r5,r1
 @ place: forward all the time, along the snake
 mov r0,r11
 bl sincos
 mov r2,#150
 mul r6,r1,r2                 @ integral of the snake, about
 mov r6,r6,asr #14
 mov r6,r6,lsl #7
 mov r2,#44
 mul r3,r11,r2
 rsb r6,r6,r3                 @ x, 8 bits
 mov r2,#176
 mul r7,r11,r2
 rsb r7,r7,#0                 @ y
 @ ground below and ahead sets the height
 mov r0,r6,lsl #16
 mov r0,r0,lsr #24
 mov r1,r7,lsl #16
 mov r1,r1,lsr #24
 orr r0,r0,r1,lsl #8
 ldr r1,=MAP
 add r0,r1,r0,lsl #1
 ldrh r2,[r0]
 mov r2,r2,lsr #8
 sub r0,r7,#16*256
 mov r0,r0,lsl #16
 mov r0,r0,lsr #24
 mov r3,r6,lsl #16
 mov r3,r3,lsr #24
 orr r0,r3,r0,lsl #8
 add r0,r1,r0,lsl #1
 ldrh r3,[r0]
 mov r3,r3,lsr #8
 cmp r3,r2
 movgt r2,r3
 cmp r2,#64
 movlt r2,#64
 add r2,r2,#52
 ldr r0,=s_cam
 ldr r1,[r0]
 rsb r3,r1,r2,lsl #8
 add r1,r1,r3,asr #4
 str r1,[r0]
 mov r3,r1,lsr #8
 @ bank with the turn: the horizon moves a little
 mov r0,r6
 mov r1,r7
 mov r2,r4
 mov r4,#58
 stmfd sp!,{r10}
 far columns
 ldmfd sp!,{r10}
 @ sun, far away
 add r0,r10,#1024
 sub r0,r0,#30
 mov r0,r0,lsl #22
 mov r0,r0,asr #22
 rsb r0,r0,#120-32
 ldr r2,=oamsh+40*8
 cmp r0,#240
 bge 1f
 cmn r0,#64
 ble 1f
 ldr r1,=0x2000|8
 b 2f
1: mov r1,#0x200
2: strh r1,[r2]
 mov r0,r0,lsl #23
 mov r0,r0,lsr #23
 orr r0,r0,#0xC000
 strh r0,[r2,#2]
 ldr r0,=0x0400|576           @ behind the picture: shows where the land leaves colour 0
 strh r0,[r2,#4]
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool
bin landmap,landmap.bin
bin landsteps,landsteps.bin
bin landpal,landpal.bin
bin landgrad,landgrad.bin
bin sunpal,sunpal.bin
bin suntiles,sun.bin

iwram
@ r0 x, r1 y (8 bits), r2 sin, r5 cos (14 bits), r3 height, r4 horizon
columns:
 stmfd sp!,{r4-r11,lr}
 mov r12,r5
 mov r0,r0,lsl #16
 mov r1,r1,lsl #16
 add r5,r0,r1,lsr #16         @ both places in one word
 str r5,l_pos
 mov r2,r2,asr #2             @ 12 bits
 mov r12,r12,asr #2
 @ ray = forward + k right; forward = (sin,-cos), right = (cos,sin); k = -0.75 .. 0.75 over 120 columns
 mov r5,#3
 mul r6,r12,r5
 mov r6,r6,asr #2             @ 0.75 cos
 mul r7,r2,r5
 mov r7,r7,asr #2             @ 0.75 sin
 sub r8,r2,r6                 @ leftmost x, 12 bits
 mov r8,r8,lsl #4             @ 16 bits
 rsb r9,r12,#0
 sub r9,r9,r7
 mov r9,r9,lsl #4
 ldr r10,=273*4               @ 1/60 in 16 bits
 mul r11,r6,r10
 mov r11,r11,asr #12          @ step x per column, 16 bits
 mul r6,r7,r10
 mov r6,r6,asr #12
 str r11,l_dx
 str r6,l_dy
 mov r12,#0
 ldr r2,=MAP
column:
 str r12,l_col
 str r8,l_rx
 str r9,l_ry
 mov r8,r8,asr #8
 mov r9,r9,asr #8
 add r1,r9,r8,lsl #16         @ one step of the ray
 ldr r0,l_pos
 add r0,r0,r1,lsl #1
 add r0,r0,r1
 ldr r6,=G
 ldr r6,[r6,#g_back]
 add r6,r6,r12,lsl #1
 add r6,r6,#159*240&0xFF00
 add r6,r6,#159*240&0xFF
 mov r5,#160                  @ highest line drawn so far
 ldr r7,=s_steps
 .rept 3
 mov r11,#8
1:
 .rept 4
 and r8,r0,#0xFF00
 add r8,r8,r0,lsr #24
 add r8,r2,r8,lsl #1
 ldrh r8,[r8]
 ldr r10,[r7],#4
 sub r9,r3,r8,lsr #8
 mul r9,r10,r9
 add r9,r4,r9,asr #16
 cmp r9,r5
 bllt post
 add r0,r0,r1
 .endr
 subs r11,r11,#1
 bne 1b
 mov r1,r1,lsl #1
 .endr
 @ sky
 mov r8,#0
 rsb r9,r5,#160
 add pc,pc,r9,lsl #2
 nop
 .rept 160
 strh r8,[r6],#-240
 .endr
 ldr r8,l_rx
 ldr r9,l_ry
 ldr r11,l_dx
 ldr r12,l_dy
 add r8,r8,r11
 add r9,r9,r12
 ldr r12,l_col
 add r12,r12,#1
 cmp r12,#120
 bne column
 ldmfd sp!,{r4-r11,lr}
 bx lr
post:                         @ from line r5 up to line r9, colour r8 + haze r10
 cmp r9,#0
 movlt r9,#0
 add r8,r8,r10
 and r8,r8,#0xFF
 orr r8,r8,r8,lsl #8
 sub r12,r5,r9
 mov r5,r9
 rsb r12,r12,#160
 add pc,pc,r12,lsl #2
 nop
 .rept 160
 strh r8,[r6],#-240
 .endr
 bx lr
l_pos: .word 0
l_dx: .word 0
l_dy: .word 0
l_rx: .word 0
l_ry: .word 0
l_col: .word 0
.pool
