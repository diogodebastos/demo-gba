@ A glass on the move. The wine is a disc of 44 x 44 columns; its walls push it when the hand speeds up or slows down.
.include "src/gba.inc"
.equ S,46
.equ s_h,shared               @ heights, 6 bits fraction of a pixel
.equ s_s,shared+S*S*2         @ speeds
.equ s_in,s_s+S*S*2           @ 1 inside the glass
.equ s_off,s_in+S*S+4         @ where the hand is: this picture's, and the one on the screen
.equ LEVEL,66                 @ line of the middle of the surface
rom
.global wine_init,wine_draw,wine_hook
wine_init:
 stmfd sp!,{r4,lr}
 ldr r1,=shared
 ldr r2,=S*S*4
 bl zero
 ldr r0,=winedisc
 ldr r1,=s_in
 ldr r2,=S*S+4
 bl copy
 ldr r1,=s_off
 mov r2,#8
 bl zero
 ldr r0,=glass
 ldr r1,=VRAM
 ldr r2,=38400
 bl copy
 ldr r0,=glass
 ldr r1,=VRAM+0xA000
 ldr r2,=38400
 bl copy
 ldr r0,=winepal
 ldr r1,=PAL
 mov r2,#512
 bl copy
 ldr r0,=winegrad
 bl setgrad
 ldmfd sp!,{r4,lr}
 bx lr
