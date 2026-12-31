_AnimateTileset::
; Increment [hTileAnimFrame] and run that frame's function
; from the array pointed to by wTilesetAnim.

; Called in WRAM bank 1, VRAM bank 0, so map tiles
; $80 and above in VRAM bank 1 cannot be animated
; without switching to that bank themselves.

	ld a, [wTilesetAnim]
	ld e, a
	ld a, [wTilesetAnim + 1]
	ld d, a

	ldh a, [hTileAnimFrame]
	ld l, a
	inc a
	ldh [hTileAnimFrame], a

	ld h, 0
	add hl, hl
	add hl, hl
	add hl, de

; 2-byte parameter
; All functions take input de
	ld e, [hl]
	inc hl
	ld d, [hl]
	inc hl

; Function address
	ld a, [hli]
	ld h, [hl]
	ld l, a

	jp hl

INCLUDE "data/tileset_anims.asm"

DoneTileAnimation:
; Reset the animation command loop.
	xor a
	ldh [hTileAnimFrame], a

WaitTileAnimation:
; Do nothing this frame.
	ret

StandingTileFrame8:
; Tick the wTileAnimationTimer, wrapping from 7 to 0.
	ld a, [wTileAnimationTimer]
	inc a
	and %111
	ld [wTileAnimationTimer], a
	ret

StandingTileFrameUndergroundWater:
; Tick the wTileAnimationTimer, wrapping from the last frame of the underground's water to 0.
	ld a, [wTileAnimationTimer]
	inc a
	cp NUM_UNDERGROUND_WATER_FRAMES
	jr c, .got_timer
	xor a
.got_timer
	ld [wTileAnimationTimer], a
	ret

ScrollTileRightLeft:
; Scroll right for 4 ticks, then left for 4 ticks.
	ld a, [wTileAnimationTimer]
	inc a
	and %111
	ld [wTileAnimationTimer], a
	and %100
	jr nz, ScrollTileLeft
	jr ScrollTileRight

ScrollTileUpDown: ; unreferenced
; Scroll up for 4 ticks, then down for 4 ticks.
	ld a, [wTileAnimationTimer]
	inc a
	and %111
	ld [wTileAnimationTimer], a
	and %100
	jr nz, ScrollTileDown
	jr ScrollTileUp

ScrollTileLeft:
	ld h, d
	ld l, e
	ld c, TILE_SIZE / 4
.loop
rept 4
	ld a, [hl]
	rlca
	ld [hli], a
endr
	dec c
	jr nz, .loop
	ret

ScrollTileRight:
	ld h, d
	ld l, e
	ld c, TILE_SIZE / 4
.loop
rept 4
	ld a, [hl]
	rrca
	ld [hli], a
endr
	dec c
	jr nz, .loop
	ret

ScrollTileUp:
	ld h, d
	ld l, e
	ld d, [hl]
	inc hl
	ld e, [hl]
	ld bc, TILE_SIZE - 2
	add hl, bc
	ld a, TILE_SIZE / 4
.loop
	ld c, [hl]
	ld [hl], e
	dec hl
	ld b, [hl]
	ld [hl], d
	dec hl
	ld e, [hl]
	ld [hl], c
	dec hl
	ld d, [hl]
	ld [hl], b
	dec hl
	dec a
	jr nz, .loop
	ret

ScrollTileDown:
	ld h, d
	ld l, e
	ld de, TILE_SIZE - 2
	push hl
	add hl, de
	ld d, [hl]
	inc hl
	ld e, [hl]
	pop hl
	ld a, TILE_SIZE / 4
.loop
	ld b, [hl]
	ld [hl], d
	inc hl
	ld c, [hl]
	ld [hl], e
	inc hl
	ld d, [hl]
	ld [hl], b
	inc hl
	ld e, [hl]
	ld [hl], c
	inc hl
	dec a
	jr nz, .loop
	ret

AnimateFountainTile:
; Save the stack pointer in bc for WriteTile to restore
	ld hl, sp+0
	ld b, h
	ld c, l

	ld hl, .FountainTileFramePointers

; A cycle of 8 frames, updating every tick
	ld a, [wTileAnimationTimer]
	and %111

; hl = [.FountainTileFramePointers + a * 2]
	add a
	add l
	ld l, a
	jr nc, .okay
	inc h
.okay
	ld a, [hli]
	ld h, [hl]
	ld l, a

; Write the tile graphic from hl (now sp) to de (now hl)
	ld sp, hl
	ld l, e
	ld h, d
	jp WriteTile

.FountainTileFramePointers:
	dw .FountainTile1
	dw .FountainTile2
	dw .FountainTile3
	dw .FountainTile4
	dw .FountainTile3
	dw .FountainTile4
	dw .FountainTile5
	dw .FountainTile1

.FountainTile1: INCBIN "gfx/tilesets/fountain/1.2bpp"
.FountainTile2: INCBIN "gfx/tilesets/fountain/2.2bpp"
.FountainTile3: INCBIN "gfx/tilesets/fountain/3.2bpp"
.FountainTile4: INCBIN "gfx/tilesets/fountain/4.2bpp"
.FountainTile5: INCBIN "gfx/tilesets/fountain/5.2bpp"

AnimateWaterTile:
; Save the stack pointer in bc for WriteTile to restore
	ld hl, sp+0
	ld b, h
	ld c, l

; A cycle of 4 frames, updating every other tick
	ld a, [wTileAnimationTimer]
	and %110

; hl = .WaterTileFrames + a * 8
; (a was pre-multiplied by 2 from 'and %110')
	add a
	add a
	add a
	add LOW(.WaterTileFrames)
	ld l, a
	ld a, 0
	adc HIGH(.WaterTileFrames)
	ld h, a

; Write the tile graphic from hl (now sp) to de (now hl)
	ld sp, hl
	ld l, e
	ld h, d
	jp WriteTile

.WaterTileFrames:
	INCBIN "gfx/tilesets/water/water.2bpp"

