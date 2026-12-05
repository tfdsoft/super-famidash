.segment "CODE"
    state_titlescreen:
        setaxy8 ; set registers to a known size

        wdm #0
        ENGINECALL SE_PPU_DISABLE_RENDERING

        DMA_VRAM (chr_titlescreen_end-chr_titlescreen), chr_titlescreen, $1000
        DMA_VRAM (map_title_screen_end-map_title_screen), map_title_screen, $7000
        DMA_VRAM $100, chr_icon00, $4000
        DMA_VRAM $100, (chr_icon00+256), $4100

        ENGINECALL SE_PPU_SET_PALETTE_SET, #.loword(pal_super_cool_palette), #^pal_super_cool_palette, #0
        ENGINECALL SE_PPU_SET_PALETTE_SET, #.loword(pal_title_screen), #^pal_title_screen, #1
        ENGINECALL SE_PPU_SET_PALETTE_SET, #.loword(pal_player), #^pal_player, #8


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
        ENGINECALL SE_PPU_ENABLE_LAYER_MAIN, #%10001 ; bg1, sprites
        ENGINECALL SE_PPU_ENABLE_RENDERING

        ENGINECALL SE_PPU_FADE_SCREEN_BRIGHTNESS, #0, #15


        @loop:
            ENGINECALL SE_WAIT_VSYNC
            ENGINECALL SE_OAM_CLEAR

            seta8
            setxy16
            jsl SPC_PROCESS



            setxy16
            ENGINECALL SE_JOYPAD_GET, #%0100 ; port 1, pressed
            sta __rc2

            bit #CTRL_L
            beq :+
                seta8
                setxy16
                lda #2
                jsl SPC_PLAY_SOUND
            :

            seta16
            lda __rc2
            bit #CTRL_R
            beq :+
                php
                seta8
                setxy16
                lda #3
                jsl SPC_PLAY_SOUND
                plp
            :
            


            ENGINECALL SE_GRAY_LINE
            brl @loop
        
        @return:
        rts
