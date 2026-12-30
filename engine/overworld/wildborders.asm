; The borders between biomes on the surface are gradients instead of lines.
;
; Each block corner has one of NUM_WILDS_GROUNDS kinds of ground: that of its biome, or sand at the
; water, or that of the cliffs next to it. A block whose corners aren't all like the block
; itself is mixed. Nothing grows on it, so it becomes bare ground of its biome, and it gets a
; skin of its own (see engine/tilesets/wilds_mixes.asm).
;
; Between two grounds, each pixel is that of one ground or the other: that's a dither pattern, which has one
; of NUM_WILDS_MIX_SHAPES in each tile. WildMixBorders already finds out what the tiles of the mixed blocks
; are, because that takes a while.
;
; Swamps are flooded, so they have a bank of mud towards other biomes.
;
; WildFindGrounds and WildMixBorders run before and after WildPlaceBlocks, with BANK(wWildGenRows) on.

DEF WILD_MIX_LOWER_ROW EQUS "(wWildGenRows + (WILDS_CORNERS - 1) * WILDS_ROW_STRIDE)"

; WILDS_MOISTURE isn't needed anymore once the biome of a corner is known. Then it has the BIOME_*
; in the lower four bits and, in the end, the ground in the upper ones. Meanwhile, those are:
	const_def 5
	const WILD_CORNER_LOW_F   ; 5: a beach, in some biomes
	const WILD_CORNER_WATER_F ; 6: there's water next to it
	const WILD_CORNER_CLIFF_F ; 7: there's a cliff next to it

	assert LOW(@) == 0
WildCornerGrounds:
; what becomes of the value of a corner
	table_width 1
FOR n, $100
	DEF biome = n & %1111
	DEF ground = biome
	IF n & (1 << WILD_CORNER_CLIFF_F)
		IF biome == BIOME_SNOWFIELD
			DEF ground = BIOME_SNOWFIELD
		ELIF biome == BIOME_DESERT || biome == BIOME_VOLCANO
			DEF ground = BIOME_VOLCANO
		ELSE
			DEF ground = BIOME_HIGHLANDS
		ENDC
	ELIF n & (1 << WILD_CORNER_WATER_F)
		DEF ground = WILDS_GROUND_SAND
	ELIF n & (1 << WILD_CORNER_LOW_F)
		IF biome == BIOME_GRASSLAND || biome == BIOME_SAVANNA
			DEF ground = WILDS_GROUND_SAND
		ENDC
	ENDC
	db ground << 4 | biome
ENDR
	assert_table_length $100

DEF WILD_KEEPS_LOOK EQU 1

	assert LOW(@) == 0
WildBlockGrounds:
; the ground of each block in the upper four bits, or WILD_KEEPS_LOOK if the block can't be mixed
	table_width 1
FOR n, $100
	DEF ground = -1
	IF n == WILDS_BLOCK_SNOWY_TREE
		DEF ground = BIOME_SNOWFIELD
	ELIF n >= WILDS_BLOCK_BEACH && n < WILDS_BIOME_BLOCKS
		DEF ground = WILDS_GROUND_SAND
	ELIF n == WILDS_BIOME_BLOCKS + BIOME_VOLCANO * NUM_WILDS_BIOME_BLOCKS + WILDS_DETAIL
		; lava
	ELIF n == WILDS_BLOCK_QUICKSAND
	ELIF n >= WILDS_BIOME_BLOCKS && n < WILDS_CLIFF_BLOCKS
		DEF ground = (n - WILDS_BIOME_BLOCKS) / NUM_WILDS_BIOME_BLOCKS
	ELIF n >= WILDS_GRASS_BLOCKS && n < WILDS_LARGE_TREE_BLOCKS
		DEF ground = (n - WILDS_GRASS_BLOCKS) / NUM_WILDS_GRASS_BLOCKS
	ELIF n == WILDS_LARGE_TREE_BLOCKS + 0
		DEF ground = BIOME_GRASSLAND
	ELIF n == WILDS_LARGE_TREE_BLOCKS + 1
		DEF ground = BIOME_FOREST
	ELIF n == WILDS_LARGE_TREE_BLOCKS + 2
		DEF ground = BIOME_DEEP_FOREST
	ELIF n == WILDS_LARGE_TREE_BLOCKS + 3
		DEF ground = BIOME_SAVANNA
	ELIF n == WILDS_LARGE_TREE_BLOCKS + 4
		DEF ground = BIOME_SWAMP
	ELIF n == WILDS_LARGE_TREE_BLOCKS + 5
		DEF ground = BIOME_GRAVEYARD
	ENDC
	IF ground == -1
		db WILD_KEEPS_LOOK
	ELSE
		db ground << 4
	ENDC