AnimateWildsWaterTile:
; Like AnimateWaterTile, but in the colors of deep water.
	ld hl, sp+0
	ld b, h
	ld c, l
	ld a, [wTileAnimationTimer]
	and %110
	add a
	add a
	add a
	ld l, a
	ld h, 0
	ld de, .Frames
	add hl, de
	ld sp, hl
	ld hl, vTiles2 tile $14
	jp WriteTile

.Frames:
	INCBIN "gfx/tilesets/wilds/water.2bpp"

AnimateWildsSkyWaterTile:
; Input de points to the destination in VRAM, then the source tile frames.
	ld hl, sp+0
	ld b, h
	ld c, l
	ld l, e
	ld h, d
	ld e, [hl]
	inc hl
	ld d, [hl]
	inc hl

; A cycle of 8 frames, updating every tick
	ld a, [wTileAnimationTimer]
	and %111
	swap a
	add [hl]
	inc hl
	ld h, [hl]
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	ld sp, hl
	ld l, e
	ld h, d
	jp WriteTile

; deep and shallow water, two tiles each
WildsSkyWaterFrames1: dw vTiles2 tile $14, WildsSkyWaterTiles + 0 * 8 tiles
WildsSkyWaterFrames2: dw vTiles2 tile $15, WildsSkyWaterTiles + 1 * 8 tiles
WildsSkyWaterFrames3: dw vTiles2 tile $16, WildsSkyWaterTiles + 2 * 8 tiles
WildsSkyWaterFrames4: dw vTiles2 tile $17, WildsSkyWaterTiles + 3 * 8 tiles

; Theirs are one tile that changes less often: see AnimateWildsSkyShoreTile.
WildsSkyJungleWaterFrames1: dw vTiles2 tile $14, WildsSkyJungleWaterTiles + 0 tiles, WildsSkyJungleWaterTiles + 1 tiles, WildsSkyJungleWaterTiles + 2 tiles, WildsSkyJungleWaterTiles + 3 tiles
WildsSkyJungleWaterFrames2: dw vTiles2 tile $15, WildsSkyJungleWaterTiles + 0 tiles, WildsSkyJungleWaterTiles + 1 tiles, WildsSkyJungleWaterTiles + 2 tiles, WildsSkyJungleWaterTiles + 3 tiles
WildsSkyJungleWaterFrames3: dw vTiles2 tile $16, WildsSkyJungleWaterTiles + 0 tiles, WildsSkyJungleWaterTiles + 1 tiles, WildsSkyJungleWaterTiles + 2 tiles, WildsSkyJungleWaterTiles + 3 tiles
WildsSkyJungleWaterFrames4: dw vTiles2 tile $17, WildsSkyJungleWaterTiles + 0 tiles, WildsSkyJungleWaterTiles + 1 tiles, WildsSkyJungleWaterTiles + 2 tiles, WildsSkyJungleWaterTiles + 3 tiles
WildsSkyMagnetWaterFrames1: dw vTiles2 tile $14, WildsSkyMagnetWaterTiles + 0 tiles, WildsSkyMagnetWaterTiles + 0 tiles, WildsSkyMagnetWaterTiles + 1 tiles, WildsSkyMagnetWaterTiles + 1 tiles
WildsSkyMagnetWaterFrames2: dw vTiles2 tile $15, WildsSkyMagnetWaterTiles + 0 tiles, WildsSkyMagnetWaterTiles + 0 tiles, WildsSkyMagnetWaterTiles + 1 tiles, WildsSkyMagnetWaterTiles + 1 tiles
WildsSkyMagnetWaterFrames3: dw vTiles2 tile $16, WildsSkyMagnetWaterTiles + 0 tiles, WildsSkyMagnetWaterTiles + 0 tiles, WildsSkyMagnetWaterTiles + 1 tiles, WildsSkyMagnetWaterTiles + 1 tiles
WildsSkyMagnetWaterFrames4: dw vTiles2 tile $17, WildsSkyMagnetWaterTiles + 0 tiles, WildsSkyMagnetWaterTiles + 0 tiles, WildsSkyMagnetWaterTiles + 1 tiles, WildsSkyMagnetWaterTiles + 1 tiles

WildsSkyJungleWaterTiles: INCBIN "gfx/tilesets/wilds/sky_jungle_water.2bpp" ; from PokeWilds
WildsSkyMagnetWaterTiles: INCBIN "gfx/tilesets/wilds/sky_magnet_water.2bpp" ; from PokeWilds

WildsSkyWaterTiles:
; from Pokemon Orange, https://github.com/PiaCarrot/pokeorange
	INCBIN "gfx/tilesets/wilds/sky_water.2bpp"

AnimateWildsSkyShoreTile:
; Input de points to the destination in VRAM, then the source for each frame.
	ld hl, sp+0
	ld b, h
	ld c, l
	ld h, d
	ld l, e
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	call GetWildsShoreFrame
	ld sp, hl
	ld h, d
	ld l, e
	jp WriteTile

AnimateWildsShallowsTile:
; Input de points to a tile of the wilds, then the source for each frame. The tile has its place in
; VRAM only while the area needs it.
	ld hl, sp+0
	ld b, h
	ld c, l
	ld h, d
	ld l, e
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	call GetWildsShoreFrame
	ld a, BANK(wWildTileSlots)
	ldh [rWBK], a ; AnimateTileset restores this and the VRAM bank
	ld a, [de]
	and a
	ret z
.got_slot
; Write the tile at hl to slot a.
	cp WILDS_BANK_1_SLOTS
	jr c, .bank_0
	sub WILDS_BANK_1_SLOTS
	cp WILDS_EXTRA_SLOTS - WILDS_BANK_1_SLOTS
	jr c, .got_tile
	add WILDS_EXTRA_TILES - (WILDS_EXTRA_SLOTS - WILDS_BANK_1_SLOTS)
.got_tile
	ld e, a
	ld a, 1
	ldh [rVBK], a
	ld a, e
