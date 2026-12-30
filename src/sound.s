@ seven sampled voices, stereo, 18157 Hz: 304 samples a frame, 924 cycles each, so the frame and the sound never drift
.include "src/gba.inc"
.equ N,304
.equ VOICES,7
@ voice: 0 sample, 4 place<<12, 8 step, 12 end<<12, 16 loop<<12, 20 loudness<<8, 24 decay/256 a frame, 28 left | right<<16 (0-16)
rom
.global sound_init
sound_init:
 mov r10,#IO
 mov r0,#0x80
 strh r0,[r10,#0x84]
 ldr r0,=0x9A0C               @ FIFO A left, B right, both on timer 0
 strh r0,[r10,#0x82]
 ldr r0,=0x040000A0
 str r0,[r10,#0xC0]
 add r0,r0,#4
 str r0,[r10,#0xCC]
 ldr r1,=voices
 mov r2,#VOICES
 ldr r0,=ins_hat
 ldr r0,[r0]
1: str r0,[r1]
 mov r3,#0
 str r3,[r1,#4]
 str r3,[r1,#8]
 mov r3,#0x7FFFFFFF
 str r3,[r1,#12]
 add r1,r1,#32
 subs r2,r2,#1
 bne 1b
1: ldrh r0,[r10,#6]           @ start in a line that keeps buffer changes far from refills
 cmp r0,#180
 bne 1b
 ldr r0,=0x0080FC64
 add r1,r10,#0x100
 str r0,[r1]
 bx lr
.pool

iwram
.global sound_swap,sound_mix
sound_swap:                   @ r9 G, r10 IO
 ldr r0,[r9,#g_sbuf]
 ldr r1,=sndbuf
 mov r2,#N*2
 mla r1,r0,r2,r1
 eor r0,r0,#1
 str r0,[r9,#g_sbuf]
 mov r2,#0
 strh r2,[r10,#0xC6]
 strh r2,[r10,#0xD2]
 str r1,[r10,#0xBC]
 add r1,r1,#N
 str r1,[r10,#0xC8]
 ldr r2,=0xB640
 strh r2,[r10,#0xC6]
 strh r2,[r10,#0xD2]
 bx lr

sound_mix:
 stmfd sp!,{lr}
 @ ---- score: six frames a row
 ldr r9,=G
 ldr r0,[r9,#g_tick]
 subs r0,r0,#1
 movmi r0,#5
 str r0,[r9,#g_tick]
 bpl mix
 ldr r8,[r9,#g_row]
 ldr r1,=song
 add r7,r1,r8,lsl #3
 add r8,r8,#1
 ldr r2,=songrows
 ldr r2,[r2]
 cmp r8,r2
 movhs r8,#0
 str r8,[r9,#g_row]
 ldr r6,=voices
 ldr r5,=ins_lead
 ldrb r0,[r7]
 mov r4,#0
 bl keyon
 ldrb r0,[r7,#1]              @ the lead again, three rows late, on the other side
 mov r4,#1
 bl keyon
 ldrb r0,[r7,#2]
 mov r4,#2
 bl keyon
 ldrb r0,[r7,#3]
 mov r4,#3
 bl keyon
 ldrb r0,[r7,#4]
 mov r4,#4
 ldrb r1,[r7,#5]
 cmp r1,#0
 movne r4,#5                  @ major chord sample
 mov r3,#4
 bl keyon2
 ldrb r0,[r7,#6]
 cmp r0,#0
 addne r4,r0,#5
 movne r3,#5
 movne r0,#60
 blne keyon2
 ldrb r0,[r7,#7]
 cmp r0,#0
 addne r4,r0,#7
 movne r3,#6
 movne r0,#60
 blne keyon2
 b mix
keyon:
 mov r3,r4
keyon2:                       @ r0 note, r4 instrument, r3 voice, r5 table, r6 voices
 cmp r0,#0
 bxeq lr
 add r1,r5,r4,lsl #5
 add r2,r6,r3,lsl #5
 stmfd sp!,{r7,r8}
 ldr r7,=notes
 ldr r7,[r7,r0,lsl #2]
 ldr r8,[r1,#4]               @ drums play at their own speed
 cmp r8,#0
 movne r7,r8
 str r7,[r2,#8]
 ldr r7,[r1]
 str r7,[r2]
 mov r7,#0
 str r7,[r2,#4]
 ldr r7,[r1,#12]
 str r7,[r2,#12]
 ldr r7,[r1,#16]
 str r7,[r2,#16]
 ldr r7,[r1,#20]
 str r7,[r2,#20]
 ldr r7,[r1,#24]
 str r7,[r2,#24]
 ldr r7,[r1,#28]
 str r7,[r2,#28]
 ldmfd sp!,{r7,r8}
 bx lr
mix:
 ldr r0,=accum
 mov r1,#0
 mov r2,#0
 mov r3,#0
 mov r4,#0
 mov r5,#N/8
1: stmia r0!,{r1-r4}
 stmia r0!,{r1-r4}
 subs r5,r5,#1
 bne 1b
 ldr lr,=voices
 mov r0,#0
 str r0,mixdc
 mov r0,#VOICES
 str r0,mixn
voice:
 ldmia lr,{r1-r8}             @ sample place step end loop loud decay pan
 mul r9,r6,r7
 mov r9,r9,lsr #8
 str r9,[lr,#20]
 mov r6,r6,lsr #8             @ 0-64
 mul r6,r8,r6                 @ both sides in one word
 mov r6,r6,lsr #4
 ldr r7,=0x0FFF0FFF
 and r6,r6,r7
 cmp r6,#0
 beq silent
 ldr r0,mixdc
 add r0,r0,r6
 str r0,mixdc
 ldr r0,=accum
 mov r12,#N/4
2: ldmia r0,{r8-r11}
 .irp a,r8,r9,r10,r11
 ldrb r7,[r1,r2,lsr #12]
 add r2,r2,r3
 cmp r2,r4
 subhs r2,r2,r5
 mla \a,r6,r7,\a
 .endr
 stmia r0!,{r8-r11}
 subs r12,r12,#1
 bne 2b
 str r2,[lr,#4]
silent:
 add lr,lr,#32
 ldr r0,mixn
 subs r0,r0,#1
 str r0,mixn
 bne voice
 @ samples were unsigned: take 128 x loudness off again, limit, split
 ldr r9,=G
 ldr r0,[r9,#g_sbuf]
 ldr r1,=sndbuf
 mov r2,#N*2
 mla r1,r0,r2,r1
 ldr r2,=accum
 ldr r3,mixdc
 mov r3,r3,lsl #7
 mov r4,r3,lsr #16
 mov r3,r3,lsl #16
 mov r3,r3,lsr #16
 mov r5,#N
 add r8,r1,#N
3: ldr r6,[r2],#4
 rsb r7,r4,r6,lsr #16
 mov r6,r6,lsl #16
 rsb r6,r3,r6,lsr #16
 mov r6,r6,asr #7
 mov r7,r7,asr #7
 cmp r6,#127
 movgt r6,#127
 cmn r6,#127
 mvnlt r6,#126
 cmp r7,#127
 movgt r7,#127
 cmn r7,#127
 mvnlt r7,#126
 strb r6,[r1],#1
 strb r7,[r8],#1
 subs r5,r5,#1
 bne 3b
 ldmfd sp!,{pc}
mixdc: .word 0
mixn: .word 0
.pool
.section .bss
.align 2
accum: .space N*4
sndbuf: .space N*4
voices: .space 32*VOICES
.section .rodata
.align 2
.include "build/ins.inc"
bin notes,notes.bin
bin song,song.bin
.global songrows
songrows: .word (songrows-song)/8