ENDR
	assert_table_length $100

	assert LOW(@) == 0
INCLUDE "data/tilesets/wilds_mix_shapes.asm"

WildFindCornerBiomeDE::
; Put the biome of the corner at de in its WILDS_MOISTURE.
	ld h, d
	ld l, e
	; fallthrough

WildFindCornerBiome:
; Likewise, for the corner at hl. Preserves hl.
; The vegetation moves the borders around by up to BORDER, so they aren't too smooth.
	push hl
	ld a, l
	add WILDS_VEGETATION
	ld l, a
	ld a, [hl] ; 4-131
	swap a
	srl a
	and %111
	ld c, a
	ld a, l
	sub WILDS_VEGETATION
	ld l, a
	ld e, [hl] ; WILDS_ELEVATION
	ld a, l
	add WILDS_TEMPERATURE
	ld l, a
	ld a, [hl]
	add c
	ld b, a
	ld a, l
	add WILDS_MOISTURE - WILDS_TEMPERATURE
	ld l, a
	ld a, b
	ld d, BIOME_SNOWFIELD
	cp WILDS_COLD + BORDER
	jr c, .got_biome
	cp WILDS_HOT + BORDER
	jr c, .not_hot
	ld d, BIOME_DESERT
	ld a, e
	cp WILDS_VOLCANO_LEVEL
	jr c, .got_biome
	ld d, BIOME_VOLCANO
	jr .got_biome

.not_hot
	ld a, [hl]
	add c
	ld c, a
	ld d, BIOME_HIGHLANDS
	ld a, e
	cp WILDS_HIGHLAND_LEVEL
	jr nc, .got_biome
	ld a, c
	cp WILDS_MOIST + BORDER
	jr c, .no_graveyard
	ld a, b
	cp WILDS_COOL + BORDER
	ld d, BIOME_GRAVEYARD
	jr c, .got_biome
.no_graveyard
	ld a, c
	ld d, BIOME_SAVANNA
	cp WILDS_DRY + BORDER
	jr c, .got_biome
	ld d, BIOME_GRASSLAND
	cp WILDS_WET + BORDER
	jr c, .got_biome
	cp WILDS_SOAKED + BORDER
	jr c, .no_swamp
	ld a, b
	cp WILDS_WARM + BORDER
	ld d, BIOME_SWAMP
	jr nc, .got_biome
.no_swamp
	ld d, BIOME_FOREST
	ld a, c
	cp WILDS_VERY_WET + BORDER
	jr c, .got_biome
	ld d, BIOME_DEEP_FOREST
.got_biome
	ld a, e
	cp WILDS_BEACH_LEVEL
	jr nc, .not_low
	set WILD_CORNER_LOW_F, d
.not_low
	ld [hl], d
	pop hl
	ret

MACRO next_wild_row
; hl += WILDS_ROW_STRIDE - \1
	ld a, l
	add WILDS_ROW_STRIDE - (\1)
	ld l, a
	jr nc, :+
	inc h
:
ENDM

WildFindGrounds::
; Find the biome and the ground of all corners.
	ld hl, wWildGenRows
	ld b, WILDS_CORNERS
.biome_row
	ld c, WILDS_CORNERS
.biome_loop
	push bc
	call WildFindCornerBiome
	pop bc
	inc l
	dec c
	jr nz, .biome_loop
	next_wild_row WILDS_CORNERS
	dec b
	jr nz, .biome_row

; Mark the corners of all blocks with water or cliffs.
	ld hl, wWildGenRows + WILDS_FEATURES
	ld b, WILDS_CORNERS - 1
.block_row
	ld c, WILDS_CORNERS - 1
.block_loop
; a = corners with water (bits 0-3) and cliffs (bits 4-7)
	ld a, [hli]
	ld d, a
	ld a, [hl]
	add a
	or d
	jr nz, .has_features
