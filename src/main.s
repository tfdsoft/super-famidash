.include "snes.inc"
.include "sniperengine/se.inc"
;.include "snesmod_dev.s" ; sound driver

.include "header.s"
.include "vectors.s"
.include "registers.s"

.include "reset.s"


;; pretty much everything you want your game to use
;; goes in assets.s
.include "assets.s"



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;  GAMESTATES GO HERE!!!!
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
.include "state_logos.s"
.include "state_titlescreen.s"
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

.segment "BSS"
    b_gamestate: .res 1
    
.segment "HIRAM1"   : far
.segment "HIRAM2"   : far




.segment "CODE"
    main:
        ENGINECALL SE_PPU_CLEAR_PALETTE
        ENGINECALL SE_PPU_SET_SCREEN_BRIGHTNESS, #0

        ; load music lmao
        seta8
        setxy16
        ENGINECALL SE_CPU_DISABLE_NMI
        jsl SPC_BOOT
        ENGINECALL SE_CPU_ENABLE_NMI

        lda #26
        jsl SPC_ALLOCATE_SOUND_REGION

        lda #^sfx_SoundTable
        ldy #.LOWORD(sfx_SoundTable)
        jsl SPC_SET_SOUND_TABLE

        ldx #$3f
        jsl SPC_SET_MODULE_VOLUME

        jsl SPC_PROCESS



        ; SET UP MODE 1
        seta8 ;TODO: replace register numbers with labels
        ENGINECALL SE_PPU_SET_REGISTER, #1, #$02
        ENGINECALL SE_PPU_SET_REGISTER, #2, #$01 ; mode 1
        ENGINECALL SE_PPU_SET_REGISTER, #4, #$71 ; bg1 tilemap: $7000, 64x32
        ENGINECALL SE_PPU_SET_REGISTER, #5, #$79 ; bg2 tilemap: $7800, 64x32
        ENGINECALL SE_PPU_SET_REGISTER, #6, #$68 ; bg3 tilemap: $6800, 32x32 dual
        seta16
        ENGINECALL SE_PPU_SET_REGISTER, #8, #$0600 ; bg chr: $0000, $0000, $6000, (unused)

        ; reset scroll so there's no snapping when fading in
        ENGINECALL SE_PPU_SET_SCROLL, #0, #0, #0
        ENGINECALL SE_PPU_SET_SCROLL, #1, #0, #0
        ENGINECALL SE_PPU_SET_SCROLL, #2, #0, #0
        ENGINECALL SE_PPU_SET_SCROLL, #3, #0, #0



        @loop:
            ENGINECALL SE_PPU_DISABLE_RENDERING
            ENGINECALL SE_OAM_CLEAR

            setaxy8
            lda b_gamestate
            asl
            tax
            
            ; man where was this instruction when i needed it on the nes
            jsr (main_gamestate_jumper, x)

            brl @loop


    main_gamestate_jumper:
        .addr state_logos
        .addr state_titlescreen

            

