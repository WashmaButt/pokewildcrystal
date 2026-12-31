; The map of the underground (see engine/overworld/wildmap.asm).
;
; Every explored area is generated like when the player goes there, up to the corners of its blocks,
; so the map shows where one can walk. That takes a few frames each, so it starts at the player and
; goes around in a spiral. After that, it looks for the ladders in the same order, and draws the
; areas that have some again with the tunnels that lead there.
;
; The world view does that for a tile at a time, which has 2x2 areas.

DEF UNDERGROUND_MAP_NEAR_AREAS EQU 9 * 9 ; as many as may be on the screen

; colors of the pixels, apart from the floor of the biome
DEF UNDERGROUND_MAP_ROCK   EQU 0
DEF UNDERGROUND_MAP_TUNNEL EQU 1
DEF UNDERGROUND_MAP_WATER  EQU 3 ; only in the palette of UNDERGROUND_SPRING

DEF UNDERGROUND_MAP_FIRST_SPRITE EQU 2 ; after the player and the camp
DEF UNDERGROUND_MAP_LADDER       EQU 3 ; tiles
DEF UNDERGROUND_MAP_LAIR         EQU 4

WildGetUndergroundName::
; Copy the name of the player's biome to wStringBuffer1.
	farcall WildGetUndergroundTileset
	ld a, c
	sub TILESET_WILDS_UG_ROCK
	ld hl, .Names
	call GetNthString
	ld de, wStringBuffer1
	ld bc, STRING_BUFFER_LENGTH
	jp CopyBytes

.Names:
	db "ROCKY CAVERN@"
	db "ICY CAVERN@"
	db "LAVA CAVERN@"
	db "JUNGLE CAVERN@"
	db "SPRING CAVERN@"
	db "DESERT CAVERN@"
	db "CRYSTAL CAVERN@"
	db "SWAMP CAVERN@"
	db "PRIMEVAL CAVE@"
	db "ACID CAVERN@"

WildDrawUndergroundMap::
; Draw the explored areas over the fog. Stop and return carry if a button is pressed.
	farcall WildStartUndergroundMap
	ldh a, [rWBK]
	push af
	ld a, BANK(wUndergroundMapSaved)
	ldh [rWBK], a
; The generator uses these for something else.
	ld hl, wWildMapPlayerX
	ld de, wUndergroundMapSaved
	ld bc, wUndergroundMapSavedEnd - wUndergroundMapSaved
	call CopyBytes
	ld a, UNDERGROUND_MAP_FIRST_SPRITE
	ld [wUndergroundMapNextSprite], a
	xor a
	ld [wUndergroundMapMargin], a

	assert WILDS_PAGE_X_F == 0 && WILDS_PAGE_Y_F == 1
	ld a, [wUndergroundMapPlayerPage]
	rrca
	ld a, [wUndergroundMapPlayerX]
	call .GetArea
	ld [wUndergroundMapPlayerAreaX], a
	ld a, [wUndergroundMapPlayerPage]
	rrca
	rrca
	ld a, [wUndergroundMapPlayerY]
	call .GetArea
	ld [wUndergroundMapPlayerAreaY], a

	call .PlaceLairs
	ld a, [wUndergroundMapWorldView]
	and a
	ld hl, .DrawArea
	jr z, .got_draw
	ld hl, .DrawTile
.got_draw
	call .ForEachArea
	jr c, .done
	ld a, [wUndergroundMapWorldView]
	and a
	ld hl, .FindLadders
	jr z, .got_find
	ld hl, .FindTileLadders
.got_find
	call .ForEachArea
.done
	push af
	ld hl, wUndergroundMapSaved
	ld de, wWildMapPlayerX
	ld bc, wUndergroundMapSavedEnd - wUndergroundMapSaved
	call CopyBytes
	pop af
	pop bc
	ld a, b
	ldh [rWBK], a
	ret

.GetArea:
; Return the area of block a. Carry is its highest bit.
	rra
	srl a
	srl a
	srl a
	ret

.ForEachArea:
; Call hl for every explored area (or tile) d, e, in a spiral from the player's. Return carry if a button was pressed.
	ld a, l
	ld [wUndergroundMapCallback], a
	ld a, h
	ld [wUndergroundMapCallback + 1], a
	ld a, [wUndergroundMapPlayerAreaX]
	ld d, a
	ld a, [wUndergroundMapPlayerAreaY]
	ld e, a
	ld a, [wUndergroundMapWorldView]
	and a
	ld a, UNDERGROUND_MAP_NEAR_AREAS
	jr z, .got_count
	srl d
	srl e
	xor a ; 256
