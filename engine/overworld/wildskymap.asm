; The world map above the clouds (see engine/overworld/wildmap.asm).
;
; WildMakeSky uses the same noise for 2x2 blocks, so that's 2x2 pixels of the near view. The world
; view has every other one. This works out the same noise, but tells the lakes and beaches by it alone.

; colors of the pixels
	const_def
	const SKY_MAP_GRASS  ; 0
	const SKY_MAP_SAND   ; 1
	const SKY_MAP_LAKE   ; 2
	const SKY_MAP_AIR    ; 3
	const SKY_MAP_CLOUDS ; 4: the thick ones around the pavilion
	const SKY_MAP_TERRACES ; 5-7: grass with more and more pixels of sand, on the terraces

; palettes (see WildSkyMapPals)
DEF SKY_MAP_PLAIN   EQU 0
DEF SKY_MAP_JUNGLE  EQU 1
DEF SKY_MAP_MEADOW  EQU 3
DEF SKY_MAP_ONLY_AIR EQU 5 ; the color of lakes is white
DEF SKY_MAP_MAGNET  EQU 6
DEF SKY_MAP_STORM   EQU SKY_MAP_JUNGLE ; likewise
DEF SKY_MAP_FIRE    EQU SKY_MAP_ONLY_AIR ; likewise: dark gray
DEF SKY_MAP_ICE     EQU SKY_MAP_ONLY_AIR ; with other colors

; There's only air this close to where different kinds of islands meet (see .SeparateKinds).
DEF SKY_MAP_GAP EQU 8

DEF WILDS_SKY_MAP_POINTS EQU 5 * 5

WildSkyMapPermutation:
	assert LOW(WildSkyMapPermutation) == 0
INCLUDE "engine/overworld/wildsky_permutation.asm"

MACRO sky_map_edge
; Save the value from function \1 at point d, e to \2, followed by its change per 2 blocks until
; the point below.
	call \1
	ld a, l
	ld [\2], a
	ld a, h
	ld [\2 + 1], a
	push hl
	inc e
	call \1
	dec e
	pop bc
	ld a, l
	sub c
	ld l, a
	ld a, h
	sbc b
	ld h, a
	divide_change hl, 2
	ld a, l
	ld [\2 + 2], a
	ld a, h
	ld [\2 + 3], a
ENDM

MACRO sky_map_field
; Fill \2 with the values from function \1 in the quarter at point d, e.
	sky_map_edge \1, wWildMapEdges
	inc d
	sky_map_edge \1, wWildMapEdges + 4
	dec d
	ld hl, \2
	call .Interpolate
ENDM

WildDrawSkyMapTile::
; Draw pair of areas or quarter wWildGenX, wWildGenY to wWildMapTile, and return its palette in c.
; b = wWildShrineFlags
	ld a, b
	and 1 << WILD_SKY_OPEN_F
	ld [wWildSkyMapOpen], a
	call .FindKinds

; d, e = point of the noise, which are 8 blocks apart
	assert SKY_OFFSET_X == 8
	ld a, [wWildGenX]
	ld d, a
	ld a, [wWildGenY]
	ld e, a
	ld a, [wWildMapWorldView]
	and a
	jr nz, .world

	dec d
	push de
	ld hl, wWildSkyMapCells
	call .DrawQuarter
; make it twice as large
	ld hl, wWildSkyMapCells + 3 * 8 + 3
	ld de, wWildSkyMapCells + 7 * 8 + 7
	ld c, 4
.large_row
	push de
	ld b, 4
.large_column
	ld a, [hld]
	ld [de], a
	dec e
	ld [de], a
	dec e
	dec b
	jr nz, .large_column
	pop de
	push hl
	ld h, d
	ld a, e
	sub 8
	ld l, a
	ld b, 8
.large_copy
	ld a, [de]
	ld [hld], a
	dec e
	dec b
	jr nz, .large_copy
	ld d, h
	ld e, l
	pop hl
	ld a, l
	sub 4
	ld l, a
	dec c
	jr nz, .large_row
	jp .got_cells

