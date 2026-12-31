; What there is to find in the mountains (see engine/overworld/wildheights.asm for the mountains themselves):
; - how high up the player is, for the wild Pokemon and the weather
; - waterfalls: a stream runs down the terraces, and sometimes it hides the entrance of a cave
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


; Waterfalls. Each area has at most one stream, away from its sides, so the areas next to it don't have to know.
; It follows a column of corners, and only goes over cliffs that face the player. Both blocks at its sides have the
; same kind of cliff there. Their skins depend on the corners with water (see WildPlaceBlocks).
; Where it lands at the foot of a mountain, it hides the entrance of a cave.

DEF FALL_FIRST EQU 3 ; the blocks of the area that can have some of it
DEF FALL_LAST  EQU WILDS_AREA_SIZE - 4
DEF FALL_MAX_FLAT EQU 3 ; blocks it goes on for at each end
DEF FALL_COLD EQU 40 ; temperature
DEF FALL_HOT  EQU WILDS_SNOWCAP_HOT
DEF wWildFallFirst EQUS "wWildGenCellX" ; FALL_FIRST and FALL_LAST in wWildGenRows, which may start with a border
DEF wWildFallLast  EQUS "wWildGenCellY"

WildPlaceFalls::
; Add a stream to the corners in wWildGenRows. This is called from the WRAM bank of that, by both WildPrepareSurface
; and WildFindSurfaceCaves.
	ld a, [wWildGenSize]
	sub WILDS_AREA_SIZE + 1
	srl a
	add FALL_FIRST
	ld [wWildFallFirst], a
	add FALL_LAST - FALL_FIRST
	ld [wWildFallLast], a
	call WildGetAreaHash
	ld [wWildGenHash], a
	ld a, WILDS_FOOT_CLIFF << 4
	call .Find
	ret c
	ld a, WILDS_FRONT_CLIFF_MASK << 4

.Find:
; Look for a place where both blocks have cliff mask a. Place the stream there and return carry if there's one.
	ld [wWildGenRowHash], a
	ld a, [wWildFallLast]
	ld [wWildGenCount], a
.column_loop
	ld a, [wWildFallFirst]
	inc a
	ld b, a
.row_loop
	call .GetRowKind
	ld hl, wWildGenRowHash
	cp [hl]
	jr nz, .next_row
	push bc
	call .GetFeatures
	ld a, l
	sub WILDS_FEATURES - WILDS_TEMPERATURE
	ld l, a
	ld a, [hl]
	sub FALL_COLD
	cp FALL_HOT - FALL_COLD
	call c, .Place ; or else it would be frozen or dried up
	pop bc
	ret c
.next_row
	inc b
	ld a, [wWildFallLast]
	cp b
	jr nz, .row_loop
	ld hl, wWildGenCount
	dec [hl]
	ld a, [wWildFallFirst]
	cp [hl]
	jr nz, .column_loop
	and a
	ret

.GetRowKind:
; Return the cliff mask of both blocks of row b in bits 4 to 7 of a, 0 if it's flat, or 1 if they can't have the
; stream. Preserves bc.
	ld a, [wWildFallLast]
	cp b
	jr c, .bad
	ld a, [wWildFallFirst]
	dec a
	cp b
	jr nc, .bad
	push bc
	call .GetFeatures
	pop bc
	ld a, [hld]
	cp [hl]
	jr nz, .bad
	and a
	ret z
	cp WILDS_FRONT_CLIFF_MASK << 4
	ret z
	cp WILDS_FOOT_CLIFF << 4
	ret z
.bad
	ld a, 1
	ret

.GetFeatures:
; Point hl to the features of the corner in row b.
	ld a, [wWildGenCount]
	ld c, a
.GetFeaturesAt:
	assert WILDS_ROW_STRIDE == $80
	ld h, b
	ld l, 0
	srl h
	rr l
	ld a, l
	add c
	add WILDS_FEATURES
	ld l, a
	ld a, h
	add HIGH(wWildGenRows)
	ld h, a
	assert LOW(wWildGenRows) == 0
	ret

.Place:
; Place a stream that goes over the cliff in row b. Return nc if that isn't possible.
; First find the ends: d = first row of corners, e = last one.
	ld d, b
	ld c, -1
	ld a, [wWildGenHash]
	rlca
	rlca
	call .FindEnd
	ret nc
	ld d, a
	push de
	ld d, b
	inc d
	ld c, 1
	ld a, [wWildGenHash]
	rrca
	rrca
	rrca
	call .FindEnd
	pop de
	ret nc
	ld e, a

; Both ends are ponds if there's room.
	ld a, d
	ld [wWildGenFractionX], a
	push de
	ld b, d
	ld a, [wWildGenCount]
	ld c, a
	call .PlacePond
	pop de
	push de
	ld b, e
	ld a, [wWildGenCount]
	ld c, a
	call .PlacePond
	pop de
.corner_loop
	ld b, d
	ld a, [wWildGenCount]
	ld c, a
	call .PlaceCorner
	ld a, d
	inc d
	cp e
	jr nz, .corner_loop

; Does it land at the foot of the mountain?
	ld b, e
