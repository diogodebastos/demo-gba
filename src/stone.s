@ A stone giant made of 3072 flat chips: turned, lit, sorted by depth and laid down from back to front.
.include "src/gba.inc"
.equ COUNT,3072
.equ s_list,shared            @ chips by depth: next, place in the page, colour
.equ s_heads,shared+16384
.equ s_chips,EW               @ place x y z shade, facing x y z, lichen: a byte each
.equ s_out,EW+0x8000          @ {next<<16 | colour, address}
rom
.global stone_init,stone_draw
stone_init:
 stmfd sp!,{r4,lr}
 ldr r0,=moai
 ldr r1,=s_chips
 ldr r2,=COUNT*8
 bl copy
 ldr r0,=stonepal
 ldr r1,=PAL
 mov r2,#512
 bl copy
 ldr r0,=stonegrad
 bl setgrad
 ldmfd sp!,{r4,lr}
 bx lr
stone_draw:
 stmfd sp!,{r4-r11,lr}
 mov r11,r0
 far clearpage
 add r0,r11,r11,lsl #1
 sub r0,r0,#200
 bl sincos
 mov r4,r0,asr #6             @ 256 = 1
 mov r5,r1,asr #6
 mov r0,r11,lsl #2            @ the sun wanders
 bl sincos
 mov r6,r0,asr #7
 mov r7,r1,asr #8
 far chips
 far lay
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool
bin moai,../gen/data/moai.bin
bin stonepal,stonepal.bin
bin stonegrad,stonegrad.bin
iwram
@ r4 r5 sin cos of the turn, r6 r7 direction of the light
chips:
 stmfd sp!,{r4-r11,lr}
 ldr r0,=s_heads
 mov r1,#0
 mov r2,#96
1: str r1,[r0],#4
 subs r2,r2,#1
 bne 1b
 str r6,k_lx
 str r7,k_lz
 ldr r0,=s_chips
 ldr r1,=s_out+8
 mov r2,#1
 ldr r12,=G
 ldr r12,[r12,#g_back]
 str r12,k_page
2: ldr r3,[r0],#4             @ x y z shade
 ldr r6,[r0],#4               @ facing
 mov r7,r6,lsl #24
 mov r7,r7,asr #24            @ nx
 mov r8,r6,lsl #8
 mov r8,r8,asr #24            @ nz
 mul r9,r8,r5
 mul r10,r7,r4
 subs r9,r9,r10               @ towards the back?
 cmp r9,#2560
 bgt skip
 mul r10,r7,r5
 mla r10,r8,r4,r10            @ nx turned, 8 bits
 ldr r11,k_lx
 mul r12,r10,r11              @ light: from above, moving sideways
 mov r12,r12,asr #8
 mov r11,r6,lsl #16
 mov r11,r11,asr #24          @ ny
 sub r12,r12,r11,lsl #6
 sub r12,r12,r11,lsl #5
 sub r12,r12,r9,asr #1
 cmp r12,#0
 movlt r12,#0
 add r12,r12,#3200            @ sky light
 mov r11,r3,asr #24           @ its own shade
 mul r11,r12,r11
 mov r11,r11,lsr #15
 cmp r11,#59
 movgt r11,#59
 add r11,r11,#4
 tst r6,#0xFF000000
 addne r11,r11,#60
 orr r11,r11,r11,lsl #8       @ colour
 mov r7,r3,lsl #24
 mov r7,r7,asr #24
 mov r8,r3,lsl #8
 mov r8,r8,asr #24
 mul r9,r8,r5
 mul r10,r7,r4
 sub r9,r9,r10                @ depth
 mul r10,r7,r5
 mla r10,r8,r4,r10            @ across
 mov r9,r9,asr #8
 ldr r12,=918
 sub r12,r12,r9,lsl #1        @ a little perspective: 1024 = 1
 mul r10,r12,r10
 mov r10,r10,asr #18
 mov r3,r3,lsl #16
 mov r3,r3,asr #24
 mul r3,r12,r3
 mov r3,r3,asr #10
 add r10,r10,#118
 bic r10,r10,#1
 add r3,r3,#78
 cmp r3,#152
 bhs skip
 rsb r3,r3,r3,lsl #4
 add r10,r10,r3,lsl #4
 ldr r3,k_page
 add r10,r10,r3
 @ into its depth
 add r9,r9,#92
 ldr r3,=s_heads
 add r3,r3,r9,lsl #1
 ldrh r7,[r3]
 strh r2,[r3]
 orr r11,r11,r7,lsl #16
 stmia r1,{r10,r11}
 mov r7,r2
skip:
 add r1,r1,#8
 add r2,r2,#1
 ldr r3,=COUNT
 cmp r2,r3
 ble 2b
 ldmfd sp!,{r4-r11,lr}
 bx lr
k_lx: .word 0
k_lz: .word 0
k_page: .word 0
.pool
lay:
 stmfd sp!,{r4-r7}
 ldr r0,=s_heads+380
 ldr r4,=s_heads
 ldr r5,=s_out
1: ldrh r1,[r0],#-2
2: cmp r1,#0
 beq 3f
 add r2,r5,r1,lsl #3
 ldmia r2,{r2,r3}
 strh r3,[r2]
 strh r3,[r2,#2]
 strh r3,[r2,#240]
 strh r3,[r2,#242]
 add r2,r2,#480
 strh r3,[r2]
 strh r3,[r2,#2]
 strh r3,[r2,#240]
 strh r3,[r2,#242]
 mov r1,r3,lsr #16
 b 2b
3: cmp r0,r4
 bhs 1b
 ldmfd sp!,{r4-r7}
 bx lr
.pool