.got_count
	ld [wUndergroundMapCount], a
	ld a, d
	ld [wUndergroundMapX], a
	ld a, e
	ld [wUndergroundMapY], a
	xor a
	ld [wUndergroundMapDirection], a
	inc a
	ld [wUndergroundMapLength], a
	ld [wUndergroundMapSteps], a
.area_loop
	ld a, [wUndergroundMapX]
	ld d, a
	ld a, [wUndergroundMapY]
	ld e, a
	ld a, [wUndergroundMapWorldView]
	and a
	jr nz, .tile
	farcall WildIsAreaExplored
	jr z, .next_area
	jr .call
.tile
	farcall WildIsMapTileExplored
	jr z, .next_area
.call
	ld hl, wUndergroundMapCallback
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call _hl_
	ld a, BANK(wJoypadDisable)
	ldh [rWBK], a
	call GetJoypad
	ld a, BANK(wUndergroundMapX)
	ldh [rWBK], a
	ldh a, [hJoyPressed]
	and PAD_BUTTONS
	scf
	ret nz

.next_area
	ld hl, wUndergroundMapCount
	dec [hl]
	jr z, .no_areas_left
	ld a, [wUndergroundMapDirection]
	ld hl, wUndergroundMapX
	bit 0, a
	jr z, .got_axis
	inc hl
	assert wUndergroundMapX + 1 == wUndergroundMapY
.got_axis
	bit 1, a
	ld a, [hl]
	jr nz, .back
	inc a
	jr .moved
.back
	dec a
.moved
	ld c, a
	ld a, [wUndergroundMapWorldView]
	and a
	ld a, 32 - 1
	jr z, .got_mask
	ld a, 16 - 1
.got_mask
	and c
	ld [hl], a

	ld hl, wUndergroundMapSteps
	dec [hl]
	jr nz, .area_loop
; Turn. Every other time, the next side is one longer.
	ld a, [wUndergroundMapDirection]
	inc a
	and %11
	ld [wUndergroundMapDirection], a
	ld hl, wUndergroundMapLength
	bit 0, a
	jr nz, .got_length
	inc [hl]
.got_length
	ld a, [hl]
	ld [wUndergroundMapSteps], a
	jr .area_loop

.no_areas_left
	and a
	ret

.GetAreaBlock:
; Turn area d, e into its first block, on page c.
	ld a, e
	swap a
	and WILDS_PAGE_MASK
	add a
	ld c, a
	ld a, d
	swap a
	and 1
	or c
	and WILDS_PAGE_MASK
	ld c, a
	ld a, d
	swap a
	and $f0
	ld d, a
	ld a, e
	swap a
	and $f0
	ld e, a
	ret

.MakeArea:
; Fill wWildGenRows with the colors of area d, e's blocks.
	call .GetAreaBlock
	ld a, d
	ld [wWildGenX], a
	ld a, e
	ld [wWildGenY], a
	ld a, c
	ld [wUndergroundPage], a
	farcall WildMakeUndergroundMapArea ; c = biome
	ld b, 0
	ld hl, .BiomeColors
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld [wUndergroundMapPalette], a
	ld a, [hl]
	ld [wUndergroundMapColor], a
	ld a, c
	cp UNDERGROUND_SPRING
	ld a, UNDERGROUND_MAP_WATER
	jr z, .got_water
	ld a, UNDERGROUND_MAP_ROCK ; nobody can walk there
.got_water
	ld [wUndergroundMapPoolColor], a

; There are no pools on paths (see UndergroundTrimPools).
	call .GetFirstCorner
	ld b, WILDS_AREA_SIZE + 1
.path_row
	push hl
	ld c, WILDS_AREA_SIZE + 1
.path_column
	bit UNDERGROUND_PATH_F, [hl]
	jr z, .no_path
	res UNDERGROUND_POOL_F, [hl]
.no_path
	inc l
	dec c
	jr nz, .path_column
	pop hl
	ld de, WILDS_ROW_STRIDE
	add hl, de
	dec b
	jr nz, .path_row

; Turn the corners into the colors of blocks. There's floor between four open ones.
	call .GetFirstCorner
	ld b, WILDS_AREA_SIZE
.color_row
	push bc
	push hl
	ld d, h
	ld a, l
	add WILDS_ROW_STRIDE
	ld e, a
	jr nc, .got_next_row
	inc d
.got_next_row
	ld b, WILDS_AREA_SIZE
.color_column
	push bc
	ld a, [hli]
	ld b, a ; top left
	and [hl]
	ld c, a
	ld a, [de]
	inc e
	and c
	ld c, a
	ld a, [de]
	and c
	assert UNDERGROUND_OPEN_F == 0
	rrca
	jr nc, .rock
	bit UNDERGROUND_BIOME_F, b
	ld b, UNDERGROUND_MAP_TUNNEL
	jr z, .got_color
	bit UNDERGROUND_POOL_F - 1, a
	ld a, [wUndergroundMapColor]
	jr z, .got_floor
	ld a, [wUndergroundMapPoolColor]
.got_floor
	ld b, a
	jr .got_color
.rock
	ld b, UNDERGROUND_MAP_ROCK
.got_color
	dec l
	ld a, b
	ld [hli], a
	pop bc
	dec b
	jr nz, .color_column
	pop hl
	ld bc, WILDS_ROW_STRIDE
	add hl, bc
	pop bc
	dec b
	jr nz, .color_row
	ret

.DrawArea:
	call .MakeArea
; a tile for each quarter, if that's on the screen
	ld b, 0 ; bit 0: right, bit 1: bottom
.quarter_loop
	push bc
	ld a, [wUndergroundMapPlayerAreaX]
	ld l, a
	ld a, [wUndergroundMapPlayerX]
	ld d, a
	ld a, b
	and 1
	ld e, a
	ld a, [wUndergroundMapX]
	call .GetTileCoord
	jr nc, .next_quarter
	ld c, a
	ld a, [wUndergroundMapPlayerAreaY]
	ld l, a
	ld a, [wUndergroundMapPlayerY]
	ld d, a
	ld e, b
	srl e
	ld a, [wUndergroundMapY]
	call .GetTileCoord
	jr nc, .next_quarter
	swap a
	or c
	ld [wWildGenCount], a

	call .GetFirstCorner
	bit 0, b
	jr z, .left
	ld a, l
	add 8
	ld l, a
.left
	bit 1, b
	jr z, .top
	ld a, h
	add HIGH(8 * WILDS_ROW_STRIDE)
	ld h, a
.top
	ld de, wWildMapTile
	ld b, 8
.near_row
	push bc
	push hl
	ld b, 8
.near_pixel
	ld a, [hli]
	rra
	rl c
	rra
	ldh a, [hMathBuffer]
	rla
	ldh [hMathBuffer], a
	dec b
	jr nz, .near_pixel
	call .FinishRow
	pop hl
	ld bc, WILDS_ROW_STRIDE
	add hl, bc
	pop bc
	dec b
	jr nz, .near_row
	call .ShowTile
.next_quarter
	pop bc
	inc b
	bit 2, b
	jr z, .quarter_loop
	ret

.DrawTile:
	xor a
	ld [wUndergroundMapHasLadders], a
.DrawTileWithLadders:
	ld hl, wUndergroundMapTile
	ld bc, TILE_SIZE
	xor a
	ld [wUndergroundMapQuadrant], a
	call ByteFill
.quadrant_loop
	call .GetQuadrant
	jr z, .next_quadrant
	ld a, [wUndergroundMapHasLadders]
	and a
	jr z, .no_ladders
	push de
	call .FindEntrances
	pop de
	jr z, .no_ladders
	ld a, UNDERGROUND_MARGIN
	ld [wUndergroundMapMargin], a
	push de
	call .MakeArea
	call .ShrinkArea
	pop de
	xor a
	ld [wUndergroundMapMargin], a
	call .PlaceLadders
	jr .next_quadrant
.no_ladders
	call .MakeArea
	call .ShrinkArea
.next_quadrant
	ld hl, wUndergroundMapQuadrant
	inc [hl]
	bit 2, [hl]
	jr z, .quadrant_loop

	ld hl, wUndergroundMapTile
	ld de, wWildMapTile
	ld bc, TILE_SIZE
	call CopyBytes
	ld a, [wUndergroundMapY]
	swap a
	ld c, a
	ld a, [wUndergroundMapX]
	or c
	xor $88 ; the camp is in the middle
	ld [wWildGenCount], a
	jp .ShowTile

.GetQuadrant:
; Return the area of wUndergroundMapQuadrant in d, e, and nz if it's explored.
	ld a, [wUndergroundMapQuadrant]
	rrca
	ld b, a
	ld a, [wUndergroundMapX]
	adc a
	ld d, a
	srl b
	ld a, [wUndergroundMapY]
	adc a
	ld e, a
	farcall WildIsAreaExplored
	ret

