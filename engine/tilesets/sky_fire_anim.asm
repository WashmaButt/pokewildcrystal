_AnimateWildsSkyFireTile::
; The lava and the flames of the islands of fire. Copy the current frame of the tile at de (see fire_frames)
; to its place in VRAM.
; Called by AnimateWildsSkyFireTile in VBlank.
	ld hl, sp+0
	ld b, h
	ld c, l
	ld h, d
	ld l, e
	ld a, [hli]
	ldh [rVBK], a ; AnimateTileset restores this
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [wTileAnimationTimer]
	and %110
	add l
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld sp, hl
	ld h, d
	ld l, e
rept TILE_SIZE / 2
	pop de
	ld a, e
	ld [hli], a
	ld a, d
	ld [hli], a
endr
	ld h, b
	ld l, c
	ld sp, hl
	ret

MACRO fire_frames
; VRAM tiles, tile in these, source, tile in that, tiles per frame
	db BANK(\1)
	dw \1 tile (\2)
	for i, 4
		dw \3 + (i * \5 + \4) * TILE_SIZE
	endr
ENDM

; on the fire islands
WildsSkyFireLavaFrames::
	for n, 4
		fire_frames vTiles2, $14 + n, WildsSkyFireLavaTiles, n, 4
	endr
WildsSkyFireFlameFrames::
	fire_frames vTiles5, $1b, WildsSkyFireFlameTiles, 0, NUM_WILDS_SKY_FLAME_TILES
	fire_frames vTiles5, $1c, WildsSkyFireFlameTiles, 1, NUM_WILDS_SKY_FLAME_TILES
	fire_frames vTiles5, $39, WildsSkyFireFlameTiles, 2, NUM_WILDS_SKY_FLAME_TILES
	fire_frames vTiles5, $3a, WildsSkyFireFlameTiles, 3, NUM_WILDS_SKY_FLAME_TILES
	fire_frames vTiles5, $3b, WildsSkyFireFlameTiles, 4, NUM_WILDS_SKY_FLAME_TILES
	fire_frames vTiles5, $3c, WildsSkyFireFlameTiles, 5, NUM_WILDS_SKY_FLAME_TILES
	fire_frames vTiles5, $3d, WildsSkyFireFlameTiles, 6, NUM_WILDS_SKY_FLAME_TILES
	fire_frames vTiles5, $3e, WildsSkyFireFlameTiles, 7, NUM_WILDS_SKY_FLAME_TILES
	assert @ - WildsSkyFireLavaFrames == (4 + NUM_WILDS_SKY_FLAME_TILES) * WILDS_SKY_FIRE_LENGTH

WildsSkyFireLavaTiles: INCBIN "gfx/tilesets/wilds/sky_fire_lava.2bpp" ; from PokeWilds
WildsSkyFireFlameTiles: INCBIN "gfx/tilesets/wilds/sky_fire_flames.2bpp" ; from Black and White 3: Genesis
