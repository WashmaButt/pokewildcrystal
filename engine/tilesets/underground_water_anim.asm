_AnimateUndergroundWaterTiles::
; Water in the pools of the underground: light on deep water, in the three colors that the ground
; doesn't use. Copy the current frame of group e of four tiles: first the pool's own tiles, then
; those of its shores. They have the same places in every tileset with water.
; Called by AnimateUndergroundWaterTiles in VBlank.
	ld hl, sp+0
	ld b, h
	ld c, l

; de = e * 4 tiles
	ld a, e
	ld d, 0
	assert 4 * TILE_SIZE == 1 << 6
	swap a
	add a
	jr nc, .no_carry_1
	ld d, 2
.no_carry_1
	add a
	jr nc, .no_carry_2
	inc d
.no_carry_2
	ld e, a

; hl = the frame's tiles. The timer may be that of another tileset.
	ld a, [wTileAnimationTimer]
	cp NUM_UNDERGROUND_WATER_FRAMES
	jr c, .got_frame
	xor a
.got_frame
	ld h, a
	add a
	add h
	assert NUM_UNDERGROUND_WATER_TILES * TILE_SIZE == 3 << 8
	ld h, a
	ld l, 0
	add hl, de
	push de
	ld de, UndergroundWaterTiles
	add hl, de
	pop de

; de = the place in VRAM
	ld a, d
	or e
	jr z, .pool
	push hl
	ld hl, vTiles2 tile (UNDERGROUND_SHORE_TILE - 4)
	add hl, de
	ld d, h
	ld e, l
	pop hl
	jr .write

.pool
	ld de, vTiles2 tile 0
.write
	write_four_tiles

UndergroundWaterTiles:
; for each frame, the four tiles of the pools, then the shores
; the pattern is from Black and White 3: Genesis, https://github.com/AzureKeys/PolishedBW3G
	INCBIN "gfx/tilesets/wilds/underground_water.2bpp"
	assert @ - UndergroundWaterTiles == NUM_UNDERGROUND_WATER_FRAMES * NUM_UNDERGROUND_WATER_TILES * TILE_SIZE
