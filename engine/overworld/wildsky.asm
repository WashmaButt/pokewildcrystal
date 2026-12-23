; TRIAL: islands above the clouds, a third layer of the generated world.
;
; While wWildSky isn't 0, WildGenerateMap uses another seed, and WildMakeSky turns the
; corners with a high elevation into floating land.

DEF WILDS_SKY_LEVEL EQU 126

DEF SKY_CLEAR   EQU $10
DEF SKY_CLOUDS  EQU $11 ; to $13
DEF SKY_BIG     EQU $15
DEF SKY_DEEP    EQU $15 ; + mask 1 to 3
DEF SKY_HANG    EQU $18 ; + mask of the block above
DEF SKY_FLOWERS EQU $1c
DEF SKY_TREES   EQU $1d
DEF SKY_TREE    EQU $1e
DEF SKY_GRASS   EQU $1f
DEF SKY_RUINS   EQU $20
DEF SKY_PAVING  EQU $21
DEF SKY_POND    EQU $22
DEF SKY_BUSH    EQU $23
DEF SKY_TUFTS   EQU $24
DEF SKY_GROUND  EQU $0f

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

	ld hl, wWildGenRows
	ld de, wOverworldMapBlocks
	ld c, 0 ; row
.row
	ld b, 0 ; column
	push hl
.column
	push bc
	call .GetMask
	pop bc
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
	ld bc, $80 ; WILDS_ROW_STRIDE
	add hl, bc
	pop bc
	inc c
	ld a, c
	cp WILDS_BUFFER_SIZE
	jr nz, .row
	scf
	ret

.GetMask:
; Return the corners of the block at hl that are land in a.
	push hl
	ld c, 0
	ld a, [hli]
	cp WILDS_SKY_LEVEL
	jr c, .no_top_left
	set 0, c
.no_top_left
	ld a, [hld]
	cp WILDS_SKY_LEVEL
	jr c, .no_top_right
	set 1, c
.no_top_right
	ld a, l
	add $80
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	ld a, [hli]
	cp WILDS_SKY_LEVEL
	jr c, .no_bottom_left
	set 2, c
.no_bottom_left
	ld a, [hl]
	cp WILDS_SKY_LEVEL
	jr c, .no_bottom_right
	set 3, c
.no_bottom_right
	ld a, c
	pop hl
	ret

.GetBlock:
; Return the block for mask a at column b, row c. de = its place in wOverworldMapBlocks
	and a
	jr z, .air
	cp SKY_GROUND
	ret nz

; land
	push bc
	call .Hash2x2
	cp 24
	jr c, .ruins
	cp 110
	ld a, 0
	rla
	push af
	call .Hash
	ld b, a
	pop af
	and a
	jr z, .no_grass
	ld a, b
	cp 150
	ld a, SKY_GRASS
	jr c, .got_block
.no_grass
	ld a, b
	ld hl, .Land
	jr .Find

.ruins
	call .Hash
	ld hl, .Ruins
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
	db 14, SKY_TREE
	db 34, SKY_TREES
	db 46, SKY_BUSH
	db 54, SKY_POND
	db 88, SKY_FLOWERS
	db 108, SKY_TUFTS
	db 255, SKY_GROUND
.Ruins:
	db 90, SKY_RUINS
	db 210, SKY_PAVING
	db 255, SKY_GROUND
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
