; Which blocks need which palettes (see engine/tilesets/wilds_colors.asm)

; what WildCheckColors has to know about a block
IF !DEF(WILD_COLORS_VOLCANO_F)
	const_def
	const WILD_COLORS_VOLCANO_F ; 0
	const WILD_COLORS_GRAY_F    ; 1: it needs the usual PAL_BG_GRAY
	const WILD_COLORS_RED_F     ; 2: it needs the usual PAL_BG_RED; flowers don't count
	const WILD_COLORS_SWAMP_F   ; 3
ENDC

	assert LOW(@) == 0
{WILDS_PREFIX}BlockColors:
	table_width 1
	db 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 2, 4, 1, 2, 2 ; $00
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ; $10
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ; $20
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2 ; $30
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 8, 8, 8 ; $40
	db 2, 2, 2, 2, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0 ; $50
	db 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2 ; $60
	db 2, 2, 2, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 ; $70
	db 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ; $80
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ; $90
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2 ; $a0
	db 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 0, 0, 0, 0, 0, 0 ; $b0
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ; $c0
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ; $d0
	db 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 2, 2, 2 ; $e0
	db 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 0, 0, 0, 8, 2 ; $f0
	assert_table_length $100