.next_block
	dec c
	jr nz, .block_loop
	next_wild_row WILDS_CORNERS - 1
	dec b
	jr nz, .block_row

	ld hl, wWildGenRows + WILDS_MOISTURE
	ld d, HIGH(WildCornerGrounds)
	ld b, WILDS_CORNERS
.ground_row
	ld c, WILDS_CORNERS
.ground_loop
	ld e, [hl]
	ld a, [de]
	ld [hli], a
	dec c
	jr nz, .ground_loop
	next_wild_row WILDS_CORNERS
	dec b
	jr nz, .ground_row

; Where a swamp touches something else, its corners get so little vegetation that WildPlaceBlocks puts mud there.
	ld hl, wWildGenRows + WILDS_MOISTURE
	ld b, WILDS_CORNERS - 1
.swamp_row
	ld c, WILDS_CORNERS - 1
.swamp_loop
	ld a, [hl]
	and %1111 << 4
	ld d, a
; Do the other corners have the same ground?
	push hl
	inc l
	ld a, [hl]
	xor d
	ld e, a
	next_wild_row 0
	ld a, [hld]
	xor d
	or e
	ld e, a
	ld a, [hl]
	xor d
	or e
	and %1111 << 4
	pop hl
	call nz, .MakeBank
	inc l
	dec c
	jr nz, .swamp_loop
	next_wild_row WILDS_CORNERS - 1
	dec b
	jr nz, .swamp_row
	ret

.has_features
	cp %1111 << 4 ; above the cliffs
	jr z, .next_block
	ld d, 1 << WILD_CORNER_WATER_F
	and %1111
	jr nz, .mark
	ld d, 1 << WILD_CORNER_CLIFF_F
.mark
	push hl
	ld a, l
	sub WILDS_FEATURES - WILDS_MOISTURE
	ld l, a
	ld a, [hl]
	or d
	ld [hld], a
	ld a, [hl]
	or d
	ld [hl], a
	next_wild_row 0
	ld a, [hl]
	or d
	ld [hli], a
	ld a, [hl]
	or d
	ld [hl], a
	pop hl
	jr .next_block

.MakeBank:
; Clear the vegetation of the corners of a swamp around block hl. That's not so little that there would be quicksand.
	push hl
	call .Corner
	inc l
	call .Corner
	next_wild_row 0
	call .Corner
	dec l
	call .Corner
	pop hl
	ret

.Corner:
	ld a, [hl]
	and %1111 << 4
	cp WILDS_GROUND_MUD << 4
	ret nz
	push hl
	ld a, l
	sub WILDS_MOISTURE - WILDS_VEGETATION
	ld l, a
	assert WILDS_QUICKSAND_VEGETATION <= WILDS_MUD_VEGETATION - 1
	ld [hl], WILDS_MUD_VEGETATION - 1
	pop hl
	ret

WildMatchForests:
; Between forests and deep forests, the light makes the border (see WildPlaceForestLight): corners that touch a
; forest are in the light, so their ground is that of a forest. The others have the ground of deep forests.
	ld b, BIOME_DEEP_FOREST << 4
	ld c, BIOME_FOREST << 4
	call .Match
	ld b, BIOME_FOREST << 4
	ld c, BIOME_DEEP_FOREST << 4
.Match:
; The corners of all blocks with ground b that have ground c get ground b, too.
	ld hl, wWildGenRows + WILDS_ROW_STRIDE + 1 + WILDS_MOISTURE
	ld de, wWildNextBlocks
.row
	push hl
.column
	ld a, [de]
	cp WILDS_BLOCK_BERRY_TREE + 1
	jr z, .forest_block
	push hl
	ld l, a
	ld h, HIGH(WildBlockGrounds)
	ld a, [hl]
	pop hl
	cp b
	call z, .Block
.next
	inc de
	inc l
	ld a, l
	and WILDS_ROW_STRIDE - 1
	cp 1 + WILDS_MOISTURE + WILDS_BUFFER_SIZE
	jr nz, .column
	pop hl
	next_wild_row 0
	ld a, e
	cp LOW(wWildNextBlocks + WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE)
	jr nz, .row
	ld a, d
	cp HIGH(wWildNextBlocks + WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE)
	jr nz, .row
	ret

.forest_block
	ld a, b
	cp BIOME_FOREST << 4
	call z, .Block
	jr .next

.Block:
	push hl
	call .Corner
	inc l
	call .Corner
	next_wild_row 0
	call .Corner
	dec l
	call .Corner
	pop hl
	ret

