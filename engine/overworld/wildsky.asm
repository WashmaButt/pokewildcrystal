; TRIAL: islands above the clouds, a third layer of the generated world. The tiles of the islands
; are from Pokemon Orange (https://github.com/PiaCarrot/pokeorange).
;
; While wWildSky isn't 0, WildGenerateMap uses another seed and other noise, and WildMakeSky
; turns the corners with a high elevation into floating land, with lakes, beaches and grass.

DEF SKY_LAND_LEVEL  EQU 124 ; elevation of the land
DEF SKY_ISLET_LEVEL EQU 90  ; from here up there can be islets
DEF SKY_INNER_LEVEL EQU 131 ; from here up there can be grass
DEF SKY_SHORE_LEVEL EQU 133 ; from here up there can be water
DEF SKY_LAKE_LEVEL  EQU 136 ; of the noise for the lakes

DEF SKY_SEED EQU $5b ; the seed of the sky is that of the surface xor this

DEF SKY_FOREST EQU 76 ; from here up there are palm forests
DEF SKY_CLOUDY EQU 64 ; from here up there are many clouds
DEF SKY_MEADOW EQU 50 ; below, there are flowers
DEF SKY_FIELD  EQU 40 ; below, there's tall grass everywhere

DEF SKY_SAND    EQU $0f
DEF SKY_CLEAR   EQU $10
DEF SKY_CLOUDS  EQU $11 ; to $13
DEF SKY_BIG     EQU $15
DEF SKY_GRASS   EQU $20 ; + mask of the corners with grass
DEF SKY_GROUND  EQU SKY_GRASS + %1111
DEF SKY_WATER   EQU $30 ; + mask of the corners with water
DEF SKY_PALM    EQU $50
DEF SKY_BEACH_PALM EQU $51
DEF SKY_TREES   EQU $52
DEF SKY_FLOWERS EQU $53
DEF SKY_TALL_GRASS EQU $54
DEF SKY_ROSES   EQU $55
DEF SKY_TUFTS   EQU $56

DEF SKY_FALLS   EQU $57 ; pairs: mouth of the lake, channel, edge, fall, mist
DEF SKY_ROCK    EQU $61 ; then SKY_FEATHER

; for the hash of the sand of a beach, from these up
DEF SKY_FEATHER_HASH EQU 218
DEF SKY_ROCK_HASH    EQU 236

; Where the noise is, compared to the areas. With this, many lakes and the coasts to the south of
; them are in the same area, so there can be waterfalls.
DEF SKY_OFFSET_X EQU 8
DEF SKY_OFFSET_Y EQU 2

; There's nothing else in the 2x2 areas of the pavilion, because they have another tileset, nor
; in what's visible from them or of them.
DEF SKY_EMPTY_X    EQU LOW(SKY_PAVILION_AREA_X - MAP_CONNECTION_PADDING_WIDTH)
DEF SKY_EMPTY_Y    EQU LOW(SKY_PAVILION_AREA_Y - MAP_CONNECTION_PADDING_WIDTH)
DEF SKY_EMPTY_SIZE EQU 2 * (WILDS_AREA_SIZE + MAP_CONNECTION_PADDING_WIDTH) + 1 ; corners

; Columns of a row in wWildGenRows. First there's a byte for each corner.
	rsset 0
DEF SKY_CORNERS    rb WILDS_BUFFER_SIZE + 1 ; the elevation, then flags: land, water, grass
DEF SKY_LAKE_NOISE rb WILDS_BUFFER_SIZE + 1
DEF SKY_THEME      rb WILDS_BUFFER_SIZE + 1
; Then there's a bit for each corner. The last bit is for what's outside, and always set.
DEF SKY_ROW_SIZE EQU 3
	assert (WILDS_BUFFER_SIZE + 1) == SKY_ROW_SIZE * 8 - 1
DEF SKY_LAND       rb SKY_ROW_SIZE
DEF SKY_INNER      rb SKY_ROW_SIZE
DEF SKY_LAKE       rb SKY_ROW_SIZE
DEF SKY_ERODED     rb SKY_ROW_SIZE
DEF SKY_STRIDE EQU $80
	assert _RS <= SKY_STRIDE

	const_def
	const SKY_LAND_F
	const SKY_WATER_F
	const SKY_GRASS_F
; The high nybble is the block of a waterfall, from 1.

WildSkyPermutation:
	assert LOW(WildSkyPermutation) == 0
INCLUDE "engine/overworld/wildsky_permutation.asm"

WildSkySeed::
; Change the seed and place of the area that's about to be generated.
	ld a, [wWildSky]
	and a
	ret z
	ld hl, wWildGenSeed
	ld c, 4
.loop
	ld a, [hl]
	xor SKY_SEED
	ld [hli], a
	dec c
	jr nz, .loop
	ld a, [wWildGenX]
	sub SKY_OFFSET_X
	ld [wWildGenX], a
	ld a, [wWildGenY]
	sub SKY_OFFSET_Y
	ld [wWildGenY], a
	ret

MACRO sky_next_row
	ld a, l
	add SKY_STRIDE
	ld l, a
	jr nc, :+
	inc h
:
ENDM

MACRO sky_and
; for all corners: \1 = \1 and \2
	lb de, LOW(wWildGenRows) + \2, LOW(wWildGenRows) + \1
	call .And
ENDM

MACRO sky_erode
; SKY_ERODED = the corners where \1 is set, as well as for all 8 corners around
	ld a, LOW(wWildGenRows) + \1
	call .Erode
ENDM

WildMakeSky::
; Fill wOverworldMapBlocks from the noise in wWildGenRows. Return carry if the player is
; in the sky.
	ld a, BANK(wWildSky)
	ldh [rWBK], a
	ld a, [wWildSky]
	and a
	ld a, BANK(wWildGenRows)
	ldh [rWBK], a
	ret z

	call .MakeCoarse
	call .ClearSky
	call .FindCorners
	call .PlaceFalls
	ld hl, wWildGenRows + SKY_CORNERS
	ld de, wOverworldMapBlocks
	ld c, 0 ; row
.row
	ld b, 0 ; column
	push hl
.column
	push hl
	push de
	push bc
	call .GetBlock
	pop bc
	pop de
	pop hl
	ld [de], a
	inc de
	inc hl
	inc b
	ld a, b
	cp WILDS_BUFFER_SIZE
	jr nz, .column
	pop hl
	sky_next_row
	inc c
	ld a, c
	cp WILDS_BUFFER_SIZE
	jr nz, .row
	call .PlacePavilion
	scf
	ret

.MakeCoarse:
; Use the noise of one corner for 2x2 of them. Without this, most coasts would be stairs with small
; steps. The noise is at the same place for all areas, because their size is even.
	assert WILDS_AREA_SIZE % 2 == 0 && SKY_OFFSET_X % 2 == 0 && SKY_OFFSET_Y % 2 == 0
	assert SKY_LAKE_NOISE == SKY_CORNERS + WILDS_BUFFER_SIZE + 1
	ld hl, wWildGenRows + SKY_CORNERS
	ld c, (WILDS_BUFFER_SIZE + 1) / 2
.coarse_row
	push hl
	call .coarse_columns
	inc l ; the last column has no other
	call .coarse_columns
	pop hl
	ld d, h
	ld e, l
	sky_next_row
	push hl
	ld b, (WILDS_BUFFER_SIZE + 1) * 2
.coarse_copy
	ld a, [de]
	inc e
	ld [hli], a
	dec b
	jr nz, .coarse_copy
	pop hl
	sky_next_row
	dec c
	jr nz, .coarse_row
; the last row has no other either
	call .coarse_columns
	inc l
.coarse_columns
	ld b, (WILDS_BUFFER_SIZE + 1) / 2
.coarse_column
	ld a, [hli]
	ld [hli], a
	dec b
	jr nz, .coarse_column
	ret

.FindCorners:
; Set the flags in SKY_CORNERS.
	lb de, LOW(wWildGenRows) + SKY_CORNERS, LOW(wWildGenRows) + SKY_LAND
	ld b, SKY_LAND_LEVEL
	call .Compare
	call .AddIslets
	lb de, LOW(wWildGenRows) + SKY_CORNERS, LOW(wWildGenRows) + SKY_INNER
	ld b, SKY_INNER_LEVEL
	call .Compare
	lb de, LOW(wWildGenRows) + SKY_LAKE_NOISE, LOW(wWildGenRows) + SKY_LAKE
	ld b, SKY_LAKE_LEVEL
	call .Compare
	lb de, LOW(wWildGenRows) + SKY_CORNERS, LOW(wWildGenRows) + SKY_ERODED
	ld b, SKY_SHORE_LEVEL
	call .Compare
	sky_and SKY_LAKE, SKY_ERODED

; There's a beach along the edge of an island.
	sky_erode SKY_LAND
	sky_and SKY_INNER, SKY_ERODED
	sky_and SKY_LAKE, SKY_INNER
; Shrink the lakes and grow them again, so there are no small ones. From here on SKY_LAKE is
; set where there's no water.
	sky_erode SKY_LAKE
	ld a, $ff
	call .CopyEroded
	sky_erode SKY_LAKE
	xor a
	call .CopyEroded
; The lakes have a beach too.
	sky_erode SKY_LAKE
	sky_and SKY_INNER, SKY_ERODED

	ld hl, wWildGenRows
	ld c, WILDS_BUFFER_SIZE + 1
.flags_row
	push bc
	push hl
	ld d, h
	ld a, l
	add SKY_LAND
	ld e, a
	ld a, SKY_ROW_SIZE
.flags_byte
	push af
	push de
	push hl
	ld h, d
	ld l, e
	ld de, SKY_ROW_SIZE
	assert SKY_INNER == SKY_LAND + SKY_ROW_SIZE && SKY_LAKE == SKY_INNER + SKY_ROW_SIZE
	ld b, [hl]
	add hl, de
	ld c, [hl]
	add hl, de
	ld a, [hl]
	cpl
	ld d, a
	pop hl
	ld e, 8
.flags_corner
	xor a
	rlc c
	rla
	rlc d
	rla
	rlc b
	rla
	ld [hli], a
	dec e
	jr nz, .flags_corner
	pop de
	inc e
	pop af
	dec a
	jr nz, .flags_byte
	pop hl
	sky_next_row
	pop bc
	dec c
	jr nz, .flags_row
	ret

.Compare:
; Set the bits of the columns from e where the byte in the columns from d is at least b.
	ld h, HIGH(wWildGenRows)
	assert LOW(wWildGenRows) == 0
	ld l, d
	ld c, WILDS_BUFFER_SIZE + 1
.compare_row
	push bc
	push hl
	push de
	ld a, l
	and SKY_STRIDE
	or e
	ld e, a
	ld d, h
for n, SKY_ROW_SIZE
	if n < SKY_ROW_SIZE - 1
		rept 8
			ld a, [hli]
			cp b
			rl c
		endr
	else
		rept 7
			ld a, [hli]
			cp b
			rl c
		endr
		and a
		rl c
	endc
	ld a, c
	cpl
	ld [de], a
	inc e
endr
	pop de
	pop hl
	sky_next_row
	pop bc
	dec c
	jp nz, .compare_row
	ret

.And:
	ld h, HIGH(wWildGenRows)
	ld l, e
	ld e, d
	ld d, h
	ld c, WILDS_BUFFER_SIZE + 1
.and_row
rept SKY_ROW_SIZE
	ld a, [de]
	and [hl]
	ld [hli], a
	inc e
endr
	ld a, e
	add SKY_STRIDE - SKY_ROW_SIZE
	ld e, a
	ld a, l
	add SKY_STRIDE - SKY_ROW_SIZE
	ld l, a
	jr nc, .and_no_carry
	inc h
	inc d
.and_no_carry
	dec c
	jr nz, .and_row
	ret

.CopyEroded:
; SKY_LAKE = SKY_ERODED xor a
	ld b, a
	ld hl, wWildGenRows + SKY_ERODED
	ld de, wWildGenRows + SKY_LAKE
	ld c, WILDS_BUFFER_SIZE + 1
.copy_row
for n, SKY_ROW_SIZE
	ld a, [hli]
	xor b
	if n == SKY_ROW_SIZE - 1
		or 1
	endc
	ld [de], a
	inc e
endr
	ld a, e
	add SKY_STRIDE - SKY_ROW_SIZE
	ld e, a
	ld a, l
	add SKY_STRIDE - SKY_ROW_SIZE
	ld l, a
	jr nc, .copy_no_carry
	inc h
	inc d
.copy_no_carry
	dec c
	jr nz, .copy_row
	ret

.Erode:
; First each row by itself: keep a bit if the ones to its left and right are set as well.
	ld h, HIGH(wWildGenRows)
	ld l, a
	ld a, WILDS_BUFFER_SIZE + 1
.erode_row
	push af
	push hl
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	ld d, [hl]
	ld a, l
	and SKY_STRIDE
	or SKY_ERODED + 2
	ld l, a
	scf
	ld a, d
	rla
	ld [hld], a
	ld a, c
	rla
	ld [hld], a
	ld a, b
	rla
	and b
	ld [hli], a
	ld a, [hl]
	and c
	ld [hli], a
	ld a, [hl]
	and d
	ld [hl], a
	scf
	rr b
	rr c
	rr d
	ld a, [hl]
	and d
	or 1
	ld [hld], a
	ld a, [hl]
	and c
	ld [hld], a
	ld a, [hl]
	and b
	ld [hl], a
	pop hl
	sky_next_row
	pop af
	dec a
	jr nz, .erode_row

; Then likewise with the rows above and below.
	ld hl, wWildGenRows + SKY_ERODED
	ld b, SKY_ROW_SIZE
.erode_columns
	push hl
	ld c, WILDS_BUFFER_SIZE
	ld e, $ff
.erode_down
	ld d, [hl]
	push hl
	sky_next_row
	ld a, [hl]
	pop hl
	and d
	ld d, a
	and e
	ld [hl], a
	ld e, d
	sky_next_row
	dec c
	jr nz, .erode_down
	ld a, [hl]
	and e
	ld [hl], a
	pop hl
	inc l
	dec b
	jr nz, .erode_columns
	ret

.AddIslets:
; Low land has some islets of 2x2 corners.
	ld hl, wWildGenRows + SKY_CORNERS
	ld c, 0
.islet_row
	push hl
	ld b, 0
.islet_column
	ld a, [hli]
	cp SKY_ISLET_LEVEL
	jr c, .no_islet
	cp SKY_LAND_LEVEL
	jr nc, .no_islet
	push hl
	call .Hash2x2
	pop hl
	cp 6
	jr nc, .no_islet
	push hl
	ld a, b
	and %111
	ld e, a
	ld a, 1
	inc e
.islet_bit
	rrca
	dec e
	jr nz, .islet_bit
	ld e, a
	ld a, b
	srl a
	srl a
	srl a
	add SKY_LAND
	ld d, a
	dec l
	ld a, l
	and SKY_STRIDE
	or d
	ld l, a
	ld a, [hl]
	or e
	ld [hl], a
	pop hl
.no_islet
	inc b
	ld a, b
	cp WILDS_BUFFER_SIZE + 1
	jr nz, .islet_column
	pop hl
	sky_next_row
	inc c
	ld a, c
	cp WILDS_BUFFER_SIZE + 1
	jr nz, .islet_row
	ret

.NextMask:
; Return the next flag of the corners in e, d, c and b.
	xor a
	rr b
	rla
	rr c
	rla
	rr d
	rla
	rr e
	rla
	ret

.GetPlace:
; Return the column and row that .GetBlock works on in bc, and the theme in d.
	ld hl, sp + 4
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	inc hl
	inc hl
	ld a, [hli]
	ld h, [hl]
	add SKY_THEME ; no carry
	ld l, a
	ld d, [hl]
	ret

.GetBlock:
; Return the block whose first corner is at hl. On the stack: column and row, place in
; wOverworldMapBlocks, hl.
	ld a, [hl]
	and $f0
	jr z, .no_fall_block
	swap a
	add SKY_FALLS - 1
	ret
.no_fall_block
	ld a, [hli]
	ld e, a
	ld a, [hld]
	ld d, a
	sky_next_row
	ld a, [hli]
	ld c, a
	ld b, [hl]
	call .NextMask
	and a
	jr z, .air
	cp %1111
	ret nz
	call .NextMask
	and a
	jr z, .dry
	add SKY_WATER
	ret
.dry
	call .NextMask
	and a
	jr z, .beach
	cp %1111
	jr z, .grass
	add SKY_GRASS
	ret

.beach
	call .GetPlace
	ld e, 40
	ld a, d
	cp SKY_FOREST
	jr c, .got_beach
	ld e, 110
.got_beach
	call .Hash
	cp e
	jr c, .beach_palm
	cp SKY_FEATHER_HASH
	jr c, .sand
	cp SKY_ROCK_HASH
	ld a, SKY_FEATHER
	ret c
	ld a, SKY_ROCK
	ret
.beach_palm
	ld a, SKY_BEACH_PALM
	ret
.sand
	ld a, SKY_SAND
	ret

.grass
	call .GetPlace
	ld a, d
	ld de, .Forest
	cp SKY_FOREST
	jr nc, .Find
	cp SKY_MEADOW
	jr nc, .plain
	ld de, .Meadow
	cp SKY_FIELD
	jr nc, .Find
	call .Hash
	cp 230
	jr nc, .Find
	ld a, SKY_TALL_GRASS
	ret
.plain
	ld de, .Plain
	call .Hash2x2
	cp 60
	jr nc, .Find
	call .Hash
	cp 200
	jr nc, .Find
	ld a, SKY_TALL_GRASS
	ret

.air
	call .GetPlace
	ld a, d
	ld de, .FewClouds
	cp SKY_CLOUDY
	jr c, .Find
	ld de, .Clouds
.Find:
; Find the block in the table at de by the hash.
	call .Hash
	ld h, d
	ld l, e
	ld b, a
.find_loop
	ld a, [hli]
	cp b
	ld a, [hli]
	jr c, .find_loop
	ret

; highest hash, block
.Forest:
	db 95, SKY_PALM
	db 125, SKY_TREES
	db 150, SKY_TUFTS
	db 165, SKY_FLOWERS
	db 255, SKY_GROUND
.Meadow:
	db 60, SKY_FLOWERS
	db 85, SKY_ROSES
	db 110, SKY_TUFTS
	db 118, SKY_PALM
	db 255, SKY_GROUND
.Plain:
	db 14, SKY_PALM
	db 26, SKY_TREES
	db 55, SKY_FLOWERS
	db 65, SKY_ROSES
	db 100, SKY_TUFTS
	db 255, SKY_GROUND
.FewClouds:
	db 14, SKY_CLOUDS
	db 30, SKY_CLOUDS + 1
	db 75, SKY_CLOUDS + 2
	db 90, SKY_BIG
	db 255, SKY_CLEAR
.Clouds:
	db 70, SKY_CLOUDS
	db 120, SKY_CLOUDS + 1
	db 140, SKY_CLOUDS + 2
	db 190, SKY_BIG
	db 255, SKY_CLEAR

.ClearSky:
; Remove the land around the pavilion.
	call .GetPavilionOffset
	ld hl, wWildGenRows
	ld c, 0
.clear_row
	ld a, [wWildGenY]
	add c
	add LOW(SKY_OFFSET_Y - SKY_EMPTY_Y)
	sub e
	cp SKY_EMPTY_SIZE
	jr nc, .next_clear_row
	push hl
	ld b, 0
.clear_column
	ld a, [wWildGenX]
	add b
	add LOW(SKY_OFFSET_X - SKY_EMPTY_X)
	sub d
	cp SKY_EMPTY_SIZE
	jr nc, .next_clear_column
	push hl
	ld [hl], 0
	ld a, l
	add SKY_LAKE_NOISE - SKY_CORNERS
	ld l, a
	ld [hl], 0
	add SKY_THEME - SKY_LAKE_NOISE
	ld l, a
	ld [hl], SKY_CLOUDY + 6
	pop hl
.next_clear_column
	inc l
	inc b
	ld a, b
	cp WILDS_BUFFER_SIZE + 1
	jr nz, .clear_column
	pop hl
.next_clear_row
	sky_next_row
	inc c
	ld a, c
	cp WILDS_BUFFER_SIZE + 1
	jr nz, .clear_row
	ret

.GetPavilionOffset:
	ld a, [wWildGenSeed + 1]
	and $f0
	ld d, a
	ld a, [wWildGenSeed + 3]
	and $f0
	ld e, a
	ret

.PlacePavilion:
; wWildGenX and wWildGenY aren't needed afterwards.
	call .GetPavilionOffset
	ld hl, wWildGenX
	ld a, [hl]
	sub d
	ld [hl], a
	ld hl, wWildGenY
	ld a, [hl]
	sub e
	ld [hl], a
	ld de, wOverworldMapBlocks
	ld c, 0
.pavilion_row
	ld a, [wWildGenY]
	add c
	add LOW(SKY_OFFSET_Y - SKY_PAVILION_Y)
	ld hl, SkyPavilionBlocks
	cp SKY_PAVILION_HEIGHT
	jr c, .got_pavilion_row
	ld a, e
	add WILDS_BUFFER_SIZE
	ld e, a
	jr nc, .next_pavilion_row
	inc d
	jr .next_pavilion_row
.got_pavilion_row
	push bc
	ld bc, SKY_PAVILION_WIDTH
	call AddNTimes
	pop bc
	ld b, 0
.pavilion_column
	ld a, [wWildGenX]
	add b
	add LOW(SKY_OFFSET_X - SKY_PAVILION_X)
	cp SKY_PAVILION_WIDTH
	jr nc, .next_pavilion_column
	push hl
	add l
	ld l, a
	jr nc, .pavilion_no_carry
	inc h
.pavilion_no_carry
	ld a, BANK(SkyPavilionBlocks)
	call GetFarByte
	pop hl
	and a
	jr z, .next_pavilion_column
	ld [de], a
.next_pavilion_column
	inc de
	inc b
	ld a, b
	cp WILDS_BUFFER_SIZE
	jr nz, .pavilion_column
.next_pavilion_row
	inc c
	ld a, c
	cp WILDS_BUFFER_SIZE
	jr nz, .pavilion_row
	ret

.PlaceFalls:
; Lakes flow off the island in the south, where the coast isn't far. This changes the corners so
; that both the shore and the coast are straight there, and adds the blocks.
	ld c, WILDS_BUFFER_SIZE - 2 ; row
.falls_row
	ld b, WILDS_BUFFER_SIZE - 3 ; column
.falls_column
	call .FindFall
	jr nc, .next_fall
; Only one for each piece of shore: this goes from right to left.
	push de
	dec b
	call .FindFall
	inc b
	pop de
	call nc, .DrawFall
.next_fall
	dec b
	jr nz, .falls_column
	dec c
	bit 7, c
	jr z, .falls_row
	ret

.FindFall:
; Can the lake flow down from corners b to b + 2 of row c? Return carry if so, and the first row
; that isn't all land in d.
	ld a, c
	call .GetThree
	bit SKY_WATER_F, a
	jp z, .no_fall
	ld a, c
	inc a
	call .GetThree
	bit SKY_WATER_F, a
	jp nz, .no_fall
; All of it has to be in the same part of the buffer: visible from this area only, or from both
; this one and the next one.
	ld a, b
	dec a
	bit 7, a
	jp nz, .no_fall
	call .GetLimit
	sub b
	jp c, .no_fall
	cp 2
	jp c, .no_fall
	ld d, c
	inc d
.find_coast
	inc d
	ld a, c
	call .GetLimit
	sub 2
	cp d
	jp c, .no_fall
	ld a, d
	call .GetThree
	bit SKY_WATER_F, e
	jp nz, .no_fall
	bit SKY_LAND_F, a
	jr nz, .find_coast

; Not if this would remove too much land, or if there's another lake.
	ld a, d
	call .GetCorner
	ld e, 0
rept 3
	rept 3
		ld a, [hli]
		and 1 << SKY_LAND_F
		add e
		ld e, a
	endr
	ld a, l
	add SKY_STRIDE - 3
	ld l, a
	ld a, h
	adc 0
	ld h, a
endr
	ld a, e
	cp 6
	jp nc, .no_fall
	ld a, d
	dec a
	call .GetCorner
	dec l
	ld e, 0
rept 5
	rept 5
		ld a, [hli]
		or e
		ld e, a
	endr
	ld a, l
	add SKY_STRIDE - 5
	ld l, a
	ld a, h
	adc 0
	ld h, a
endr
	bit SKY_WATER_F, e
	jr nz, .no_fall
; Not next to another one either.
	ld a, c
.find_other_fall
	push af
	call .GetCorner
	dec l
	ld a, e
rept 5
	or [hl]
	inc l
endr
	ld e, a
	pop af
	inc a
	cp d
	jr nz, .find_other_fall
	ld a, e
	and $f0
	jr nz, .no_fall
	scf
	ret
.no_fall
	and a
	ret

.GetLimit:
; Return the last row or column of the part of the buffer that a is in.
	cp MAP_CONNECTION_PADDING_WIDTH * 2
	jr nc, .not_first_part
	ld a, MAP_CONNECTION_PADDING_WIDTH * 2 - 1
	ret
.not_first_part
	cp WILDS_AREA_SIZE
	ld a, WILDS_AREA_SIZE - 1
	ret c
	ld a, WILDS_BUFFER_SIZE - 1
	ret

.GetCorner:
; hl = the corner at column b, row a
	ld h, a
	xor a
	srl h
	rra
	or b
	ld l, a
	ld a, h
	add HIGH(wWildGenRows)
	ld h, a
	ret

.GetThree:
; Return the flags that all corners b to b + 2 of row a have in a, and those that any has in e.
	call .GetCorner
	ld a, [hli]
	or [hl]
	inc l
	or [hl]
	ld e, a
	ld a, [hld]
	and [hl]
	dec l
	and [hl]
	ret

.DrawFall:
	push bc
	ld a, c
	inc a
	call .GetCorner
rept 3
	res SKY_WATER_F, [hl]
	inc l
endr
; the coast
	ld a, d
	call .GetCorner
	ld e, 3
.clear_land
rept 3
	res SKY_LAND_F, [hl]
	inc l
endr
	dec l
	dec l
	dec l
	sky_next_row
	dec e
	jr nz, .clear_land
	ld a, d
	dec a
	call .GetCorner
	dec l
	ld e, 5
.clear_grass
rept 5
	res SKY_GRASS_F, [hl]
	inc l
endr
	ld a, l
	sub 5
	ld l, a
	sky_next_row
	dec e
	jr nz, .clear_grass

; the way from the lake to the coast
	ld a, d
	sub c
	ld e, a ; rows
	ld a, c
	call .GetCorner
	ld c, 1 << 4 ; mouth
.draw_channel
	call .DrawPair
	ld c, 3 << 4 ; channel
	dec e
	ld a, e
	dec a
	jr nz, .draw_channel
	ld c, 5 << 4 ; edge
	call .DrawPair
	ld c, 7 << 4 ; fall
	call .DrawPair
	ld c, 9 << 4 ; mist
	call .DrawPair
	pop bc
	ret

.DrawPair:
	ld a, [hl]
	and ~(1 << SKY_GRASS_F) & $f
	or c
	ld [hli], a
	ld a, [hl]
	and ~(1 << SKY_GRASS_F) & $f
	or c
	add 1 << 4
	ld [hli], a
	res SKY_GRASS_F, [hl]
	dec l
	dec l
	sky_next_row
	ret

.HashPlace:
; Return a hash of column b, row a.
	push bc
	jr .got_place

.Hash2x2:
; Return a hash of the 2x2 blocks around column b, row c.
	push bc
	ld a, [wWildGenX]
	add b
	srl a
	ld b, a
	ld a, [wWildGenY]
	add c
	srl a
	xor $a7
	jr .got_place

.Hash:
	push bc
	ld a, [wWildGenX]
	add b
	ld b, a
	ld a, [wWildGenY]
	add c
.got_place
	ld h, HIGH(WildSkyPermutation)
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
	pop bc
	ret

WildIsNearPavilion::
; Return carry if the player is in one of the areas of the pavilion above the clouds.
	ld a, [wWildSky]
	and a
	ret z
	call WildGetPavilionOffset
	ld a, [wWildOriginX]
	sub SKY_PAVILION_AREA_X
	sub d
	cp 2 * WILDS_AREA_SIZE
	ret nc
	ld a, [wWildOriginY]
	sub SKY_PAVILION_AREA_Y
	sub e
	cp 2 * WILDS_AREA_SIZE
	ret

WildIsMewArea::
; Return z if the player is in the area above the clouds where Mew is.
	call WildGetPavilionOffset
	ld a, [wWildOriginX]
	sub d
	cp SKY_MEW_AREA_X
	ret nz
	ld a, [wWildOriginY]
	sub e
	cp SKY_MEW_AREA_Y
	ret

WildGetPavilionOffset:
; Return how far the pavilion is from SKY_PAVILION_X, SKY_PAVILION_Y in d, e.
	ld a, [wWildSeed + 1]
	xor SKY_SEED
	and $f0
	ld d, a
	ld a, [wWildSeed + 3]
	xor SKY_SEED
	and $f0
	ld e, a
	ret

WildGetPavilionOnMap::
; If the player has a map of it, return carry and the place of the pavilion's middle in e, d.
	ld a, [wWildShrineFlags]
	and 1 << WILD_SKY_MAP_F
	ret z
	call WildGetPavilionOffset
	ld a, e
	add SKY_PAVILION_Y + SKY_PAVILION_HEIGHT / 2
	ld e, d
	ld d, a
	ld a, e
	add LOW(SKY_PAVILION_X + SKY_PAVILION_WIDTH / 2)
	ld e, a
	scf
	ret

WildSkyInput::
; SELECT while flying over the shadow of a cloud goes up, and A or B above the clouds goes back
; down. So does surfing off the edge of an island. Return carry if so.
	call CheckWilds
	ret nc
	ld a, [wWildDungeonFloor]
	and a
	jr nz, .no
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr nz, .not_flying
	ld a, [wWildSky]
	and a
	ldh a, [hJoyPressed]
	jr nz, .in_sky
	and PAD_SELECT
	ret z
	farcall WildIsInCloudShadow
	ld hl, WildSkyUpScript
	jr c, .script
	ld hl, WildSkyNoShadowScript
	jr .script
.in_sky
	and PAD_A | PAD_B
	ret z
	ld a, [wPlayerTileCollision]
	cp COLL_WALL
	jr nz, .no
	ld hl, WildSkyDownScript
.script
	ld a, BANK(WildSkyUpScript)
	call CallScript
	scf
	ret
.no
	and a
	ret

.not_flying
	ld b, a
	ld a, [wWildSky]
	and a
	ret z
	ld a, b
	cp PLAYER_SURF
	jr z, .surfing
	farcall WildTryFeather
	ret
.surfing
	ldh a, [hJoyDown]
	and PAD_DOWN
	ret z
	ld a, [wYCoord]
	rrca
	jr c, .no
	and $7f
	ld hl, wOverworldMapBlocks + MAP_CONNECTION_PADDING_WIDTH * WILDS_BUFFER_SIZE + MAP_CONNECTION_PADDING_WIDTH
	ld bc, WILDS_BUFFER_SIZE
	call AddNTimes
	ld a, [wXCoord]
	srl a
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [wMapTileset]
	cp TILESET_WILDS_SKY
	jr nz, .no
	ld a, [hl]
	sub SKY_FALLS + 4
	cp 2
	jr nc, .no
	ld hl, WildSkyFallScript
	jr .script

WildSkyNoShadowScript:
	opentext
	writetext .Text
	waitbutton
	closetext
	end
.Text:
	text "There's no way up"
	line "from here…"

	para "Look for the"
	line "shadow of a cloud"
	cont "on the ground!"
	done

WildSkyFallScript:
	opentext
	writetext .Text
	pause 20
	closetext
	playsound SFX_KINESIS
	callasm .Slide
	callasm .Fall
	newloadmap MAPSETUP_LINKRETURN
	playsound SFX_WATER_GUN
	end
.Text:
	text "The current is too"
	line "strong!"
	done

.Slide:
; Down the waterfall, faster and faster
	ld c, 0
.slide_loop
	push bc
	ld hl, wPlayerStruct + OBJECT_SPRITE_Y_OFFSET
	ld a, c
	srl a
	srl a
	srl a
	inc a
	add [hl]
	ld [hl], a
	call UpdateSprites
	call DelayFrame
	pop bc
	inc c
	ld a, c
	cp 28
	jr nz, .slide_loop
	ret

.Fall:
	farcall FadeOutToWhite
	xor a
	ld [wPlayerStruct + OBJECT_SPRITE_Y_OFFSET], a
	ld [wWildSky], a

; Look for water, first in this area, and then in the ones around it.
	ld a, [wWildOriginX]
	ld d, a
	ld a, [wWildOriginY]
	ld e, a
	push de
	ld hl, .Areas
	ld b, (.AreasEnd - .Areas) / 2
.area
	pop de
	push de
	ld a, [hli]
	ld [wWildHarvestItem], a ; to find what's closest to the player
	add d
	ld d, a
	ld a, [hli]
	ld [wWildHarvestOtherItem], a
	add e
	ld e, a
	push hl
	push bc
	call .TryArea
	pop bc
	pop hl
	jr c, .found
	dec b
	jr nz, .area
; There's only land.
	pop de
	ld a, d
	ld [wWildOriginX], a
	ld a, e
	ld [wWildOriginY], a
	xor a
	ld [wWildHarvestItem], a
	ld [wWildHarvestOtherItem], a
	assert PLAYER_NORMAL == 0
	ld [wPlayerState], a
	farcall WildGenerateMap
	ld a, COLL_FLOOR
	call .FindNearest
	ld a, COLL_FLOOR
	jr .land

.found
	pop hl
	ld a, COLL_WATER
.land
	push af
	farcall WildMovePlayerToBlock
	pop af
	ld [wPlayerTileCollision], a
	ret

.Areas:
	db 0, 0
	db 0, WILDS_AREA_SIZE
	db WILDS_AREA_SIZE, 0
	db -WILDS_AREA_SIZE, 0
	db 0, -WILDS_AREA_SIZE
	db WILDS_AREA_SIZE, WILDS_AREA_SIZE
	db -WILDS_AREA_SIZE, WILDS_AREA_SIZE
	db WILDS_AREA_SIZE, -WILDS_AREA_SIZE
	db -WILDS_AREA_SIZE, -WILDS_AREA_SIZE
.AreasEnd

.TryArea:
; Return carry if there's water in area d, e, and where in d, e.
	ld hl, wWildOriginX
	ld a, [hli]
	cp d
	jr nz, .other_area
	ld a, [hl]
	cp e
	jr z, .got_area
.other_area
; The area of the camp is another map.
	ld a, [wMapNumber]
	cp MAP_WILDS_CAMP
	ret z
	ld a, d
	or e
	ret z
.got_area
	ld a, e
	ld [hld], a
	ld [hl], d
	farcall WildGenerateMap
	ld a, COLL_WATER
	; fallthrough

.FindNearest:
; Return the block in d, e that has collision a in its lower left cell and is closest to the
; player. Return carry if there is one.
	ld [wWildHarvestTool], a
	ld a, [wXCoord]
	srl a
	ld hl, wWildHarvestItem
	sub [hl]
	ld [wWildGenX], a
	ld a, [wYCoord]
	srl a
	ld hl, wWildHarvestOtherItem
	sub [hl]
	ld [wWildGenY], a
	lb de, 8, 8
	ld a, $ff
	ld [wWildHarvestQuantity], a ; distance
	ld hl, wOverworldMapBlocks + MAP_CONNECTION_PADDING_WIDTH * WILDS_BUFFER_SIZE + MAP_CONNECTION_PADDING_WIDTH
	ld c, 0
.nearest_row
	ld b, 0
.nearest_column
	push hl
	ld a, [hl]
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	push de
	ld de, TilesetWildsColl + 2
	add hl, de
	pop de
	ld a, BANK(TilesetWildsColl)
	call GetFarByte
	ld hl, wWildHarvestTool
	cp [hl]
	jr nz, .next_nearest
	ld a, [wWildGenX]
	sub b
	call .Abs
	ld h, a
	ld a, [wWildGenY]
	sub c
	call .Abs
	add h
	ld hl, wWildHarvestQuantity
	cp [hl]
	jr nc, .next_nearest
	ld [hl], a
	ld d, b
	ld e, c
.next_nearest
	pop hl
	inc hl
	inc b
	ld a, b
	cp WILDS_AREA_SIZE
	jr nz, .nearest_column
	push bc
	ld bc, WILDS_BUFFER_SIZE - WILDS_AREA_SIZE
	add hl, bc
	pop bc
	inc c
	ld a, c
	cp WILDS_AREA_SIZE
	jr nz, .nearest_row
	ld a, [wWildHarvestQuantity]
	cp $ff
	ret

.Abs:
	bit 7, a
	ret z
	cpl
	inc a
	ret

WildSkyUpScript:
	opentext
	writetext .Text
	yesorno
	closetext
	iffalse .end
	playsound SFX_FLY
	callasm .Up
	newloadmap MAPSETUP_LINKRETURN
.end
	end
.Up:
	farcall FadeOutToWhite
	ld a, TRUE
	ld [wWildSky], a
	farcall WildLeavePlace
	ret
.Text:
	text "There's an opening"
	line "in the clouds!"

	para "Fly up through it?"
	done

WildSkyDownScript:
	opentext
	writetext .Text
	yesorno
	closetext
	iffalse .end
	playsound SFX_FLY
	callasm .Down
	newloadmap MAPSETUP_LINKRETURN
.end
	end
.Down:
	farcall FadeOutToWhite
	xor a
	ld [wWildSky], a
	farcall WildLeavePlace
	ret
.Text:
	text "Dive back through"
	line "the clouds?"
	done

WildSkyChooseMon::
; Replace [wTempWildMonSpecies] in the sky.
	ld a, [wWildSky]
	and a
	ret z
	call Random
	and %111
	ld c, a
	ld b, 0
	ld hl, .Mons
	ld a, [wWildMonNewMovement]
	cp SPRITEMOVEDATA_SWIMMING_WILD_MON
	jr nz, .got_mons
	ld hl, .WaterMons
.got_mons
	add hl, bc
	ld a, [hl]
	ld [wTempWildMonSpecies], a
	ret
.Mons:
	db HOPPIP, SKIPLOOM, JUMPLUFF, NATU
	db TOGETIC, DRATINI, CLEFAIRY, PIDGEOTTO
.WaterMons:
	db GOLDEEN, SEAKING, MARILL, AZUMARILL
	db DRATINI, DRAGONAIR, CORSOLA, MANTINE
