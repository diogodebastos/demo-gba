@ triangles with a 64 x 64 picture on them, straight into the 8-bit page.
@ The two picture coordinates share one register, so one addition moves both.
.ifndef BIG                  @ face.s takes a second copy of all this for a picture 256 wide
.include "src/gba.inc"
.global tl,heads,nexts
.endif
iwram
.macro cswap a,b,c,d
 cmp \a,\c
 bls 1f
 mov r12,\a
 mov \a,\c
 mov \c,r12
 mov r12,\b
 mov \b,\d
 mov \d,r12
1:
.endm
.macro texel to
 .ifdef BIG
 and r1,r12,#0xFF00
 add r1,r1,r12,lsr #24
 .else
 and r1,r14,r12,lsr #4
 add r1,r1,r12,lsr #26
 .endif
 ldrb \to,[r9,r1]
 add r12,r12,r8
.endm
@ corners: r3 r5 r7 = y<<16|x (all on the screen), r4 r6 r8 = u<<16|v (6.10 each). r9 = picture
.ifndef BIG
.global tri,quads
.endif
tri:
 stmfd sp!,{r4-r11,lr}
 cswap r3,r4,r5,r6
 cswap r5,r6,r7,r8
 cswap r3,r4,r5,r6
 mov r0,r3,lsr #16
 rsb r1,r0,r5,lsr #16         @ height of a-b
 rsbs r2,r0,r7,lsr #16        @ height of a-c, the long side
 beq out
 sub r10,r5,r3
 mov r10,r10,lsl #16
 mov r10,r10,asr #16
 sub r11,r7,r3
 mov r11,r11,lsl #16
 mov r11,r11,asr #16
 mul r12,r10,r2
 mul lr,r11,r1
 subs r12,r12,lr              @ twice the area, with sign
 beq out
 ldr r0,=tl
 stmia r0,{r1,r2,r3,r4,r5,r7,r10,r11}
 rsbmi lr,r12,#0
 movpl lr,r12
 ldr r0,=recip
 cmp lr,#4096
 movhs lr,lr,lsr #4
 ldr r0,[r0,lr,lsl #2]
 movhs r0,r0,lsr #4
 .ifdef BIG
 cmp lr,#4
 .else
 cmp lr,#14                    @ slivers get one flat colour
 .endif
 movlo r0,#0
 cmp r12,#0
 rsbmi r0,r0,#0
 @ change of u and v per pixel to the right
 mov r3,r6,lsr #16
 sub r3,r3,r4,lsr #16
 mov r5,r8,lsr #16
 sub r5,r5,r4,lsr #16
 mul r7,r3,r2
 mul lr,r5,r1
 sub r7,r7,lr
 smull lr,r12,r7,r0
 mov r10,lr,lsr #16
 orr r10,r10,r12,lsl #16      @ du
 mov r4,r4,lsl #16
 mov r6,r6,lsl #16
 mov r8,r8,lsl #16
 mov r3,r6,lsr #16
 sub r3,r3,r4,lsr #16
 mov r6,r8,lsr #16
 sub r6,r6,r4,lsr #16
 mul r7,r3,r2
 mul lr,r6,r1
 sub r7,r7,lr
 smull lr,r12,r7,r0
 mov r11,lr,lsr #16
 orr r11,r11,r12,lsl #16      @ dv
 add r8,r11,r10,lsl #16
 @ down the long side
 ldr r0,=recip
 ldr r12,[r0,r2,lsl #2]
 mov lr,r12,lsr #1
 mul r7,r5,lr
 mov r7,r7,asr #15
 mul r3,r6,lr
 mov r3,r3,asr #15
 add r7,r3,r7,lsl #16
 ldr r2,=tl
 ldmia r2,{r1,r2,r3,r6,r10,r11}  @ dy1 dy2 a uv b c
 ldr r4,=tl
 ldr r4,[r4,#28]
 mov lr,r3,lsl #16
 add r2,lr,#0x8000            @ x on the long side
 mul r5,r12,r4
 mov r4,r2                    @ x on the short side
 ldr r12,=G
 ldr r12,[r12,#g_back]
 mov lr,r3,lsr #16
 rsb lr,lr,lr,lsl #4
 add r0,r12,lr,lsl #4         @ line
 mov r3,r5                    @ slope of the long side
 cmp r1,#0
 beq 1f
 ldr r5,=recip
 ldr r5,[r5,r1,lsl #2]
 ldr r12,=tl
 ldr r12,[r12,#24]
 mul r5,r12,r5
 bl half
1: ldr r12,=tl
 ldr r10,[r12,#16]
 ldr r11,[r12,#20]
 mov r1,r11,lsr #16
 subs r1,r1,r10,lsr #16
 beq out
 ldr r5,=recip
 ldr r5,[r5,r1,lsl #2]
 sub r12,r11,r10
 mov r12,r12,lsl #16
 mov r12,r12,asr #16
 mul r5,r12,r5
 mov r4,r10,lsl #16
 add r4,r4,#0x8000
 bl half
out:
 ldmfd sp!,{r4-r11,lr}
 bx lr
@ r0 line, r1 lines, r2 r3 long side, r4 r5 short side, r6 r7 uv on the long side, r8 uv per pixel, r9 picture
half:
 stmfd sp!,{lr}
line:
 mov r10,r2,asr #16
 rsbs r11,r10,r4,asr #16
 movge r12,r6
 addlt r10,r10,r11
 rsblt r11,r11,#0
 mullt r12,r11,r8
 rsblt r12,r12,r6
 cmp r11,#0
 beq 9f
 stmfd sp!,{r1,r3,r7}
 mov r14,#0xFC0
 add r10,r0,r10
 tst r10,#1
 beq 1f
 ldrh r3,[r10,#-1]!
 and r3,r3,#0xFF
 texel r7
 orr r3,r3,r7,lsl #8
 strh r3,[r10],#2
 sub r11,r11,#1
1: subs r11,r11,#2
 bmi 3f
2: texel r3
 texel r7
 orr r3,r3,r7,lsl #8
 strh r3,[r10],#2
 subs r11,r11,#2
 bpl 2b
3: tst r11,#1
 beq 4f
 ldrh r7,[r10]
 and r7,r7,#0xFF00
 texel r3
 orr r3,r3,r7
 strh r3,[r10]
4: ldmfd sp!,{r1,r3,r7}
9: add r0,r0,#240
 add r2,r2,r3
 add r4,r4,r5
 add r6,r6,r7
 subs r1,r1,#1
 bne line
 ldmfd sp!,{pc}
.pool

@ quads: r0 corners {y<<16|x, u<<16|v, depth 0-255}, r1 list of four byte offsets each, r2 how many, r3 = 1 to drop the ones facing away, r9 picture
@ sorted into 256 depths, far ones first
quads:
 stmfd sp!,{r4-r11,lr}
 ldr r4,=heads
 mov r5,#0
 mov r6,#128
1: str r5,[r4],#4
 subs r6,r6,#1
 bne 1b
 ldr r4,=heads
 ldr r5,=nexts
 mov r6,#1
 str r1,[r4,#-4]              @ remembered for the second half
2: ldrh r7,[r1],#2
 ldrh r8,[r1],#2
 ldrh r10,[r1],#2
 ldrh r11,[r1],#2
 add r7,r7,r0
 add r8,r8,r0
 add r10,r10,r0
 add r11,r11,r0
 ldr r12,[r7,#8]
 ldr lr,[r10,#8]
 add r12,r12,lr
 bic r12,r12,#1               @ (depth a + depth c) / 2, as a halfword offset
 cmp r3,#0
 beq 3f
 ldr r7,[r7]
 ldr r8,[r8]
 ldr r10,[r10]
 ldr r11,[r11]
 stmfd sp!,{r0,r1}
 sub r7,r10,r7                @ a-c
 sub r8,r11,r8                @ b-d
 mov r0,r7,lsl #16
 mov r0,r0,asr #16
 sub r7,r7,r0
 mov r7,r7,asr #16
 mov r1,r8,lsl #16
 mov r1,r1,asr #16
 sub r8,r8,r1
 mov r8,r8,asr #16
 mul r10,r0,r8
 mul r11,r7,r1
 cmp r10,r11
 ldmfd sp!,{r0,r1}
 ble 4f
3: ldrh lr,[r4,r12]
 strh r6,[r4,r12]
 mov r7,r6,lsl #1
 strh lr,[r5,r7]
4: add r6,r6,#1
 subs r2,r2,#1
 bne 2b
 ldr r1,[r4,#-4]
 ldr r2,=510
5: ldr r4,=heads
 ldrh r6,[r4,r2]
6: cmp r6,#0
 beq 7f
 stmfd sp!,{r0,r1,r2,r6}
 sub r6,r6,#1
 add r1,r1,r6,lsl #3
 ldrh r7,[r1]
 ldrh r8,[r1,#2]
 ldrh r10,[r1,#4]
 ldrh r11,[r1,#6]
 add r7,r7,r0
 add r8,r8,r0
 add r10,r10,r0
 add r11,r11,r0
 stmfd sp!,{r7,r10,r11}
 ldmia r7,{r3,r4}
 ldmia r8,{r5,r6}
 ldmia r10,{r7,r8}
 bl tri
 ldmfd sp!,{r7,r10,r11}
 ldmia r7,{r3,r4}
 ldmia r10,{r5,r6}
 ldmia r11,{r7,r8}
 bl tri
 ldmfd sp!,{r0,r1,r2,r6}
 ldr r5,=nexts
 mov r6,r6,lsl #1
 ldrh r6,[r5,r6]
 b 6b
7: subs r2,r2,#2
 bpl 5b
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool
.ifndef BIG
.section .bss
.align 2
tl: .space 32
 .space 4
heads: .space 512
nexts: .space 388*2
.endif
