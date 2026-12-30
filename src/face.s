@ A stone face that moves: one still picture, a net of 340 knots over it, ten ways to pull the net and fifteen springs that do the pulling.
.include "src/gba.inc"
.include "build/face.inc"
.equ s_acc,shared             @ NV x {x y z}, 1/2048 pixel
.equ s_vtx,s_acc+NV*12        @ for the triangles
.equ s_s,s_vtx+(NV+NEXT)*12   @ springs: place, speed, wanted
.equ s_time,s_s+NS*12
.equ s_feel,s_time+4
.equ s_rot,s_feel+4           @ sin and cos of the three turns
rom
.global face_init,face_draw
face_init:
 stmfd sp!,{r4-r8,lr}
 ldr r1,=s_s
 ldr r2,=NS*12+8
 bl zero
 ldr r0,=facefeel
 ldr r1,=s_feel
 str r0,[r1]
 ldr r0,=facetex
 mov r1,#EW
 ldr r2,=256*160
 bl copy
 ldr r0,=facepal
 ldr r1,=PAL
 mov r2,#512
 bl copy
 ldr r0,=facegrad
 bl setgrad
 ldr r0,=faceuv
 ldr r1,=s_vtx+4
 ldr r2,=NV
1: ldr r3,[r0],#4
 str r3,[r1],#12
 subs r2,r2,#1
 bne 1b
 ldmfd sp!,{r4-r8,lr}
 bx lr
face_draw:
 stmfd sp!,{r4-r11,lr}
 mov r11,r0
 @ ---- the springs catch up with the clock
