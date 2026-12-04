.segment "CODE"
    state_logos:
        setaxy8

        wdm #0
        ENGINECALL SE_PPU_DISABLE_RENDERING

        DMA_VRAM (chr_font_pusab_2bpp_end-chr_font_pusab_2bpp), chr_font_pusab_2bpp, $6100
        DMA_VRAM (chr_logos_2bpp_end-chr_logos_2bpp), chr_logos_2bpp, $6400
        DMA_VRAM (map_boot_end-map_boot), map_boot, $6800
        ENGINECALL SE_PPU_SET_PALETTE_SET, #.loword(pal_boot), #^pal_boot, #0


        ENGINECALL SE_PPU_SET_SCREEN_BRIGHTNESS, #15
        ENGINECALL SE_PPU_FADE_SCREEN_BRIGHTNESS, #15, #0

        seta8
        setxy16
        lda #0
        jsl SPC_PLAY_SOUND


        ENGINECALL SE_PPU_ENABLE_LAYER_MAIN, #%00100
        ENGINECALL SE_PPU_ENABLE_RENDERING
        ENGINECALL SE_PPU_FADE_SCREEN_BRIGHTNESS, #0, #15

        setxy8
        ldx #120
        @while_1:
            phx

            ENGINECALL SE_WAIT_VSYNC
            ENGINECALL SE_OAM_CLEAR
            jsl SPC_PROCESS

            setxy8
            plx
            dex
            bne @while_1

        @exit:

        seta8
        inc .loword(b_gamestate)
        ENGINECALL SE_PPU_FADE_SCREEN_BRIGHTNESS, #15, #0
        rts