.world
; Every other point is enough for the colors of 4x4 blocks, so there are 5x5 of them.
	sla d
	sla d
	sla e
	sla e
	push de
	dec d
	call .PrepareQuarter
	ld bc, wWildSkyMapPoints
.world_point
	push bc
	call .GetElevation
	pop bc
	ld a, h
	ld [bc], a
	push bc
	call .GetLakes
	pop bc
	ld a, c
	add WILDS_SKY_MAP_POINTS
	ld c, a
	ld a, h
	ld [bc], a
	ld a, c
	sub WILDS_SKY_MAP_POINTS - 1
	ld c, a
	inc d
	ld a, d
	and 4 - 1
	cp 4 - 1
	jr nz, .world_point
; that was the fourth; add the fifth
	push bc
	call .GetElevation
	pop bc
	ld a, h
	ld [bc], a
	push bc
	call .GetLakes
	pop bc
	ld a, c
	add WILDS_SKY_MAP_POINTS
	ld c, a
	ld a, h
	ld [bc], a
	ld a, c
	sub WILDS_SKY_MAP_POINTS - 1
	ld c, a
	ld a, d
	sub 4
	ld d, a
	inc e
	ld a, c
	cp LOW(wWildSkyMapPoints) + WILDS_SKY_MAP_POINTS
	jr nz, .world_point

	ld hl, wWildSkyMapCells
	ld b, 0 ; row
.world_row
	ld c, 0 ; column
.world_pixel
	push hl
	push bc
; the point above and to the left: 5 * (b / 2) + c / 2
	ld a, b
	srl a
	ld l, a
	add a
	add a
	add l
	srl c
	add c
	add LOW(wWildSkyMapPoints)
	ld l, a
	ld h, HIGH(wWildSkyMapPoints)
	pop bc
	push bc
	call .GetAverage
	ld [wWildSkyMapElevation], a
	ld a, l
	add WILDS_SKY_MAP_POINTS
	ld l, a
	call .GetAverage
	ld [wWildSkyMapLakes], a
	ld bc, wWildSkyMapElevation
	call .GetColor
	pop bc
	pop hl
	ld [hli], a
	ld a, [wWildSkyMapX]
	add 4
	ld [wWildSkyMapX], a
	inc c
	bit 3, c
	jr z, .world_pixel
	ld a, [wWildSkyMapX]
	sub 8 * 4
	ld [wWildSkyMapX], a
	ld a, [wWildSkyMapY]
	add 4
	ld [wWildSkyMapY], a
	inc b
	bit 3, b
	jr z, .world_row

; .GetTheme should start next to the middle.
	pop de
	inc d
	inc e
	push de
.got_cells


; Make the tile, and see in b if there's any land.
	ld hl, wWildSkyMapCells
	ld de, wWildMapTile
	ld b, FALSE
.tile_row
	push de
	ld c, 8
.tile_column
	ld a, [hl]
	cp SKY_MAP_TERRACES
	call nc, .GetTerraceColor
	inc hl
	cp SKY_MAP_AIR
	jr nc, .no_land
	ld b, TRUE
.no_land
	cp SKY_MAP_CLOUDS
	jr nz, .got_color
	ld a, 2
.got_color
	rra
	rl d
	rra
	rl e
	dec c
	jr nz, .tile_column
	ld a, d
	ld c, e
	pop de
	ld [de], a
	inc e
	ld a, c
	ld [de], a
	inc e
	ld a, e
	cp LOW(wWildMapTile) + TILE_SIZE
	jr nz, .tile_row

