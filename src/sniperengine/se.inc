SE_BASE_ADDRESS = $809000



SE_INIT =                   	0

SE_GPL_WAIT_VSYNC =             	1

SE_CPU_DISABLE_NMI =        	2
SE_CPU_ENABLE_NMI =         	3

SE_PPU_DISABLE_RENDERING =  	4
SE_PPU_ENABLE_RENDERING =   	5

SE_PPU_SET_SCREEN_BRIGHTNESS =  6
SE_PPU_FADE_SCREEN_BRIGHTNESS = 7 ; NO MEMES OR I KILL YOU. -usersniper

SE_PPU_SET_PALETTE_COLOR =      8
SE_PPU_SET_PALETTE_SET =        9
SE_PPU_CLEAR_PALETTE =          10

; TODO: replace with a common SE_PPU_REG_WRITE routine
SE_PPU_ENABLE_LAYER_MAIN =		11
SE_PPU_ENABLE_LAYER_SUB =		12
SE_PPU_DISABLE_LAYER_MAIN =		13
SE_PPU_DISABLE_LAYER_SUB =		14

SE_GRAY_LINE =					15

;
;; (fututre ppu functions will go here)
;

SE_OAM_CLEAR = 					16
SE_OAM_DRAW_SPRITE = 			17
SE_OAM_DRAW_METASPRITE =		18


SE_VRAM_BUFFER_FLUSH =			19
SE_VRAM_BUFFER_ADD =			20


SE_PPU_SET_REGISTER =			31
SE_PPU_SET_SCROLL =				32

SE_JOYPAD_GET =					33

SE_SNESMOD_DISABLE_AUTOMATIC_UPDATES = 	34
SE_SNESMOD_ENABLE_AUTOMATIC_UPDATES = 	35

SE_GPL_LERP_COLOR_SINGLE =		36


SPC_BOOT =                  SE_BASE_ADDRESS + $80
SPC_SET_BANK =              SE_BASE_ADDRESS + $83
SPC_LOAD =                  SE_BASE_ADDRESS + $86
SPC_TEST =                  SE_BASE_ADDRESS + $89
SPC_PLAY =                  SE_BASE_ADDRESS + $8c
SPC_STOP =                  SE_BASE_ADDRESS + $8f
SPC_READ_STATUS =           SE_BASE_ADDRESS + $92
SPC_READ_POSITION =         SE_BASE_ADDRESS + $95
SPC_GET_CUES =              SE_BASE_ADDRESS + $98

SPC_SET_MODULE_VOLUME =     SE_BASE_ADDRESS + $9b
SPC_FADE_MODULE_VOLUME =    SE_BASE_ADDRESS + $9e
SPC_LOAD_EFFECT =           SE_BASE_ADDRESS + $a1
SPC_EFFECT =                SE_BASE_ADDRESS + $a4

SPC_FLUSH =                 SE_BASE_ADDRESS + $a7
SPC_PROCESS =               SE_BASE_ADDRESS + $aa

SPC_SET_SOUND_TABLE =       SE_BASE_ADDRESS + $ad
SPC_ALLOCATE_SOUND_REGION = SE_BASE_ADDRESS + $b0
SPC_PLAY_SOUND =            SE_BASE_ADDRESS + $b3
SPC_PLAY_SOUND_V =          SE_BASE_ADDRESS + $b6
SPC_PLAY_SOUND_EX =         SE_BASE_ADDRESS + $b9


SE_IDENTITY_TABLE =     SE_BASE_ADDRESS + $100

SE_SINE_TABLE = 		SE_BASE_ADDRESS + $200

SE_TEST =				SE_BASE_ADDRESS + $300
SE_TEST_2 =				SE_BASE_ADDRESS + $303


.macro ENGINECALL_ARGLESS n
	jsl SE_BASE_ADDRESS + (n * 3)
.endmacro

