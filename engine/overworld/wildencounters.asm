; Which wild Pokemon there are (see WildChooseMon in engine/overworld/wildgen.asm).

WildChooseHabitatMon::
; Choose a Pokemon and its level for biome c (or another of NUM_WILDS_HABITATS), by the time of day
; and the distance from the camp.
	ld a, c
	cp BIOME_WATER
	jr nz, .got_habitat
	ld a, [wMapTileset]
	cp TILESET_WILDS_UG_PRIMAL
	ld a, BIOME_WATER
	jr nz, .got_habitat
	ld a, BIOME_PRIMAL_WATER
.got_habitat
	push af
	call .GetDistance
	ld d, a

; level = minimum + 3/8 of the distance + 0 to 3, plus some for each floor of a dungeon
	srl a
	srl a
	ld b, a
	srl a
	add b
	add WILDS_MIN_LEVEL
	ld b, a
	call Random
	and %11
	add b
	ld b, a
	ld a, [wWildDungeonFloor]
	ld c, a
	assert DUNGEON_FLOOR_LEVELS == 3
	add a
	add c
	add b
	ld [wCurPartyLevel], a

; Is it a friendly one?
	pop af
	push af
	ld hl, WildsFriendlyMons
	ld bc, NUM_WILDS_FRIENDLY_SLOTS * 2
	call AddNTimes
.friendly_random_loop
	call Random
	cp 100
	jr nc, .friendly_random_loop
	ld b, a
	ld c, NUM_WILDS_FRIENDLY_SLOTS
.friendly_loop
	ld a, b
	cp [hl]
	inc hl
	jr c, .friendly
	inc hl
	dec c
	jr nz, .friendly_loop

; table row = (biome * rings + ring) * 2 + night
	pop af
	ld b, a
	add a
	add b
	assert NUM_WILDS_RINGS == 3
	ld b, a
; Dungeons have a floor instead of a ring.
	ld a, [wWildDungeonFloor]
	and a
	jr z, .outside
	assert DUNGEON_MIN_FLOORS + 1 == NUM_WILDS_RINGS
	dec a
; The rooms of the underground have rings, too, but the last one is for the giant caverns.
	ld c, a
	ld a, b
	cp BIOME_UNDERGROUND * NUM_WILDS_RINGS
	ld a, c
	jr c, .got_floor
	farcall WildIsInCavern
	ld a, NUM_WILDS_RINGS - 1
	jr c, .in_cavern
	ld a, d
	cp WILDS_FAR_DISTANCE
	ld a, 1
	sbc 0
	jr .got_floor
.in_cavern
	ld hl, wCurPartyLevel
rept UNDERGROUND_CAVERN_LEVELS
	inc [hl]
endr
.got_floor
	add b
	ld b, a
	jr .got_ring
.outside
	ld c, 0
	ld a, d
	cp WILDS_MID_DISTANCE
	jr c, .got_ring
	inc c
	cp WILDS_FAR_DISTANCE
	jr c, .closer_loop
	inc c
.closer_loop
; Pokemon from closer to camp are here as well.
	call Random
	cp WILDS_CLOSER_CHANCE
	jr nc, .got_outside_ring
	dec c
	jr nz, .closer_loop
.got_outside_ring
	ld a, c
	add b
	ld b, a
.got_ring
	sla b
	ld a, [wTimeOfDay]
	cp NITE_F
	jr c, .day
	inc b
.day
	ld a, b
	ld hl, WildsMons
	ld bc, NUM_WILDS_SLOTS
	call AddNTimes

.random_loop
	call Random
	cp 100
	jr nc, .random_loop
	ld b, a
	ld de, WildsSlotChances
.slot_loop
	ld a, [de]
	cp b
	jr z, .next_slot
	jr nc, .got_slot
.next_slot
	inc de
	inc hl
	jr .slot_loop
.got_slot
	ld a, [hl]
	ld [wTempWildMonSpecies], a
	ret

.friendly
	pop af
	jr .got_slot

.GetDistance:
; Return the blocks between the player and the camp in a, along the longer axis.
	ld a, [wXCoord]
	srl a
	ld hl, wWildOriginX
	add [hl]
	sub WILDS_CAMP_X
	call .Absolute
	ld b, a
	ld a, [wYCoord]
	srl a
	ld hl, wWildOriginY
	add [hl]
	sub WILDS_CAMP_Y
	call .Absolute
	cp b
	ret nc
	ld a, b
	ret

.Absolute:
; The world wraps around, so nothing is more than 128 blocks away.
	bit 7, a
	ret z
	cpl
	inc a
	ret

INCLUDE "data/wild/wilds.asm"
