; The map of the underground (see engine/overworld/wildmap.asm).
;
; Every explored area is generated like when the player goes there, up to the corners of its blocks,
; so the map shows where one can walk. That takes a few frames each, so it starts at the player and
; goes around in a spiral. After that, it looks for the ladders in the same order, and draws the
; areas that have some again with the tunnels that lead there.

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

	call .PlaceLairs
	ld hl, .DrawArea
	call .ForEachArea
	jr c, .done
	ld hl, .FindLadders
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

.ForEachArea:
; Call hl for every explored area, in a spiral from the player's. Return carry if a button was pressed.
	ld a, l
	ld [wUndergroundMapCallback], a
	ld a, h
	ld [wUndergroundMapCallback + 1], a
	ld a, [wUndergroundMapPlayerX]
	swap a
	and $f
	ld [wUndergroundMapX], a
	ld a, [wUndergroundMapPlayerY]
	swap a
	and $f
	ld [wUndergroundMapY], a
	ld a, [wUndergroundMapWorldView]
	and a
	ld a, UNDERGROUND_MAP_NEAR_AREAS
	jr z, .got_count
	xor a ; 256
.got_count
	ld [wUndergroundMapCount], a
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
	call .IsExplored
	jr z, .next_area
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
	and $f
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

.IsExplored:
; Return nz if the player has been in area d, e. Preserves de.
	ld a, e
	add a
	ld c, a
	ld a, d
	rrca
	rrca
	rrca
	and 1
	or c
	ld c, a
	ld b, 0
	ld hl, wWildUndergroundExplored
	add hl, bc
	ld a, d
	and %111
	ld b, a
	inc b
	ld a, 1
	jr .bit
.bit_loop
	add a
.bit
	dec b
	jr nz, .bit_loop
	ld c, a
	ld a, BANK(wWildUndergroundExplored)
	ldh [rWBK], a
	ld b, [hl]
	ld a, BANK(wUndergroundMapX)
	ldh [rWBK], a
	ld a, b
	and c
	ret

.DrawArea:
	ld a, d
	swap a
	ld [wWildGenX], a
	ld a, e
	swap a
	ld [wWildGenY], a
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

	ld a, [wUndergroundMapWorldView]
	and a
	jr nz, .world

; near: a tile for each quarter, if that's on the screen
	ld b, 0 ; bit 0: right, bit 1: bottom
.quarter_loop
	push bc
	ld a, [wUndergroundMapPlayerX]
	ld d, a
	ld a, b
	and 1
	ld e, a
	ld a, [wUndergroundMapX]
	call .GetTileCoord
	jr nc, .next_quarter
	ld c, a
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

.world
; A pixel is as open as the best of its four blocks, or the tunnels would have gaps.
	ld a, [wUndergroundMapY]
	swap a
	ld c, a
	ld a, [wUndergroundMapX]
	or c
	xor $88 ; the camp is in the middle
	ld [wWildGenCount], a
	call .GetFirstCorner
	ld de, wWildMapTile
	ld b, 8
.world_row
	push bc
	push hl
	ld b, 8
.world_pixel
	push bc
	ld a, [hli]
	ld b, a
	ld a, [hld]
	call .GetHigher
	ld a, l
	add WILDS_ROW_STRIDE
	assert UNDERGROUND_FEATURES + UNDERGROUND_MARGIN + WILDS_AREA_SIZE <= WILDS_ROW_STRIDE
	ld l, a
	ld a, [hli]
	call .GetHigher
	ld a, [hli]
	call .GetHigher
	ld a, l
	sub WILDS_ROW_STRIDE
	ld l, a
	ld a, b
	pop bc
	rra
	rl c
	rra
	ldh a, [hMathBuffer]
	rla
	ldh [hMathBuffer], a
	dec b
	jr nz, .world_pixel
	call .FinishRow
	pop hl
	inc h ; two rows
	pop bc
	dec b
	jr nz, .world_row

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

.GetHigher:
	cp b
	ret c
	ld b, a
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
; Return the column of half e of area a if the player is at block d, and carry if it's on the
; screen. It works for rows, too.
	add a
	add e
	ld e, a
	ld a, d
	rrca
	rrca
	rrca
	and 32 - 1
	ld d, a
	ld a, e
	sub d
	add 8
	and 32 - 1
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
	db 6, 3 ; UNDERGROUND_PRIMAL
	assert_table_length NUM_UNDERGROUND_BIOMES

.FindLadders:
	push de
	ld a, d
	swap a
	ld d, a
	ld a, e
	swap a
	ld e, a
	farcall WildFindUndergroundEntrances
	pop de
	ld a, [wUndergroundNumEntrances]
	and a
	ret z
	ld a, UNDERGROUND_MARGIN
	ld [wUndergroundMapMargin], a
	call .DrawArea
	xor a
	ld [wUndergroundMapMargin], a
	ld a, [wUndergroundNumEntrances]
	ld b, a
	ld hl, wUndergroundEntrances
.ladder_loop
	push bc
	ld a, [wUndergroundMapX]
	swap a
	add [hl]
	ld d, a
	inc hl
	ld a, [wUndergroundMapY]
	swap a
	add [hl]
	ld e, a
	inc hl
	inc hl
	push hl
	ld c, UNDERGROUND_MAP_LADDER
	call .PlaceSprite
	pop hl
	pop bc
	dec b
	jr nz, .ladder_loop
	ret

.PlaceLairs:
; Show the stairs to the lairs that are in explored areas.
	ld b, 0
.lair_loop
	ld c, b
	ld b, 0
	ld hl, wUndergroundLairCells
	add hl, bc
	ld a, [hl]
	cp -1
	jr z, .next_lair
	ld b, a
	ld hl, .LairFeatures
	ld a, c
	add a
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, b
	and $70 ; cell * 16
	add a
	add [hl]
	ld d, a
	inc hl
	ld a, b
	swap a
	and $70
	add a
	add [hl]
	ld e, a
	push bc
	push de
	ld a, d
	swap a
	and $f
	ld d, a
	ld a, e
	swap a
	and $f
	ld e, a
	call .IsExplored
	pop de
	ld c, UNDERGROUND_MAP_LAIR
	call nz, .PlaceSprite
	pop bc
.next_lair
	ld b, c
	inc b
	ld a, b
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
; Place tile c at block d, e, if that's on the map and there's a sprite left.
	ld a, [wUndergroundMapNextSprite]
	cp OAM_COUNT
	ret nc
	ld a, [wUndergroundMapPlayerX]
	ld b, a
	ld a, d
	call .GetPixel
	ret nc
	ld d, a
	ld a, [wUndergroundMapPlayerY]
	ld b, a
	ld a, e
	call .GetPixel
	ret nc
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
	ld a, c
	ld [hli], a
	ld [hl], 0
	ret

.GetPixel:
; Return the pixel of block a if the player is at block b, and carry if it's on the map.
	push hl
	ld l, a
	ld a, [wUndergroundMapWorldView]
	and a
	ld a, l
	pop hl
	jr nz, .world_pixel_coord
	push bc
	ld c, a
	ld a, b
	and ~%111
	ld b, a
	ld a, c
	sub b
	add 64
	pop bc
	cp 128
	ret

.world_pixel_coord
	xor $80
	srl a
	scf
	ret