; this is the shittest macro in the history of history
.macro ENGINECALL n, arg1, arg2, arg3, arg4, arg5
	;.if n >= 34
	;	.error "invalid engine call!"
	;.endif

	.if n = SE_PPU_SET_SCREEN_BRIGHTNESS
		seta8
		lda arg1
	.endif
	.if n = SE_PPU_FADE_SCREEN_BRIGHTNESS
		setaxy8
		lda arg1
		ldx arg2
	.endif
	.if n = SE_PPU_SET_PALETTE_COLOR
		seta16
		setxy8
		lda arg1
		ldx arg2
	.endif
	.if n = SE_PPU_SET_PALETTE_SET
		seta16
        lda arg1
        sta __rc2
        seta8
        lda arg2
        sta __rc4
        lda arg3
	.endif
	.if n = SE_PPU_ENABLE_LAYER_MAIN
		seta8
		lda arg1
	.endif
	.if n = SE_PPU_ENABLE_LAYER_SUB
		seta8
		lda arg1
	.endif
	.if n = SE_PPU_DISABLE_LAYER_MAIN
		seta8
		lda arg1
	.endif
	.if n = SE_PPU_DISABLE_LAYER_SUB
		seta8
		lda arg1
	.endif
	.if n = SE_OAM_DRAW_SPRITE
		seta16
		setxy8
		ldx arg3
		stx __rc2
		ldx arg4
		stx __rc3
		ldx arg2
		lda arg1
		and #$1ff
		.if arg5 > 0
			ora #$200
		.endif
	.endif

	.if n = SE_VRAM_BUFFER_ADD
		; arg1 = vmain write (a8)
		; arg2 = tile OR length of data (x8/__rc2)
		; arg3 = vram address (__rc3-__rc4)
		; arg4 = tile data addr (__rc5-__rc7)

		setaxy16
		.ifnblank arg4  ; if tile data address is not empty,
						; it's multi! populate __rc5-__rc7
			lda #<arg4
			sta __rc5
			setxy8
			ldx #^arg4
			stx __rc7
		.endif
		lda arg3
		sta __rc3
		lda arg2
		setaxy8
		xba
		sta __rc2
		xba
		tax
		lda arg1
	.endif


	.if n = SE_PPU_SET_REGISTER
		lda arg2
		.if .isize = 16
			setxy8
		.endif
		ldx arg1
	.endif

	.if n = SE_PPU_SET_SCROLL
		seta16
		lda arg2
		sta __rc2
		lda arg3
		sta __rc4
		seta8
		lda arg1
	.endif

	.if n = SE_JOYPAD_GET
		seta8
		lda #0
		xba
		lda arg1
	.endif

	.if n = SE_GPL_LERP_COLOR_SINGLE
		seta16
		lda arg2
		sta __rc2
		lda arg3
		sta __rc4
		seta8
		lda arg1
	.endif

	jsl SE_BASE_ADDRESS + (n*3)

	.if n = SE_JOYPAD_GET || n = SE_GPL_LERP_COLOR_SINGLE
		.a16	; for some reason everything breaks if i
				; don't put this here
	.endif
.endmacro






; CONTROLLER BUTTON MACROS
CTRL_R = .loword($0010)
CTRL_L = .loword($0020)
CTRL_X = .loword($0040)
CTRL_A = .loword($0080)

CTRL_RIGHT 	= .loword($0100)
CTRL_LEFT	= .loword($0200)
CTRL_DOWN	= .loword($0400)
CTRL_UP		= .loword($0800)
CTRL_START	= .loword($1000)
CTRL_SELECT = .loword($2000)
CTRL_Y		= .loword($4000)
CTRL_B		= .loword($8000)







;; block move macro (credit to nesdoug)
; memcpy, block move
;for WRAM to WRAM data transfers (can't be done with DMA)
.macro BLOCK_MOVE  length, src_addr, dst_addr
;mnv changes the data bank register, need to preserve it
	phb
    .if .asize = 8
        rep #$30
    .elseif .isize = 8
        rep #$30
    .endif
	lda #(length-1)
	ldx #.loword(src_addr)
	ldy #.loword(dst_addr)	
;	mvn src_bank, dst_bank
	.byte $54, ^dst_addr, ^src_addr
	plb
.endmacro
.define memcpy(to,from,count) BLOCK_MOVE count, from, to


;; dma macro (credit to nesdoug)
.macro DMA_VRAM  length, src_addr, dst_addr
;dst is address in the VRAM
;a should be 8 bit, xy should be 16 bit
    .if .asize = 16
        seta8
    .endif
    .if .isize = 8
        setxy16
    .endif
	ldx #dst_addr
	stx $2116 ; vram address
	
	lda #1
	sta $4370 ; transfer mode, 2 registers 1 write
			  ; $2118 and $2119 are a pair Low/High
	lda #$18  ; $2118
	sta $4371 ; destination, vram data
	ldx #.loword(src_addr)
	stx $4372 ; source
	lda #^src_addr
	sta $4374 ; bank
	ldx #length
	stx $4375 ; length
	lda #%10000000
	sta $420b ; start dma, channel 7
.endmacro
.define memcpy_to_vram(to,from,count) DMA_VRAM count, from, to