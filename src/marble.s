@ An Easter Island head under two moving lamps. The picture never changes: every one of its 239 colours is a way of answering to light, mixed anew 60 times a second.
.include "src/gba.inc"
.equ s_resp,EW                @ 239 x 128 answers
.equ s_pal,shared             @ this picture's palette
.equ s_mix,shared+512         @ two lamps x {offset, weight} x 4
rom
.global marble_init,marble_draw,marble_hook
marble_init:
 stmfd sp!,{r4-r6,lr}
 ldr r0,=marbleresp
 ldr r1,=s_resp
 ldr r2,=239*128
 bl copy
 mov r5,#VRAM
 mov r6,#2
1: ldr r0,=marbleimg
 add r1,r5,#48
 mov r4,#160
2: mov r2,#144
 bl copy
 add r1,r1,#96
 subs r4,r4,#1
 bne 2b
 add r5,r5,#0xA000
 subs r6,r6,#1
 bne 1b
 ldr r1,=s_pal
 mov r2,#512
 bl zero
 ldr r0,=lamps
 ldr r1,=VRAM+0x14800
 mov r2,#2048
 bl copy
 ldr r0,=lamppal
 ldr r1,=PAL+0x200
 mov r2,#64
 bl copy
 ldmfd sp!,{r4-r6,lr}
 bx lr
marble_hook:
 cmp r0,#0
 bxeq lr
 ldr r0,=s_pal
 mov r1,#PAL
 mov r2,#16
1: ldmia r0!,{r3-r8,r11,r12}
 stmia r1!,{r3-r8,r11,r12}
 subs r2,r2,#1
 bne 1b
 bx lr
marble_draw:
 stmfd sp!,{r4-r11,lr}
 mov r11,r0
 mov r10,#0
lamp:
 @ the lamps pass each other in front of the face, both up and down
 add r0,r11,r11,lsl #2
 add r0,r0,r10,lsl #9
 add r0,r0,#100
 bl sincos
 ldr r1,=290
 mul r4,r0,r1
 mov r4,r4,asr #14            @ from ear to ear and back, 0 = in front of the nose
 mov r0,r11,lsl #1
 add r0,r0,r11
 add r0,r0,r10,lsl #9
 bl sincos
 mov r5,r0,asr #5             @ +-512
 add r5,r5,#0x460             @ row of lamps, 8 bits
 @ table place and the four shares
 mov r0,r4,lsl #22
 mov r0,r0,lsr #22
 mov r6,r0,lsr #6             @ column 0-15
 and r7,r0,#63                @ share, 6 bits
 mov r8,r5,lsr #8
 and r9,r5,#255
 mov r9,r9,lsr #2
 add r1,r6,#1
 and r1,r1,#15
 ldr r12,=s_mix
 add r12,r12,r10,lsl #5
 rsb r2,r7,#64
 rsb r3,r9,#64
 add r0,r6,r8,lsl #4
 str r0,[r12],#4
 mul r0,r2,r3
 str r0,[r12],#4
 add r0,r1,r8,lsl #4
 str r0,[r12],#4
 mul r0,r7,r3
 str r0,[r12],#4
 add r8,r8,#1
 add r0,r6,r8,lsl #4
 str r0,[r12],#4
 mul r0,r2,r9
 str r0,[r12],#4
 add r0,r1,r8,lsl #4
 str r0,[r12],#4
 mul r0,r7,r9
 str r0,[r12],#4
 @ the lamp itself: a glow, before or behind the head
 mov r0,r4
 bl sincos
 mov r2,#98
 mul r3,r0,r2
 mov r3,r3,asr #14
 add r3,r3,#120-16
 mov r7,r1
 sub r0,r5,#154*4
 mov r0,r0,lsr #3
 rsb r0,r0,#134
 ldr r2,=oamsh+40*8
 add r2,r2,r10,lsl #3
 and r0,r0,#0xFF
 orr r0,r0,#0x2000
 strh r0,[r2]
 mov r3,r3,lsl #23
 mov r3,r3,lsr #23
 orr r3,r3,#0x8000
 strh r3,[r2,#2]
 ldr r0,=576
 add r0,r0,r10,lsl #5
 cmp r7,#0
 orrlt r0,r0,#0x400           @ behind
 strh r0,[r2,#4]
 add r10,r10,#1
 cmp r10,#2
 bne lamp
 far relight
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool
bin marbleimg,../gen/data/marble_img.bin
bin marbleresp,../gen/data/marble_resp.bin
bin lamps,lamps.bin
bin lamppal,lamppal.bin
bin tone,tone.bin
iwram
relight:
 stmfd sp!,{r4-r11,lr}
 ldr r0,=s_resp
 ldr r1,=s_pal+2
 mov r2,#239
1: ldr r12,=s_mix
 .irp o,r10,r11
 mov \o,#0
 .rept 4
 ldmia r12!,{r3,r4}
 ldrb r3,[r0,r3]
 mla \o,r3,r4,\o              @ 8 + 12 bits
 .endr
 mov \o,\o,lsr #12
 .endr
 add r0,r0,#128
 @ lamp 0 warm, lamp 1 blue. a curve for each channel keeps bright spots from burning out
 ldr r9,=tone
 add r10,r10,#5               @ a dark room is never quite dark
 add r11,r11,#9
 add r3,r10,r11,lsr #1
 ldrb r3,[r9,r3]
 mov r4,r10,lsr #1
 add r4,r4,r10,lsr #3
 add r4,r4,r10,lsr #4
 add r4,r4,r11,lsr #1
 add r4,r4,r11,lsr #3
 ldrb r4,[r9,r4]
 mov r5,r11
 add r5,r5,r10,lsr #1
 ldrb r5,[r9,r5]
 orr r3,r3,r4,lsl #5
 orr r3,r3,r5,lsl #10
 strh r3,[r1],#2
 subs r2,r2,#1
 bne 1b
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool
