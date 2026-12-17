state_game:
    setaxy8


    ENGINECALL SE_PPU_ENABLE_RENDERING
    ENGINECALL SE_PPU_FADE_SCREEN_BRIGHTNESS, #0, #15
    @while_1:
        ENGINECALL SE_JOYPAD_GET, #%0100 ; controller 0, pressed
        .a16
        bit #CTRL_B
        bne @exit_while_1 ; exit loop if B is pressed

        brl @while_1
    @exit_while_1:

    ENGINECALL SE_PPU_FADE_SCREEN_BRIGHTNESS, #15, #0
    rts