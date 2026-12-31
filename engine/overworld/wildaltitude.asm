; What there is to find in the mountains (see engine/overworld/wildheights.asm for the mountains themselves):
; - how high up the player is, for the wild Pokemon and the weather
; - crystals on the summits

WildMapPermutation:
	assert LOW(WildMapPermutation) == 0
INCLUDE "engine/overworld/wildsky_permutation.asm"

WildMapNoise:
	REDEF NOISE_TABLE EQUS "WildMapPermutation"
INCLUDE "engine/overworld/wildnoise.asm"

WildGetAltitude::
; Return the terrace that the player is on in c: 0 for low ground.
; This works out the same noise as the generator, for the block corner that's the closest to the player.
	ld a, [wWildPage]
	ld c, a
	ld a, [wXCoord]
	inc a
	srl a
	ld d, a
	ld a, [wWildOriginX]
	add d
	ld d, a
	jr nc, .got_x
	ld a, c
	xor 1 << WILDS_PAGE_X_F
	ld c, a
.got_x
	ld a, [wYCoord]
	inc a
	srl a
	ld e, a
	ld a, [wWildOriginY]
	add e
	ld e, a
	jr nc, .got_y
	ld a, c
	xor 1 << WILDS_PAGE_Y_F
	ld c, a
.got_y
	ld hl, .ElevationLayer
	call .GetLayer
	ld b, a
	ld hl, .HillsLayer
	push bc
	call .GetLayer
	pop bc
	add b
	ld b, a
	cp WILDS_HEIGHT_MIN_LEVEL
	ld a, 0
	jr c, .got_level
	ld hl, .TemperatureLayer
	push bc
	call .GetLayer
	pop bc
	ld d, a
	ld e, b
	farcall WildGetHeightLevel
	ld a, c
	swap a
.got_level
	ld c, a
	ret

MACRO altitude_layer
; log2 of the cell size, *_NOISE, then the index into wWildSeed and the value to xor for both salts, like in
; WildNoiseLayers
	db \1, \2, \3, \4, \5, \6
ENDM

.ElevationLayer:   altitude_layer 5, ELEVATION_NOISE, 0, $00, 1, $00
.HillsLayer:       altitude_layer 3, HILLS_NOISE, 1, $5a, 2, $00
.TemperatureLayer: altitude_layer 5, CLIMATE_NOISE, 3, $3c, 0, $c3

.GetLayer:
; Return the layer at hl for corner d, e of page c in a. Preserves cde.
; The corners of its cell go to wWildGenSeed, and where it is in there to wWildGenX and wWildGenY.
	push bc
	push de
	ld a, [hli]
	ld [wWildGenShift], a
	ld a, [hli]
	ld [wWildGenAmplitude], a
	call .GetSalt
	ld [wWildGenSalt1], a
	call .GetSalt
	ld [wWildGenSalt2], a

	ld a, [wWildGenShift]
	cp 5
	ld b, (1 << 5) - 1
	jr z, .got_mask
	ld b, (1 << 3) - 1
.got_mask
	ld a, d
	and b
	ld [wWildGenX], a
	ld a, e
	and b
	ld [wWildGenY], a
	ld a, c
	rrca
	ld a, d
	call .GetCell
	ld d, a
	ld a, c
	rrca
	rrca
	ld a, e
	call .GetCell
	ld e, a

; the noise at the corners
	ld a, [wWildGenShift]
	cp 5
	ld b, ($200 >> 5) - 1
	jr z, .got_cell_mask
	ld b, ($200 >> 3) - 1
.got_cell_mask
	ld hl, wWildGenSeed
	call .GetRow
	inc e
	ld a, e
	and b
	ld e, a
	call .GetRow

; The same steps as in WildStartNoiseCells, so that it rounds the same way.
	ld hl, wWildGenSeed + 1
	ld a, [hld]
	sub [hl]
	call .Divide
	push hl ; change along the top edge
	ld hl, wWildGenSeed + 3
	ld a, [hld]
	sub [hl]
	call .Divide ; along the bottom edge
	pop de
	ld a, l
	sub e
	ld l, a
	ld a, h
	sbc d
	ld h, a
	call .DivideAgain
	ld a, [wWildGenY]
	call .Multiply
	add hl, de
	ld a, [wWildGenX]
	call .Multiply
	push hl
	ld a, [wWildGenSeed + 0]
	ld b, a
	ld a, [wWildGenSeed + 2]
	sub b
	call .Divide ; along the left edge
	ld a, [wWildGenY]
	call .Multiply
	pop de
	add hl, de
	ld a, [wWildGenSeed + 0]
	add h
	pop de
	pop bc
	ret

.GetSalt:
	ld a, [hli]
	push de
	push hl
	ld e, a
	ld d, 0
	ld hl, wWildSeed
	add hl, de
	ld a, [hl]
	pop hl
	pop de
	xor [hl]
	inc hl
	ret

.GetCell:
; Divide a by the cell size. Carry is the ninth bit.
	ld hl, wWildGenShift
	ld b, [hl]
	rra
	jr .divided_once