.bank_0
	ld sp, hl
	ld h, HIGH(vTiles0) >> 4
	bit 7, a
	jr nz, .tiles_1
	ld h, HIGH(vTiles2) >> 4
.tiles_1
	ld l, a
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	jp WriteTile

AnimateWildsStart:
; Near a volcano, use the rest of TilesetWildsAnim, which has lava, too.
	ld a, [wWildVolcanoColors]
	and WILD_VOLCANO_MASK
	ret z
	ld a, NUM_WILDS_ANIM_FRAMES
	ldh [hTileAnimFrame], a
	ret

AnimateTwoWildsSwampTiles:
	push de
	call AnimateWildsSwampTile
	xor a
	ldh [rVBK], a
	inc a ; BANK(wTileAnimationTimer)
	ldh [rWBK], a
	pop de
	ld hl, 4
	add hl, de
	ld d, h
	ld e, l
	; fallthrough

AnimateWildsSwampTile:
; Likewise, for the water of swamps: de points to the tile and its first frame. There are eight.
	ld hl, sp+0
	ld b, h
	ld c, l
	ld h, d
	ld l, e
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [wTileAnimationTimer]
	and %111
	push af
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop af
	swap a
	assert TILE_SIZE == 1 << 4
	add l
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	ld a, BANK(wWildTileSlots)
	ldh [rWBK], a
	ld a, [de]
	and a
	ret z
	jp AnimateWildsShallowsTile.got_slot

AnimateTwoWildsShallowsTiles:
	push de
	call AnimateWildsShallowsTile
	xor a
	ldh [rVBK], a
	inc a ; BANK(wTileAnimationTimer)
	ldh [rWBK], a
	pop de
	ld hl, WILDS_SHALLOWS_LENGTH
	add hl, de
	ld d, h
	ld e, l
	jp AnimateWildsShallowsTile

AnimateFourWildsLavaTiles:
rept 3
	push de
	call AnimateWildsLavaTile
	pop de
	inc e
endr
	; fallthrough

AnimateWildsLavaTile:
; Update tile e of WILDS_LAVA_TILES: first the four of lava, then the shores. Like those of shallow
; water, they have places in VRAM only while the area needs them.
	ld hl, sp+0
	ld b, h
	ld c, l
	ld d, 0
	ld a, BANK(wWildTileSlots)
	ldh [rWBK], a
	ld hl, wWildTileSlots + WILDS_LAVA_TILES
	add hl, de
	ld a, [hl]
	and a
	jr z, .done
	push af ; slot
	ld a, BANK(wTileAnimationTimer)
	ldh [rWBK], a
	ld a, [wTileAnimationTimer]
	and %111
	ld l, a
	ld h, d
	ld a, e
	sub 4
	jr nc, .shore
; There are eight frames of the first tile, then of the next one.
	ld a, e
	add a
	add a
	add a
	add l
	ld l, a
	ld de, WildsUndergroundLavaTiles
	jr .got_frame

.shore
	ld e, a
	add hl, hl
	push de
	ld de, .ShoreFrames
	add hl, de
	pop de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	add hl, de
	ld de, UndergroundLavaShoreTiles
.got_frame
rept 4
	add hl, hl
endr
	assert TILE_SIZE == 1 << 4
	add hl, de
	xor a
	ldh [rVBK], a
	pop af
	jp AnimateWildsShallowsTile.got_slot

.done
	ld a, BANK(wTileAnimationTimer)
	ldh [rWBK], a
	ret

.ShoreFrames:
; the first tile for each value of the timer, like UndergroundLavaShores
	dw 0 * NUM_UNDERGROUND_LAVA_SHORE_TILES
	dw 0 * NUM_UNDERGROUND_LAVA_SHORE_TILES
	dw 1 * NUM_UNDERGROUND_LAVA_SHORE_TILES
	dw 1 * NUM_UNDERGROUND_LAVA_SHORE_TILES
	dw 3 * NUM_UNDERGROUND_LAVA_SHORE_TILES
	dw 2 * NUM_UNDERGROUND_LAVA_SHORE_TILES
	dw 5 * NUM_UNDERGROUND_LAVA_SHORE_TILES
	dw 4 * NUM_UNDERGROUND_LAVA_SHORE_TILES

AnimateWildsFallTiles:
; Waterfalls: the water rolls down, and there are four frames of where it lands.
	ld e, 2
.loop
	push de
	call .AnimateTile
	xor a
	ldh [rVBK], a
	inc a ; BANK(wTileAnimationTimer)
	ldh [rWBK], a
	pop de
	dec e
	bit 7, e
	jr z, .loop
	ret

.AnimateTile:
	ld hl, sp+0
	ld b, h
	ld c, l
	ld a, BANK(wWildTileSlots)
	ldh [rWBK], a
	ld d, 0
	ld hl, wWildTileSlots + WILDS_FALL_TILES
	add hl, de
	ld a, [hl]
	and a
	ret z
	push af
	ldh a, [hVBlankCounter]
	rrca
	rrca
	bit 1, e
	jr nz, .landing
; Each tile is there twice, so it can start at any row.
	and %111
	cpl
	add 8 + 1
	add a
	bit 0, e
	jr z, .got_offset
	add 2 * TILE_SIZE
	jr .got_offset
.landing
	and %110
	add a
	add a
	add a
	add 4 * TILE_SIZE
.got_offset
	ld e, a
	ld hl, WildsFallTiles
	add hl, de
	pop af
	jp AnimateWildsShallowsTile.got_slot

WildsFallTiles: INCBIN "gfx/tilesets/wilds/waterfall.2bpp"

GetWildsShoreFrame:
; Point hl to the current one of the frames at hl. Preserves bc and de.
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
	ret

MACRO shore_frames
; destination, source, tile in that, tiles per frame: the waves come and go
	dw \1
	for i, 3
		dw \2 + (i * \4 + \3) * TILE_SIZE
	endr
	dw \2 + (\4 + \3) * TILE_SIZE