.Corner:
	ld a, [hl]
	and %1111 << 4
	cp c
	ret nz
	ld a, [hl]
	and %1111
	or b
	ld [hl], a
	ret

WildMixBorders::
; Clear the mixed blocks in wWildNextBlocks, and fill wWildNextHashes. For mixed blocks that's
; WILDS_FIRST_MIX plus the number of the kind of mixed block. For the others it's less than WILDS_FIRST_MIX, or
; at least WILDS_MIX_HASHES_END for the mud of swamps.
	xor a
	ld [wWildNumMixes], a
	call WildMatchForests
	ld hl, wWildGenRows + WILDS_ROW_STRIDE + 1
	ld de, wWildNextBlocks
	ld b, WILDS_BUFFER_SIZE
.row
	ld c, WILDS_BUFFER_SIZE
.column
	push de
	ld a, [de]
	ld e, a
	ld d, HIGH(WildBlockGrounds)
	ld a, [de]
	ld d, a
	assert WILD_KEEPS_LOOK == 1 << 0
	rrca
	jr c, .not_mixed
; Do all corners have the ground of the block?
	push hl
	ld a, l
	add WILDS_MOISTURE
	ld l, a
	ld a, [hli]
	xor d
	ld e, a
	ld a, [hl]
	xor d
	or e
	ld e, a
	next_wild_row 0
	ld a, [hld]
	xor d
	or e
	ld e, a
	ld a, [hl]
	xor d
	or e
	and %1111 << 4
	jr nz, .mixed
	pop hl
.not_mixed
	ld a, [hl]
	and WILDS_MIX_HASHES_END | (WILDS_FIRST_MIX - 1)
.got_hash
	ld [hli], a
	pop de
	inc de
	dec c
	jr nz, .column
	next_wild_row WILDS_BUFFER_SIZE
	dec b
	jr nz, .row

; They were in place of the elevation. Something else may use the first rows soon.
	ld hl, wWildGenRows + WILDS_ROW_STRIDE + 1
	ld de, wWildNextHashes
	assert wWildNextHashes >= wWildGenRows + WILDS_ROW_STRIDE * (WILDS_BUFFER_SIZE + 1)
	ld a, WILDS_BUFFER_SIZE
.copy_loop
	cp WILDS_BUFFER_SIZE - 5
	call z, .MoveLowerHalves
	push af
	ld bc, WILDS_BUFFER_SIZE
	call CopyBytes
	next_wild_row WILDS_BUFFER_SIZE
	pop af
	dec a
	jr nz, .copy_loop
	jp WildMakeMixCodes

.MoveLowerHalves:
; They're in the last row, which nothing else needs, but which the hashes are about to reach.
	assert wWildNextHashes + 5 * WILDS_BUFFER_SIZE <= WILD_MIX_LOWER_ROW
	assert wWildMixLowerHalves + NUM_WILDS_MIXES <= wWildGenRows + 6 * WILDS_ROW_STRIDE
	push af
	push hl
	push de
	ld hl, WILD_MIX_LOWER_ROW
	ld de, wWildMixLowerHalves
	ld bc, NUM_WILDS_MIXES
	call CopyBytes
	pop de
	pop hl
	pop af
	ret

.mixed
; d, e = grounds of the corners at the top and at the bottom
	ld a, [hli]
	and %1111 << 4
	ld e, a
	ld a, [hld]
	swap a
	and %1111
	or e
	ld e, a
	ld a, l
	sub WILDS_ROW_STRIDE
	ld l, a
	jr nc, .no_borrow
	dec h
.no_borrow
	ld a, [hli]
	and %1111 << 4
	ld d, a
	ld a, [hl]
	swap a
	and %1111
	or d
	ld d, a
	call .IsForestEdge
	jr nz, .has_gradient
	pop hl
	jp .not_mixed

.has_gradient
; Find them in the list. Until this is done, the upper halves are in the first row, which isn't
; needed anymore.
	push bc
	ld hl, wWildGenRows
	ld a, [wWildNumMixes]
	and a
	jr z, .new
	ld b, a
	ld a, d
.find_loop
	cp [hl]
	jr z, .check_other
.not_same
	inc l
	dec b
	jr nz, .find_loop
	ld a, [wWildNumMixes]
	cp NUM_WILDS_MIXES
	jr z, .full
