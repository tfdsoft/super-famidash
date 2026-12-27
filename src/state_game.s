state_game:
    setaxy8

    DMA_VRAM (chr_level_bg01_end-chr_level_bg01), chr_level_bg01, $0000


    ENGINECALL SE_PPU_ENABLE_RENDERING
    ENGINECALL SE_PPU_FADE_SCREEN_BRIGHTNESS, #0, #15
    @while_1:
        ENGINECALL SE_JOYPAD_GET, #%0100 ; controller 0, pressed
        .a16
        bit #CTRL_B
        bne @exit_while_1 ; exit loop if B is pressed

        brl @while_1
    @exit_while_1:

    seta8
    setxy16
    lda #3
    jsl SPC_PLAY_SOUND

    lda #1
    sta b_gamestate

    ENGINECALL SE_PPU_FADE_SCREEN_BRIGHTNESS, #15, #0

    rts