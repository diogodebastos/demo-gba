@ Fire: a real flow on 30 x 20 cells (buoyancy, swirl, pressure) carries a 120 x 72 picture of heat.
@ The heat IS the picture: every new page is the old one, looked up against the wind.
.include "src/gba.inc"
.equ GW,32
.equ ROWB,GW*4
.equ GSZ,GW*22*4
.equ s_u,shared
.equ s_v,shared+GSZ
.equ s_nu,shared+GSZ*2
.equ s_nv,shared+GSZ*3
.equ s_p,shared+GSZ*4
.equ s_d,shared+GSZ*5
.equ s_ball,shared+GSZ*6      @ x y in pixels
.equ s_glow,s_ball+8          @ 16 directions
rom
.global fire_init,fire_draw
fire_init:
 stmfd sp!,{r4,lr}
 ldr r1,=shared
 ldr r2,=GSZ*6+72
 bl zero
 ldr r1,=s_v                  @ a draught to start with
 ldr r2,=GW*21
 ldr r0,=-1300
1: str r0,[r1],#4
 subs r2,r2,#1
 bne 1b
 ldr r0,=firepal
 ldr r1,=PAL
 mov r2,#512
 bl copy
 ldr r0,=fireball
 ldr r1,=VRAM+0x14800
 mov r2,#4096
 bl copy
 ldmfd sp!,{r4,lr}
 bx lr
