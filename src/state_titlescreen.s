.segment "CODE"
    state_titlescreen:
        setaxy8 ; set registers to a known size

        ;; locals
            @w_bg2_scroll_value = tmp+0
            @w_bg_lerp = tmp+2
        ;; ------

        ; zero out local vars
        seta16
        stz @w_bg2_scroll_value
        stz @w_bg_lerp

        DMA_VRAM (chr_titlescreen_end-chr_titlescreen), chr_titlescreen, $1000
        DMA_VRAM (map_title_screen_bg1_end-map_title_screen_bg1), map_title_screen_bg1, $7000

        DMA_VRAM (map_title_screen_bg2_end-map_title_screen_bg2), map_title_screen_bg2, $7800
        DMA_VRAM (map_title_screen_bg2_end-map_title_screen_bg2), map_title_screen_bg2, $7c00 ; do this twice
        ;DMA_VRAM $100, chr_icon00, $4000
        ;DMA_VRAM $100, (chr_icon00+256), $4100

        ENGINECALL SE_PPU_SET_SCROLL, #1, @w_bg2_scroll_value, #0

        ENGINECALL SE_PPU_SET_PALETTE_SET, #.loword(pal_super_cool_palette), #^pal_super_cool_palette, #0
        ENGINECALL SE_PPU_SET_PALETTE_SET, #.loword(pal_title_screen), #^pal_title_screen, #1
        ENGINECALL SE_PPU_SET_PALETTE_SET, #.loword(pal_player), #^pal_player, #8

        

        ENGINECALL SE_SNESMOD_DISABLE_AUTOMATIC_UPDATES

        seta8
        setxy16
        lda #^song_menu_theme
        jsl SPC_SET_BANK

        ldx #0
        jsl SPC_LOAD

        jsl SPC_PROCESS

        ENGINECALL SE_SNESMOD_ENABLE_AUTOMATIC_UPDATES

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
            ENGINECALL SE_JOYPAD_GET, #%0100 ; port 1, pressed
            sta __rc18

            lda #CTRL_L
            bit __rc18
            beq :+
                seta8
                setxy16
                lda #1
                jsl SPC_PLAY_SOUND
                seta16
            :

            lda #CTRL_R
            bit __rc18
            beq :+
                seta8
                setxy16
                lda #3
                jsl SPC_PLAY_SOUND
                seta16
            :
            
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
                seta16
            :

            
            inc @w_bg2_scroll_value
            ENGINECALL SE_PPU_SET_SCROLL, #1, @w_bg2_scroll_value, #0
            
            jsr state_titlescreen_do_bg_color_thingy_i_think

            seta16
            lda @w_bg_lerp
            adc #$0002
            sta @w_bg_lerp
            ;inc @w_bg_lerp

            ENGINECALL SE_GRAY_LINE
            brl @while_1
        
        @exit_while_1:

        ENGINECALL SE_PPU_FADE_SCREEN_BRIGHTNESS, #15, #0
        rts




    state_titlescreen_do_bg_color_thingy_i_think:
        ;; locals
            @w_bg_lerp = tmp+2
            @w_bg_color = tmp+4
            @b_color_index = tmp+6
        ;; ------
        
        seta16
        setxy8
        lda @w_bg_lerp
        cmp #$0c00
        bcc :+
            sbc #$0c00
            sta @w_bg_lerp
        :
        xba
        asl
        tax

        ; first color
        lda pal_player_colors + 0, x
        sta __rc2

        ; second color needs a bit more work
        ; if bg_lerp is $0a00 or more, read from
        ; index 0 instead
        lda #$0b00
        cmp @w_bg_lerp
        bcc :+ ;if
            lda pal_player_colors + 2, x
            bra :++
        : ;else
            lda pal_player_colors
        :
        sta __rc4

        seta8
        lda @w_bg_lerp
        ENGINECALL_ARGLESS SE_GPL_LERP_COLOR_SINGLE
        .a16

        ; starting color is now in A
        ; set that as the background and begin
        sta @w_bg_color
        ldx #0
        ENGINECALL_ARGLESS SE_PPU_SET_PALETTE_COLOR
        ldx #1 
        .a16
        .i8
        
        ; what to do:
        ; lerp between background color and black
        ; between colors $02-$06
        seta16
        lda @w_bg_color
        sta __rc2
        stz __rc4
        seta8
        ldx #$01
        ;stx @b_color_index
        
        @loop:
            seta8
            txa
            asl
            asl
            asl
            asl
            asl
            phx
            ENGINECALL_ARGLESS SE_GPL_LERP_COLOR_SINGLE
            .a16
            .i8
            plx
            phx
            ENGINECALL_ARGLESS SE_PPU_SET_PALETTE_COLOR
            plx
            ; ok so if the brightness level is about half
            ; set the shadow in the title palette too
            cpx #$03
            bne :+
                phx
                ldx #$12
                ENGINECALL_ARGLESS SE_PPU_SET_PALETTE_COLOR
                plx
            :
            inx
            cpx #$07
            bne @loop


        


        rts