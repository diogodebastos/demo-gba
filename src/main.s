@ DEMO GBA - boot, scene changes, vertical blank
.include "src/gba.inc"
.section .start,"ax",%progbits
.arm
.global _start
_start: b reset
 .space 188                   @ cartridge header, filled in by gbafix
reset:
 msr cpsr_c,#0x92
 ldr sp,=0x03007FA0
 msr cpsr_c,#0x1F
 ldr sp,=0x03007F00
 mov r10,#IO
 mov r0,#0
 str r0,[r10,#0x208]          @ interrupts off
 mov r0,#0x80
 strh r0,[r10]                @ blank
 ldr r1,=0x4317               @ ROM 3/1 wait states, prefetch on
 ldr r0,=0x04000204
 strh r1,[r0]
 ldr r0,=__iw_load
 ldr r1,=__iw
 ldr r2,=__iw_end
1: ldr r3,[r0],#4
 str r3,[r1],#4
 cmp r1,r2
 blo 1b
 ldr r1,=__bss
 ldr r2,=__bss_end
 mov r3,#0
1: str r3,[r1],#4
 cmp r1,r2
 blo 1b
 ldr r1,=STATS
 mov r2,#16
1: str r3,[r1],#4
 subs r2,r2,#1
 bne 1b
 ldr r9,=G
 mvn r0,#0
 str r0,[r9,#g_ready]
 mov r0,#0x80
 str r0,[r9,#g_disp]
 ldr r0,=0x12345
 str r0,[r9,#g_seed]
 bl oamclear
 bl sound_init
 ldr r0,=isr
 ldr r1,=0x03007FFC
 str r0,[r1]
 mov r0,#8
 strh r0,[r10,#4]             @ vblank interrupt
 add r1,r10,#0x200
 mov r0,#1
 strh r0,[r1]
 strh r0,[r1,#8]

 mov r8,#0                    @ scene
 .ifdef START
 mov r8,#START
 .endif
scene:
 ldr r9,=G
 str r8,[r9,#g_scene]
 mvn r0,#0
 str r0,[r9,#g_ready]
 mov r0,#0
 str r0,[r9,#g_hook]
 str r0,[r9,#g_grad]
 bl vsync                     @ one black frame before touching video memory
 mov r10,#IO
 mov r0,#0
 strh r0,[r10,#0xBA]          @ line DMAs off
 strh r0,[r10,#0xDE]
 ldr r0,=0x24FF               @ fade to black acts on everything
 strh r0,[r10,#0x50]
 ldr r0,=0x0900
 strh r0,[r10,#0x52]
 mov r0,#256                  @ affine background back to 1:1
 strh r0,[r10,#0x20]
 strh r0,[r10,#0x26]
 mov r0,#0
 strh r0,[r10,#0x22]
 strh r0,[r10,#0x24]
 str r0,[r10,#0x28]
 str r0,[r10,#0x2C]
 strh r0,[r10,#0x0C]
 bl oamclear
 @ font and its colours
 ldr r0,=font
 ldr r1,=VRAM+0x14000
 mov r2,#2048
 bl copy
 ldr r0,=fontpal
 ldr r1,=PAL+0x3E0
 mov r2,#32
 bl copy
 ldr r1,=VRAM                 @ both pages empty
 ldr r2,=0x14000
 bl zero
 mov r0,#VRAM
 add r0,r0,#0xA000
 str r0,[r9,#g_back]
 ldr r0,=0x1444               @ mode 4, BG2 + sprites, 1D tiles
 str r0,[r9,#g_disp]
 ldr r7,=scenes
 add r7,r7,r8,lsl #5
 ldr r0,[r7,#12]
 str r0,[r9,#g_sclen]
 stmfd sp!,{r7,r8}
 ldr r0,[r7,#20]              @ its fast code
 ldr r1,=__ov
 ldr r2,[r7,#24]
 cmp r2,#0
 blne copy
 ldr r12,[r7]
 mov lr,pc
 bx r12
 ldmfd sp!,{r7,r8}
 ldr r9,=G
 ldr r0,[r7,#8]
 str r0,[r9,#g_hook]
 mov r6,#1                    @ first picture still to be shown
frame:
 ldr r9,=G
 ldr r0,[r9,#g_frame]
 ldr r1,[r9,#g_scstart]
 sub r0,r0,r1
 ldr r1,[r9,#g_sclen]
 cmp r0,r1
 bge next
 str r0,[r9,#g_t]
 stmfd sp!,{r6,r7,r8}
 ldr r1,[r7,#16]
 bl caption
 ldr r9,=G
 ldr r0,[r9,#g_t]
 ldr r12,[r7,#4]
 ldr r1,=0x04000108           @ stopwatch, 64 cycles a tick
 mov r2,#0
 strh r2,[r1,#2]
 ldr r2,=0x00810000
 str r2,[r1]
 mov lr,pc
 bx r12
 ldr r1,=0x04000108
 ldrh r2,[r1]
 ldr r1,=STATS
 str r2,[r1,#20]
 bl vsync
 ldmfd sp!,{r6,r7,r8}
 ldr r9,=G
 ldr r0,[r9,#g_back]
 eor r0,r0,#0xA000
 str r0,[r9,#g_back]
 ldr r0,[r9,#g_pics]
 add r0,r0,#1
 str r0,[r9,#g_pics]
 cmp r6,#0
 ldrne r0,[r9,#g_frame]
 strne r0,[r9,#g_ready]
 mov r6,#0
 b frame
next:
 ldr r0,[r9,#g_scstart]
 ldr r1,[r9,#g_sclen]
 add r0,r0,r1
 str r0,[r9,#g_scstart]
 .ifndef HOLD
 add r8,r8,#1
 cmp r8,#(scenes_end-scenes)/32
 moveq r8,#0
 .endif
 b scene
.align 2
@ init, draw one picture, vertical blank hook, frames, caption
scenes:
 .word balls_init,balls_draw,balls_hook,576,cap_balls,__load_start_ov_balls,__size_balls,0
 .word marble_init,marble_draw,marble_hook,384,cap_marble,__load_start_ov_marble,__size_marble,0
 .word fire_init,fire_draw,0,576,cap_fire,__load_start_ov_fire,__size_fire,0
 .word sea_init,sea_draw,0,384,cap_sea,__load_start_ov_sea,__size_sea,0
 .word land_init,land_draw,0,576,cap_land,__load_start_ov_land,__size_land,0
 .word wine_init,wine_draw,wine_hook,576,cap_wine,__load_start_ov_wine,__size_wine,0
 .word water_init,water_draw,0,384,cap_water,__load_start_ov_water,__size_water,0
 .word face_init,face_draw,0,576,cap_face,__load_start_ov_face,__size_face,0
 .word cloth_init,cloth_draw,0,576,cap_cloth,__load_start_ov_cloth,__size_cloth,0
 .word wall_init,wall_draw,0,576,cap_wall,__load_start_ov_wall,__size_wall,0
 .word knot_init,knot_draw,0,384,cap_knot,__load_start_ov_knot,__size_knot,0
 .word hair_init,hair_draw,0,576,cap_hair,__load_start_ov_hair,__size_hair,0
 .word stone_init,stone_draw,0,384,cap_stone,__load_start_ov_stone,__size_stone,0
 .word man_init,man_draw,man_hook,576,cap_man,__load_start_ov_man,__size_man,0
 .word dots_init,dots_draw,0,576,cap_dots,__load_start_ov_dots,__size_dots,0
scenes_end:
cap_balls: .asciz "LIVE REFLECTIONS AT 60 FPS"
cap_marble: .asciz "RELIT 60 TIMES A SECOND"
cap_fire: .asciz "FIRE. A LIVE FLUID"
cap_sea: .asciz "OPEN SEA. SIX LIVE WAVES"
cap_land: .asciz "A 256 X 256 WORLD, RAY BY RAY"
cap_wine: .asciz "1500 COLUMNS OF LIVE WINE"
cap_water: .asciz "7200 CELLS OF LIVE WATER"
cap_cloth: .asciz "SILK. 412 THREADS PULLING"
cap_wall: .asciz "24 BRICKS. LIVE PHYSICS"
cap_knot: .asciz "624 TRIANGLES. NO 3D CHIP"
cap_stone: .asciz "3072 CHIPS OF STONE"
cap_face: .asciz "EVERY EXPRESSION ON SPRINGS"
cap_hair: .asciz "1000 YEARS WITHOUT A HAIRCUT"
cap_man: .asciz "HE LEARNED TO RUN BY FALLING"
cap_dots: .asciz "2048 DOTS ON SPRINGS"
.align 2
.pool

@ ask for the picture to go up and sleep until it has
.global vsync
vsync:
 ldr r1,=G
 mov r0,#1
 str r0,[r1,#g_flip]
 ldr r2,=0x04000208
1: mov r0,#0
 strh r0,[r2]                 @ closed between the look and the sleep, so no blank is slept through
 ldr r3,[r1,#g_flip]
 cmp r3,#0
 beq 2f
 mov r3,#IO                   @ just before the blank: stay awake, or the interrupt could slip in ahead of the sleep
 ldrh r3,[r3,#6]
 sub r3,r3,#156
 cmp r3,#5
 movlo r0,#1
 strhlo r0,[r2]
 blo 1b
 stmfd sp!,{r1,r2,lr}
 swi 0x020000
 ldmfd sp!,{r1,r2,lr}
 mov r0,#1
 strh r0,[r2]
 b 1b
2: mov r0,#1
 strh r0,[r2]
 bx lr

.global copy,zero,setgrad
setgrad:                      @ r0 table in ROM. DMA 0 cannot read the cartridge, so it gets a copy
 stmfd sp!,{lr}
 ldr r1,=EW+0x3F000
 ldr r2,=G
 str r1,[r2,#g_grad]
 ldr r2,=161*8
 bl copy
 ldmfd sp!,{pc}
copy:                         @ r0 from, r1 to, r2 bytes (multiple of 4)
 ldr r3,[r0],#4
 str r3,[r1],#4
 subs r2,r2,#4
 bgt copy
 bx lr
zero:                         @ r1 to, r2 bytes
 mov r3,#0
1: str r3,[r1],#4
 subs r2,r2,#4
 bgt 1b
 bx lr
oamclear:
 ldr r1,=oamsh
 mov r2,#128
 mov r3,#0x200
 mov r0,#0
1: str r3,[r1],#4
 str r0,[r1],#4
 subs r2,r2,#1
 bne 1b
 bx lr

.global sincos,random
sincos:                       @ r0 angle, 1024 a turn -> r0 sin, r1 cos, 16384 = 1. Keeps the rest except r2
 ldr r2,=sintab
 mov r0,r0,lsl #22
 add r0,r2,r0,lsr #21
 add r1,r0,#512
 ldrsh r1,[r1]
 ldrsh r0,[r0]
 bx lr
random:                       @ -> r0, uses r1 r2
 ldr r2,=G
 ldr r0,[r2,#g_seed]
 eor r0,r0,r0,lsl #13
 eor r0,r0,r0,lsr #17
 eor r0,r0,r0,lsl #5
 str r0,[r2,#g_seed]
 bx lr

caption:                      @ r0 time, r1 text: a new letter every second frame
 stmfd sp!,{r4,r5,lr}
 mov r2,#0
1: ldrb r3,[r1,r2]
 cmp r3,#0
 addne r2,r2,#1
 bne 1b
 rsb r4,r2,#30                @ centred
 mov r4,r4,lsl #2
 subs r0,r0,#24
 ble 9f
 mov r0,r0,lsr #1
 cmp r0,r2
 movgt r0,r2
 cmp r0,#0
 beq 9f
 ldr r2,=oamsh
2: ldrb r3,[r1],#1
 sub r3,r3,#32
 mov r5,#149
 strh r5,[r2]
 strh r4,[r2,#2]
 add r3,r3,#0x200
 orr r3,r3,#0xF000
 strh r3,[r2,#4]
 add r2,r2,#8
 add r4,r4,#8
 subs r0,r0,#1
 bne 2b
9: ldmfd sp!,{r4,r5,lr}
 bx lr
.pool

iwram
.global isr
isr:
 stmfd sp!,{r4-r11,lr}
 mov r10,#IO
 add r0,r10,#0x200
 ldrh r1,[r0,#2]
 strh r1,[r0,#2]
 ldr r9,=G
 bl sound_swap
 ldr r8,[r9,#g_flip]
 ldr r0,[r9,#g_disp]
 cmp r8,#0
 eorne r0,r0,#0x10
 strne r0,[r9,#g_disp]
 strh r0,[r10]
 mov r1,#0
 str r1,[r9,#g_flip]
 @ sprites
 ldr r0,=oamsh
 mov r1,#OAM
 mov r2,#32
1: ldmia r0!,{r3-r7,r11,r12,lr}
 stmia r1!,{r3-r7,r11,r12,lr}
 subs r2,r2,#1
 bne 1b
 @ background colours line by line
 ldr r0,[r9,#g_grad]
 cmp r0,#0
 beq 2f
 mov r1,#0
 strh r1,[r10,#0xBA]
 mov r3,#PAL
 ldmia r0!,{r1,r2}
 stmia r3,{r1,r2}
 str r0,[r10,#0xB0]
 str r3,[r10,#0xB4]
 ldr r0,=0xA6600002
 str r0,[r10,#0xB8]
2: ldr r12,[r9,#g_hook]
 cmp r12,#0
 movne r0,r8
 movne lr,pc
 bxne r12
 mov r10,#IO
 ldr r9,=G
 @ fade
 ldr r0,[r9,#g_frame]
 add r0,r0,#1
 str r0,[r9,#g_frame]
 ldr r1,[r9,#g_ready]
 cmn r1,#1
 mov r2,#16
 beq 3f
 sub r2,r0,r1
 rsb r2,r2,#16
 ldr r3,[r9,#g_scstart]
 sub r3,r0,r3
 ldr r4,[r9,#g_sclen]
 sub r4,r4,#17
 sub r3,r3,r4
 cmp r2,r3
 movlt r2,r3
 cmp r2,#0
 movlt r2,#0
 cmp r2,#16
 movgt r2,#16
3: strh r2,[r10,#0x54]
 bl sound_mix
 @ numbers for the checker
 ldr r9,=G
 ldr r0,=STATS
 ldr r1,[r9,#g_frame]
 ldr r2,[r9,#g_scene]
 ldr r3,[r9,#g_pics]
 mov r4,#IO
 ldrh r4,[r4,#6]
 ldr r5,[r9,#g_ready]
 stmia r0,{r1-r5}
 ldmfd sp!,{r4-r11,lr}
 bx lr
.pool

@ clear 240 x 160 at the page being drawn
.global clearpage
clearpage:
 stmfd sp!,{r4-r9}
 ldr r0,=G
 ldr r0,[r0,#g_back]
 mov r1,#240
 mov r2,#0
 mov r3,#0
 mov r4,#0
 mov r5,#0
 mov r6,#0
 mov r7,#0
 mov r8,#0
 mov r9,#0
1: .rept 5
 stmia r0!,{r2-r9}
 .endr
 subs r1,r1,#1
 bne 1b
 ldmfd sp!,{r4-r9}
 bx lr
.pool

.section .bss.first,"aw",%nobits
.global shared,oamsh,G
.align 8
shared: .space 18432          @ each scene lays this out as it likes
.section .bss
.align 2
G: .space 64
oamsh: .space 1024
bin sintab,sin.bin
bin recip,recip.bin
bin font,font.bin
bin fontpal,fontpal.bin
