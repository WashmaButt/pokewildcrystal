_AnimateUndergroundAcidTiles::
; The acid of the underground: its bubbles, its shores and the geysers. Copy the current frame of
; group e of four tiles to its place in VRAM.
; Called by AnimateUndergroundAcidTiles in VBlank.
	ld hl, sp+0
	ld b, h
	ld c, l

	ld d, 0
	ld hl, .Places
	add hl, de
	add hl, de
	add hl, de
	ld a, [hli]
	ldh [rVBK], a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push hl

; de = e * 4 tiles
	ld d, e
	ld e, 0
	assert 4 * TILE_SIZE == 1 << 6
rept 2
	srl d
	rr e
endr

; hl = the frame's tiles
	ld a, [wTileAnimationTimer]
	and %111
	ld h, a
	ld l, 0
	assert NUM_UNDERGROUND_ACID_TILES * TILE_SIZE == 4 << 8 + 1 << 7
	add a
	add a
	srl h
	rr l
	add h
	ld h, a
	add hl, de
	ld de, UndergroundAcidTiles
	add hl, de

	pop de
	write_four_tiles

MACRO acid_places
; tiles of VRAM, first tile in these, number of tiles
	for i, 0, \3, 4
		db BANK(\1)
		dw \1 tile (\2 + i)
	endr
ENDM

.Places:
	table_width 3
	acid_places vTiles2, 0, 4 ; bubbles
	acid_places vTiles2, UNDERGROUND_SHORE_TILE, NUM_UNDERGROUND_ACID_SHORE_LOW_TILES
	acid_places vTiles5, UNDERGROUND_SHORE_BANK_1_TILE + NUM_UNDERGROUND_GEYSER_TILES, NUM_UNDERGROUND_ACID_SHORE_HIGH_TILES
	acid_places vTiles5, UNDERGROUND_SHORE_BANK_1_TILE, NUM_UNDERGROUND_GEYSER_TILES
	assert_table_length NUM_UNDERGROUND_ACID_TILES / 4

UndergroundAcidTiles:
; for each of the 8 frames, the tiles in the order of .Places
; from PokeWilds, https://github.com/SheerSt/pokewilds
	INCBIN "gfx/tilesets/wilds/underground_acid.2bpp"
	assert @ - UndergroundAcidTiles == 8 * NUM_UNDERGROUND_ACID_TILES * TILE_SIZE