.foot_loop
	ld a, [wWildGenFractionX]
	cp b
	jr z, .done
	dec b
	push bc
	call .GetFeatures
	pop bc
	ld a, [hl]
	and %1111 << 4
	cp WILDS_FOOT_CLIFF << 4
	jr nz, .foot_loop
; A cave can only be to the right of the corner, as the entrance is in the left half of a block.
	dec l
	call .RemoveCave
	jr .foot_loop

.done
	scf
	ret

.RemoveCave:
; Turn the cliff at hl into one that never has a cave.
	ld a, [hl]
	and %1111
	or WILDS_FRONT_CLIFF_MASK << 4
	ld [hl], a
	ret

.FindEnd:
; Follow the stream from the corner in row d, in direction c: up if it's -1. It goes over all cliffs that it can, and
; then on for 0 to FALL_MAX_FLAT flat blocks, by the lowest bits of a. Return the row of the last corner in a and
; carry, or nc if it would have to end in a cliff. Preserves b.
	and %11
	assert FALL_MAX_FLAT == %11
	ld e, a
	push bc
	xor a
	ld [wWildGenFractionX], a ; flat blocks since the last cliff
	ld [wWildGenFractionY], a ; where it can end
.end_loop
; the block after this corner: row d - 1 to go up, d to go down
	ld a, c
	rlca ; carry if up
	ld a, d
	sbc 0
	ld b, a
	call .GetRowKind
	cp 1
	jr z, .found
	and a
	ld hl, wWildGenFractionX
	jr nz, .cliff
; It can end at a flat block, as only the corners at this side of it have water.
	ld a, [hl]
	inc [hl]
	cp e
	jr z, .good_end
	jr nc, .next_corner
.good_end
	ld a, d
	ld [wWildGenFractionY], a
	jr .next_corner
.cliff
	ld [hl], 0
.next_corner
	ld a, d
	add c
	ld d, a
	jr .end_loop

.found
	pop bc
	ld a, [wWildGenFractionY]
	and a
	ret z
	scf
	ret

.PlacePond:
; Add water to both sides of corner c in row b, if all blocks there are flat.
	push bc
	ld a, [wWildFallFirst]
	inc a
	cp c
	jr nc, .no_pond
	ld a, [wWildFallLast]
	cp c
	jr z, .no_pond
	call .GetFeaturesAt
	dec l
	dec l
	call .IsFlat
	jr nz, .no_pond
	ld bc, -WILDS_ROW_STRIDE
	add hl, bc
	call .IsFlat
	jr nz, .no_pond
	pop bc
	push bc
	dec c
	call .PlaceCorner
	pop bc
	inc c
	jr .PlaceCorner
.no_pond
	pop bc
	ret

.IsFlat:
; Return z if the 4 blocks from hl have neither cliffs nor water. Preserves hl.
	push hl
	ld a, [hli]
	or [hl]
	inc l
	or [hl]
	inc l
	or [hl]
	pop hl
	ret

.PlaceCorner:
; Add water to corner c in row b.
	push de
	call .GetFeaturesAt
	set 0, [hl]
; the row above has it as well, for the lower corners of its blocks
	ld de, -WILDS_ROW_STRIDE
	add hl, de
	set 2, [hl]
	pop de
	ret

WildGetAreaHash:
; Return a hash of the area that's being generated.
	ld a, [wWildFallFirst]
	sub FALL_FIRST
	ld c, a ; border
	ld a, [wWildGenX]
	add c
	swap a
	and $f
	ld b, a
	ld a, [wWildGenY]
	add c
	and $f0
	or b
	ld h, HIGH(WildMapPermutation)
	ld l, a
	ld a, [wWildGenPage]
	add a
	add a
	add a
	xor [hl]
	ld l, a
	ld a, [wWildGenSeed + 3]
	xor [hl]
	ld l, a
	ld a, [wWildGenSeed + 0]
	xor [hl]
	ld l, a
	ld a, [hl]
	ret


; Crystals. The highest place of an area has one, if it's on a summit: ground from WILDS_SUMMIT_LEVEL up is covered in
; snow, whatever its climate.

DEF SUMMIT_FIRST EQU MAP_CONNECTION_PADDING_WIDTH + FALL_FIRST ; in wWildGenRows, with its border

WildPlaceSummit::
; Put WILDS_BLOCK_SUMMIT in wWildNextBlocks if this area has a summit. This is called from the WRAM bank of that.
	ld hl, wWildGenRows + WILDS_ROW_STRIDE * SUMMIT_FIRST + SUMMIT_FIRST + WILDS_ELEVATION
	ld de, wWildNextBlocks + WILDS_BUFFER_SIZE * SUMMIT_FIRST + SUMMIT_FIRST
	xor a
	ld [wWildGenRowHash], a ; the highest so far
	ld b, FALL_LAST - FALL_FIRST
.row
	ld c, FALL_LAST - FALL_FIRST + 1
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
	ld bc, WILDS_ROW_STRIDE - (FALL_LAST - FALL_FIRST + 1)
	add hl, bc
	ld a, e
	add WILDS_BUFFER_SIZE - (FALL_LAST - FALL_FIRST + 1)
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
