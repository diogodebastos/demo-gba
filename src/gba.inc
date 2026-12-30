@ shared names and macros
.syntax unified
.cpu arm7tdmi
.arm
.equ IO,    0x04000000
.equ PAL,   0x05000000
.equ VRAM,  0x06000000
.equ OAM,   0x07000000
.equ EW,    0x02000000        @ big per-scene work area
.equ STATS, 0x0203FFC0        @ read by tools/check.py
@ G: engine state, one struct in fast RAM
.equ g_frame, 0
.equ g_scstart, 4
.equ g_sclen, 8
.equ g_ready, 12              @ frame number at which the scene became visible, -1 while loading
.equ g_flip, 16               @ main asks, interrupt answers
.equ g_back, 20               @ page being drawn
.equ g_grad, 24               @ 160 lines x 8 bytes for palette entries 0-3, or 0
.equ g_hook, 28               @ called in every vertical blank, r0 = 1 if a new picture goes up
.equ g_disp, 32
.equ g_pics, 36
.equ g_scene, 40
.equ g_sbuf, 44
.equ g_row, 48
.equ g_tick, 52
.equ g_seed, 56
.equ g_t, 60
.macro far f
 ldr r12,=\f
 mov lr,pc
 bx r12
.endm
.macro iwram
 .section .iwram,"ax",%progbits
 .arm
 .align 2
.endm
.macro rom
 .text
 .arm
 .align 2
.endm
.macro bin name,file
 .section .rodata
 .align 2
 .global \name
\name: .incbin "build/\file"
 .align 2
.endm
