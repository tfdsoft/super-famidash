.segment "CODE"
    state_titlescreen:

        ;; locals
            w_l_bg2_scroll_value = tmp+0
        ;; ------

        setaxy8 ; set registers to a known size

        DMA_VRAM (chr_titlescreen_end-chr_titlescreen), chr_titlescreen, $1000
        DMA_VRAM (map_title_screen_bg1_end-map_title_screen_bg1), map_title_screen_bg1, $7000

        DMA_VRAM (map_title_screen_bg2_end-map_title_screen_bg2), map_title_screen_bg2, $7800
        DMA_VRAM (map_title_screen_bg2_end-map_title_screen_bg2), map_title_screen_bg2, $7c00 ; do this twice
        DMA_VRAM $100, chr_icon00, $4000
        DMA_VRAM $100, (chr_icon00+256), $4100

        ENGINECALL SE_PPU_SET_PALETTE_SET, #.loword(pal_super_cool_palette), #^pal_super_cool_palette, #0
        ENGINECALL SE_PPU_SET_PALETTE_SET, #.loword(pal_title_screen), #^pal_title_screen, #1
        ENGINECALL SE_PPU_SET_PALETTE_SET, #.loword(pal_player), #^pal_player, #8

        seta16
        stz w_l_bg2_scroll_value

        seta8
        setxy16
        lda #^song_menu_theme
        jsl SPC_SET_BANK

        ldx #0
        jsl SPC_LOAD

        jsl SPC_PROCESS

        ;lda #^sfx_SoundTable
        ;ldy #.LOWORD(sfx_SoundTable)
        ;jsl SPC_SET_SOUND_TABLE

        ;lda #26
        ;jsl SPC_ALLOCATE_SOUND_REGION

        ldx #0
        jsl SPC_PLAY

        ;jsl SPC_PROCESS

        ; turn on the screen; all the changes done to vram/cgram
        ; will be updated in nmi
        ENGINECALL SE_PPU_ENABLE_LAYER_MAIN, #%10011 ; bg1, bg2, sprites
        ENGINECALL SE_PPU_ENABLE_RENDERING

        ENGINECALL SE_PPU_FADE_SCREEN_BRIGHTNESS, #0, #15


        @while_1:
            ENGINECALL SE_GPL_WAIT_VSYNC
            ENGINECALL SE_OAM_CLEAR

            seta8
            setxy16
            ;jsl SPC_PROCESS



            setxy16
            ENGINECALL SE_JOYPAD_GET, #%0100 ; port 1, pressed
            sta __rc18

            lda #CTRL_L
            bit __rc18
            beq :+
                seta8
                setxy16
                lda #1
                jsl SPC_PLAY_SOUND
            :

            seta16
            lda #CTRL_R
            bit __rc18
            beq :+
                seta8
                setxy16
                lda #3
                jsl SPC_PLAY_SOUND
            :

            seta16
            lda #CTRL_START
            bit __rc18
            beq :+
                seta8
                setxy16
                jsl SPC_STOP
                JSL SPC_PROCESS
                lda #2
                jsl SPC_PLAY_SOUND
                .a8
                lda #2
                sta b_gamestate
                brl @exit_while_1
            :
            


            ;ENGINECALL SE_PPU_SET_SCROLL, #0, #0, #0

            seta16
            inc w_l_bg2_scroll_value
            ENGINECALL SE_PPU_SET_SCROLL, #1, w_l_bg2_scroll_value, #0
            


            ENGINECALL SE_GRAY_LINE
            brl @while_1
        
        @exit_while_1:

        ENGINECALL SE_PPU_FADE_SCREEN_BRIGHTNESS, #15, #0
        rts
