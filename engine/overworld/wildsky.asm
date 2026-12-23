; TRIAL: islands above the clouds, a third layer of the generated world. The tiles of the islands
; and their shrine are from Pokemon Orange (https://github.com/PiaCarrot/pokeorange).
;
; While wWildSky isn't 0, WildGenerateMap uses another seed and other noise, and WildMakeSky
; turns the corners with a high elevation into floating land, with lakes, beaches and grass.

DEF SKY_LAND_LEVEL  EQU 124 ; elevation of the land
DEF SKY_ISLET_LEVEL EQU 90  ; from here up there can be islets
DEF SKY_INNER_LEVEL EQU 131 ; from here up there can be grass
DEF SKY_SHORE_LEVEL EQU 133 ; from here up there can be water
DEF SKY_LAKE_LEVEL  EQU 136 ; of the noise for the lakes

DEF SKY_FOREST EQU 76 ; from here up there are palm forests
DEF SKY_CLOUDY EQU 64 ; from here up there are many clouds
DEF SKY_MEADOW EQU 50 ; below, there are flowers
DEF SKY_FIELD  EQU 40 ; below, there's tall grass everywhere

DEF SKY_SAND    EQU $0f
DEF SKY_CLEAR   EQU $10
DEF SKY_CLOUDS  EQU $11 ; to $13
DEF SKY_BIG     EQU $15
DEF SKY_ROCK    EQU $16 ; southern edge of the land
DEF SKY_HANG    EQU $17 ; below SKY_ROCK
DEF SKY_GRASS   EQU $20 ; + mask of the corners with grass
DEF SKY_GROUND  EQU SKY_GRASS + %1111
DEF SKY_WATER   EQU $30 ; + mask of the corners with water
DEF SKY_SHRINE  EQU $40 ; 4x4 blocks
DEF SKY_PALM    EQU $50
DEF SKY_BEACH_PALM EQU $51
DEF SKY_TREES   EQU $52
DEF SKY_FLOWERS EQU $53
DEF SKY_TALL_GRASS EQU $54
DEF SKY_ROSES   EQU $55
DEF SKY_TUFTS   EQU $56

DEF SKY_MOUTH   EQU $57 ; where the water leaves a lake
DEF SKY_CHANNEL EQU $58
DEF SKY_FALL_TOP EQU $59 ; replaces SKY_ROCK
DEF SKY_FALL    EQU $5a ; replaces SKY_HANG
DEF SKY_MIST    EQU $5b

DEF SKY_SHRINE_SIZE EQU 4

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

WildSkyPermutation:
	assert LOW(WildSkyPermutation) == 0
INCLUDE "engine/overworld/wildsky_permutation.asm"

WildSkySeed::
; Change the seed of the area that's about to be generated.
	ld a, [wWildSky]
	and a
	ret z
	ld hl, wWildGenSeed
	ld c, 4
.loop
	ld a, [hl]
	xor $5b
	ld [hli], a
	dec c
	jr nz, .loop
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

	call .FindCorners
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
	call .PlaceShrine
	call .PlaceFalls
	scf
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
	ld a, SKY_BEACH_PALM
	ret c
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
; The rock of an island hangs into the block below.
	ld hl, sp + 2
	ld a, [hli] ; row
	and a
	jr z, .no_rock
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, -WILDS_BUFFER_SIZE
	add hl, de
	ld a, [hl]
	cp %0011
	jr nz, .no_rock
	ld [hl], SKY_ROCK
	ld a, SKY_HANG
	ret
.no_rock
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

.PlaceShrine:
; Two areas out of 2x2 can have a shrine: at the first place with enough grass, away from
; the border so that no other area sees it.
	ld a, [wWildGenX]
	add MAP_CONNECTION_PADDING_WIDTH
	swap a
	and $f
	ld d, a
	srl a
	ld b, a
	ld a, [wWildGenY]
	add MAP_CONNECTION_PADDING_WIDTH
	swap a
	and $f
	ld e, a
	srl a
	call .HashPlace
	xor d
	xor e
	rra
	ret c

DEF SKY_SHRINE_FIRST EQU MAP_CONNECTION_PADDING_WIDTH * 2
DEF SKY_SHRINE_PLACES EQU WILDS_BUFFER_SIZE - 2 * SKY_SHRINE_FIRST - SKY_SHRINE_SIZE + 1
	ld hl, wWildGenRows + SKY_SHRINE_FIRST * SKY_STRIDE + SKY_SHRINE_FIRST
	ld de, wOverworldMapBlocks + SKY_SHRINE_FIRST * WILDS_BUFFER_SIZE + SKY_SHRINE_FIRST
	ld c, SKY_SHRINE_PLACES
.shrine_row
	ld b, SKY_SHRINE_PLACES
	push hl
.shrine_column
	push hl
	push bc
	ld c, SKY_SHRINE_SIZE + 1
.shrine_corner_row
	ld b, SKY_SHRINE_SIZE + 1
.shrine_corner
	bit SKY_GRASS_F, [hl]
	jr z, .no_shrine
	inc l
	dec b
	jr nz, .shrine_corner
	ld a, l
	add SKY_STRIDE - SKY_SHRINE_SIZE - 1
	ld l, a
	jr nc, .shrine_no_carry
	inc h
.shrine_no_carry
	dec c
	jr nz, .shrine_corner_row
	add sp, 6

	ld h, d
	ld l, e
	ld a, SKY_SHRINE
	ld de, WILDS_BUFFER_SIZE - SKY_SHRINE_SIZE
	ld c, SKY_SHRINE_SIZE
.draw_row
	ld b, SKY_SHRINE_SIZE
.draw_block
	ld [hli], a
	inc a
	dec b
	jr nz, .draw_block
	add hl, de
	dec c
	jr nz, .draw_row
	ret

.no_shrine
	pop bc
	pop hl
	inc hl
	inc de
	dec b
	jr nz, .shrine_column
	pop hl
	sky_next_row
	ld a, e
	add WILDS_BUFFER_SIZE - SKY_SHRINE_PLACES
	ld e, a
	jr nc, .shrine_next
	inc d
.shrine_next
	dec c
	jr nz, .shrine_row
	ret

.PlaceFalls:
; A lake flows off the island if there's only land between its southern shore and a straight
; coast. This goes from right to left, so the column to the left is still unchanged.
	ld hl, wOverworldMapBlocks + WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE - 1
	ld c, WILDS_BUFFER_SIZE - 1 ; row
.falls_row
	ld b, WILDS_BUFFER_SIZE - 1 ; column
.falls_column
	call .FindFall
	jr nc, .next_fall
	ld a, b
	and a
	jr z, .draw_fall
; Only one for each piece of shore.
	push de
	dec hl
	call .FindFall
	inc hl
	pop de
	jr c, .next_fall
.draw_fall
	push hl
	push bc
	ld bc, WILDS_BUFFER_SIZE
	ld [hl], SKY_MOUTH
.draw_channel
	add hl, bc
	dec e
	jr z, .draw_edge
	ld [hl], SKY_CHANNEL
	jr .draw_channel
.draw_edge
	ld [hl], SKY_FALL_TOP
	add hl, bc
	ld [hl], SKY_FALL
	add hl, bc
	ld [hl], SKY_MIST
	pop bc
	pop hl
.next_fall
	dec hl
	dec b
	bit 7, b
	jr z, .falls_column
	dec c
	bit 7, c
	jr z, .falls_row
	ret

.FindFall:
; Can the water flow down from the block at hl, in row c? Return carry if so, and how many
; rows below the coast is in e.
	ld a, [hl]
	cp SKY_WATER + %0011
	jr nz, .no_fall
; All of it has to be visible from this area only, or from both this one and the next one.
	ld a, c
	ld d, MAP_CONNECTION_PADDING_WIDTH * 2 - 1
	cp MAP_CONNECTION_PADDING_WIDTH * 2
	jr c, .got_last_row
	ld d, WILDS_AREA_SIZE - 1
	cp WILDS_AREA_SIZE
	jr c, .got_last_row
	ld d, WILDS_BUFFER_SIZE - 1
.got_last_row
	ld a, d
	sub c
	sub 2 ; the fall and the mist
	jr c, .no_fall
	jr z, .no_fall
	ld d, a ; rows to look at
	ld e, 0
	push hl
	push bc
	ld bc, WILDS_BUFFER_SIZE
.find_coast
	add hl, bc
	inc e
	ld a, [hl]
	cp SKY_ROCK
	jr z, .found_coast
	cp SKY_SAND
	jr z, .is_land
	cp SKY_GRASS
	jr c, .blocked
	cp SKY_WATER
	jr c, .is_land
	cp SKY_PALM
	jr c, .blocked
	cp SKY_TUFTS + 1
	jr nc, .blocked
.is_land
	dec d
	jr nz, .find_coast
.blocked
	pop bc
	pop hl
.no_fall
	and a
	ret

.found_coast
	add hl, bc
	add hl, bc
	ld a, [hl]
	pop bc
	pop hl
	cp SKY_CLEAR
	jr c, .no_fall
	cp SKY_BIG + 1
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

WildSkyInput::
; SELECT while flying goes up, and A or B above the clouds goes back down. Return carry if so.
	call CheckWilds
	ret nc
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr nz, .no
	ld a, [wWildDungeonFloor]
	and a
	jr nz, .no
	ld a, [wWildSky]
	and a
	ldh a, [hJoyPressed]
	jr nz, .in_sky
	and PAD_SELECT
	ret z
	ld hl, WildSkyUpScript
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
	text "Fly up above the"
	line "clouds?"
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