ENDM

WildsSkyShores:
	shore_frames vTiles2 tile $41, WildsSkyShoreTiles, 0, NUM_WILDS_SKY_SHORE_TILES
	shore_frames vTiles2 tile $42, WildsSkyShoreTiles, 1, NUM_WILDS_SKY_SHORE_TILES
	shore_frames vTiles2 tile $43, WildsSkyShoreTiles, 2, NUM_WILDS_SKY_SHORE_TILES
	shore_frames vTiles2 tile $49, WildsSkyShoreTiles, 3, NUM_WILDS_SKY_SHORE_TILES
	shore_frames vTiles2 tile $4a, WildsSkyShoreTiles, 4, NUM_WILDS_SKY_SHORE_TILES
	shore_frames vTiles2 tile $4b, WildsSkyShoreTiles, 5, NUM_WILDS_SKY_SHORE_TILES
	shore_frames vTiles2 tile $4c, WildsSkyShoreTiles, 6, NUM_WILDS_SKY_SHORE_TILES
	shore_frames vTiles2 tile $4d, WildsSkyShoreTiles, 7, NUM_WILDS_SKY_SHORE_TILES
	assert @ - WildsSkyShores == NUM_WILDS_SKY_SHORE_TILES * WILDS_SKY_SHORE_LENGTH

; The shores of the other islands: the water is above, at the left, on both sides, and only at the
; corner. The blocks flip these for the other directions.
WildsSkyJungleShores:
	shore_frames vTiles2 tile $13, WildsSkyJungleShoreTiles, 0, NUM_WILDS_SKY_SHORE_TILES
	shore_frames vTiles2 tile $19, WildsSkyJungleShoreTiles, 1, NUM_WILDS_SKY_SHORE_TILES
	shore_frames vTiles2 tile $1a, WildsSkyJungleShoreTiles, 2, NUM_WILDS_SKY_SHORE_TILES
	shore_frames vTiles2 tile $1b, WildsSkyJungleShoreTiles, 3, NUM_WILDS_SKY_SHORE_TILES
	shore_frames vTiles2 tile $1c, WildsSkyJungleShoreTiles, 4, NUM_WILDS_SKY_SHORE_TILES
	shore_frames vTiles2 tile $1d, WildsSkyJungleShoreTiles, 5, NUM_WILDS_SKY_SHORE_TILES
	shore_frames vTiles2 tile $1e, WildsSkyJungleShoreTiles, 6, NUM_WILDS_SKY_SHORE_TILES
	shore_frames vTiles2 tile $1f, WildsSkyJungleShoreTiles, 7, NUM_WILDS_SKY_SHORE_TILES
WildsSkyMagnetShores:
	shore_frames vTiles2 tile $13, WildsSkyMagnetShoreTiles, 0, NUM_WILDS_SKY_SHORE_TILES
	shore_frames vTiles2 tile $19, WildsSkyMagnetShoreTiles, 1, NUM_WILDS_SKY_SHORE_TILES
	shore_frames vTiles2 tile $1a, WildsSkyMagnetShoreTiles, 2, NUM_WILDS_SKY_SHORE_TILES
	shore_frames vTiles2 tile $1b, WildsSkyMagnetShoreTiles, 3, NUM_WILDS_SKY_SHORE_TILES
	shore_frames vTiles2 tile $1c, WildsSkyMagnetShoreTiles, 4, NUM_WILDS_SKY_SHORE_TILES
	shore_frames vTiles2 tile $1d, WildsSkyMagnetShoreTiles, 5, NUM_WILDS_SKY_SHORE_TILES
	shore_frames vTiles2 tile $1e, WildsSkyMagnetShoreTiles, 6, NUM_WILDS_SKY_SHORE_TILES
	shore_frames vTiles2 tile $1f, WildsSkyMagnetShoreTiles, 7, NUM_WILDS_SKY_SHORE_TILES
	assert @ - WildsSkyJungleShores == 2 * NUM_WILDS_SKY_SHORE_TILES * WILDS_SKY_SHORE_LENGTH

WildsSkyJungleShoreTiles: INCBIN "gfx/tilesets/wilds/sky_jungle_shore.2bpp"
WildsSkyMagnetShoreTiles: INCBIN "gfx/tilesets/wilds/sky_magnet_shore.2bpp"

WildsSkyShoreTiles:
	INCBIN "gfx/tilesets/wilds/sky_shore.2bpp"

; shallow water, then where it meets deep water
WildsShallows:
	shore_frames wWildTileSlots + $84, WildsShallowsTiles,  0, NUM_WILDS_SHALLOWS_TILES
	shore_frames wWildTileSlots + $85, WildsShallowsTiles,  1, NUM_WILDS_SHALLOWS_TILES
	shore_frames wWildTileSlots + $86, WildsShallowsTiles,  2, NUM_WILDS_SHALLOWS_TILES
	shore_frames wWildTileSlots + $87, WildsShallowsTiles,  3, NUM_WILDS_SHALLOWS_TILES
	shore_frames wWildTileSlots + $89, WildsShallowsTiles,  4, NUM_WILDS_SHALLOWS_TILES
	shore_frames wWildTileSlots + $8b, WildsShallowsTiles,  5, NUM_WILDS_SHALLOWS_TILES
	shore_frames wWildTileSlots + $8c, WildsShallowsTiles,  6, NUM_WILDS_SHALLOWS_TILES
	shore_frames wWildTileSlots + $8d, WildsShallowsTiles,  7, NUM_WILDS_SHALLOWS_TILES
	shore_frames wWildTileSlots + $8e, WildsShallowsTiles,  8, NUM_WILDS_SHALLOWS_TILES
	shore_frames wWildTileSlots + $8f, WildsShallowsTiles,  9, NUM_WILDS_SHALLOWS_TILES
	shore_frames wWildTileSlots + $93, WildsShallowsTiles, 10, NUM_WILDS_SHALLOWS_TILES
	assert @ - WildsShallows == NUM_WILDS_SHALLOWS_TILES * WILDS_SHALLOWS_LENGTH