.new
	inc a
	ld [wWildNumMixes], a
	ld [hl], d
	ld a, l
	ld c, a
	ld b, HIGH(WILD_MIX_LOWER_ROW)
	assert LOW(WILD_MIX_LOWER_ROW) == 0 && LOW(wWildGenRows) == 0
	ld a, e
	ld [bc], a
.found
	ld a, l
	add WILDS_FIRST_MIX
.got_mix
	pop bc
	pop hl
	pop de
	push de
	push af
; Clear the block.
	ld a, [de]
	sub WILDS_BLOCK_BEACH
	cp WILDS_BIOME_BLOCKS - WILDS_BLOCK_BEACH
	ld a, WILDS_BLOCK_BEACH
	call nc, .GetGround
	ld [de], a
	pop af
	jp .got_hash

.full
	xor a
	jr .got_mix

.IsForestEdge:
; Return z if d and e only have the grounds of forests and deep forests.
	ld a, d
	call .IsForestPair
	ret nz
	ld a, e
.IsForestPair:
	cp BIOME_FOREST << 4 | BIOME_FOREST
	ret z
	cp BIOME_FOREST << 4 | BIOME_DEEP_FOREST
	ret z
	cp BIOME_DEEP_FOREST << 4 | BIOME_FOREST
	ret z
	cp BIOME_DEEP_FOREST << 4 | BIOME_DEEP_FOREST
	ret

.check_other
	push hl
	ld h, HIGH(WILD_MIX_LOWER_ROW)
	ld a, [hl]
	pop hl
	cp e
	jr z, .found
	ld a, d
	jr .not_same

.GetGround:
; Return the bare block of the biome of block [de].
	push hl
	ld a, [de]
	ld l, a
	ld h, HIGH(WildBlockGrounds)
	ld a, [hl]
	pop hl
	rrca
	rrca
	assert NUM_WILDS_BIOME_BLOCKS == 4
	add WILDS_BIOME_BLOCKS + WILDS_GROUND
	ret

; This is behind the grounds of the upper corners of all kinds of mixed blocks, in the same page.
	rsset (NUM_WILDS_MIXES + 3) & ~%11
DEF WILD_MIX_CORNERS rb 4 ; the grounds of the block's corners
DEF WILD_MIX_TILE_CORNERS rb 4 ; and those that a tile uses
DEF WILD_MIX_INDEX   rb 1
	assert _RS <= $80 && LOW(wWildMixUpperHalves) == 0 && WILD_MIX_CORNERS & %111 == 0

WildMakeMixCodes:
; Fill wWildMixPairs, wWildMixKeyTiles, wWildMixKeyAttributes and wWildMixCodes.
	xor a
	ld [wWildNumMixPairs], a
	ld [wWildNumMixKeys], a
	ld a, [wWildNumMixes]
	and a
	ret z
	ld hl, wWildGenRows
	ld de, wWildMixUpperHalves
	ld c, a
	ld b, 0
	call CopyBytes
	ld hl, wWildMixHashTable
	assert LOW(wWildMixHashTable) == 0
	xor a
.clear_loop
	ld [hli], a
	inc l
	dec l
	jr nz, .clear_loop
	ld c, 0
.loop
	ld a, [wWildNumMixes]
	cp c
	ret z
	ld a, c
	ld [wWildMixUpperHalves + WILD_MIX_INDEX], a
	ld hl, wWildMixUpperHalves + WILD_MIX_CORNERS
	ld d, HIGH(wWildMixUpperHalves)
	ld e, c
	call .TwoCorners
	ld a, c
	add LOW(wWildMixLowerHalves)
	ld e, a
	adc HIGH(wWildMixLowerHalves)
	sub e
	ld d, a
	call .TwoCorners

	assert LOW(wWildMixCodes) == 0
	ld a, c
	swap a
	ld b, a
	and $f0
	ld e, a
	ld a, b
	and $f
	add HIGH(wWildMixCodes)
	ld d, a

; Are there more than two grounds? Then the tiles at the sides only depend on the corners there.
	ld hl, wWildMixUpperHalves + WILD_MIX_CORNERS
	ld a, [hli]
	ld b, a
	ld c, a ; the first other one
rept 3
	ld a, [hli]
	call .CheckGround
endr
	inc b
	ld hl, WildMixTileCorners.Two
	jr nz, .got_corners
	ld hl, WildMixTileCorners.More
.got_corners

