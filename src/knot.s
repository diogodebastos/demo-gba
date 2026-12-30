@ A chrome knot: 312 corners, 624 triangles, a painted room mirrored by the direction every corner faces.
.include "src/gba.inc"
.equ s_vtx,shared             @ 312 x 12
.equ s_tex,shared+4608        @ 64 x 64
rom
.global knot_init,knot_draw
knot_init:
 stmfd sp!,{r4,lr}
 ldr r0,=chrome
 ldr r1,=s_tex
 mov r2,#4096
 bl copy
 ldr r0,=chromepal
 ldr r1,=PAL
 mov r2,#512
 bl copy
 ldr r0,=knotgrad
 bl setgrad
 ldmfd sp!,{r4,lr}
 bx lr
knot_draw:
 stmfd sp!,{r4-r11,lr}
 mov r11,r0
 far clearpage
 add r0,r11,r11,lsl #1
 bl sincos
 mov r4,r0
 mov r5,r1
 mov r0,r11,lsl #1
 add r0,r0,#100
 bl sincos
 mov r6,r0
 mov r7,r1
 ldr r0,=knotpts
 ldr r1,=s_vtx
 ldr r2,=312
 ldr r3,=persp
 far turn
 ldr r0,=s_vtx
 ldr r1,=knotquads
 ldr r2,=312
 mov r3,#1
 ldr r9,=s_tex
 far quads
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool
bin knotpts,knotpts.bin
bin knotquads,knotquads.bin
bin chrome,chrome.bin
bin chromepal,chromepal.bin
bin knotgrad,knotgrad.bin
.global persp
bin persp,persp.bin

iwram
@ r0 points {x y z nx ny nz}, r1 corners out, r2 how many, r3 depth table, r4 r5 sin cos about y, r6 r7 sin cos about x (14 bits)
turn:
 stmfd sp!,{r4-r11,lr}
1: stmfd sp!,{r2}
 ldrsh r8,[r0],#2
 ldrsh r9,[r0],#2
 ldrsh r10,[r0],#2
 mul r11,r8,r5
 mla r11,r10,r4,r11           @ x' 
 mul r12,r10,r5
 mul lr,r8,r4
 sub r12,r12,lr
 mov r12,r12,asr #14          @ z between
 mul r8,r9,r7
 mul lr,r12,r6
 sub r8,r8,lr                 @ y'
 mul r10,r9,r6
 mla r10,r12,r7,r10           @ z'
 mov r11,r11,asr #14
 mov r8,r8,asr #14
 mov r10,r10,asr #14
 add r10,r10,#2048
 mov r10,r10,lsr #4           @ 0-255
 ldr r12,[r3,r10,lsl #2]
 str r10,[r1,#8]
 mul r9,r11,r12
 mov r9,r9,asr #16
 add r9,r9,#120
 mul r10,r8,r12
 mov r10,r10,asr #16
 add r10,r10,#78
 cmp r9,#0
 movlt r9,#0
 cmp r9,#239
 movgt r9,#239
 cmp r10,#0
 movlt r10,#0
 cmp r10,#159
 movgt r10,#159
 orr r9,r9,r10,lsl #16
 str r9,[r1],#4
 ldrsh r8,[r0],#2
 ldrsh r9,[r0],#2
 ldrsh r10,[r0],#2
 mul r11,r8,r5
 mla r11,r10,r4,r11
 mul r12,r10,r5
 mul lr,r8,r4
 sub r12,r12,lr
 mov r12,r12,asr #14
 mul r8,r9,r7
 mul lr,r12,r6
 sub r8,r8,lr
 mov r11,r11,asr #10          @ +-29440
 mov r8,r8,asr #10
 add r11,r11,#32768
 add r8,r8,#32768
 orr r8,r8,r11,lsl #16
 str r8,[r1],#8
 ldmfd sp!,{r2}
 subs r2,r2,#1
 bne 1b
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool
