; The borders between biomes on the surface are gradients instead of lines.
;
; Each block corner has one of NUM_WILDS_GROUNDS kinds of ground: that of its biome, or sand at the
; water, or that of the cliffs next to it. A block whose corners aren't all like the block
; itself is mixed. Nothing grows on it, so it becomes bare ground of its biome, and it gets a
; skin of its own (see engine/tilesets/wilds_mixes.asm).
;
; Skins are drawn from codes, one for each combination of a tile and its attributes. WildMixBorders already
; chooses them, because that takes a while.
;
; WildFindGrounds and WildMixBorders run before and after WildPlaceBlocks, with BANK(wWildGenRows) on.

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
INCLUDE "data/tilesets/wilds_mixes.asm"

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
	jr c, .not_highlands
	cp WILDS_PLATEAU_LEVEL
	jr c, .got_biome
.not_highlands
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
	ld d, BIOME_SWAMP
	ld a, e
	cp WILDS_SWAMP_LEVEL
	jr c, .got_biome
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

WildMixBorders::
; Clear the mixed blocks in wWildNextBlocks, and fill wWildNextHashes. For mixed blocks that's
; WILDS_FIRST_MIX plus the number of the kind of mixed block. For the others it's less than WILDS_FIRST_MIX.
	xor a
	ld [wWildNumMixes], a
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
	and WILDS_FIRST_MIX - 1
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
	push af
	ld bc, WILDS_BUFFER_SIZE
	call CopyBytes
	next_wild_row WILDS_BUFFER_SIZE
	pop af
	dec a
	jr nz, .copy_loop
	jp WildMakeMixCodes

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
	add LOW(wWildMixLowerHalves)
	ld c, a
	ld b, HIGH(wWildMixLowerHalves)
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

.check_other
	push hl
	ld a, l
	add LOW(wWildMixLowerHalves)
	ld l, a
	ld h, HIGH(wWildMixLowerHalves)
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

; The first row has the grounds of the upper corners of all kinds of mixed blocks. This is behind them.
	rsset (NUM_WILDS_MIXES + 3) & ~%11
DEF WILD_MIX_CORNERS rb 4
DEF WILD_MIX_INDEX   rb 1
	assert _RS <= WILDS_ROW_STRIDE

WildMakeMixCodes:
; Fill wWildMixCodes and wWildMixColors.
	xor a
	ld [wWildMixColors], a
	ld c, a
.loop
	ld a, [wWildNumMixes]
	cp c
	ret z
	ld a, c
	ld [wWildGenRows + WILD_MIX_INDEX], a
	ld hl, wWildGenRows + WILD_MIX_CORNERS
	ld d, HIGH(wWildGenRows)
	assert LOW(wWildGenRows) == 0
	ld e, c
	call .TwoCorners
	ld a, c
	add LOW(wWildMixLowerHalves)
	ld e, a
	ld d, HIGH(wWildMixLowerHalves)
	assert HIGH(wWildMixLowerHalves) == HIGH(wWildMixLowerHalves + NUM_WILDS_MIXES - 1)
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

; the four quarters, with their first tile and corner
	lb bc, 0, LOW(wWildGenRows + WILD_MIX_CORNERS)
	call .Quarter
	lb bc, 2, LOW(wWildGenRows + WILD_MIX_CORNERS + 1)
	call .Quarter
	lb bc, 8, LOW(wWildGenRows + WILD_MIX_CORNERS + 2)
	call .Quarter
	lb bc, 10, LOW(wWildGenRows + WILD_MIX_CORNERS + 3)
	call .Quarter
	ld a, [wWildGenRows + WILD_MIX_INDEX]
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

.Quarter:
; b = first tile, c = low byte of the quarter's own corner, de = codes of the block (preserved)
	push de
	ld a, e
	or b
	ld e, a
	push de
	ld h, HIGH(wWildGenRows)
	ld l, c
	ld d, [hl]
; The other ground is that of the corner beside it, above or below it, or else across from it.
	assert WILD_MIX_CORNERS & %11 == 0
	ld a, c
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
.got_other
	ld e, a
	cp d
	ld c, 0
	jr z, .got_mask
; which corners have it, times 16
	ld l, LOW(wWildGenRows + WILD_MIX_CORNERS)
FOR n, 4
	ld a, [hli]
	cp e
	jr nz, .not_other_{d:n}
	set 4 + n, c
.not_other_{d:n}
ENDR
.got_mask

; What do they need the palettes for?
	ld h, 0
	ld l, d
	push de
	ld de, .GroundColors
	add hl, de
	pop de
	ld a, [wWildMixColors]
	or [hl]
	ld [wWildMixColors], a

	push bc
; bc = WildMixPairs + (d * NUM_WILDS_GROUNDS + e) * NUM_WILDS_MIX_LEVELS
	ld a, d
	assert NUM_WILDS_GROUNDS == 10
	add a
	ld b, a
	add a
	add a
	add b
	add e
	ld l, a
	ld h, 0
	add hl, hl
	ld b, h
	ld c, l
	add hl, hl
	add hl, bc
	assert NUM_WILDS_MIX_LEVELS == 6
	ld bc, WildMixPairs
	add hl, bc
	ld b, h
	ld c, l
	pop hl
	pop de
	ld a, e
	and $f
	or l
	ld l, a
	ld h, HIGH(WildMixLevels)
	assert LOW(WildMixLevels) == 0
	call .Tile
	inc l
	inc e
	call .Tile
	inc l
	inc l
	inc l
	inc e
	inc e
	inc e
	call .Tile
	inc l
	inc e
	call .Tile
	pop de
	ret

.Tile:
	push hl
	ld l, [hl]
	ld h, 0
	add hl, bc
	ld a, [hl]
	ld [de], a
	pop hl
	ret

.GroundColors:
	table_width 1
	db 1 << WILD_COLORS_GREEN_F   ; BIOME_GRASSLAND
	db 1 << WILD_COLORS_ROOF_F    ; BIOME_FOREST
	db 1 << WILD_COLORS_YELLOW_F  ; BIOME_DESERT
	db 1 << WILD_COLORS_GRAY_F    ; BIOME_SNOWFIELD
	db 1 << WILD_COLORS_BROWN_F   ; BIOME_HIGHLANDS
	db 1 << WILD_COLORS_YELLOW_F  ; BIOME_SAVANNA
	db 1 << WILD_COLORS_ROOF_F    ; BIOME_DEEP_FOREST
	db 1 << WILD_COLORS_BROWN_F   ; BIOME_SWAMP
	db 1 << WILD_COLORS_GRAY_F    ; BIOME_GRAVEYARD
	db 1 << WILD_COLORS_VOLCANO_F ; BIOME_VOLCANO
	assert_table_length NUM_WILDS_GROUNDS

WildShowChanges::
; The player has walked into another area. If WildLoadSkins has changed the look of
; blocks that are on the screen, draw it again.
	ld a, [wMapTileset]
	cp TILESET_WILDS
	ret nz
	ld hl, wWildColors
	bit WILD_COLORS_CHANGED_F, [hl]
	ret z
	res WILD_COLORS_CHANGED_F, [hl]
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
	ld b, SCREEN_WIDTH
.screen_column
	ld a, [hli]
	ld [de], a
	ld a, e
	inc a
	xor e
	and TILEMAP_WIDTH - 1
	xor e
	ld e, a
	dec b
	jr nz, .screen_column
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