1: ldr r10,=s_time
 ldr r0,[r10]
 cmp r0,r11
 bgt 5f
 ldr r1,[r10,#4]
 ldrh r2,[r1]
 cmp r0,r2
 blt 3f
 add r1,r1,#2                 @ a new feeling
 ldr r3,=s_s+8
 mov r4,#NS
2: ldrsh r5,[r1],#2
 mov r5,r5,lsl #8
 str r5,[r3],#12
 subs r4,r4,#1
 bne 2b
 str r1,[r10,#4]
3: add r0,r0,#1
 str r0,[r10]
 ldr r3,=s_s
 ldr r8,=facespring
 mov r4,#NS
4: ldmia r3,{r5,r6,r7}
 ldrh r0,[r8],#2
 ldrh r1,[r8],#2
 sub r7,r7,r5
 mul r2,r7,r0
 add r2,r2,#128
 mul r7,r6,r1
 add r6,r6,r2,asr #8
 sub r6,r6,r7,asr #8
 add r5,r5,r6
 stmia r3,{r5,r6}
 add r3,r3,#12
 subs r4,r4,#1
 bne 4b
 b 1b
5: ldr r4,=s_s+(NS-5)*12
 ldr r5,=s_rot
 mov r6,#3
6: ldr r0,[r4],#12
 mov r0,r0,asr #11            @ 1024 a turn
 bl sincos
 mov r0,r0,asr #2
 mov r1,r1,asr #2
 stmia r5!,{r0,r1}
 subs r6,r6,#1
 bne 6b
 far stretchface
 far clearpage
 ldr r0,=s_vtx
 ldr r1,=facecells
 ldr r2,=NCELL
 mov r3,#1
 mov r9,#EW
 far quads
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool
bin facerest,facerest.bin
bin faceshapes,faceshapes.bin
bin facecells,facecells.bin
bin faceext,faceext.bin
bin faceuv,faceuv.bin
bin facetex,facetex.bin
bin facepal,facepal.bin
bin facegrad,facegrad.bin
bin facespring,facespring.bin
bin facefeel,facefeel.bin

iwram
stretchface:
 stmfd sp!,{r4-r11,lr}
 ldr r0,=facerest
 ldr r1,=s_acc
 ldr r2,=NV*3/6
1: ldmia r0!,{r3-r8}
 stmia r1!,{r3-r8}
 subs r2,r2,#1
 bne 1b
 @ every expression adds its share
 ldr r0,=faceshapes
 ldr r1,=s_s
 ldr r2,=s_acc
 mov r3,#NS-5
2: ldrh r4,[r0],#2            @ knots it moves
 ldr r5,[r1],#12
 movs r5,r5,asr #8
 addeq r0,r0,r4,lsl #3
 beq 4f
3: ldrh r6,[r0],#2
 ldrsh r7,[r0],#2
 ldrsh r8,[r0],#2
 ldrsh r9,[r0],#2
 add r6,r2,r6
 ldmia r6,{r10,r11,r12}
 mla r10,r7,r5,r10
 mla r11,r8,r5,r11
 mla r12,r9,r5,r12
 stmia r6,{r10,r11,r12}
 subs r4,r4,#1
 bne 3b
4: subs r3,r3,#1
 bne 2b
 @ turn the head
 ldr r0,=s_acc
 ldr r1,=s_vtx
 ldr r2,=NV
5: ldr r12,=s_rot
 ldmia r0!,{r3,r4,r5}
 mov r3,r3,asr #4             @ 7 bits
 mov r4,r4,asr #4
 mov r5,r5,asr #4
 ldmia r12!,{r6,r7}
 mul r8,r3,r7
 mla r8,r5,r6,r8              @ x
 mul r9,r5,r7
 mul r10,r3,r6
 sub r9,r9,r10                @ z
 mov r8,r8,asr #12
 mov r9,r9,asr #12
 ldmia r12!,{r6,r7}
 mul r10,r4,r7
 mul r11,r9,r6
 sub r10,r10,r11              @ y
 mul r11,r4,r6
 mla r11,r9,r7,r11            @ z
 mov r10,r10,asr #12
 mov r11,r11,asr #19
 add r11,r11,#140
 cmp r11,#0
 movlt r11,#0
 cmp r11,#255
 movgt r11,#255
 str r11,[r1,#8]
 ldmia r12,{r6,r7}
 mul r3,r8,r7
 mul r4,r10,r6
 sub r3,r3,r4
 mul r4,r8,r6
 mla r4,r10,r7,r4
 rsb r3,r3,r3,lsl #4          @ 15/16 of the size
 rsb r4,r4,r4,lsl #4
 mov r3,r3,asr #23
 mov r4,r4,asr #23
 adds r3,r3,#120
 movmi r3,#0
 cmp r3,#239
 movgt r3,#239
 adds r4,r4,#134
 movmi r4,#0
 cmp r4,#159
 movgt r4,#159
 orr r3,r3,r4,lsl #16
 str r3,[r1],#12
 subs r2,r2,#1
 bne 5b
 @ eyes and mouth: same places, but the picture under them stays put (or looks around)
 ldr r0,=faceext
 mov r2,#NEXT
 ldr r12,=s_s+(NS-2)*12
 ldr r11,[r12]
 ldr r12,[r12,#12]
6: ldmia r0!,{r3,r4,r5,r6}
 ldr r7,=s_acc
 add r7,r7,r3
 ldmia r7,{r8,r9}
 add r8,r8,r4
 add r9,r9,r5
 cmp r6,#1
 subeq r8,r8,r11,asr #5
 subeq r9,r9,r12,asr #5
 mov r8,r8,asr #3
 movne r8,r6,lsr #16          @ the mouth stretches sideways
 mov r9,r9,asr #3
 mov r9,r9,lsl #16
 mov r9,r9,lsr #16
 orr r9,r9,r8,lsl #16
 ldr r7,=s_vtx
 add r7,r7,r3
 ldr r8,[r7]
 ldr r10,[r7,#8]
 stmia r1!,{r8,r9,r10}
 subs r2,r2,#1
 bne 6b
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool
.equ BIG,1
.include "src/tri.s"