.tile_loop
; Get the corners that count for this tile.
	push de
	ld b, HIGH(wWildMixUpperHalves)
	ld de, wWildMixUpperHalves + WILD_MIX_TILE_CORNERS
rept 4
	ld a, [hli]
	ld c, a
	ld a, [bc]
	ld [de], a
	inc e
endr
	pop de
	push hl
	push de
	ld a, e
	and $f
	ld b, a
	call .GetKey
	pop de
	pop hl
	ld [de], a
	inc e
	ld a, e
	and $f
	jr nz, .tile_loop
	ld a, [wWildMixUpperHalves + WILD_MIX_INDEX]
	inc a
	ld c, a
	jr .loop

.TwoCorners:
	ld a, [de]
	ld b, a
	swap a
	and %1111
	ld [hli], a
	ld a, b
	and %1111
	ld [hli], a
	ret

.CheckGround:
; b and c are the grounds so far. If a is a third one, set b to -1, and keep it like that.
	cp c
	ret z
	cp b
	ret z
	inc b
	jr z, .third
	dec b
	push af
	ld a, b
	cp c
	jr nz, .third_ground
	pop af
	ld c, a
	ret
.third_ground
	pop af
.third
	ld b, -1
	ret

.GetKey:
; Return the key of tile b with the corners in WILD_MIX_TILE_CORNERS in a.
; d = the tile's own corner, e = the other ground: that of the corner beside it, above or below it, or else
; across from it
	ld a, b
	and %1010
	assert METATILE_WIDTH == 4 ; %1000: lower half, %0010: right half
	rrca
	bit 2, a
	jr z, .got_quarter
	xor %110
.got_quarter
	ld c, a
	ld h, HIGH(wWildMixUpperHalves)
	add WILD_MIX_TILE_CORNERS
	ld l, a
	ld d, [hl]
	xor 1
	ld l, a
	ld a, [hl]
	cp d
	jr nz, .got_other
	ld a, l
	xor 3
	ld l, a
	ld a, [hl]
	cp d
	jr nz, .got_other
	ld a, l
	xor 1
	ld l, a
	ld a, [hl]
	cp d
	jr z, .only_ground
.got_other
; Always have the lower ground first.
	cp d
	jr c, .got_order
	ld e, d
	ld d, a
	ld a, e
.got_order
	ld e, a ; the lower one
; c = which corners have ground d, times 16. A third ground counts as that of the tile's own corner.
	push bc
	ld a, c
	add WILD_MIX_TILE_CORNERS
	ld l, a
	ld c, 0
	ld a, [hl]
	cp d
	ld b, 0
	jr nz, .own_is_first
	inc b
.own_is_first
	ld l, WILD_MIX_TILE_CORNERS
FOR n, 4
	ld a, [hli]
	cp d
	jr z, .second_{d:n}
	cp e
	jr z, .first_{d:n}
	bit 0, b
	jr z, .first_{d:n}
.second_{d:n}
	set 4 + n, c
.first_{d:n}
ENDR
	ld a, c
	pop bc
	or b
	ld l, a
	ld h, HIGH(WildMixShapes)
	assert LOW(WildMixShapes) == 0
	ld a, [hl]
	cp WILDS_MIX_SECOND
	jr z, .only_ground
	cp WILDS_MIX_FIRST
	jr nz, .mixed
	ld d, e
.only_ground
; Some have four different tiles.
	ld a, d
	add WILDS_GROUND_KEY
	ld c, a
	ld a, d
	cp WILDS_GROUND_MUD
	jr z, .four_tiles
	cp BIOME_VOLCANO
	ld a, 0
	jr nz, .find_key
.four_tiles
	ld a, b
	and %101
	bit 2, a
	jr z, .find_key
	xor %110
.find_key
	ld b, a
	jr .FindKey

.mixed
; Find the pair in the list, or add it.
	ld b, a
	ld a, e
	swap a
	or d
	ld e, a
	ld hl, wWildMixPairs
	ld a, [wWildNumMixPairs]
	ld d, a
	ld c, WILDS_MIX_KEY
	and a
	jr z, .new_pair
.pair_loop
	ld a, [hli]
	cp e
	jr z, .FindKey
	inc c
	dec d
	jr nz, .pair_loop