; What grows there is about the same in the whole tile.
	pop de
	push bc
	call .GetTheme
	ld a, h
	push af
	inc d
	inc e
	call .GetTheme
	pop af
	add h ; no carry
	srl a
	pop bc
	dec b
	jr nz, .only_air
	ld b, a
	ld a, [wWildSkyMapKind]
	ld c, SKY_MAP_JUNGLE
	cp SKY_KIND_JUNGLE
	ret z
	ld c, SKY_MAP_MAGNET
	cp SKY_KIND_MAGNET
	ret z
	cp SKY_KIND_ICE
	jr z, .ice
	cp SKY_KIND_STORM
	jr z, .storm
	cp SKY_KIND_FIRE
	ld c, SKY_MAP_FIRE
	ret z
	ld a, b
	ld c, SKY_MAP_PLAIN
	cp SKY_MEADOW
	ret nc
	cp SKY_FIELD
	ret c
	ld c, SKY_MAP_MEADOW
	ret

.storm
; Likewise with the colors of the jungle islands: grass and sand to 1, which is brown, and lakes to 0.
	ld hl, wWildMapTile
	ld b, TILE_SIZE / 2
.storm_row
	ld a, [hli]
	ld c, a
	ld a, [hl]
	and c
	ld d, a
	ld a, [hl]
	cpl
	or c
	dec hl
	ld [hli], a
	ld a, d
	ld [hli], a
	dec b
	jr nz, .storm_row
	ld c, SKY_MAP_STORM
	ret

.GetTerraceColor:
; Return the color of the pixel at hl, which is on terrace a - SKY_MAP_TERRACES. Preserves the other registers.
	push bc
	ld b, a
	ld a, l
	sub LOW(wWildSkyMapCells)
	ld c, a ; bit 0 is that of the column, bit 3 that of the row
	ld a, b
	sub SKY_MAP_TERRACES + 1
	ld a, c
	jr c, .first_terrace
	jr z, .second_terrace
	and %1001
	cp %1001
	jr .got_terrace_color
.first_terrace
	and %1001
	jr z, .terrace_sand
.terrace_grass
	pop bc
	ld a, SKY_MAP_GRASS
	ret
.second_terrace
	rrca
	rrca
	rrca
	xor c
	and 1
.got_terrace_color
	jr z, .terrace_grass
.terrace_sand
	pop bc
	ld a, SKY_MAP_SAND
	ret

.ice
; There's no other palette left: use white for the snow, gray for the edges, and the color of the sky for
; the ice. That's grass to 2, sand to 1 and lakes to 3.
	ld hl, wWildMapTile
	ld b, TILE_SIZE / 2
.ice_row
	ld a, [hli]
	ld c, a
	ld d, [hl]
	cpl
	or d
	ld [hld], a
	ld a, c
	or d
	ld [hli], a
	inc hl
	dec b
	jr nz, .ice_row
	ld c, SKY_MAP_ICE
	ret

.only_air
; Add some clouds. More of the tiles have them where there are many.
	ld e, 90
	cp SKY_CLOUDY
	jr c, .got_chance
	ld e, 190
.got_chance
	push de
	ld a, [wWildGenX]
	ld b, a
	ld a, [wWildGenY]
	ld c, a
	call .GetNoise
	pop de
	cp e
	jr nc, .no_clouds
	and %11
	add a
	add a
	add a
	add LOW(.Clouds)
	ld l, a
	adc HIGH(.Clouds)
	sub l
	ld h, a
	ld de, wWildMapTile
	ld c, 8
.cloud_row
	ld a, [hli]
	cpl
	ld b, a
	ld a, [de]
	and b
	ld [de], a
	inc e
	inc e
	dec c
	jr nz, .cloud_row
.no_clouds
	ld c, SKY_MAP_ONLY_AIR
	ret

.Clouds:
	db %00000000
	db %00110000
	db %01111000
	db %11111110
	db %00000000
	db %00000000
	db %00000000
	db %00000000

	db %00000000
	db %00000000
	db %00000000
	db %00000000
	db %00011000
	db %00111100
	db %01111111
	db %00000000

	db %00000000
	db %00000110
	db %00011111
	db %00000000
	db %00000000
	db %01100000
	db %11111000
	db %00000000

	db %00000000
	db %00000000
	db %00000000
	db %00011000
	db %01111110
	db %00000000
	db %00000000
	db %00000000

