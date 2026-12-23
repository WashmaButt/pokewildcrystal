; TRIAL: islands above the clouds, a third layer of the generated world. The tiles of the islands
; are from Pokemon Orange (https://github.com/PiaCarrot/pokeorange).
;
; While wWildSky isn't 0, WildGenerateMap uses another seed, and WildMakeSky turns the
; corners with a high elevation into floating land.

DEF WILDS_SKY_LEVEL EQU 126

DEF SKY_SAND    EQU $0f
DEF SKY_CLEAR   EQU $10
DEF SKY_CLOUDS  EQU $11 ; to $13
DEF SKY_BIG     EQU $15
DEF SKY_DEEP    EQU $15 ; + mask 1 to 3
DEF SKY_HANG    EQU $18 ; + mask of the block above
DEF SKY_GRASS   EQU $20 ; + mask of the corners with grass
DEF SKY_GROUND  EQU SKY_GRASS + %1111
DEF SKY_LAGOON  EQU $30 ; 2x2 blocks
DEF SKY_TEMPLE  EQU $34 ; likewise
DEF SKY_PALM    EQU $38
DEF SKY_BEACH_PALM EQU $39
DEF SKY_TREES   EQU $3a
DEF SKY_FLOWERS EQU $3b
DEF SKY_TALL_GRASS EQU $3c
DEF SKY_ROSES   EQU $3d
DEF SKY_TUFTS   EQU $3e

; columns of a row in wWildGenRows, for each corner
DEF SKY_LAND  EQU WILDS_BUFFER_SIZE + 1       ; is it land?
DEF SKY_ROW   EQU (WILDS_BUFFER_SIZE + 1) * 2 ; is it land, as well as the corners next to it?
DEF SKY_INNER EQU (WILDS_BUFFER_SIZE + 1) * 3 ; likewise, for all around it: there's grass
DEF SKY_STRIDE EQU $80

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

WildMakeSky::
; Fill wOverworldMapBlocks from the elevation in wWildGenRows. Return carry if the player is
; in the sky.
	ld a, BANK(wWildSky)
	ldh [rWBK], a
	ld a, [wWildSky]
	and a
	ld a, BANK(wWildGenRows)
	ldh [rWBK], a
	ret z

	call .FindLand
	ld hl, wWildGenRows
	ld de, wOverworldMapBlocks
	ld c, 0 ; row
.row
	ld b, 0 ; column
	push hl
.column
	push hl
	call .GetBlock
	pop hl
	ld [de], a
	inc de
	inc hl
	inc b
	ld a, b
	cp WILDS_BUFFER_SIZE
	jr nz, .column
	pop hl
	push bc
	ld bc, SKY_STRIDE
	add hl, bc
	pop bc
	inc c
	ld a, c
	cp WILDS_BUFFER_SIZE
	jr nz, .row

; Lagoons and temples take 2x2 blocks of grass, at even coordinates in the world.
	ld c, 1
.big_row
	ld b, 1
.big_column
	call .TryBig
	inc b
	inc b
	ld a, b
	cp WILDS_BUFFER_SIZE - 1
	jr c, .big_column
	inc c
	inc c
	ld a, c
	cp WILDS_BUFFER_SIZE - 1
	jr c, .big_row
	scf
	ret

.FindLand:
	ld hl, wWildGenRows
	ld c, WILDS_BUFFER_SIZE + 1
.land_row
	push hl
	ld b, WILDS_BUFFER_SIZE + 1
.land_column
	ld a, [hl]
	cp WILDS_SKY_LEVEL
	ccf
	ld a, 0
	rla
	ld de, SKY_LAND
	push hl
	add hl, de
	ld [hl], a
	pop hl
	inc hl
	dec b
	jr nz, .land_column
	pop hl
	ld de, SKY_STRIDE
	add hl, de
	dec c
	jr nz, .land_row

; What's outside counts as land.
	ld hl, wWildGenRows + SKY_LAND
	ld c, WILDS_BUFFER_SIZE + 1
.inner_row
	push hl
	ld b, WILDS_BUFFER_SIZE + 1
	ld e, 1 ; the corner to the left
.inner_column
	ld a, [hli]
	ld d, a
	and e
	ld e, d
	ld d, a
	ld a, b
	dec a
	ld a, 1
	jr z, .got_right
	ld a, [hl]
.got_right
	and d
	push hl
	push de
	ld de, SKY_ROW - SKY_LAND - 1
	add hl, de
	pop de
	ld [hl], a
	pop hl
	dec b
	jr nz, .inner_column
	pop hl
	ld de, SKY_STRIDE
	add hl, de
	dec c
	jr nz, .inner_row

	ld b, WILDS_BUFFER_SIZE + 1
	ld hl, wWildGenRows + SKY_ROW
.inner_column_2
	push hl
	ld c, WILDS_BUFFER_SIZE + 1
	ld e, 1 ; the corner above
.inner_row_2
	ld d, [hl]
	ld a, d
	and e
	ld e, d
	ld d, a
	push hl
	ld a, l
	add SKY_STRIDE
	ld l, a
	jr nc, .no_carry_below
	inc h
.no_carry_below
	ld a, c
	dec a
	ld a, 1
	jr z, .got_below
	ld a, [hl]
.got_below
	and d
	pop hl
	push hl
	push de
	ld de, SKY_INNER - SKY_ROW
	add hl, de
	pop de
	ld [hl], a
	pop hl
	ld a, l
	add SKY_STRIDE
	ld l, a
	jr nc, .no_carry_next
	inc h
.no_carry_next
	dec c
	jr nz, .inner_row_2
	pop hl
	inc hl
	dec b
	jr nz, .inner_column_2
	ret

.TryBig:
; Put something large at column b, row c, if there's only grass.
	push bc
	call .Hash2x2
	cp 40
	jr nc, .big_done
	push af
; de = the corner
	ld a, c
	srl a
	ld d, a
	ld a, 0
	rra
	add b
	add SKY_INNER
	ld e, a
	ld hl, wWildGenRows
	add hl, de
	ld de, SKY_STRIDE - 2
	ld a, [hli]
	and [hl]
	inc hl
	and [hl]
	add hl, de
	and [hl]
	inc hl
	and [hl]
	inc hl
	and [hl]
	add hl, de
	and [hl]
	inc hl
	and [hl]
	inc hl
	and [hl]
	jr z, .big_pop
	ld a, c
	ld e, b
	ld d, 0
	ld hl, wOverworldMapBlocks
	add hl, de
	ld bc, WILDS_BUFFER_SIZE
	call AddNTimes
	pop af
	cp 24
	ld a, SKY_LAGOON
	jr c, .got_big
	ld a, SKY_TEMPLE
.got_big
	ld [hli], a
	inc a
	ld [hld], a
	inc a
	add hl, bc
	ld [hli], a
	inc a
	ld [hl], a
	jr .big_done
.big_pop
	pop af
.big_done
	pop bc
	ret

.GetMask:
; Return the corners of the block that are set in a. hl = the first one
	push bc
	ld a, [hli]
	ld c, a
	ld a, [hld]
	add a
	or c
	ld c, a
	ld a, l
	add SKY_STRIDE
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	ld a, [hli]
	ld b, a
	ld a, [hl]
	add a
	or b
	add a
	add a
	or c
	pop bc
	ret

.GetBlock:
; Return the block at column b, row c. hl = its corner, de = its place in wOverworldMapBlocks
	push hl
	push bc
	ld bc, SKY_LAND
	add hl, bc
	pop bc
	call .GetMask
	pop hl
	and a
	jr z, .air
	cp %1111
	ret nz

; land
	push bc
	ld bc, SKY_INNER
	add hl, bc
	pop bc
	call .GetMask
	and a
	jr z, .beach
	cp %1111
	jr z, .grass
	add SKY_GRASS
	ret

.beach
	push bc
	call .Hash
	ld hl, .Beach
	jr .Find

.grass
	push bc
	call .Hash2x2
	cp 40
	jr c, .no_tall_grass
	cp 110
	jr nc, .no_tall_grass
	call .Hash
	cp 150
	ld a, SKY_TALL_GRASS
	jr c, .got_block
.no_tall_grass
	call .Hash
	ld hl, .Land
	jr .Find

.air
; The rock of an island hangs into the block below.
	ld a, c
	and a
	jr z, .no_rock
	ld hl, -WILDS_BUFFER_SIZE
	add hl, de
	ld a, [hl]
	cp 4
	jr nc, .no_rock
	add SKY_DEEP
	ld [hl], a
	add SKY_HANG - SKY_DEEP
	ret
.no_rock
	push bc
	call .Hash
	ld hl, .Air
.Find:
	ld b, a
.find_loop
	ld a, [hli]
	cp b
	ld a, [hli]
	jr c, .find_loop
.got_block
	pop bc
	ret

; highest hash, block
.Land:
	db 26, SKY_PALM
	db 48, SKY_TREES
	db 80, SKY_FLOWERS
	db 92, SKY_ROSES
	db 116, SKY_TUFTS
	db 255, SKY_GROUND
.Beach:
	db 104, SKY_BEACH_PALM
	db 255, SKY_SAND
.Air:
	db 40, SKY_CLOUDS
	db 80, SKY_CLOUDS + 1
	db 116, SKY_CLOUDS + 2
	db 152, SKY_BIG
	db 255, SKY_CLEAR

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
	add hl, bc
	ld a, [hl]
	ld [wTempWildMonSpecies], a
	ret
.Mons:
	db HOPPIP, SKIPLOOM, JUMPLUFF, NATU
	db TOGETIC, DRATINI, CLEFAIRY, PIDGEOTTO
