;;; Pretracker 2.0 C-callable wrapper.
;;; Created by Miguel Mendez in December of 2019.
;;; Updated for PreTracker 2.0 in December of 2026.
;;; This file is public domain.

	section text
	public _prtInit
	public  _prtVBL
	public _getPrtVBL

    include "../../third_party/aYS_PreTracker_2_0/replayer/ASM/Prt2Player.i"

;;; a1 = pointer to Chipmem buffer.
;;; a2 = pointer to Pretracker module.

_prtInit:
	movem.l d0-a6, -(sp)
	movem.l a1-a2, -(sp)

    ; Initialize the player once.
    prtInit PrtBinPlayer

    movem.l (sp)+, a1-a2
    movem.l a1, -(sp)

    ; Generate samples in the 128 KB chip-memory buffer.
    ; d0 = sampleOutBuffer, d1 = PrtData.
    move.l a1,d0
    move.l a2,d1
    PrtStackSynthGenerateSamples PrtBinPlayer

    ; d0 = songStart; preserve it for PlayInit.
    move.l d0,d2

    movem.l (sp)+, a1

    ; PlayInit(samplesOut, songStart).
    move.l a1,d0
    move.l d2,d1
    prtPackPlayInit PrtBinPlayer

    ; Select subsong 0.
    moveq #0,d0
    prtPackSetSong PrtBinPlayer

	movem.l (sp)+, d0-a6
	rts

_getPrtVBL:
        lea	_prtVBL, a0
        move.l	a0,d0
        rts

_prtVBL:
	movem.l d1-a6, -(sp)
    prtPackPlayTick PrtBinPlayer
	movem.l (sp)+, d1-a6
	rts

        section .rodata,data
        even
PrtBinPlayer:
        incbin "../../third_party/aYS_PreTracker_2_0/replayer/ASM/Prt2Player.bin"