.GetAverage:
; Return the value at column c / 2 and row b / 2, if hl is the point above and to the left. Preserves
; the other registers.
	push de
	call .GetRowAverage
	bit 0, b
	jr z, .got_average
	ld e, a
	push hl
	ld a, l
	add 5
	ld l, a
	call .GetRowAverage
	pop hl
	add e
	rra
.got_average
	pop de
	ret

.GetRowAverage:
	ld a, [hl]
	bit 0, c
	ret z
	inc l
	add [hl]
	rra
	dec l
	ret

.DrawQuarter:
; Save the colors of 4x4 pixels to hl and the rows below, for the 8x8 blocks from point d, e.
	push hl
	sky_map_field .GetElevation, wWildSkyMapElevation
	sky_map_field .GetLakes, wWildSkyMapLakes
	call .PrepareQuarter
	pop hl
	ld bc, wWildSkyMapElevation
.pixel_loop
	push de
	push hl
	push bc
	call .GetColor
	pop bc
	pop hl
	pop de
	ld [hli], a
	inc c
	ld a, [wWildSkyMapX]
	add 2
	ld [wWildSkyMapX], a
	and 8 - 1
	jr nz, .pixel_loop
	ld a, [wWildSkyMapX]
	sub 8
	ld [wWildSkyMapX], a
	ld a, l
	add 8 - 4
	ld l, a
	ld a, [wWildSkyMapY]
	add 2
	ld [wWildSkyMapY], a
	and 8 - 1
	jr nz, .pixel_loop
	ret

.FindKinds:
; The tile is in one region of 64x64 blocks. Find which one, and the closest ones around.
	ld a, [wWildGenX]
	ld d, a
	ld a, [wWildGenY]
	ld e, a
	ld a, [wWildMapWorldView]
	and a
	jr nz, .got_pair
	srl d
	srl d
	srl e
	srl e
.got_pair
	ld b, -1
	srl d
	jr nc, .got_column
	ld b, 1
.got_column
	ld c, -1
	srl e
	jr nc, .got_row
	ld c, 1
.got_row
	farcall WildGetSkyMapKind
	ld a, b
	ld [wWildSkyMapKind], a
	ld a, c
	ld [wWildSkyMapGaps], a
	ret

.IsGap:
; Return carry if there's only air at wWildSkyMapX, wWildSkyMapY because other islands are close.
; Preserves bc.
	ld a, [wWildSkyMapGaps]
	and a
	ret z
	ld e, a
	ld d, 0
	ld a, [wWildSkyMapX]
	add SKY_OFFSET_X
	call .IsNearBorder
	rl d
	ld a, [wWildSkyMapY]
	add SKY_OFFSET_Y
	call .IsNearBorder
	rl d
; d = 1: near a row, 2: near a column, 3: near both
	ld a, d
	and a
	ret z
	cp 3
	jr z, .corner
	xor %11 ; bit 0 for the column, 1 for the row
	and e
	ret z
	scf
	ret
.corner
	bit 2, e
	ret z ; no carry
	scf
	ret

.IsNearBorder:
	add SKY_MAP_GAP - 1
	and 4 * WILDS_AREA_SIZE - 1
	cp 2 * SKY_MAP_GAP - 1
	ret

.PrepareQuarter:
; Set the first block for .GetColor, and see if the pavilion or a shrine is near. Preserves de.
	ld a, d
	add a
	add a
	add a
	ld [wWildSkyMapX], a
	ld c, a
	ld a, e
	add a
	add a
	add a
	ld [wWildSkyMapY], a
	push de
; the page
	ld a, d
	and 32
	ld b, a
	ld a, e
	and 32
	add a
	or b
	swap a
	rrca
	assert WILDS_PAGE_X_F == 0 && WILDS_PAGE_Y_F == 1
	ld b, c
	ld e, a
	ld a, [wWildSkyMapY]
	ld c, a
	pop hl
	ld d, e
	push de ; the page is in d
	push hl
	farcall WildIsPavilionHere
	ld a, 0
	jr nz, .got_pavilion
	inc a