.ShrinkArea:
; Draw the area to its quarter of wUndergroundMapTile. A pixel is as open as the best of its 4x4 blocks,
; or the tunnels would have gaps.
	call .GetFirstCorner
	ld de, wUndergroundMapTile
	ld a, [wUndergroundMapQuadrant]
	bit 1, a
	jr z, .got_half
	ld de, wUndergroundMapTile + TILE_SIZE / 2
.got_half
	ld b, 4
.shrink_row
	push bc
	push hl
	xor a
	ldh [hMathBuffer], a ; the pixels' upper bits
	ldh [hMathBuffer + 1], a ; and their lower bits
	ld b, 4
.shrink_pixel
	push hl
	ld c, 0
rept 4
	rept 4
		ld a, [hli]
		cp c
		jr c, :+
		ld c, a
	:
	endr
	ld a, l
	add WILDS_ROW_STRIDE - 4
	ld l, a
	adc h
	sub l
	ld h, a
endr
	srl c
	ldh a, [hMathBuffer + 1]
	rla
	ldh [hMathBuffer + 1], a
	srl c
	ldh a, [hMathBuffer]
	rla
	ldh [hMathBuffer], a
	pop hl
	ld a, l
	add 4
	ld l, a
	dec b
	jp nz, .shrink_pixel
	ldh a, [hMathBuffer + 1]
	call .MergePixels
	ldh a, [hMathBuffer]
	call .MergePixels
	pop hl
	ld bc, 4 * WILDS_ROW_STRIDE
	add hl, bc
	pop bc
	dec b
	jp nz, .shrink_row
	ret

.MergePixels:
; Add the four bits in a to the byte at de.
	ld b, a
	ld a, [wUndergroundMapQuadrant]
	rrca
	jr c, .right_half
	swap b
.right_half
	ld a, [de]
	or b
	ld [de], a
	inc de
	ret

.ShowTile:
	ld a, [wUndergroundMapPalette]
	ld c, a
	farcall WildMapShowTileWithPalette
	ret

.GetFirstCorner:
; Point hl to the area's first corner. Preserves all other registers but a.
	ld hl, wWildGenRows + UNDERGROUND_FEATURES
	ld a, [wUndergroundMapMargin]
	and a
	ret z
	ld hl, wWildGenRows + UNDERGROUND_MARGIN * WILDS_ROW_STRIDE + UNDERGROUND_MARGIN + UNDERGROUND_FEATURES
	ret

.FinishRow:
	ld a, c
	ld [de], a
	inc e
	ldh a, [hMathBuffer]
	ld [de], a
	inc e
	ret

.GetTileCoord:
; Return the column of half e of area a if the player is at block d in area l, and carry if it's on the
; screen. It works for rows, too.
	sub l
	add a
	add e
	bit 3, d
	jr z, .got_player_half
	dec a
.got_player_half
	add 8
	and 64 - 1
	cp 16
	ret

.BiomeColors:
; palette and color (see WildUndergroundMapPals)
	table_width 2
	db 0, 2 ; UNDERGROUND_ROCK
	db 0, 3 ; UNDERGROUND_ICE
	db 1, 2 ; UNDERGROUND_LAVA
	db 1, 3 ; UNDERGROUND_JUNGLE
	db 3, 2 ; UNDERGROUND_SPRING
	db 5, 2 ; UNDERGROUND_DESERT
	db 5, 3 ; UNDERGROUND_CRYSTAL
	db 6, 2 ; UNDERGROUND_SWAMP
	db 1, 3 ; UNDERGROUND_PRIMAL, whose shape is unlike a jungle's
	db 6, 3 ; UNDERGROUND_ACID
	assert_table_length NUM_UNDERGROUND_BIOMES

.FindEntrances:
; Return nz if area d, e has ladders.
	call .GetAreaBlock
	farcall WildFindUndergroundEntrances
	ld a, [wUndergroundNumEntrances]
	and a
	ret

.FindLadders:
	push de
	call .FindEntrances
	pop de
	ret z
	ld a, UNDERGROUND_MARGIN
	ld [wUndergroundMapMargin], a
	push de
	call .DrawArea
	pop de
	xor a
	ld [wUndergroundMapMargin], a
.PlaceLadders:
; Show those of area d, e.
	ld a, [wUndergroundNumEntrances]
	ld b, a
	ld hl, wUndergroundEntrances