.new_pair
	ld a, [wWildNumMixPairs]
	cp NUM_WILDS_AREA_PAIRS
	jr z, .no_pair
	inc a
	ld [wWildNumMixPairs], a
	ld [hl], e
	jr .FindKey

.no_pair
; It never comes to that. Use the ground that there's more of.
	ld a, b
	cp FIRST_DENSE_MIX_SHAPE
	ld a, e
	jr nc, .dense
	swap a
.dense
	and %1111
	add WILDS_GROUND_KEY
	ld c, a
	ld b, 0
	; fallthrough

.FindKey:
; Return the number of the key with bytes b and c in a.
	ld a, c
	swap a
	ld l, a
	add a
	add l
	add b
	ld l, a
.find_loop
	ld h, HIGH(wWildMixHashTable)
	ld a, [hl]
	and a
	jr z, .new_key
	ld e, a
	dec e
	ld d, HIGH(wWildMixKeyTiles)
	ld a, [de]
	cp b
	jr nz, .next_key
	inc d
	assert HIGH(wWildMixKeyTiles) + 1 == HIGH(wWildMixKeyAttributes)
	ld a, [de]
	cp c
	ld a, e
	ret z
.next_key
	inc l
	jr .find_loop

.new_key
	ld a, [wWildNumMixKeys]
	cp $ff
	jr z, .no_key
	ld e, a
	inc a
	ld [wWildNumMixKeys], a
	ld [hl], a
	ld h, HIGH(wWildMixKeyTiles)
	ld l, e
	ld [hl], b
	inc h
	ld [hl], c
	ld a, e
	ret

.no_key
	dec a
	ret

MACRO wild_mix_corners
; for each tile: which corners of the block it uses as its upper left, upper right, lower left and lower right corners
	rept _NARG
	for n, 4
		db WILD_MIX_CORNERS + (((\1) >> ((3 - n) * 4)) & $f)
	endr
	shift
	endr
ENDM

WildMixTileCorners:
.Two:
	wild_mix_corners $0123, $0123, $0123, $0123
	wild_mix_corners $0123, $0123, $0123, $0123
	wild_mix_corners $0123, $0123, $0123, $0123
	wild_mix_corners $0123, $0123, $0123, $0123
.More:
	wild_mix_corners $0000, $0101, $0101, $1111
	wild_mix_corners $0022, $0123, $0123, $1133
	wild_mix_corners $0022, $0123, $0123, $1133
	wild_mix_corners $2222, $2323, $2323, $3333

WildShowChanges::
; The player has walked into another area. If there are gradients, their tiles and palettes may have changed,
; so draw the screen again.
	ld a, [wMapTileset]
	cp TILESET_WILDS
	ret nz
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildMixesChanged)
	ldh [rWBK], a
	ld hl, wWildMixesChanged
	ld a, [hl]
	ld [hl], 0
	ld h, a
	pop af
	ldh [rWBK], a
	ld a, h
	and a
	ret z
	call LoadOverworldTilemapAndAttrmapPals

	ldh a, [rWBK]
	push af
	ldh a, [rVBK]
	push af
	ld a, [wBGMapAnchor]
	ld e, a
	ld a, [wBGMapAnchor + 1]
	and HIGH(TILEMAP_AREA - 1)
	ld d, a
	ld a, BANK(wDecompressScratch)
	ldh [rWBK], a
	assert LOW(wDecompressScratch) == 0 && HIGH(wDecompressScratch) & 7 == 0
	push de
	push de
	hlcoord 0, 0
	ld b, HIGH(wDecompressScratch)
	call .CopyScreen
	pop de
	hlcoord 0, 0, wAttrmap
	ld b, HIGH(wDecompressScratch + TILEMAP_AREA)
	call .CopyScreen
	call WildDrawLateTiles

; Change the palettes and the tilemap in the same VBlank. Until then, wBGPals2 has to wait.
.wait_early_line
	ldh a, [rLY]
	cp LY_VBLANK - 40
	jr nc, .wait_early_line
	farcall _UpdateTimePals
	ld a, BANK(wDecompressScratch)
	ldh [rWBK], a
	pop de
	ld a, e
	and ~(TILEMAP_WIDTH - 1)
	ld e, a
	di