.got_pavilion
	ld [wWildSkyMapPavilion], a
	pop de
	pop bc
	push de
	ld e, b
	ld a, [wWildSkyMapX]
	ld b, a
	ld a, [wWildSkyMapY]
	ld c, a
	farcall WildFindSkyMapShrine
	ld hl, wWildSkyMapShrine
	sbc a
	ld [hli], a
	ld a, b
	ld [hli], a
	ld [hl], c
	pop de
	ret

.GetColor:
; Return the SKY_MAP_* of block wWildSkyMapX, wWildSkyMapY in a. Its elevation is at bc.
	ld a, [wWildSkyMapPavilion]
	and a
	jr z, .not_pavilion
	ld a, [wWildGenSeed + 1]
	and $f0
	ld d, a
	ld a, [wWildGenSeed + 3]
	and $f0
	ld e, a
	ld a, [wWildSkyMapX]
	add LOW(SKY_OFFSET_X - SKY_EMPTY_X)
	sub d
	cp SKY_EMPTY_SIZE
	jr nc, .not_pavilion
	ld a, [wWildSkyMapY]
	add LOW(SKY_OFFSET_Y - SKY_EMPTY_Y)
	sub e
	cp SKY_EMPTY_SIZE
	jr nc, .not_pavilion

; The thick clouds have about the same shape as what's below.
	ld a, [wWildSkyMapX]
	add LOW(SKY_OFFSET_X - SKY_PAVILION_X)
	sub d
	ld b, a
	ld a, [wWildSkyMapY]
	add LOW(SKY_OFFSET_Y - SKY_PAVILION_Y)
	sub e
	ld c, a
	farcall WildGetFogMask
	ld a, SKY_MAP_AIR
	ret z
	ld a, [wWildSkyMapOpen]
	and a
	ld a, SKY_MAP_CLOUDS
	ret z
	ld a, SKY_MAP_SAND ; it has the same color everywhere
	ret

.not_pavilion
	ld hl, wWildSkyMapShrine
	ld a, [hli]
	and a
	jr z, .not_shrine
	ld a, [wWildSkyMapX]
	sub [hl]
	ld d, a
	inc hl
	ld a, [wWildSkyMapY]
	sub [hl]
	ld e, a
	add 4
	cp WILDS_AREA_SIZE + 2 * 4
	jr nc, .not_shrine
	ld a, d
	add 4
	cp WILDS_AREA_SIZE + 2 * 4
	jr nc, .not_shrine
	ld a, d
	or e
	cp WILDS_AREA_SIZE
	jp nc, .air
	ld b, d
	ld c, e
	farcall WildGetSkyMapShrineColor
	ld a, c
	and a
	jr z, .air
	dec a
	ret z
	assert SKY_MAP_GRASS == 0
	ld a, SKY_MAP_LAKE
	ret

.not_shrine
	call .IsGap
	jr c, .air
	ld a, [bc]
	cp SKY_LAND_LEVEL
	jr c, .low
	cp SKY_INNER_LEVEL
	jr c, .sand
	ld d, a
	ld a, c
	add wWildSkyMapLakes - wWildSkyMapElevation
	ld c, a
	ld h, SKY_LAKE_LEVEL
	ld a, [wWildSkyMapKind]
	cp SKY_KIND_ICE
	jr nz, .got_lake_level
	ld h, SKY_ICE_LAKE_LEVEL
.got_lake_level
	ld a, [bc]
	cp h
	jr c, .ground
	ld a, d
	cp SKY_SHORE_LEVEL
	jr c, .sand
	ld a, SKY_MAP_LAKE
	ret