wine_hook:
 cmp r0,#0
 bxeq lr
 ldr r1,=s_off
 ldr r1,[r1]
 rsb r1,r1,#0
 mov r2,#IO
 str r1,[r2,#0x28]
 bx lr
hand:                         @ r0 time -> r0 place, 8 bits
 stmfd sp!,{r4,r5,lr}
 mov r4,r0
 mov r0,r0,lsl #3
 bl sincos
 mov r2,#26
 mul r5,r0,r2
 mov r0,r4,lsl #4
 sub r0,r0,r4
 bl sincos
 mov r2,#13
 mla r5,r0,r2,r5
 mov r0,r5,asr #6
 ldmfd sp!,{r4,r5,lr}
 bx lr
wine_draw:
 stmfd sp!,{r4-r11,lr}
 mov r11,r0
 bl hand
 mov r4,r0
 sub r0,r11,#3
 bl hand
 mov r5,r0
 sub r0,r11,#6
 bl hand
 sub r1,r4,r5,lsl #1          @ how hard it is pushed
 add r0,r0,r1
 ldr r1,=s_off
 str r4,[r1]
 mov r6,r0
 mov r0,r11,lsl #3
 add r0,r0,r11,lsl #1
 bl sincos
 mov r1,r0,asr #10            @ and a little towards us and back
 mov r0,r6
 stmfd sp!,{r0,r1}
 far slosh
 ldmia sp,{r0,r1}
 far slosh
 add sp,sp,#8
 ldr r0,=glass
 ldr r1,=glassfull
 far pour
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool
bin glass,glass.bin
bin glassfull,glassfull.bin
bin winedisc,winedisc.bin
bin winepal,winepal.bin
bin winegrad,winegrad.bin
bin winerim,winerim.bin
iwram
@ r0 push across, r1 push to the front. Two passes: speeds, then heights
slosh:
 stmfd sp!,{r4-r11,lr}
 mov r12,r0
 mov r11,r1
 ldr r0,=s_h+S*2+2
 ldr r1,=s_s+S*2+2
 ldr r2,=s_in+S+1
 mov r3,#S-2
1: mov r4,#S-2
2: ldrb r5,[r2]
 cmp r5,#0
 beq 3f
 ldrsh r5,[r0]
 mov r10,#0
 .macro side in,at,push,op
 ldrb r6,[r2,#\in]
 cmp r6,#0
 ldrshne r7,[r0,#\at]
 subne r7,r7,r5
 addne r10,r10,r7
 \op\()eq r10,r10,\push       @ a wall: nothing flows, but it pushes
 .endm
 side 1,2,r12,sub
 side -1,-2,r12,add
 side S,S*2,r11,sub
 side -S,-S*2,r11,add
 ldrsh r7,[r1]
 sub r7,r7,r7,asr #7
 add r7,r7,r10,asr #1
 strh r7,[r1]
3: add r0,r0,#2
 add r1,r1,#2
 add r2,r2,#1
 subs r4,r4,#1
 bne 2b
 add r0,r0,#4
 add r1,r1,#4
 add r2,r2,#2
 subs r3,r3,#1
 bne 1b
 ldr r0,=s_h
 ldr r1,=s_s
 ldr r3,=S*S/2
 ldr r7,=1150
4: .rept 2
 ldrsh r4,[r0]
 ldrsh r5,[r1],#2
 add r4,r4,r5
 cmp r4,r7
 movgt r4,r7
 cmn r4,r7
 rsblt r4,r7,#0
 strh r4,[r0],#2
 .endr
 subs r3,r3,#1
 bne 4b
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool
@ r0 picture of the empty glass, r1 picture of a glass full of wine. 44 double columns, x 76 .. 163
@ bottom up: wine seen through the glass, then the surface from the near rim to the far one, then empty glass
pour:
 stmfd sp!,{r4-r11,lr}
 str r0,p_empty
 str r1,p_full
 mov r3,#0
5: str r3,p_x
 ldr r12,=G
 ldr r12,[r12,#g_back]
 add r12,r12,#76
 add r12,r12,r3,lsl #1        @ this column in the page
 ldr r10,=winerim
 add r10,r10,r3,lsl #1
 ldrb r4,[r10]                @ nearest row of the disc in this column (counted from the far end)
 ldrb r5,[r10,#1]             @ farthest
 @ line of the surface at the near rim
 ldr r6,=s_h
 add r6,r6,r3,lsl #1
 add r6,r6,#2
 mov r7,#S*2
 mla r6,r7,r4,r6              @ heights of this column, near row
 ldrsh r8,[r6]
 @ y = LEVEL + (row - 22.5) / 2 - height
 mov r9,r4,lsl #5
 add r9,r9,#0xD00
 add r9,r9,#0xA0
 sub r9,r9,r8
 mov r9,r9,asr #6
 mov r11,#118                 @ lowest line of the wine
 @ wine through the glass, r9 .. 118
 ldr r0,p_full
 add r0,r0,#76
 add r0,r0,r3,lsl #1
 mov r7,#240
 mla r2,r7,r11,r12
 mla r0,r7,r11,r0
 sub r1,r11,r9
6: ldrh r8,[r0],#-240
 strh r8,[r2],#-240
 subs r1,r1,#1
 bpl 6b
 mov r11,r9                   @ highest line so far
 @ surface
7: cmp r4,r5
 blt 9f
 ldrsh r8,[r6]
 ldrsh r0,[r6,#-S*2]
 ldrsh r1,[r6,#2]
 ldrsh r3,[r6,#-2]
 sub r6,r6,#S*2
 mov r9,r4,lsl #5
 add r9,r9,#0xD00
 add r9,r9,#0xA0
 sub r9,r9,r8
 mov r9,r9,asr #6
 sub r4,r4,#1
 cmp r9,r11
 bge 7b
 sub r0,r8,r0                 @ slopes -> shine
 sub r1,r1,r3
 add r0,r1,r0,lsl #1
 mov r0,r0,asr #4
 sub r1,r0,#11                @ the lamp shines back from one slope only
 mov r0,r0,asr #1
 add r0,r0,#18
 add r0,r0,r4,lsr #2
 cmp r0,#4
 movlt r0,#4
 cmp r0,#44
 movgt r0,#44
 cmp r1,#4
 movlo r0,#60
 add r0,r0,#176
 orr r0,r0,r0,lsl #8
8: strh r0,[r2],#-240
 sub r11,r11,#1
 cmp r11,r9
 bgt 8b
 b 7b
9: @ empty glass above, up to line 28
 ldr r0,p_empty
 add r0,r0,#76
 ldr r3,p_x
 add r0,r0,r3,lsl #1
 mla r0,r7,r11,r0
 sub r0,r0,#240
 subs r1,r11,#29
10: ldrhge r8,[r0],#-240
 strhge r8,[r2],#-240
 subs r1,r1,#1
 bge 10b
 add r3,r3,#1
 cmp r3,#44
 bne 5b
 ldmfd sp!,{r4-r11,lr}
 bx lr
p_empty: .word 0
p_full: .word 0
p_x: .word 0
.pool