.cell_loop
	srl a
.divided_once
	dec b
	jr nz, .cell_loop
	ret

.GetRow:
; Write the noise at d, e and the next column to hl. The grid is b + 1 points wide. Preserves b, d and e.
	call WildMapNoise.GetNoise
	ld [hli], a
	push de
	inc d
	ld a, d
	and b
	ld d, a
	call WildMapNoise.GetNoise
	ld [hli], a
	pop de
	ret

.Divide:
; hl = signed a * 256 / cell size
	ld h, a
	ld l, 0
.DivideAgain:
	ld a, [wWildGenShift]
.divide_loop
	sra h
	rr l
	dec a
	jr nz, .divide_loop
	ret

.Multiply:
; hl = hl * a, for a < 32. Preserves de.
	push de
	ld d, h
	ld e, l
	ld hl, 0
	add a
	add a
	add a
	ld b, 5
.multiply_loop
	add hl, hl
	add a
	jr nc, .no_add
	add hl, de
.no_add
	dec b
	jr nz, .multiply_loop
	pop de
	ret


; Crystals. The highest place of an area has one, if it's on a summit: ground from WILDS_SUMMIT_LEVEL up is covered in
; snow, whatever its climate.

DEF SUMMIT_SIDE EQU 3 ; blocks at each side of the area that can't have it
DEF SUMMIT_FIRST EQU MAP_CONNECTION_PADDING_WIDTH + SUMMIT_SIDE ; in wWildGenRows, with its border
DEF SUMMIT_COLUMNS EQU WILDS_AREA_SIZE - 2 * SUMMIT_SIDE

WildPlaceSummit::
; Put WILDS_BLOCK_SUMMIT in wWildNextBlocks if this area has a summit. This is called from the WRAM bank of that.
	ld hl, wWildGenRows + WILDS_ROW_STRIDE * SUMMIT_FIRST + SUMMIT_FIRST + WILDS_ELEVATION
	ld de, wWildNextBlocks + WILDS_BUFFER_SIZE * SUMMIT_FIRST + SUMMIT_FIRST
	xor a
	ld [wWildGenRowHash], a ; the highest so far
	ld b, SUMMIT_COLUMNS - 1 ; there's a block in front of it
.row
	ld c, SUMMIT_COLUMNS
.column
	ld a, [hl]
	cp WILDS_SUMMIT_LEVEL - WILDS_HEIGHT_COLD
	jr c, .next
	push hl
	push bc
	ld b, a
; cold ground is higher up than that
	ld a, l
	add WILDS_TEMPERATURE - WILDS_ELEVATION
	ld l, a
	ld a, WILDS_HEIGHT_COLD
	sub [hl]
	jr nc, .got_raise
	xor a
.got_raise
	add b
	cp WILDS_SUMMIT_LEVEL
	jr c, .not_higher
	ld hl, wWildGenRowHash
	cp [hl]
	jr c, .not_higher
	jr z, .not_higher
	ld b, a
; It needs room, and some in front of it.
	push de
	ld a, [de]
	call .IsSnow
	jr nc, .no_room
	ld hl, WILDS_BUFFER_SIZE
	add hl, de
	ld a, [hl]
	call .IsSnow
	jr nc, .no_room
	ld a, b
	ld [wWildGenRowHash], a
	ld a, e
	ld [wWildGenColumn], a
	ld a, d
	ld [wWildGenFractionX], a
.no_room
	pop de
.not_higher
	pop bc
	pop hl
.next
	inc l
	inc de
	dec c
	jr nz, .column
	push bc
	ld bc, WILDS_ROW_STRIDE - SUMMIT_COLUMNS
	add hl, bc
	ld a, e
	add WILDS_BUFFER_SIZE - SUMMIT_COLUMNS
	ld e, a
	jr nc, .no_carry
	inc d
.no_carry
	pop bc
	dec b
	jr nz, .row

	ld a, [wWildGenRowHash]
	and a
	ret z
	ld a, [wWildGenColumn]
	ld l, a
	ld a, [wWildGenFractionX]
	ld h, a
	ld [hl], WILDS_BLOCK_SUMMIT
	ld bc, WILDS_BUFFER_SIZE
	add hl, bc
	ld [hl], WILDS_BIOME_BLOCKS + BIOME_SNOWFIELD * NUM_WILDS_BIOME_BLOCKS + WILDS_GROUND
	ret

.IsSnow:
; Return carry if block a is flat ground with snow, and maybe trees or grass.
	cp WILDS_BLOCK_SNOWY_TREE
	scf
	ret z
	sub WILDS_BIOME_BLOCKS + BIOME_SNOWFIELD * NUM_WILDS_BIOME_BLOCKS
	cp NUM_WILDS_BIOME_BLOCKS
	ret c
	sub WILDS_GRASS_BLOCKS + BIOME_SNOWFIELD * NUM_WILDS_GRASS_BLOCKS - (WILDS_BIOME_BLOCKS + BIOME_SNOWFIELD * NUM_WILDS_BIOME_BLOCKS)
	cp NUM_WILDS_GRASS_BLOCKS
	ret