WildsSwampFrames:
; tile of the wilds, first of its frames: one of the water, then one of the shores of mud
	dw wWildTileSlots + $55, WildsSwampTiles + 0 * 8 tiles
	dw wWildTileSlots + $2f7, WildsSwampShoreTiles + 0 * 8 tiles
	dw wWildTileSlots + $57, WildsSwampTiles + 1 * 8 tiles
	dw wWildTileSlots + $2f8, WildsSwampShoreTiles + 1 * 8 tiles
	dw wWildTileSlots + $58, WildsSwampTiles + 2 * 8 tiles
	dw wWildTileSlots + $2f9, WildsSwampShoreTiles + 2 * 8 tiles
	dw wWildTileSlots + $59, WildsSwampTiles + 3 * 8 tiles
	dw wWildTileSlots + $2fa, WildsSwampShoreTiles + 3 * 8 tiles
	assert @ - WildsSwampFrames == NUM_WILDS_SWAMP_TILES * 2 * 4

WildsSwampTiles:
	INCBIN "gfx/tilesets/wilds/swamp.2bpp"

WildsSwampShoreTiles:
	INCBIN "gfx/tilesets/wilds/swamp_shore.2bpp"

WildsShallowsTiles:
	INCBIN "gfx/tilesets/wilds/shallows.2bpp"

; seaweed, two tiles, and a bubble
WildsGrottoFrames1: dw vTiles2 tile $00, WildsGrottoTiles + 0 * 8 tiles
WildsGrottoFrames2: dw vTiles2 tile $01, WildsGrottoTiles + 1 * 8 tiles
WildsGrottoFrames3: dw vTiles2 tile $02, WildsGrottoTiles + 2 * 8 tiles

WildsGrottoTiles:
; from Pokemon Orange, https://github.com/PiaCarrot/pokeorange
	INCBIN "gfx/tilesets/wilds/grotto_anims.2bpp"

; the lava of the underground, four tiles
WildsUndergroundLavaFrames1: dw vTiles2 tile $00, WildsUndergroundLavaTiles + 0 * 8 tiles
WildsUndergroundLavaFrames2: dw vTiles2 tile $01, WildsUndergroundLavaTiles + 1 * 8 tiles
WildsUndergroundLavaFrames3: dw vTiles2 tile $02, WildsUndergroundLavaTiles + 2 * 8 tiles
WildsUndergroundLavaFrames4: dw vTiles2 tile $03, WildsUndergroundLavaTiles + 3 * 8 tiles

WildsUndergroundLavaTiles:
	INCBIN "gfx/tilesets/wilds/underground_lava.2bpp"

MACRO write_four_tiles
; Copy four tiles from hl to de, then restore the stack pointer from bc and VRAM bank 0, and return.
	ld sp, hl
	ld h, d
	ld l, e
rept 4 * TILE_SIZE / 2
	pop de
	ld a, e
	ld [hli], a
	ld a, d
	ld [hli], a
endr
	ld h, b
	ld l, c
	ld sp, hl
	xor a
	ldh [rVBK], a
	ret
ENDM

AnimateUndergroundShoreTiles:
; Input de points to the bank and the address in VRAM, then the source of four tiles for each value
; of the timer.
	ld hl, sp+0
	ld b, h
	ld c, l
	ld h, d
	ld l, e
	ld a, [hli]
	ldh [rVBK], a
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [wTileAnimationTimer]
	and %111
	add a
	add l
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp AnimateWildsShoreTiles.WriteFourTiles

MACRO shore_tiles
; source, tiles of VRAM, tile in these, tiles per frame, frame for each value of the timer
	db BANK(\2)
	dw \2 tile (\3)
	for i, 5, _NARG + 1
		dw \1 + (\<i> * \4 + SHORE_TILE) * TILE_SIZE
	endr
ENDM

; The foam at the shores of the underground's lava. The tiles that move are the first ones after
; those of the rock.
UndergroundLavaShores:
for SHORE_TILE, 0, NUM_UNDERGROUND_LAVA_SHORE_TILES, 4
if SHORE_TILE < NUM_UNDERGROUND_LAVA_SHORE_LOW_TILES
	shore_tiles UndergroundLavaShoreTiles, vTiles2, UNDERGROUND_SHORE_TILE + SHORE_TILE, NUM_UNDERGROUND_LAVA_SHORE_TILES, 0, 0, 1, 1, 3, 2, 5, 4
else
	shore_tiles UndergroundLavaShoreTiles, vTiles5, UNDERGROUND_SHORE_BANK_1_TILE + SHORE_TILE - NUM_UNDERGROUND_LAVA_SHORE_LOW_TILES, NUM_UNDERGROUND_LAVA_SHORE_TILES, 0, 0, 1, 1, 3, 2, 5, 4
endc
endr

UndergroundLavaShoreTiles:
	INCBIN "gfx/tilesets/wilds/underground_lava_shore.2bpp"

DEF NUM_WILDS_SHORE_FRAMES EQU 7

AnimateWildsShoreTiles:
; Waves roll onto the beach. Copy four tiles, starting at tile de of NUM_WILDS_SHORE_TILES.
	ld hl, sp+0
	ld b, h
	ld c, l
	ld a, [wTileAnimationTimer]
	and %111
	cp NUM_WILDS_SHORE_FRAMES
	jr c, .got_frame
	xor a
.got_frame
	ld hl, .Frames
	assert NUM_WILDS_SHORE_TILES * TILE_SIZE == $100
	add h
	ld h, a
; hl = the frame's tiles, de = the place in VRAM
	swap e ; tiles to bytes
	ld a, l
	add e
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	ld a, e
	add LOW(vTiles5 tile WILDS_SHORE_TILE)
	ld e, a
	adc HIGH(vTiles5 tile WILDS_SHORE_TILE)
	sub e
	ld d, a

	ld a, BANK(vTiles5)
	ldh [rVBK], a
