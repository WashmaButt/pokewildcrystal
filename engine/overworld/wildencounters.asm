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
	call WildGetPlayerDistance
	srl a
	ld d, a

; level = minimum + 3/8 of the pairs of blocks from the camp + 0 to 3, plus some for each floor of a dungeon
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

; It's higher in the mountains.
	push de
	call WildGetHabitatAltitude
	ld [wWildGenX], a
	add a
	assert WILDS_ALTITUDE_LEVELS == 2
	cp WILDS_MAX_ALTITUDE_LEVELS
	jr c, .got_altitude_levels
	ld a, WILDS_MAX_ALTITUDE_LEVELS
.got_altitude_levels
	ld hl, wCurPartyLevel
	add [hl]
	ld [hl], a
	pop de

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
	jp c, .friendly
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
; The mountains have Pokemon that live higher up, but there are others as well.
	ld a, [wWildGenX] ; altitude
	cp WILDS_MIDDLE_ALTITUDE
	jr c, .not_high
	ld c, 0
	cp WILDS_HIGH_ALTITUDE
	jr c, .got_altitude
	inc c
.got_altitude
	ld hl, WildsMountainRows
	ld a, b
	sub BIOME_SNOWFIELD * NUM_WILDS_RINGS
	jr z, .mountain
	sub (BIOME_HIGHLANDS - BIOME_SNOWFIELD) * NUM_WILDS_RINGS
	ld hl, WildsMountainRows + 2
	jr z, .mountain
	sub (BIOME_VOLCANO - BIOME_HIGHLANDS) * NUM_WILDS_RINGS
	ld hl, WildsMountainRows + 4
	jr nz, .not_high
.mountain
	call Random
	cp WILDS_CLOSER_CHANCE
	jr c, .not_high
	ld a, c
	add l
	ld l, a
	jr nc, .no_row_carry
	inc h
.no_row_carry
	ld b, [hl]
	jr .got_ring

.not_high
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

WildGetHabitatAltitude:
; Return the terrace that the player is on in a, or 0 if they aren't on the ground of the surface or in the sky.
; The pits of the underground count as if they were high up.
	ld a, [wWildDungeonFloor]
	and a
	jr nz, .dungeon
	ld a, [wWildSky]
	and a
	jr nz, .sky
	ld a, [wMapTileset]
	cp TILESET_WILDS
	jr nz, .no
	farcall WildGetAltitude
	ld a, c
	ret
.sky
	farcall WildGetSkyAltitude
	ld a, c
	ret
.dungeon
	farcall WildIsInPit
	ld a, 0
	ret nc
	ld a, UNDERGROUND_PIT_ALTITUDE
	ret
.no
	xor a
	ret

INCLUDE "data/wild/wilds.asm"