fire_draw:
 stmfd sp!,{r4-r11,lr}
 mov r11,r0
 @ the ball swings
 add r0,r11,r11,lsl #1
 bl sincos
 mov r2,#62
 mul r4,r0,r2
 mov r4,r4,asr #14
 add r4,r4,#120
 mul r5,r1,r1
 mov r5,r5,lsr #14
 mov r2,#22
 mul r5,r2,r5
 mov r5,r5,asr #14
 add r5,r5,#50
 ldr r0,=s_ball
 stmia r0,{r4,r5}
 mov r0,r11
 far flow
 far carry
 @ what the ball sees: the heat in 16 directions around it
 ldr r6,=s_ball
 ldmia r6!,{r4,r5}
 ldr r7,=G
 ldr r7,[r7,#g_back]
 mov r8,#0
1: mov r0,r8,lsl #6
 bl sincos
 mov r9,#0
 mov r10,#34
2: mul r2,r0,r10
 add r2,r4,r2,asr #14
 mul r3,r1,r10
 sub r3,r5,r3,asr #14
 cmp r2,#239
 bhs 3f
 cmp r3,#150
 bhs 3f
 rsb r3,r3,r3,lsl #4
 add r3,r7,r3,lsl #4
 ldrb r2,[r3,r2]
 add r9,r9,r2
3: add r10,r10,#7
 cmp r10,#62
 blt 2b
 ldr r2,[r6]
 rsb r3,r2,r9,lsl #6          @ sum of four -> 8 bits fraction
 add r2,r2,r3,asr #2
 str r2,[r6],#4
 add r8,r8,#1
 cmp r8,#16
 bne 1b
 @ 7 rings x 16 directions of ball colours
 sub r6,r6,#64
 ldr r7,=PAL+0x202
 ldr r8,=firepal
 ldr r9,=ringweight
 mov r5,#0
4: ldrb r10,[r9],#1           @ how much of the fire this ring mirrors
 ldrb r12,[r9],#1             @ how blurred: share of the opposite side
 mov r4,#0
5: ldr r0,[r6,r4,lsl #2]
 add r1,r4,#8
 and r1,r1,#15
 ldr r1,[r6,r1,lsl #2]
 sub r1,r1,r0
 mul r2,r1,r12
 add r0,r0,r2,asr #6
 mul r0,r10,r0
 mov r0,r0,lsr #14
 add r0,r0,#6
 cmp r0,#250
 movgt r0,#250
 mov r0,r0,lsl #1
 ldrh r0,[r8,r0]
 strh r0,[r7],#2
 add r4,r4,#1
 cmp r4,#16
 bne 5b
 add r5,r5,#1
 cmp r5,#7
 bne 4b
 ldr r0,=s_ball
 ldmia r0,{r4,r5}
 ldr r2,=oamsh+40*8
 sub r5,r5,#32
 and r5,r5,#0xFF
 orr r5,r5,#0x2000
 strh r5,[r2]
 sub r4,r4,#32
 orr r4,r4,#0xC000
 strh r4,[r2,#2]
 ldr r0,=576
 strh r0,[r2,#4]
 ldmfd sp!,{r4-r11,lr}
 bx lr
ringweight: .byte 26,32, 34,26, 44,18, 56,10, 66,5, 74,0, 60,0
.align 2
.pool
bin firepal,firepal.bin
bin fireball,fireball.bin

iwram
flow:                         @ r0 time
 stmfd sp!,{r4-r11,lr}
 str r0,f_t
 ldr r12,=G
 ldr r11,[r12,#g_back]
 eor r11,r11,#0xA000          @ the picture on the screen
 ldr r10,[r12,#g_seed]
 @ heat rises, and flickers
 ldr r0,=s_u+ROWB+4
 ldr r1,=s_v+ROWB+4
 ldr r2,=4*240+4
 add r2,r11,r2
 mov r3,#20
1: mov r4,#30
2: ldrb r5,[r2]
 ldrb r6,[r2,#-2]
 add r2,r2,#8
 add r5,r5,r6
 add r10,r10,r10,ror #11
 eor r10,r10,r3,lsl #7
 mov r6,r10,asr #24
 mul r7,r6,r5
 ldr r8,[r0]
 sub r8,r8,r8,asr #5
 add r8,r8,r7,asr #9
 str r8,[r0],#4
 ldr r8,[r1]
 sub r8,r8,r8,asr #5
 sub r8,r8,r5,lsr #1
 str r8,[r1],#4
 subs r4,r4,#1
 bne 2b
 add r0,r0,#8
 add r1,r1,#8
 ldr r5,=7*240
 add r2,r2,r5
 subs r3,r3,#1
 bne 1b
 str r10,[r12,#g_seed]
 @ the flow carries itself
 mov r11,#1
3: mov r10,#1
4: add r0,r10,r11,lsl #5
 mov r0,r0,lsl #2
 ldr r1,=s_u
 ldr r2,[r1,r0]
 add r1,r1,#GSZ
 ldr r3,[r1,r0]
 rsb r2,r2,r10,lsl #11        @ 256 x 8 a cell
 rsb r3,r3,r11,lsl #11
 cmp r2,#0
 movlt r2,#0
 cmp r2,#0xF700
 movgt r2,#0xF700
 cmp r3,#0
 movlt r3,#0
 cmp r3,#0xA000
 movgt r3,#0xA000
 mov r4,r2,lsr #11
 mov r5,r3,lsr #11
 add r4,r4,r5,lsl #5
 mov r2,r2,lsl #21
 mov r2,r2,lsr #24            @ fractions, 8 bits
 mov r3,r3,lsl #21
 mov r3,r3,lsr #24
 ldr r1,=s_u
 add r1,r1,r4,lsl #2
 ldr r12,=s_nu
 add r12,r12,r0
 .rept 2
 ldmia r1,{r4,r5}
 add r14,r1,#ROWB
 ldmia r14,{r6,r7}
 sub r5,r5,r4
 mul r8,r5,r2
 add r4,r4,r8,asr #8
 sub r7,r7,r6
 mul r8,r7,r2
 add r6,r6,r8,asr #8
 sub r6,r6,r4
 mul r8,r6,r3
 add r4,r4,r8,asr #8
 str r4,[r12]
 add r1,r1,#GSZ
 add r12,r12,#GSZ
 .endr
 add r10,r10,#1
 cmp r10,#31
 bne 4b
 add r11,r11,#1
 cmp r11,#21
 bne 3b
 @ the ball stands in the way
 ldr r0,=s_ball
 ldmia r0,{r1,r2}
 mov r11,#1
5: mov r10,#1
6: rsb r3,r1,r10,lsl #3
 rsb r4,r2,r11,lsl #3
 mul r5,r3,r3
 mla r5,r4,r4,r5
 cmp r5,#26*26
 bhs 7f
 add r0,r10,r11,lsl #5
 ldr r3,=s_nu
 add r3,r3,r0,lsl #2
 mov r4,#0
 str r4,[r3]
 add r3,r3,#GSZ
 str r4,[r3]
7: add r10,r10,#1
 cmp r10,#31
 bne 6b
 add r11,r11,#1
 cmp r11,#21
 bne 5b
 @ how much flows together in every cell
 ldr r0,=s_nu+ROWB+4
 ldr r1,=s_nv+ROWB+4
 ldr r2,=s_d+ROWB+4
 mov r3,#20
8: mov r4,#30
9: ldr r5,[r0,#4]
 ldr r6,[r0,#-4]
 add r0,r0,#4
 ldr r7,[r1,#ROWB]
 ldr r8,[r1,#-ROWB]
 add r1,r1,#4
 sub r5,r5,r6
 add r5,r5,r7
 sub r5,r5,r8
 mov r5,r5,asr #1
 str r5,[r2],#4
 subs r4,r4,#1
 bne 9b
 add r0,r0,#8
 add r1,r1,#8
 add r2,r2,#8
 subs r3,r3,#1
 bne 8b
 @ pressure that stops it
 mov r12,#8
10: ldr r0,=s_p+ROWB+4
 ldr r2,=s_d+ROWB+4
 mov r3,#20
11: mov r4,#15
 ldr r5,[r0,#-4]
12: .rept 2
 ldr r6,[r0,#4]
 ldr r7,[r0,#ROWB]
 ldr r8,[r0,#-ROWB]
 ldr r9,[r2],#4
 add r5,r5,r6
 add r5,r5,r7
 add r5,r5,r8
 sub r5,r5,r9
 mov r5,r5,asr #2
 str r5,[r0],#4
 .endr
 subs r4,r4,#1
 bne 12b
 add r0,r0,#8
 add r2,r2,#8
 subs r3,r3,#1
 bne 11b
 subs r12,r12,#1
 bne 10b
 @ push the flow by it
 mov r11,#ROWB+4
 mov r3,#20
 ldr r12,=1750
13: mov r4,#30
14: ldr r0,=s_p
 add r0,r0,r11
 ldr r5,[r0,#4]
 ldr r6,[r0,#-4]
 ldr r7,[r0,#ROWB]
 ldr r8,[r0,#-ROWB]
 sub r5,r5,r6
 sub r7,r7,r8
 ldr r0,=s_nu
 ldr r6,[r0,r11]!
 sub r6,r6,r5,asr #1
 add r0,r0,#GSZ
 ldr r8,[r0]
 sub r8,r8,r7,asr #1
 cmp r6,r12
 movgt r6,r12
 cmn r6,r12
 rsblt r6,r12,#0
 cmp r8,r12
 movgt r8,r12
 cmn r8,r12
 rsblt r8,r12,#0
 ldr r0,=s_u
 str r6,[r0,r11]!
 add r0,r0,#GSZ
 str r8,[r0]
 add r11,r11,#4
 subs r4,r4,#1
 bne 14b
 add r11,r11,#8
 subs r3,r3,#1
 bne 13b
 ldmfd sp!,{r4-r11,lr}
 bx lr
f_t: .word 0
.pool

.macro spot to                @ one dot of the old picture, against the wind, a little scattered
 add r12,r5,r4
 mov r11,r12,asr #28
 mov r12,r12,lsl #16
 mov r12,r12,asr #28
 add r11,r1,r11
 add r11,r11,r12,lsl #8
 sub r11,r11,r12,lsl #4
 ldrb \to,[r11]
.endm
carry:
 stmfd sp!,{r4-r11,lr}
 ldr r12,=G
 ldr r0,[r12,#g_back]
 eor r1,r0,#0xA000
 ldr r4,[r12,#g_seed]
 str r4,c_noise
 mov r3,#0                    @ block row
1: mov r2,#0                  @ block column
2: str r2,c_x
 str r3,c_y
 str r0,c_to
 str r1,c_from
 @ wind at the four corners, both parts in one word, sign turned
 ldr r12,=s_u
 add r12,r12,r3,lsl #7
 add r12,r12,r2,lsl #2
 .macro corner to,off
 ldr \to,[r12,#\off]
 ldr r11,[r12,#\off+GSZ]
 add \to,r11,\to,lsl #16
 rsb \to,\to,#0
 .endm
 corner r5,0
 corner r6,4
 corner r7,ROWB
 corner r8,ROWB+4
 sub r7,r7,r5                 @ down the left side
 sub r8,r8,r6                 @ down the right side
 sub r8,r8,r7
 sub r6,r6,r5
 mov r6,r6,lsl #2             @ to the right
 mov r9,r5,lsl #4             @ 4096 a pixel
 mov r7,r7,lsl #2
 str r7,c_down
 str r8,c_twist
 ldr r10,=0x0FFF0FFF
 ldr lr,c_noise
 mov r2,#4
3: mov r5,r9
 mov r3,#4
4: add lr,lr,lr,ror #13
 eor lr,lr,lr,lsr #7
 and r4,lr,r10
 spot r7
 eor r4,r4,r10
 spot r8
 add r7,r7,r8
 subs r7,r7,#10                @ it cools
 movmi r7,#0
 mov r7,r7,lsr #1
 orr r7,r7,r7,lsl #8
 strh r7,[r0,#240]
 strh r7,[r0],#2
 add r1,r1,#2
 add r5,r5,r6
 subs r3,r3,#1
 bne 4b
 ldr r7,c_down
 add r9,r9,r7
 ldr r7,c_twist
 add r6,r6,r7
 add r0,r0,#480-8
 add r1,r1,#480-8
 subs r2,r2,#1
 bne 3b
 str lr,c_noise
 ldr r0,c_to
 ldr r1,c_from
 add r0,r0,#8
 add r1,r1,#8
 ldr r2,c_x
 ldr r3,c_y
 add r2,r2,#1
 cmp r2,#30
 bne 2b
 add r0,r0,#7*240
 add r1,r1,#7*240
 add r3,r3,#1
 cmp r3,#18
 bne 1b
 @ fuel: the bottom 16 lines
 ldr r12,=G
 ldr r4,c_noise
 str r4,[r12,#g_seed]
 ldr r5,f_t2
 add r5,r5,#1
 str r5,f_t2
 ldr r6,=sintab
 mov r2,#8
5: mov r3,#0
6: add r4,r4,r4,ror #13
 eor r4,r4,r4,lsr #7
 sub r7,r3,#60                @ hot in the middle, and in wandering tongues
 mul r8,r7,r7
 mov r8,r8,lsr #4
 rsb r8,r8,#200
 mov r9,r3,lsl #5
 add r9,r9,r5,lsl #4
 mov r9,r9,lsl #22
 add r9,r6,r9,lsr #21
 bic r9,r9,#1
 ldrsh r9,[r9]
 add r8,r8,r9,asr #7
 mov r9,r3,lsl #6
 add r9,r9,r3,lsl #3
 sub r9,r9,r5,lsl #5
 mov r9,r9,lsl #22
 add r9,r6,r9,lsr #21
 bic r9,r9,#1
 ldrsh r9,[r9]
 add r8,r8,r9,asr #8
 add r8,r8,r4,asr #26
 cmp r8,#250
 movgt r8,#250
 cmp r8,#0
 movlt r8,#0
 orr r8,r8,r8,lsl #8
 strh r8,[r0,#240]
 strh r8,[r0],#2
 add r3,r3,#1
 cmp r3,#120
 bne 6b
 add r0,r0,#240
 subs r2,r2,#1
 bne 5b
 ldmfd sp!,{r4-r11,lr}
 bx lr
c_x: .word 0
c_y: .word 0
c_to: .word 0
c_from: .word 0
c_down: .word 0
c_twist: .word 0
c_noise: .word 0
f_t2: .word 0
.pool