.WriteFourTiles:
	write_four_tiles

.Frames:
	INCBIN "gfx/tilesets/wilds/shore.2bpp"
	assert @ - .Frames == NUM_WILDS_SHORE_FRAMES * NUM_WILDS_SHORE_TILES * TILE_SIZE

ForestTreeLeftAnimation:
; Save the stack pointer in bc for WriteTile to restore
	ld hl, sp+0
	ld b, h
	ld c, l

; Only animate this during the Celebi event
	ld a, [wCelebiEvent]
	bit CELEBIEVENT_FOREST_IS_RESTLESS_F, a
	jr nz, .do_animation
	ld hl, ForestTreeLeftFrames
	jr .got_frames

.do_animation
; A cycle of 2 frames, updating every tick
	ld a, [wTileAnimationTimer]
	call GetForestTreeFrame

; hl = ForestTreeLeftFrames + a * 8
; (a was pre-multiplied by 2 from GetForestTreeFrame)
	add a
	add a
	add a
	add LOW(ForestTreeLeftFrames)
	ld l, a
	ld a, 0
	adc HIGH(ForestTreeLeftFrames)
	ld h, a

.got_frames
; Write the tile graphic from hl (now sp) to tile $0c (now hl)
	ld sp, hl
	ld hl, vTiles2 tile $0c
	jp WriteTile

ForestTreeLeftFrames:
	INCBIN "gfx/tilesets/forest-tree/1.2bpp"
	INCBIN "gfx/tilesets/forest-tree/2.2bpp"

ForestTreeRightFrames:
	INCBIN "gfx/tilesets/forest-tree/3.2bpp"
	INCBIN "gfx/tilesets/forest-tree/4.2bpp"

ForestTreeRightAnimation:
; Save the stack pointer in bc for WriteTile to restore
	ld hl, sp+0
	ld b, h
	ld c, l

; Only animate this during the Celebi event
	ld a, [wCelebiEvent]
	bit CELEBIEVENT_FOREST_IS_RESTLESS_F, a
	jr nz, .do_animation
	ld hl, ForestTreeRightFrames
	jr .got_frames

.do_animation
; A cycle of 2 frames, updating every tick
	ld a, [wTileAnimationTimer]
	call GetForestTreeFrame

; hl = ForestTreeRightFrames + a * 8
; (a was pre-multiplied by 2 from GetForestTreeFrame)
	add a
	add a
	add a
	add LOW(ForestTreeLeftFrames)
	ld l, a
	ld a, 0
	adc HIGH(ForestTreeLeftFrames)
	ld h, a
	push bc
	ld bc, ForestTreeRightFrames - ForestTreeLeftFrames
	add hl, bc
	pop bc

.got_frames
; Write the tile graphic from hl (now sp) to tile $0f (now hl)
	ld sp, hl
	ld hl, vTiles2 tile $0f
	jp WriteTile

ForestTreeLeftAnimation2:
; Save the stack pointer in bc for WriteTile to restore
	ld hl, sp+0
	ld b, h
	ld c, l

; Only animate this during the Celebi event
	ld a, [wCelebiEvent]
	bit CELEBIEVENT_FOREST_IS_RESTLESS_F, a
	jr nz, .do_animation
	ld hl, ForestTreeLeftFrames
	jr .got_frames

.do_animation
; A cycle of 2 frames, updating every tick
	ld a, [wTileAnimationTimer]
	call GetForestTreeFrame

; Offset by 1 frame from ForestTreeLeftAnimation
	xor %10

; hl = ForestTreeLeftFrames + a * 8
; (a was pre-multiplied by 2 from GetForestTreeFrame)
	add a
	add a
	add a
	add LOW(ForestTreeLeftFrames)
	ld l, a
	ld a, 0
	adc HIGH(ForestTreeLeftFrames)
	ld h, a

.got_frames
; Write the tile graphic from hl (now sp) to tile $0c (now hl)
	ld sp, hl
	ld hl, vTiles2 tile $0c
	jp WriteTile

ForestTreeRightAnimation2:
; Save the stack pointer in bc for WriteTile to restore
	ld hl, sp+0
	ld b, h
	ld c, l

; Only animate this during the Celebi event
	ld a, [wCelebiEvent]
	bit CELEBIEVENT_FOREST_IS_RESTLESS_F, a
	jr nz, .do_animation
	ld hl, ForestTreeRightFrames
	jr .got_frames

.do_animation
; A cycle of 2 frames, updating every tick
	ld a, [wTileAnimationTimer]
	call GetForestTreeFrame

; Offset by 1 frame from ForestTreeRightAnimation
	xor %10

; hl = ForestTreeRightFrames + a * 8
; (a was pre-multiplied by 2 from GetForestTreeFrame)
	add a
	add a
	add a
	add LOW(ForestTreeLeftFrames)
	ld l, a
	ld a, 0
	adc HIGH(ForestTreeLeftFrames)
	ld h, a
	push bc
	ld bc, ForestTreeRightFrames - ForestTreeLeftFrames
	add hl, bc
	pop bc

.got_frames
; Write the tile graphic from hl (now sp) to tile $0f (now hl)
	ld sp, hl
	ld hl, vTiles2 tile $0f
	jp WriteTile

GetForestTreeFrame:
; Return 0 if a is even, or 2 if odd.
	and a
	jr z, .even
	cp 1
	jr z, .odd
	cp 2
	jr z, .even
	cp 3
	jr z, .odd
	cp 4
	jr z, .even
	cp 5
	jr z, .odd
	cp 6
	jr z, .even
.odd
	ld a, 2
	scf
	ret
.even
	xor a
	ret

AnimateFlowerTile:
; Save the stack pointer in bc for WriteTile to restore
	ld hl, sp+0
	ld b, h
	ld c, l

; A cycle of 2 frames, updating every other tick
	ld a, [wTileAnimationTimer]
	and %10

