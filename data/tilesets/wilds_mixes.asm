; Gradients between the grounds of two biomes (see engine/overworld/wildborders.asm)

WildMixLevels:
; for each mask of corners that have the other ground, how much of it there is in each of the 16 tiles,
; out of 8
	table_width 16
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db 6, 4, 3, 1, 4, 3, 2, 1, 3, 2, 1, 0, 1, 1, 0, 0
	db 1, 3, 4, 6, 1, 2, 3, 4, 0, 1, 2, 3, 0, 0, 1, 1
	db 7, 7, 7, 7, 5, 5, 5, 5, 3, 3, 3, 3, 1, 1, 1, 1
	db 1, 1, 0, 0, 3, 2, 1, 0, 4, 3, 2, 1, 6, 4, 3, 1
	db 7, 5, 3, 1, 7, 5, 3, 1, 7, 5, 3, 1, 7, 5, 3, 1
	db 2, 3, 5, 6, 3, 4, 4, 5, 5, 4, 4, 3, 6, 5, 3, 2
	db 8, 8, 7, 7, 8, 7, 6, 5, 7, 6, 5, 4, 7, 5, 4, 2
	db 0, 0, 1, 1, 0, 1, 2, 3, 1, 2, 3, 4, 1, 3, 4, 6
	db 6, 5, 3, 2, 5, 4, 4, 3, 3, 4, 4, 5, 2, 3, 5, 6
	db 1, 3, 5, 7, 1, 3, 5, 7, 1, 3, 5, 7, 1, 3, 5, 7
	db 7, 7, 8, 8, 5, 6, 7, 8, 4, 5, 6, 7, 2, 4, 5, 7
	db 1, 1, 1, 1, 3, 3, 3, 3, 5, 5, 5, 5, 7, 7, 7, 7
	db 7, 5, 4, 2, 7, 6, 5, 4, 8, 7, 6, 5, 8, 8, 7, 7
	db 2, 4, 5, 7, 4, 5, 6, 7, 5, 6, 7, 8, 7, 7, 8, 8
	db 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8
	assert_table_length 16

