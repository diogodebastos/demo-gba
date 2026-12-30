@ Open sea: six rolling waves summed at 64 x 64 places, then seen from a low flight, column by column.
.include "src/gba.inc"
.equ s_map,shared             @ 64 x 64 x (height<<8 | colour)
.equ s_wave,shared+8192       @ one crest, 256 bytes
.equ s_steps,shared+8448
.equ s_phase,shared+9216
rom
.global sea_init,sea_draw
sea_init:
 stmfd sp!,{r4,lr}
 ldr r0,=crest
 ldr r1,=s_wave
 mov r2,#256
 bl copy
 ldr r0,=seasteps
 ldr r1,=s_steps
 mov r2,#113*4
 bl copy
 ldr r1,=s_phase
 mov r2,#24
 bl zero
 ldr r0,=seapal
 ldr r1,=PAL
 mov r2,#512
 bl copy
 ldr r0,=seasunpal
 ldr r1,=PAL+0x200
 mov r2,#0x1C0
 bl copy
 ldr r0,=seasun
 ldr r1,=VRAM+0x14800
 mov r2,#4096
 bl copy
 ldr r0,=seagrad
 bl setgrad
 ldmfd sp!,{r4,lr}
 bx lr
sea_draw:
 stmfd sp!,{r4-r11,lr}
 mov r11,r0
 @ the waves run by the clock, long ones faster
 ldr r4,=s_phase
 ldr r5,=wavespeed
 mov r6,#6
