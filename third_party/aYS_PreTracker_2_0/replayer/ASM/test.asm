; Simple Amiga 500 / 68000 PreTracker 2.0 player example
; Build with vasmm68k_mot using Motorola syntax 

        include "Prt2Player.i"

        section .text,code
        xdef _start
_start:
        bsr main
        rts

main:
        ; Demo takeover: stop multi-tasking. SysBase is the ExecBase
        ; pointer at address 4; -120(a6) is Disable().
        movea.w #4,a0
        movea.l (a0),a6
        jsr -120(a6)                 ; Disable

        ; Initialize the player once.
        prtInit PrtBinPlayer

        ; Generate samples in the 128 KB chip-memory buffer.
        ; d0 = sampleOutBuffer, d1 = PrtData.
        move.l #samplesOut,d0
        move.l #PrtData,d1
        PrtStackSynthGenerateSamples PrtBinPlayer
        ; d0 = songStart; preserve it for PlayInit.
        move.l d0,d2

        ; PlayInit(samplesOut, songStart).
        move.l #samplesOut,d0
        move.l d2,d1
        prtPackPlayInit PrtBinPlayer

        ; Select subsong 0.
        moveq #0,d0
        prtPackSetSong PrtBinPlayer

play_loop:
        bsr pnkWaitVbl
        prtPackPlayTick PrtBinPlayer
        bra.s play_loop

; Wait for the same two VBL positions 
pnkWaitVbl:
wait_for_not_311:
        move.l $dff004,d0
        andi.l #$1ff00,d0
        cmpi.l #$13700,d0
        beq.s wait_for_not_311

wait_for_311:
        move.l $dff004,d0
        andi.l #$1ff00,d0
        cmpi.l #$13700,d0
        bne.s wait_for_311
        rts

        section .rodata,data
        even
PrtBinPlayer:
        incbin "Prt2Player.bin"
        even
PrtData:
        incbin "music.bin"

        section .MEMF_CHIP,data_c
        even
samplesOut:
        ds.b 128*1024