WildMixPairs:
; for each ground and another one next to it, the codes of the tiles with 0-5 parts of the other one
	table_width NUM_WILDS_MIX_LEVELS
	db $00, $00, $00, $00, $00, $00 ; grass, grass
	db $00, $0a, $0b, $0c, $0d, $0e ; grass, forest
	db $00, $0f, $10, $11, $12, $13 ; grass, sand
	db $00, $14, $15, $11, $12, $16 ; grass, snow
	db $00, $17, $18, $19, $1a, $1b ; grass, highlands
	db $00, $1c, $1d, $19, $1e, $1f ; grass, savanna
	db $00, $20, $0c, $0e, $21, $22 ; grass, deep_forest
	db $00, $23, $24, $25, $26, $27 ; grass, swamp
	db $00, $28, $29, $29, $2a, $2b ; grass, graveyard
	db $00, $2c, $2d, $2e, $2f, $30 ; grass, volcano
	db $01, $31, $32, $0e, $0d, $0c ; forest, grass
	db $01, $01, $01, $01, $01, $01 ; forest, forest
	db $01, $33, $34, $35, $36, $13 ; forest, sand
	db $01, $37, $34, $35, $38, $16 ; forest, snow
	db $01, $39, $3a, $3b, $3c, $3d ; forest, highlands
	db $01, $39, $3e, $3b, $3c, $3f ; forest, savanna
	db $01, $40, $22, $41, $42, $43 ; forest, deep_forest
	db $01, $44, $45, $46, $47, $48 ; forest, swamp
	db $01, $49, $4a, $4a, $4b, $2b ; forest, graveyard
	db $01, $4c, $4d, $4e, $4f, $30 ; forest, volcano
	db $02, $50, $51, $13, $12, $11 ; sand, grass
	db $02, $50, $51, $13, $36, $35 ; sand, forest
	db $02, $02, $02, $02, $02, $02 ; sand, sand
	db $02, $52, $53, $54, $55, $56 ; sand, snow
	db $02, $50, $51, $13, $57, $57 ; sand, highlands
	db $02, $58, $50, $59, $51, $5a ; sand, savanna
	db $02, $50, $51, $13, $5b, $34 ; sand, deep_forest
	db $02, $50, $51, $13, $5c, $5d ; sand, swamp
	db $02, $50, $5a, $5e, $5f, $2b ; sand, graveyard
	db $02, $59, $13, $60, $61, $30 ; sand, volcano
	db $03, $62, $63, $16, $12, $11 ; snow, grass
	db $03, $62, $63, $16, $38, $35 ; snow, forest
	db $03, $64, $65, $56, $55, $54 ; snow, sand
	db $03, $03, $03, $03, $03, $03 ; snow, snow
	db $03, $62, $66, $67, $68, $69 ; snow, highlands
	db $03, $62, $63, $16, $58, $59 ; snow, savanna
	db $03, $62, $63, $16, $5b, $34 ; snow, deep_forest
	db $03, $62, $63, $16, $6a, $6b ; snow, swamp
	db $03, $6c, $6d, $6e, $6f, $70 ; snow, graveyard
	db $03, $6c, $6d, $71, $72, $30 ; snow, volcano
	db $04, $73, $74, $1b, $1a, $19 ; highlands, grass
	db $04, $75, $76, $3d, $3c, $3b ; highlands, forest
	db $04, $69, $69, $57, $57, $13 ; highlands, sand
	db $04, $69, $69, $69, $68, $67 ; highlands, snow
	db $04, $04, $04, $04, $04, $04 ; highlands, highlands
	db $04, $69, $57, $57, $77, $77 ; highlands, savanna
	db $04, $78, $79, $7a, $3a, $7b ; highlands, deep_forest
	db $04, $69, $57, $7c, $7d, $7e ; highlands, swamp
	db $04, $7f, $80, $80, $81, $2b ; highlands, graveyard
	db $04, $82, $83, $84, $85, $30 ; highlands, volcano
	db $05, $86, $87, $1f, $1e, $19 ; savanna, grass
	db $05, $88, $89, $3f, $3c, $3b ; savanna, forest
	db $05, $8a, $13, $5a, $51, $59 ; savanna, sand
	db $05, $8a, $5a, $59, $58, $16 ; savanna, snow
	db $05, $8b, $8b, $77, $77, $57 ; savanna, highlands
	db $05, $05, $05, $05, $05, $05 ; savanna, savanna
	db $05, $88, $8c, $8d, $3e, $7b ; savanna, deep_forest
	db $05, $5c, $8e, $8f, $90, $91 ; savanna, swamp
	db $05, $92, $93, $93, $94, $2b ; savanna, graveyard
	db $05, $95, $96, $97, $98, $30 ; savanna, volcano
	db $06, $99, $42, $22, $21, $0e ; deep_forest, grass
	db $06, $9a, $99, $43, $42, $41 ; deep_forest, forest
	db $06, $99, $41, $34, $5b, $13 ; deep_forest, sand
	db $06, $99, $41, $34, $5b, $16 ; deep_forest, snow
	db $06, $9b, $9c, $7b, $3a, $7a ; deep_forest, highlands
	db $06, $9b, $9c, $7b, $3e, $8d ; deep_forest, savanna
	db $06, $06, $06, $06, $06, $06 ; deep_forest, deep_forest
	db $06, $9b, $9c, $9d, $9e, $47 ; deep_forest, swamp
	db $06, $9f, $a0, $a0, $a1, $2b ; deep_forest, graveyard
	db $06, $a2, $a3, $a4, $a5, $30 ; deep_forest, volcano
	db $07, $a6, $a7, $27, $26, $25 ; swamp, grass
	db $07, $a8, $a9, $48, $47, $46 ; swamp, forest
	db $07, $aa, $ab, $5d, $5c, $13 ; swamp, sand
	db $07, $aa, $ac, $6b, $6a, $16 ; swamp, snow
	db $07, $ad, $ae, $7e, $7d, $7c ; swamp, highlands
	db $07, $aa, $af, $91, $90, $8f ; swamp, savanna
	db $07, $a8, $a9, $47, $9e, $9d ; swamp, deep_forest
	db $07, $07, $07, $07, $07, $07 ; swamp, swamp
	db $07, $b0, $b1, $b1, $b2, $2b ; swamp, graveyard
	db $07, $b3, $b4, $b5, $b6, $30 ; swamp, volcano
	db $08, $b7, $b8, $2b, $2a, $29 ; graveyard, grass
	db $08, $b7, $b8, $2b, $4b, $4a ; graveyard, forest
	db $08, $b7, $b8, $2b, $5f, $5e ; graveyard, sand
	db $08, $b9, $72, $70, $6f, $6e ; graveyard, snow
	db $08, $b7, $b8, $2b, $81, $80 ; graveyard, highlands
	db $08, $b7, $b8, $2b, $94, $93 ; graveyard, savanna
	db $08, $b7, $b8, $2b, $a1, $a0 ; graveyard, deep_forest
	db $08, $b7, $b8, $2b, $b2, $b1 ; graveyard, swamp
	db $08, $08, $08, $08, $08, $08 ; graveyard, graveyard
	db $08, $b7, $b8, $2b, $ba, $30 ; graveyard, volcano
	db $09, $bb, $bc, $30, $2f, $2e ; volcano, grass
	db $09, $bb, $bc, $30, $4f, $4e ; volcano, forest
	db $09, $bb, $bc, $30, $61, $60 ; volcano, sand
	db $09, $bb, $bc, $30, $72, $71 ; volcano, snow
	db $09, $bb, $bc, $30, $85, $84 ; volcano, highlands
	db $09, $bb, $bc, $30, $98, $97 ; volcano, savanna
	db $09, $bb, $bc, $30, $a5, $a4 ; volcano, deep_forest
	db $09, $bb, $bc, $30, $b6, $b5 ; volcano, swamp
	db $09, $bb, $bc, $30, $ba, $2b ; volcano, graveyard
	db $09, $09, $09, $09, $09, $09 ; volcano, volcano
	assert_table_length NUM_WILDS_GROUNDS * NUM_WILDS_GROUNDS