.wait_vblank
	ldh a, [rLY]
	cp LY_VBLANK
	jr nz, .wait_vblank
	ld a, BANK(vAttrmap0)
	ldh [rVBK], a
	ld b, HIGH(wDecompressScratch + TILEMAP_AREA)
	push de
	call .Transfer
	pop de
	xor a ; BANK(vTilemap0)
	ldh [rVBK], a
	ld b, HIGH(wDecompressScratch)
	call .Transfer
	call ForceUpdateCGBPals
	call .TransferLateTiles
	ei
	pop af
	ldh [rVBK], a
	pop af
	ldh [rWBK], a
	ret

.Transfer:
; Copy the rows of the screen from the tilemap in page b to VRAM, starting at offset de. They can go on
; at the top.
; c = rows to the bottom of the tilemap
	ld a, d
	swap a
	rrca
	ld c, a
	ld a, e
	assert TILEMAP_WIDTH == 1 << 5
	swap a
	rrca
	or c
	cpl
	add TILEMAP_HEIGHT + 1
	ld c, a
	sub SCREEN_HEIGHT
	jr nc, .last_part
	cpl
	inc a
	push af
	call .Part
	pop af
	ld c, a
	ld de, 0
	jr .Part
.last_part
	ld c, SCREEN_HEIGHT
.Part:
; Copy c rows at offset de.
	ld a, d
	add b
	ldh [rHDMA1], a
	ld a, e
	ldh [rHDMA2], a
	ldh [rHDMA4], a
	ld a, d
	add HIGH(vTilemap0) & $1f
	ldh [rHDMA3], a
	ld a, c
	add a
	assert TILEMAP_WIDTH == 2 * TILE_SIZE
	dec a
	ldh [rHDMA5], a ; right now
	ret

.TransferLateTiles:
; There's only enough time for a few of them now. The others come in the next frame.
	ld a, [wWildNumLateSlots]
	and a
	ret z
	ld c, a
	xor a
	ld [wWildNumLateSlots], a
	ld a, BANK(wWildLateTiles)
	ldh [rWBK], a
	ld hl, wWildLateAddresses
	ld de, wWildLateTiles
.late_loop
	ldh a, [rLY]
	cp LY_VBLANK
	jr c, .wait_for_late
	cp LY_VBLANK + 9
	jr nc, .wait_for_late
	ld a, [hli]
	ldh [rVBK], a
	ld a, d
	ldh [rHDMA1], a
	ld a, e
	ldh [rHDMA2], a
	ld a, [hli]
	ldh [rHDMA3], a
	ld a, [hli]
	ldh [rHDMA4], a
	inc l
	xor a ; right now
	ldh [rHDMA5], a
	ld a, e
	add TILE_SIZE
	ld e, a
	jr nc, .no_late_carry
	inc d
.no_late_carry
	dec c
	jr nz, .late_loop
	ret

.wait_for_late
; Let the other things that happen in each frame happen.
	ei
.wait_late_line
	ldh a, [rLY]
	cp LY_VBLANK - 1
	jr nz, .wait_late_line
	di
.wait_late_vblank
	ldh a, [rLY]
	cp LY_VBLANK
	jr nz, .wait_late_vblank
	jr .late_loop

.CopyScreen:
; Copy the screen at hl to the tilemap in page b, which wraps around, with its top left corner
; at de.
	ld c, SCREEN_HEIGHT
.screen_row
	push bc
	push de
	ld a, d
	or b
	ld d, a
; b = how many tiles there are up to the right side of the tilemap, c = how many go on at the left
	ld a, e
	or ~(TILEMAP_WIDTH - 1)
	cpl
	inc a
	ld b, a
	ld a, SCREEN_WIDTH
	sub b
	jr z, .in_one_piece
	jr nc, .got_pieces
.in_one_piece
	ld b, SCREEN_WIDTH
	xor a
.got_pieces
	ld c, a
.first_piece
	ld a, [hli]
	ld [de], a
	inc e
	dec b
	jr nz, .first_piece
	inc c
	dec c
	jr z, .row_done
	dec e
	ld a, e
	and ~(TILEMAP_WIDTH - 1)
	ld e, a
.second_piece
	ld a, [hli]
	ld [de], a
	inc e
	dec c
	jr nz, .second_piece
.row_done
	pop de
	ld a, e
	add TILEMAP_WIDTH
	ld e, a
	jr nc, .no_carry
	inc d
	ld a, d
	and HIGH(TILEMAP_AREA - 1)
	ld d, a
.no_carry
	pop bc
	dec c
	jr nz, .screen_row
	ret
