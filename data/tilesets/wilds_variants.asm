; Blocks with more than one look (see engine/tilesets/wilds_tiles.asm)

	assert LOW(@) == 0
WildBlockVariants:
; the block's row in WildVariantSkins plus 1, or 0 if it only has its own skin
	table_width 1
	db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0 ; $00
	db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0 ; $10
	db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0, 32 ; $20
	db  1,  0,  4,  5,  0,  8,  6,  7,  0, 11,  0, 10,  0, 14, 12, 13 ; $30
	db  0,  0, 15, 16,  2, 18, 17, 19,  0, 22, 20, 21, 25,  0, 23, 24 ; $40
	db  3, 29, 27, 28, 31,  0, 30,  0,  0,  0, 26,  0,  0,  0,  0,  0 ; $50
	db  0,  0,  0,  0,  0,  0, 26,  0,  0, 26,  0,  0,  0,  0,  0,  0 ; $60
	db  0,  0,  0,  0,  0, 26,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0 ; $70
	db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0 ; $80
	db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0 ; $90
	db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0 ; $a0
	db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0 ; $b0
	db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0 ; $c0
	db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0 ; $d0
	db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0 ; $e0
	db  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0 ; $f0
	assert_table_length $100

WildVariantSkins:
; for hashes of a block: a skin (plus $100), or 0 for the block's own
	assert LOW(WildVariantSkins) == 0
	table_width NUM_WILDS_VARIANTS
	db $00, $00, $00, $01, $00, $00, $02, $00
	db $00, $00, $03, $00, $00, $04, $00, $00
	db $00, $00, $05, $00, $00, $06, $00, $00
	db $00, $07, $08, $00, $00, $07, $08, $00
	db $00, $09, $00, $0a, $00, $09, $00, $0a
	db $00, $0b, $0c, $00, $0b, $00, $0c, $00
	db $00, $0d, $00, $0e, $00, $0d, $00, $0e
	db $00, $0f, $00, $10, $00, $0f, $00, $10
	db $00, $11, $12, $13, $00, $11, $12, $13
	db $00, $14, $15, $16, $17, $14, $15, $16
	db $00, $00, $00, $19, $00, $00, $00, $19
	db $00, $1a, $1b, $00, $1a, $00, $1b, $00
	db $00, $1c, $00, $1c, $00, $1c, $00, $1c
	db $00, $1d, $00, $1e, $00, $1d, $00, $1e
	db $00, $1f, $20, $00, $1f, $20, $00, $1f
	db $00, $21, $22, $23, $00, $21, $22, $23
	db $00, $24, $25, $00, $24, $00, $25, $00
	db $00, $26, $27, $00, $26, $27, $00, $26
	db $00, $28, $29, $2a, $00, $28, $29, $2a
	db $00, $2b, $2c, $00, $2b, $00, $2c, $00
	db $00, $2d, $2e, $00, $2d, $2e, $00, $2d
	db $00, $2f, $30, $00, $2f, $30, $00, $2f
	db $00, $31, $32, $00, $31, $32, $00, $31
	db $00, $33, $00, $34, $00, $33, $00, $34
	db $00, $00, $35, $00, $00, $36, $00, $00
	db $00, $00, $d9, $db, $00, $d8, $da, $00 ; WILDS_FALL_SKINS (see WILDS_SNOWY_FALL_HASH)
	db $00, $38, $00, $38, $00, $38, $00, $00
	db $00, $39, $3a, $3b, $00, $39, $3a, $3b
	db $00, $3c, $3d, $00, $3c, $3d, $00, $3c
	db $00, $3e, $00, $52, $00, $3e, $00, $52
	db $00, $00, $3f, $51, $00, $50, $00, $51
	db $00, $40, $41, $00, $40, $41, $00, $40
	assert @ - WildVariantSkins <= $100

DEF NUM_WILDS_SKINS_USED EQU 412
DEF WILDS_LAVA_SHORE_SKINS EQU $142 ; for each mask of corners, from 1 to 14
DEF WILDS_MUD_SHORE_SKINS EQU $17b ; in swamps, for each mask of corners with mud, from 1 to 14
DEF WILDS_SWAMP_SKINS EQU $131 ; and the others for swamps
DEF NUM_WILDS_SWAMP_SKINS EQU 7
DEF WILDS_TREE_PART_SKINS EQU $189 ; water next to a tree: the top of cypresses, then the top, left and corner of a large tree
DEF WILDS_CYPRESS_SKIN EQU $18d
DEF WILDS_MUD_SKIN EQU $137 ; all mud
DEF WILDS_LIGHT_SKINS EQU $18e ; on the ground of deep forests, for each mask of corners in the light, from 1 to 14
DEF WILDS_LIT_TREE_SKINS EQU $19c ; trees of deep forests, with light on the ground around them: 15 for each WILDS_LIT_*
DEF NUM_WILDS_LIT_TREE_SKINS EQU NUM_WILDS_LIT_LOOKS * %1111
DEF WILDS_FALL_SKINS EQU WILDS_LIT_TREE_SKINS + NUM_WILDS_LIT_TREE_SKINS ; waterfalls: the water is in the right or left half, then the same with snow
DEF NUM_WILDS_FALL_SKINS EQU 4
	assert WILDS_FALL_SKINS == $1d8 && WILDS_FALL_SKINS + NUM_WILDS_FALL_SKINS <= NUM_WILDS_SKINS
	assert WILDS_LIT_TREE_SKINS == NUM_WILDS_SKINS_USED && WILDS_LIT_TREE_SKINS + NUM_WILDS_LIT_TREE_SKINS <= NUM_WILDS_SKINS
DEF WILDS_BUILD_SKINS EQU 339 ; for each BUILD_* (see engine/tilesets/wilds_builds.asm)
	assert WILDS_BUILD_SKINS + NUM_BUILD_SKINS == WILDS_MUD_SHORE_SKINS