; CGB has different tile graphics for flowers
	ld e, a
	ldh a, [hCGB]
	and 1
	add e

; hl = .FlowerTileFrames + a * 16
	swap a
	ld e, a
	ld d, 0
	ld hl, .FlowerTileFrames
	add hl, de

; Write the tile graphic from hl (now sp) to tile $03 (now hl)
	ld sp, hl
	ld hl, vTiles2 tile $03
	jp WriteTile

.FlowerTileFrames:
	INCBIN "gfx/tilesets/flower/dmg_1.2bpp"
	INCBIN "gfx/tilesets/flower/cgb_1.2bpp"
	INCBIN "gfx/tilesets/flower/dmg_2.2bpp"
	INCBIN "gfx/tilesets/flower/cgb_2.2bpp"

AnimateSeaweedTile:
; Save the stack pointer in bc for WriteTile to restore
	ld hl, sp+0
	ld b, h
	ld c, l

; A cycle of 2 frames, updating every 4 ticks
	ld a, [wTileAnimationTimer]
	and %100
	add a
	add a
	add LOW(.SeaweedTileFrames)
	ld l, a
	adc HIGH(.SeaweedTileFrames)
	sub l
	ld h, a

; Write the tile graphic from hl (now sp) to tile $03 (now hl)
	ld sp, hl
	ld hl, vTiles2 tile $03
	jp WriteTile

.SeaweedTileFrames:
	INCBIN "gfx/tilesets/seaweed/1.2bpp"
	INCBIN "gfx/tilesets/seaweed/2.2bpp"

AnimateLavaBubbleTile1:
; Save the stack pointer in bc for WriteTile to restore
	ld hl, sp+0
	ld b, h
	ld c, l

; A cycle of 4 frames, updating every other tick
	ld a, [wTileAnimationTimer]
	and %110

; Offset by 2 frames from AnimateLavaBubbleTile2
	srl a
	inc a
	inc a
	and %011

; hl = LavaBubbleTileFrames + a * 16
	swap a
	ld e, a
	ld d, 0
	ld hl, LavaBubbleTileFrames
	add hl, de

; Write the tile graphic from hl (now sp) to tile $5b (now hl)
	ld sp, hl
	ld hl, vTiles2 tile $5b
	jp WriteTile

AnimateLavaBubbleTile2:
; Save the stack pointer in bc for WriteTile to restore
	ld hl, sp+0
	ld b, h
	ld c, l

; A cycle of 4 frames, updating every other tick
	ld a, [wTileAnimationTimer]
	and %110

; hl = LavaBubbleTileFrames + a * 8
; (a was pre-multiplied by 2 from 'and %110')
	add a
	add a
	add a
	ld e, a
	ld d, 0
	ld hl, LavaBubbleTileFrames
	add hl, de

; Write the tile graphic from hl (now sp) to tile $38 (now hl)
	ld sp, hl
	ld hl, vTiles2 tile $38
	jp WriteTile

LavaBubbleTileFrames:
	INCBIN "gfx/tilesets/lava/1.2bpp"
	INCBIN "gfx/tilesets/lava/2.2bpp"
	INCBIN "gfx/tilesets/lava/3.2bpp"
	INCBIN "gfx/tilesets/lava/4.2bpp"

AnimateTowerPillarTile:
; Input de points to the destination in VRAM, then the source tile frames

; Save the stack pointer in bc for WriteTile to restore
	ld hl, sp+0
	ld b, h
	ld c, l

; A cycle of 8 frames, updating every tick
	ld a, [wTileAnimationTimer]
	and %111

; a = [.TowerPillarTileFrameOffsets + a]
	ld hl, .TowerPillarTileFrameOffsets
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld a, [hl]

; de = the destination in VRAM
	ld l, e
	ld h, d
	ld e, [hl]
	inc hl
	ld d, [hl]
	inc hl

; hl = the source tile frames + offset a
	add [hl]
	inc hl
	ld h, [hl]
	ld l, a
	ld a, 0
	adc h
	ld h, a

; Write the tile graphic from hl (now sp) to de (now hl)
	ld sp, hl
	ld l, e
	ld h, d
	jr WriteTile

.TowerPillarTileFrameOffsets:
	db 0 tiles
	db 1 tiles
	db 2 tiles
	db 3 tiles
	db 4 tiles
	db 3 tiles
	db 2 tiles
	db 1 tiles

StandingTileFrame:
; Tick the wTileAnimationTimer.
	ld hl, wTileAnimationTimer
	inc [hl]
	ret

AnimateWhirlpoolTile:
; Input de points to the destination in VRAM, then the source tile frames

; Save the stack pointer in bc for WriteTile to restore
	ld hl, sp+0
	ld b, h
	ld c, l

; de = the destination in VRAM
	ld l, e
	ld h, d
	ld e, [hl]
	inc hl
	ld d, [hl]
	inc hl

; A cycle of 4 frames, updating every tick
	ld a, [wTileAnimationTimer]
	and %11

; hl = the source tile frames + a * 16
	swap a
	add [hl]
	inc hl
	ld h, [hl]
	ld l, a
	ld a, 0
	adc h
	ld h, a

; Write the tile graphic from hl (now sp) to de (now hl)
	ld sp, hl
	ld l, e
	ld h, d
	jr WriteTile

WriteTileFromAnimBuffer:
; Save the stack pointer in bc for WriteTile to restore
	ld hl, sp+0
	ld b, h
	ld c, l

; Write the tile graphic from wTileAnimBuffer (now sp) to de (now hl)
	ld hl, wTileAnimBuffer
	ld sp, hl
	ld h, d
	ld l, e
	jr WriteTile

ReadTileToAnimBuffer:
; Save the stack pointer in bc for WriteTile to restore
	ld hl, sp+0
	ld b, h
	ld c, l

; Write the tile graphic from de (now sp) to wTileAnimBuffer (now hl)
	ld h, d
	ld l, e
	ld sp, hl
	ld hl, wTileAnimBuffer
	; fallthrough

