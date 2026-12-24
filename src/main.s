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
.include "state_game.s"
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

.segment "BSS"
    tmp:        .res 8 ; **use locally**
    b_gamestate: .res 1

    
.segment "HIRAM1"   : far
.segment "HIRAM2"   : far




.segment "CODE"
    main:
        ENGINECALL SE_PPU_CLEAR_PALETTE
        ENGINECALL SE_PPU_SET_SCREEN_BRIGHTNESS, #0


        ENGINECALL SE_CPU_DISABLE_NMI
        ; load music lmao
        seta8
        setxy16
        jsl SPC_BOOT
        ENGINECALL SE_CPU_ENABLE_NMI
        ENGINECALL SE_SNESMOD_DISABLE_AUTOMATIC_UPDATES
        lda #25
        jsl SPC_ALLOCATE_SOUND_REGION

        lda #^sfx_SoundTable
        ldy #.LOWORD(sfx_SoundTable)
        jsl SPC_SET_SOUND_TABLE

        ldx #$3f
        jsl SPC_SET_MODULE_VOLUME

        jsl SPC_PROCESS
        ENGINECALL SE_SNESMOD_ENABLE_AUTOMATIC_UPDATES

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
        ;ENGINECALL SE_PPU_SET_SCROLL, #3, #0, #0

        ENGINECALL SE_PPU_SET_SCREEN_BRIGHTNESS, #15
        ENGINECALL SE_PPU_ENABLE_RENDERING

        @SUPER_EPIc_loop:
            ENGINECALL SE_GPL_WAIT_VSYNC

            setaxy8
            lda tmp + 0
            clc
            adc #4
            sta tmp + 0

            wdm #0
            ENGINECALL SE_GPL_LERP_COLOR_SINGLE, tmp+0, #RGB(31,0,0), #RGB(0,31,31)
            wdm #$ff

            ldx #0
            JSL SE_BASE_ADDRESS + (SE_PPU_SET_PALETTE_COLOR*3)


            ENGINECALL SE_GRAY_LINE
            brl @SUPER_EPIc_loop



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
        .addr state_game

            