1: ldr r7,[r5],#4
 mul r8,r7,r11
 str r8,[r4],#4
 subs r6,r6,#1
 bne 1b
 far swell
 mov r0,r11,lsl #1
 bl sincos
 mov r10,r0,asr #8            @ +-64: looks left and right
 mov r0,r10
 bl sincos
 mov r2,r0
 mov r5,r1
 mov r0,r11,lsl #5
 mov r1,#90
 mul r1,r11,r1
 rsb r1,r1,#0
 stmfd sp!,{r0,r1,r2}
 add r0,r11,r11,lsl #2
 bl sincos
 mov r4,r0,asr #13            @ the horizon rolls a little
 add r4,r4,#60
 add r0,r11,r11,lsl #1
 bl sincos
 mov r3,r0,asr #10            @ and we ride the swell
 add r3,r3,#232
 ldmfd sp!,{r0,r1,r2}
 rsb r6,r10,#60*2-10          @ column of the sun, times two
 far seacolumns
 rsb r0,r10,#110-32
 ldr r2,=oamsh+40*8
 ldr r1,=0x2000|18
 strh r1,[r2]
 mov r0,r0,lsl #23
 mov r0,r0,lsr #23
 orr r0,r0,#0xC000
 strh r0,[r2,#2]
 ldr r0,=0x0400|576
 strh r0,[r2,#4]
 ldmfd sp!,{r4-r11,lr}
 bx lr
wavespeed: .word 0x01500000,0x01900000,-0x01D00000,0x02500000,0x02B00000,-0x03500000
.pool
bin crest,crest.bin
bin seasteps,seasteps.bin
bin seapal,seapal.bin
bin seagrad,seagrad.bin
bin seasun,seasun.bin
bin seasunpal,seasunpal.bin

iwram
@ one wave: how often it repeats across and down the 64 places
.macro wave ph,kx,half=0
 .if \kx>=0
 add \ph,\ph,#\kx<<26
 .else
 sub \ph,\ph,#(-(\kx))<<26
 .endif
 ldrb r9,[r6,\ph,lsr #24]
 add r7,r7,r9,lsr #\half
.endm
swell:
 stmfd sp!,{r4-r11,lr}
 ldr r6,=s_wave
 ldr r10,=s_map
 mov r11,#64
1: ldr r12,=s_phase
 ldmia r12,{r0-r5}
 add r0,r0,#1<<26
 add r1,r1,#2<<26
 add r2,r2,#1<<26
 add r3,r3,#3<<26
 add r4,r4,#5<<26
 add r5,r5,#4<<26
 stmia r12,{r0-r5}
 mov r12,#64
2: mov r7,#0
 wave r0,1
 wave r1,-1
 wave r2,2
 wave r3,1
 wave r4,-3,1
 wave r5,5,1
 cmp r11,#64
 ldrbne r8,[r10,#-127]        @ the place in front: its difference is the slope we see
 moveq r8,r7
 sub r8,r7,r8
 add r8,r8,r7,lsr #4
 subs r8,r8,#1
 movmi r8,#0
 cmp r8,#23
 movgt r8,#23
 orr r8,r8,r7,lsl #8
 strh r8,[r10],#2
 subs r12,r12,#1
 bne 2b
 subs r11,r11,#1
 bne 1b
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool
@ r0 x, r1 y (8 bits), r2 sin, r5 cos (14 bits), r3 height, r4 horizon, r6 sun column x 2
seacolumns:
 stmfd sp!,{r4-r11,lr}
 str r6,o_sun
 mov r12,r5
 mov r0,r0,lsl #16
 mov r1,r1,lsl #16
 add r5,r0,r1,lsr #16
 str r5,o_pos
 mov r2,r2,asr #2
 mov r12,r12,asr #2
 mov r5,#3
 mul r6,r12,r5
 mov r6,r6,asr #2
 mul r7,r2,r5
 mov r7,r7,asr #2
 sub r8,r2,r6
 mov r8,r8,lsl #4
 rsb r9,r12,#0
 sub r9,r9,r7
 mov r9,r9,lsl #4
 ldr r10,=1092
 mul r11,r6,r10
 mov r11,r11,asr #12
 mul r6,r7,r10
 mov r6,r6,asr #12
 str r11,o_dx
 str r6,o_dy
 mov r12,#0
 ldr r2,=s_map
column:
 str r12,o_col
 str r8,o_rx
 str r9,o_ry
 @ on the path of the sun the water glitters
 ldr r10,o_sun
 sub r10,r10,r12,lsl #1
 cmp r10,#0
 rsblt r10,r10,#0
 str r10,o_tint
 mov r8,r8,asr #8
 mov r9,r9,asr #8
 add r1,r9,r8,lsl #16
 ldr r0,o_pos
 add r0,r0,r1,lsl #4
 add r0,r0,r1,lsl #3
 ldr r6,=G
 ldr r6,[r6,#g_back]
 add r6,r6,r12,lsl #1
 add r6,r6,#159*240&0xFF00
 add r6,r6,#159*240&0xFF
 mov r5,#160
 ldr r7,=s_steps
 .irp n,10,8,10
 mov r11,#\n
1:
 .rept 4
 and r8,r0,#0x3F00
 and r9,r0,#0x3F000000
 mov r9,r9,lsr #23
 add r9,r9,r8,lsr #1
 ldrh r8,[r2,r9]
 ldr r10,[r7],#4
 sub r9,r3,r8,lsr #10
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
 mov r8,#0
 rsb r9,r5,#160
 add pc,pc,r9,lsl #2
 nop
 .rept 160
 strh r8,[r6],#-240
 .endr
 ldr r8,o_rx
 ldr r9,o_ry
 ldr r11,o_dx
 ldr r12,o_dy
 add r8,r8,r11
 add r9,r9,r12
 ldr r12,o_col
 add r12,r12,#1
 cmp r12,#120
 bne column
 ldmfd sp!,{r4-r11,lr}
 bx lr
post:
 cmp r9,#0
 movlt r9,#0
 ldr r12,o_tint               @ columns away from the sun; the path widens towards us and frays at the waves
 and r8,r8,#0xFF
 sub r12,r12,r9,lsr #2
 sub r12,r12,r8,lsl #1
 cmn r12,#14
 add r8,r8,r10
 addlt r8,r8,#121
 addge r8,r8,#1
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
o_pos: .word 0
o_dx: .word 0
o_dy: .word 0
o_rx: .word 0
o_ry: .word 0
o_col: .word 0
o_sun: .word 0
o_tint: .word 0
.pool
