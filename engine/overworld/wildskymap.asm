; The world map above the clouds (see engine/overworld/wildmap.asm).
;
; WildMakeSky uses the same noise for 2x2 blocks, so that's one pixel of the world view and 2x2 of
; the near one. This works out the same noise, but tells the lakes and beaches by it alone.

; colors of the pixels
	const_def
	const SKY_MAP_GRASS  ; 0
	const SKY_MAP_SAND   ; 1
	const SKY_MAP_LAKE   ; 2
	const SKY_MAP_AIR    ; 3
	const SKY_MAP_CLOUDS ; 4: the thick ones around the pavilion

; palettes (see WildSkyMapPals)
DEF SKY_MAP_PLAIN   EQU 0
DEF SKY_MAP_FOREST  EQU 1
DEF SKY_MAP_MEADOW  EQU 3
DEF SKY_MAP_ONLY_AIR EQU 5 ; the color of lakes is white
DEF SKY_MAP_FIELD   EQU 6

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
; Draw area or quarter wWildGenX, wWildGenY to wWildMapTile, and return its palette in c.
; b = wWildShrineFlags
	ld a, b
	and 1 << WILD_SKY_OPEN_F
	ld [wWildSkyMapOpen], a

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
	jr .got_cells

.world
	sla d
	dec d
	sla e
	push de
	ld hl, wWildSkyMapCells
	call .DrawQuarter
	inc d
	ld hl, wWildSkyMapCells + 4
	call .DrawQuarter
	inc e
	ld hl, wWildSkyMapCells + 4 * 8 + 4
	call .DrawQuarter
	dec d
	ld hl, wWildSkyMapCells + 4 * 8
	call .DrawQuarter
.got_cells


; Make the tile, and see in b if there's any land.
	ld hl, wWildSkyMapCells
	ld de, wWildMapTile
	ld b, FALSE
.tile_row
	push de
	ld c, 8
.tile_column
	ld a, [hli]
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
	ld c, SKY_MAP_FOREST
	cp SKY_FOREST
	ret nc
	ld c, SKY_MAP_PLAIN
	cp SKY_MEADOW
	ret nc
	ld c, SKY_MAP_MEADOW
	cp SKY_FIELD
	ret nc
	ld c, SKY_MAP_FIELD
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

.DrawQuarter:
; Save the colors of 4x4 pixels to hl and the rows below, for the 8x8 blocks from point d, e.
	push hl
	sky_map_field .GetElevation, wWildSkyMapElevation
	sky_map_field .GetLakes, wWildSkyMapLakes
	pop hl
	ld a, d
	add a
	add a
	add a
	ld [wWildSkyMapX], a
	ld a, e
	add a
	add a
	add a
	ld [wWildSkyMapY], a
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

.GetColor:
; Return the SKY_MAP_* of block wWildSkyMapX, wWildSkyMapY in a. Its elevation is at bc.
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
	ld a, [bc]
	cp SKY_LAND_LEVEL
	jr c, .low
	cp SKY_INNER_LEVEL
	jr c, .sand
	ld d, a
	ld a, c
	add wWildSkyMapLakes - wWildSkyMapElevation
	ld c, a
	ld a, [bc]
	cp SKY_LAKE_LEVEL
	ld a, SKY_MAP_GRASS
	ret c
	ld a, d
	cp SKY_SHORE_LEVEL
	jr c, .sand
	ld a, SKY_MAP_LAKE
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
	and 16 - 1
	ld b, a
	ld a, e
	srl a
	and 16 - 1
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
	and 32 - 1
	ld b, a
	ld a, e
	and 32 - 1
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