.ground
	ld a, [wWildSkyMapKind]
	assert SKY_KIND_NORMAL == 0 && SKY_MAP_GRASS == 0
	and a
	ret z
	ld a, [wWildMapWorldView]
	and a
	ld a, SKY_MAP_GRASS
	ret nz ; the islands are too small there
	ld a, d
	ld e, SKY_MAP_GRASS
	cp SKY_TERRACE_LEVEL
	jr c, .got_ground
	ld e, SKY_MAP_TERRACES
	cp SKY_TERRACE_LEVEL + SKY_TERRACE_HEIGHT
	jr c, .got_ground
	inc e
	cp SKY_TERRACE_LEVEL + 2 * SKY_TERRACE_HEIGHT
	jr c, .got_ground
	inc e
.got_ground
	ld a, e
	ret

.low
; like .AddIslets in WildMakeSky
	cp SKY_ISLET_LEVEL
	jr c, .air
	ld a, [wWildSkyMapX]
	srl a
	ld b, a
	ld a, [wWildSkyMapY]
	srl a
	xor $a7
	ld h, HIGH(WildSkyMapPermutation)
	ld l, a
	ld a, [wWildGenSeed + 1]
	xor l
	ld l, a
	ld a, [wWildGenSeed + 2]
	xor [hl]
	ld l, a
	ld a, [hl]
	xor b
	ld l, a
	ld a, [hl]
	cp 6
	jr nc, .air
.sand
	ld a, SKY_MAP_SAND
	ret
.air
	ld a, SKY_MAP_AIR
	ret

.Interpolate:
; Fill 4x4 bytes at hl from the edges in wWildMapEdges.
	push de
	ld b, 4
.interpolate_row
	push bc
	push hl
	ld hl, wWildMapEdges
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	inc l
	inc l
	ld a, [hli]
	sub e
	ld c, a
	ld a, [hl]
	sbc d
	ld b, a
	divide_change bc, 2
	pop hl
rept 4
	ld a, d
	ld [hli], a
	ld a, e
	add c
	ld e, a
	ld a, d
	adc b
	ld d, a
endr
	push hl
	ld hl, wWildMapEdges
	add_change
	add_change
	pop hl
	pop bc
	dec b
	jr nz, .interpolate_row
	pop de
	ret

; These return the noise at point d, e in hl, in 8.8 fixed point. See WildSkyNoiseLayers.
.GetElevation:
	map_salts 1, $5a, 2, $00
	call .GetSmallLayer
	push af
	map_salts 0, $00, 1, $00
	jr .AddLargeLayer

.GetLakes:
	map_salts 3, $a5, 0, $00
	call .GetSmallLayer
	push af
	map_salts 2, $3c, 3, $00
.AddLargeLayer:
	call .GetLargeLayer
	pop af
	add h
	ld h, a
	ret

.GetTheme:
	map_salts 3, $69, 1, $96
.GetLargeLayer:
; Its cells are 2x2 points, so the noise is the average of the corners that are the closest.
	ld hl, 0
	call .AddTwoPoints
	inc e
	call .AddTwoPoints
	dec e
	xor a
rept 2
	srl h
	rr l
	rra
endr
	ld h, l
	ld l, a
	ret

.AddTwoPoints:
	call .AddPoint
	inc d
	call .AddPoint
	dec d
	ret

.AddPoint:
	push hl
	ld a, d
	srl a
	and 32 - 1
	ld b, a
	ld a, e
	srl a
	and 32 - 1
	ld c, a
	call .GetNoise
	srl a
	add WILDS_NOISE_MARGIN
	pop hl
	add l
	ld l, a
	ret nc
	inc h
	ret

.GetSmallLayer:
	ld a, d
	and 64 - 1
	ld b, a
	ld a, e
	and 64 - 1
	ld c, a
	call .GetNoise
	srl a
	srl a
	add WILDS_NOISE_MARGIN
	ret

.GetNoise:
; Return the noise at grid point b, c in a, before it's divided.
	ld h, HIGH(WildSkyMapPermutation)
	ld a, [wWildGenSalt1]
	xor b
	ld l, a
	ld a, [hl]
	xor c
	ld l, a
	ld a, [wWildGenSalt2]
	xor [hl]
	ld l, a
	ld a, [hl]
	ret
