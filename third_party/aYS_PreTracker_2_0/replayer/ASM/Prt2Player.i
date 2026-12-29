; Prt2Player.i
; Amiga 68000 assembly interface for Prt2Player.bin
;
; Assembly calling convention:
;   The first macro argument is the address of Prt2Player.bin.
;   d0/d1 contain the other arguments, where applicable.
;   Each macro loads a0, handles the player's stack arguments,
;   calls the player, and cleans up those arguments itself.
;   The macros may change d0/d1/a0; reload arguments as needed.
;
; Example: GenerateSamples(sampleOutBuffer, stackSynthCommands)
;   move.l #samplesOut,d0
;   move.l #stackSynthCommands,d1
;   PrtStackSynthGenerateSamples PrtBinPlayer
;   ; d0 = song start

PRT_INIT_OFFSET              equ 20
PRT_GENERATE_OFFSET          equ 32
PRT_PROGRESS_OFFSET          equ 36
PRT_CHIPRAM_SIZE_OFFSET      equ 40
PRT_PLAY_INIT_OFFSET         equ 44
PRT_SET_SONG_OFFSET          equ 48
PRT_PLAY_SFX_OFFSET          equ 52
PRT_PLAY_TICK_OFFSET         equ 56
PRT_PLAY_STOP_OFFSET         equ 60
PRT_GET_RESTART_OFFSET       equ 64
PRT_GET_CHANNEL_OFFSET       equ 68

; void prtInit(player)
; No stack arguments. The player offset is optional.
prtInit macro
    movea.l #\1,a0
    move.l PRT_INIT_OFFSET(a0),d0
    beq.s prt_init_done\@
    adda.l d0,a0
    jsr (a0)
prt_init_done\@:
endm

; void* PrtStackSynthGenerateSamples(player, sampleOutBuffer, commands)
; d0 = sampleOutBuffer, d1 = commands; returns song start in d0.
PrtStackSynthGenerateSamples macro
    movea.l #\1,a0
    move.l d1,-(sp)
    move.l d0,-(sp)
    adda.l PRT_GENERATE_OFFSET(a0),a0
    jsr (a0)
    addq.l #8,sp
endm

; unsigned short* PrtStackSynthGetProgressAddr(player)
; No stack arguments; returns progress address in d0.
PrtStackSynthGetProgressAddr macro
    movea.l #\1,a0
    adda.l PRT_PROGRESS_OFFSET(a0),a0
    jsr (a0)
endm

; unsigned int PrtStackSynthGetChipramSize(player, commands)
; d0 = commands; returns required byte count in d0.
PrtStackSynthGetChipramSize macro
    movea.l #\1,a0
    move.l d0,-(sp)
    adda.l PRT_CHIPRAM_SIZE_OFFSET(a0),a0
    jsr (a0)
    addq.l #4,sp
endm

; void prtPackPlayInit(player, chipmem, datastream)
; d0 = chipmem, d1 = datastream.
prtPackPlayInit macro
    movea.l #\1,a0
    move.l d1,-(sp)
    move.l d0,-(sp)
    adda.l PRT_PLAY_INIT_OFFSET(a0),a0
    jsr (a0)
    addq.l #8,sp
endm

; void prtPackSetSong(player, songNum)
; d0 = songNum.
prtPackSetSong macro
    movea.l #\1,a0
    move.l d0,-(sp)
    adda.l PRT_SET_SONG_OFFSET(a0),a0
    jsr (a0)
    addq.l #4,sp
endm

; void prtPackPlaySfx(player, sfxNum)
; d0 = sfxNum.
prtPackPlaySfx macro
    movea.l #\1,a0
    move.l d0,-(sp)
    adda.l PRT_PLAY_SFX_OFFSET(a0),a0
    jsr (a0)
    addq.l #4,sp
endm

; void prtPackPlayTick(player)
; No stack arguments.
prtPackPlayTick macro
    movea.l #\1,a0
    adda.l PRT_PLAY_TICK_OFFSET(a0),a0
    jsr (a0)
endm

; void prtPackPlayStop(player)
; No stack arguments.
prtPackPlayStop macro
    movea.l #\1,a0
    adda.l PRT_PLAY_STOP_OFFSET(a0),a0
    jsr (a0)
endm

; unsigned char prtPackPlayGetRestart(player)
; No stack arguments; returns restart flag in d0.
prtPackPlayGetRestart macro
    movea.l #\1,a0
    adda.l PRT_GET_RESTART_OFFSET(a0),a0
    jsr (a0)
endm

; PrtAudChannel* prtPackPlayGetChannel(player, channel)
; d0 = channel; returns channel pointer in d0.
prtPackPlayGetChannel macro
    movea.l #\1,a0
    move.l d0,-(sp)
    adda.l PRT_GET_CHANNEL_OFFSET(a0),a0
    jsr (a0)
    addq.l #4,sp
endm