.ladder_loop
	push bc
	ld b, [hl]
	inc hl
	ld c, [hl]
	inc hl
	inc hl
	push hl
	ld a, UNDERGROUND_MAP_LADDER
	call .PlaceSprite
	pop hl
	pop bc
	dec b
	jr nz, .ladder_loop
	ret

.FindTileLadders:
	xor a
	ld [wUndergroundMapQuadrant], a
.find_loop
	call .GetQuadrant
	call nz, .FindEntrances
	jr nz, .found_ladders
	ld hl, wUndergroundMapQuadrant
	inc [hl]
	bit 2, [hl]
	jr z, .find_loop
	ret
.found_ladders
	ld a, TRUE
	ld [wUndergroundMapHasLadders], a
	jp .DrawTileWithLadders

.PlaceLairs:
; Show the stairs to the lairs that are in explored areas.
	ld c, 0
.lair_loop
	ld b, 0
	ld hl, wUndergroundLairCells
	add hl, bc
	ld a, [hl]
	cp -1
	jr z, .next_lair
	ld d, a ; cell
	push bc
	ld hl, .LairFeatures
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld c, [hl]
	ld b, a
	ld a, d
	and $f
	ld e, a
	ld a, d
	swap a
	and $f
	ld d, a
; Cells have 2x2 areas.
	assert UNDERGROUND_CELL_SIZE == 2 * WILDS_AREA_SIZE
	ld a, b
	and $10
	add $f0
	rl d
	ld a, b
	and $f
	ld b, a
	ld a, c
	and $10
	add $f0
	rl e
	ld a, c
	and $f
	ld c, a
	push bc
	farcall WildIsAreaExplored
	pop bc
	ld a, UNDERGROUND_MAP_LAIR
	call nz, .PlaceSprite
	pop bc
.next_lair
	inc c
	ld a, c
	cp NUM_UNDERGROUND_LAIRS
	jr nz, .lair_loop
	ret

.LairFeatures:
; the same as the first ones of UndergroundFeatures
	table_width 2
	db 14, 14 ; LEGEND_ARTICUNO
	db 17, 17 ; LEGEND_ZAPDOS
	db 17, 14 ; LEGEND_MOLTRES
	db 14, 17 ; LEGEND_MEWTWO
	assert_table_length NUM_UNDERGROUND_LAIRS

.PlaceSprite:
; Place tile a at block b, c of area d, e, if that's on the map and there's a sprite left. Preserves de.
	push de
	push af
	ld a, [wUndergroundMapNextSprite]
	cp OAM_COUNT
	jr nc, .no_sprite
	ld a, [wUndergroundMapPlayerAreaX]
	ld h, a
	ld a, [wUndergroundMapPlayerX]
	ld l, a
	ld a, d
	call .GetPixel
	jr nc, .no_sprite
	ld d, a
	ld a, [wUndergroundMapPlayerAreaY]
	ld h, a
	ld a, [wUndergroundMapPlayerY]
	ld l, a
	ld a, e
	ld b, c
	call .GetPixel
	jr nc, .no_sprite
	ld e, a
	ld hl, wUndergroundMapNextSprite
	ld a, [hl]
	inc [hl]
	add a
	add a
	add LOW(wShadowOAM)
	ld l, a
	adc HIGH(wShadowOAM)
	sub l
	ld h, a
	ld a, e
	add OAM_Y_OFS + 1 * TILE_WIDTH - 4 ; the map is in row 1
	ld [hli], a
	ld a, d
	add OAM_X_OFS + 2 * TILE_WIDTH - 4 ; and column 2
	ld [hli], a
	pop af
	ld [hli], a
	ld [hl], 0
	pop de
	ret
.no_sprite
	pop af
	pop de
	ret

.GetPixel:
; Return the pixel of block b in area a, and carry if it's on the map. The player is at block l in area h.
	push de
	ld d, a
	ld a, [wUndergroundMapWorldView]
	and a
	ld a, d
	pop de
	jr nz, .world_pixel_coord
	sub h
	add 8
	and 32 - 1
	cp 16
	ret nc
	swap a
	add b
	ld b, a
	ld a, l
	and 8
	add 128 - 64
	ld l, a
	ld a, b
	sub l
	cp 128
	ret

.world_pixel_coord
	add a
	add a
	sra b
	sra b
	add b
	xor 128 / 2
	and 128 - 1
	scf
	ret