WriteTile:
; Write one tile from sp to hl.
; The stack pointer has been saved in bc.

; This function cannot be called, only jumped to,
; because it relocates the stack pointer to quickly
; copy data with a "pop slide".

	pop de
	ld [hl], e
	inc hl
	ld [hl], d
rept (TILE_SIZE - 2) / 2
	pop de
	inc hl
	ld [hl], e
	inc hl
	ld [hl], d
endr

; Restore the stack pointer from bc
	ld h, b
	ld l, c
	ld sp, hl
	ret

AnimateWaterPalette:
; Transition between color values 0-2 for color 0 in palette 3.

; Don't update the palette on DMG
	ldh a, [hCGB]
	and a
	ret z

; Don't update a non-standard palette order
	ldh a, [rBGP]
	cp %11100100
	ret nz

; Only update on even ticks
	ld a, [wTileAnimationTimer]
	ld l, a
	and 1 ; odd
	ret nz

; Ready for BGPD input
	ld a, BGPI_AUTOINC palette PAL_BG_WATER color 0
	ldh [rBGPI], a

	ldh a, [rWBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rWBK], a

; A cycle of 4 colors (0 1 2 1), updating every other tick
	ld a, l
	and %110
	jr z, .color0
	cp %100
	jr z, .color2

; Copy one color from hl to rBGPI via rBGPD

; color1
	ld hl, wBGPals1 palette PAL_BG_WATER color 1
	ld a, [hli]
	ldh [rBGPD], a
	ld a, [hli]
	ldh [rBGPD], a
	jr .end

.color0
	ld hl, wBGPals1 palette PAL_BG_WATER color 0
	ld a, [hli]
	ldh [rBGPD], a
	ld a, [hli]
	ldh [rBGPD], a
	jr .end

.color2
	ld hl, wBGPals1 palette PAL_BG_WATER color 2
	ld a, [hli]
	ldh [rBGPD], a
	ld a, [hli]
	ldh [rBGPD], a

.end
	pop af
	ldh [rWBK], a
	ret

FlickeringCaveEntrancePalette:
; Don't update the palette on DMG
	ldh a, [hCGB]
	and a
	ret z

; Don't update a non-standard palette order
	ldh a, [rBGP]
	cp %11100100
	ret nz

; We only want to be here if we're in a dark cave.
	ld a, [wTimeOfDayPalset]
	cp DARKNESS_PALSET
	ret nz

	ldh a, [rWBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rWBK], a

; Ready for BGPD input
	ld a, BGPI_AUTOINC palette PAL_BG_YELLOW color 0
	ldh [rBGPI], a

; A cycle of 2 colors (0 2), updating every other vblank
	ldh a, [hVBlankCounter]
	and %10
	jr nz, .color1

; Copy one color from hl to rBGPI via rBGPD

; color0
	ld hl, wBGPals1 palette PAL_BG_YELLOW color 0
	jr .okay

.color1
	ld hl, wBGPals1 palette PAL_BG_YELLOW color 1

.okay
	ld a, [hli]
	ldh [rBGPD], a
	ld a, [hli]
	ldh [rBGPD], a

	pop af
	ldh [rWBK], a
	ret

TowerPillarTilePointer1:  dw vTiles2 tile $2d, TowerPillarTile1
TowerPillarTilePointer2:  dw vTiles2 tile $2f, TowerPillarTile2
TowerPillarTilePointer3:  dw vTiles2 tile $3d, TowerPillarTile3
TowerPillarTilePointer4:  dw vTiles2 tile $3f, TowerPillarTile4
TowerPillarTilePointer5:  dw vTiles2 tile $3c, TowerPillarTile5
TowerPillarTilePointer6:  dw vTiles2 tile $2c, TowerPillarTile6
TowerPillarTilePointer7:  dw vTiles2 tile $4d, TowerPillarTile7
TowerPillarTilePointer8:  dw vTiles2 tile $4f, TowerPillarTile8
TowerPillarTilePointer9:  dw vTiles2 tile $5d, TowerPillarTile9
TowerPillarTilePointer10: dw vTiles2 tile $5f, TowerPillarTile10

TowerPillarTile1:  INCBIN "gfx/tilesets/tower-pillar/1.2bpp"
TowerPillarTile2:  INCBIN "gfx/tilesets/tower-pillar/2.2bpp"
TowerPillarTile3:  INCBIN "gfx/tilesets/tower-pillar/3.2bpp"
TowerPillarTile4:  INCBIN "gfx/tilesets/tower-pillar/4.2bpp"
TowerPillarTile5:  INCBIN "gfx/tilesets/tower-pillar/5.2bpp"
TowerPillarTile6:  INCBIN "gfx/tilesets/tower-pillar/6.2bpp"
TowerPillarTile7:  INCBIN "gfx/tilesets/tower-pillar/7.2bpp"
TowerPillarTile8:  INCBIN "gfx/tilesets/tower-pillar/8.2bpp"
TowerPillarTile9:  INCBIN "gfx/tilesets/tower-pillar/9.2bpp"
TowerPillarTile10: INCBIN "gfx/tilesets/tower-pillar/10.2bpp"

WhirlpoolFrames1: dw vTiles2 tile $32, WhirlpoolTiles1
WhirlpoolFrames2: dw vTiles2 tile $33, WhirlpoolTiles2
WhirlpoolFrames3: dw vTiles2 tile $42, WhirlpoolTiles3
WhirlpoolFrames4: dw vTiles2 tile $43, WhirlpoolTiles4

WhirlpoolTiles1: INCBIN "gfx/tilesets/whirlpool/1.2bpp"
WhirlpoolTiles2: INCBIN "gfx/tilesets/whirlpool/2.2bpp"
WhirlpoolTiles3: INCBIN "gfx/tilesets/whirlpool/3.2bpp"
WhirlpoolTiles4: INCBIN "gfx/tilesets/whirlpool/4.2bpp"
