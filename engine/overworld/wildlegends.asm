; Legendary Pokemon of the generated world. There's one of each.
;
; Five of them live in a lair: a single room below the last floor of a dungeon. The dungeon is
; chosen when the player enters it for the first time, by a hash of its place in the world. The
; hash decides less and less the more dungeons were in vain, so every world has all lairs.
; While the Pokemon is there, the floor above is empty and silent.
;
; The three beasts wander about the surface. They rarely show up, run from the player, and keep
; their HP and DVs like the roaming Pokemon of Johto, in the same variables.
;
; Mew is on its island above the clouds.
;
; Ho-Oh waits at the summit of NAVEL ROCK, which is entered through a cave in the highlands. The
; cave is chosen like a lair, but it leads to maps of their own (see maps/NavelRockInside.asm).
; It only comes when the player has the three beasts.
;
; wWildLegends has a byte for each (wWildMew and wWildHoOh for the last ones): 0 if it's there,
; WILD_LEGEND_CAUGHT, or the day it was last
; battled plus one. It comes back WILD_LEGEND_DAYS later.

WildGetLair::
; Return carry if the current dungeon has a lair, and its LEGEND_* in c.
	ld hl, wWildDungeonX
	ld a, [hli]
	ld d, a
	ld e, [hl]
	ld hl, wWildLairs
	ld c, 0
.loop
	ld a, [hli]
	cp d
	ld a, [hli]
	jr nz, .next
	cp e
	jr nz, .next
	push hl
	ld b, 0
	ld hl, wWildLairPages
	add hl, bc
	ld a, [wWildDungeonPage]
	cp [hl]
	pop hl
	jr z, .found
.next
	inc c
	ld a, c
	cp NUM_WILD_LAIRS
	jr nz, .loop
	and a
	ret
.found
	scf
	ret

WildIsLairOccupied::
; Return carry if the current dungeon has a lair and its Pokemon is there. It's LEGEND_* c.
	call WildGetLair
	ret nc
	; fallthrough

WildIsLegendAround::
; Return carry if LEGEND_* c can be found in the world. Preserves bc.
	call WildGetLegendState
; fallthrough

WildIsLegendBack:
; Likewise, for the one with the byte at hl.
	ld a, [hl]
	and a
	jr z, .yes
	assert WILD_LEGEND_CAUGHT == -1
	inc a
	ret z
	push bc
	ld b, a ; the day plus two
	ld a, [wCurDay]
	add 2
	sub b
	jr nc, .got_days
	add CLOCK_DAY_CYCLE ; wCurDay is never more than that
.got_days
	pop bc
	cp WILD_LEGEND_DAYS
	ccf
	ret nc
	ld [hl], 0
.yes
	scf
	ret

WildGetLegendState:
; Point hl to the state of LEGEND_* c. Preserves bc.
	ld hl, wWildMew
	ld a, c
	cp LEGEND_MEW
	ret z
	push bc
	ld b, 0
	ld hl, wWildLegends
	add hl, bc
	pop bc
	ret

WildIsNavelRock::
; Return carry if the current dungeon is NAVEL ROCK.
	ld hl, wWildNavelRock
	ld a, [wWildDungeonX]
	cp [hl]
	jr nz, .no
	inc hl
	ld a, [wWildDungeonY]
	cp [hl]
	jr nz, .no
	ld a, [wWildDungeonPage]
	ld hl, wWildNavelRockPage
	cp [hl]
	scf
	ret z
.no
	and a
	ret

WildCheckHoOh::
; Set wScriptVar to HO_OH_HERE, HO_OH_AWAY, or HO_OH_WAITS if a beast is still to be caught.
	ld b, HO_OH_AWAY
	ld hl, wWildHoOh
	push bc
	call WildIsLegendBack
	pop bc
	jr nc, .got_state
	ld b, HO_OH_WAITS
	ld hl, wWildLegends + LEGEND_RAIKOU
	ld c, LEGEND_SUICUNE + 1 - LEGEND_RAIKOU
.loop
	ld a, [hli]
	cp WILD_LEGEND_CAUGHT
	jr nz, .got_state
	dec c
	jr nz, .loop
	ld b, HO_OH_HERE
.got_state
	ld a, b
	ld [wScriptVar], a
	ret

WildBeastCries::
; Play the cries of the beasts the player doesn't have.
	ld c, LEGEND_RAIKOU
.loop
	ld b, 0
	ld hl, wWildLegends
	add hl, bc
	ld a, [hl]
	cp WILD_LEGEND_CAUGHT
	jr z, .next
	push bc
	assert LEGEND_RAIKOU + 1 == LEGEND_ENTEI && LEGEND_ENTEI + 1 == LEGEND_SUICUNE
	ld a, c
	add RAIKOU - LEGEND_RAIKOU
	call PlayMonCry
	ld c, 20
	call DelayFrames
	pop bc
.next
	inc c
	ld a, c
	cp LEGEND_SUICUNE + 1
	jr nz, .loop
	ret

WildChooseLair::
; Called when the player enters a dungeon. Decide if it has a lair, or if it's NAVEL ROCK.
	call WildGetLair
	ret c
	call WildIsNavelRock
	ret c
; It stays the same when they come back later. Another dungeon must have been in vain since then
; for it to have another chance.
	call .IsLastTry
	ret z
	call .GetDistance
	cp WILD_LAIR_DISTANCE
	ret c
	ld b, a
	call .GetHash
	ld e, a
	ld a, [wWildDungeonType]
	and a
	jr z, .cave
	ld hl, .Lairs
	ld c, a
	add l
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	ld c, [hl]
	call .IsFree
	jp nz, .nothing
	ld a, c
	cp LEGEND_MOLTRES ; there are few volcanoes
	jr z, .take
	jr .try

.cave
; Two of them live in these, and one is NAVEL ROCK.
	ld c, LEGEND_MEWTWO
	ld a, b
	cp WILD_FAR_LAIR_DISTANCE
	jr c, .not_far
	bit 1, e
	jr z, .not_far
	call .IsFree
	jr z, .try
.not_far
	bit 2, e
	call nz, .CanBeNavelRock
	jr c, .try_navel_rock
	ld c, LEGEND_ZAPDOS
	call .IsFree
	jr z, .try
	ld c, LEGEND_MEWTWO
	ld a, b
	cp WILD_FAR_LAIR_DISTANCE
	jr c, .no_mewtwo
	call .IsFree
	jr z, .try
.no_mewtwo
	call .CanBeNavelRock
	jr c, .try_navel_rock
	ld a, b
	cp WILD_FAR_LAIR_DISTANCE
	jr c, .nothing
; Not every world has all kinds of caves.
	ld a, [wWildLairTries + DUNGEON_CAVE]
	cp WILD_OTHER_LAIR_TRIES
	jr c, .nothing
	ld a, [wWildLairTries + DUNGEON_ICE_CAVE]
	and a
	ld c, LEGEND_ARTICUNO
	call z, .IsFree
	jr z, .take
	ld a, [wWildLairTries + DUNGEON_LAVA_CAVE]
	and a
	ld c, LEGEND_MOLTRES
	call z, .IsFree
	jr z, .take
	jr .nothing

.try_navel_rock
	ld hl, wWildNavelRock
	ld c, wWildNavelRockPage - wWildLairPages
	jr .try_place

.try
	ld b, 0
	ld hl, wWildLairs
	add hl, bc
	add hl, bc
.try_place
	bit 0, e
	jr nz, .CopyPlace
	push hl
	call .GetTries
	ld a, [hl]
	pop hl
	cp WILD_LAIR_TRIES
	jr nc, .CopyPlace
	jr .nothing

.take
	ld b, 0
	ld hl, wWildLairs
	add hl, bc
	add hl, bc
	jr .CopyPlace

.nothing
	call .GetTries
	ld a, [hl]
	cp WILD_OTHER_LAIR_TRIES
	jr nc, .enough
	inc [hl]
.enough
	ld hl, wWildLastTry
	ld c, wWildLastTryPage - wWildLairPages
.CopyPlace:
; Copy the dungeon's coordinates to hl, and its page to byte c of wWildLairPages.
	ld a, [wWildDungeonX]
	ld [hli], a
	ld a, [wWildDungeonY]
	ld [hl], a
	ld b, 0
	ld hl, wWildLairPages
	add hl, bc
	ld a, [wWildDungeonPage]
	ld [hl], a
	ret

.Lairs:
	table_width 1
	db LEGEND_ZAPDOS   ; DUNGEON_CAVE
	db LEGEND_ARTICUNO ; DUNGEON_ICE_CAVE
	db LEGEND_MOLTRES  ; DUNGEON_LAVA_CAVE
	db LEGEND_LUGIA    ; DUNGEON_RUINS
	assert_table_length NUM_DUNGEON_TYPES

.IsLastTry:
; Return z if this is the last dungeon that was in vain.
	ld hl, wWildLastTry
	ld a, [wWildDungeonX]
	cp [hl]
	ret nz
	inc hl
	ld a, [wWildDungeonY]
	cp [hl]
	ret nz
	ld a, [wWildDungeonPage]
	ld hl, wWildLastTryPage
	cp [hl]
	ret

.GetTries:
; Point hl to the dungeons of this type that were in vain. Preserves bc and de.
	ld a, [wWildDungeonType]
	add LOW(wWildLairTries)
	ld l, a
	adc HIGH(wWildLairTries)
	sub l
	ld h, a
	ret

.IsFree:
; Return z if there's no lair yet for LEGEND_* c. Preserves bc and de.
	push bc
	ld b, 0
	ld hl, wWildLairs
	add hl, bc
	add hl, bc
	pop bc
	ld a, [hli]
	or [hl]
	ret

.CanBeNavelRock:
; Return carry if there's no NAVEL ROCK yet, and this cave is in the highlands. Preserves bc and de.
	ld hl, wWildNavelRock
	ld a, [hli]
	or [hl]
	ret nz
	ld a, [wWildBiome]
	cp BIOME_HIGHLANDS
	ret nz
	scf
	ret

.GetDistance:
; Return the blocks from the camp to the dungeon in a, along the longer axis.
	ld a, [wWildDungeonX]
	ld d, a
	ld a, [wWildDungeonY]
	ld e, a
	ld a, [wWildDungeonPage]
	jp WildGetCampDistance

.GetHash:
; Return a hash of the seed and of the dungeon's place in a. Preserves b.
	ld hl, wWildSeed
	ld c, 0
	ld a, [wWildDungeonX]
	call .Mix
	ld a, [wWildDungeonY]
	xor c
	call .Mix
	ld a, [wWildDungeonPage]
	call .Mix
	xor a
.Mix:
; c = (c + a + the next byte of the seed) * 5, with its halves swapped
	add c
	add [hl]
	inc hl
	ld c, a
	add a
	add a
	add c
	swap a
	ld c, a
	ret

WildUpdateLair::
; Called all the time in dungeons with a lair. If the player is there, return carry and put its
; Pokemon there when it's about to come into view.
	farcall WildIsLairFloor
	ret nc
	call WildIsLairOccupied
	jr nc, .done
	ld a, [wWildMonSpecies]
	and a
	jr nz, .done
	ld a, [wPlayerMapY]
	sub WILD_LAIR_MON_Y + 4 - WILD_LAIR_MON_RANGE
	cp WILD_LAIR_MON_RANGE * 2 + 1
	jr nc, .done
	ld a, [wPlayerMapX]
	sub WILD_LAIR_MON_X + 4 - WILD_LAIR_MON_RANGE
	cp WILD_LAIR_MON_RANGE * 2 + 1
	jr nc, .done
	call WildSetLegend
	xor a
	ld [wWildMonSlot], a
	ld a, WILD_LAIR_MON_X + 4
	ld [wWildMonNewX], a
	ld a, WILD_LAIR_MON_Y + 4
	ld [wWildMonNewY], a
	ld a, SPRITEMOVEDATA_WILD_MON
	ld [wWildMonNewMovement], a
	farcall WildAddMon
	call WildRollShiny
.done
	scf
	ret

WildSetLegend:
; Choose LEGEND_* c as the next wild Pokemon.
	ld b, 0
	ld hl, WildLegends
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld [wTempWildMonSpecies], a
	ld a, [hl]
	ld [wCurPartyLevel], a
	ret

WildFindLegend:
; Return carry if species a is a legendary Pokemon, and its LEGEND_* in c.
	ld b, a
	ld c, 0
	ld hl, WildLegends
.loop
	ld a, [hli]
	inc hl
	cp b
	scf
	ret z
	inc c
	ld a, c
	cp NUM_WILD_LEGENDS
	jr nz, .loop
	and a
	ret

WildIsSlotLegend::
; Return carry if the Pokemon in slot c is a legendary one. Preserves bc.
	push bc
	ld b, 0
	ld hl, wWildMonSpecies
	add hl, bc
	ld a, [hl]
	call WildFindLegend
	pop bc
	ret

WildIsLegendBattle::
; Return carry if a legendary Pokemon is about to be battled.
	ld a, [wTempWildMonSpecies]
	jr WildFindLegend

WildGetLairStep::
; Return carry and STANDING in e if the wild Pokemon are in a lair. Preserves bc.
	push bc
	farcall WildIsLairFloor
	pop bc
	ld e, STANDING
	ret c
	ld a, [wWildMonSlot]
	add LOW(wWildMonSpecies)
	ld l, a
	adc HIGH(wWildMonSpecies)
	sub l
	ld h, a
	ld a, [hl]
	cp MEW
	scf
	ret z
	and a
	ret

WildUpdateMew::
; Called all the time outside of dungeons. If the player is on the island of Mew, return carry while
; it's there, so that no other Pokemon appear. Put it there when it's about to come into view.
	farcall WildIsNearPavilion
	ret nc
	ld c, LEGEND_MEW
	call WildIsLegendAround
	ret nc
	farcall WildIsMewArea
	jr nz, .done
	ld a, [wPlayerMapY]
	sub SKY_MEW_Y + 4 - WILD_LAIR_MON_RANGE
	cp WILD_LAIR_MON_RANGE * 2 + 1
	jr nc, .done
	ld a, [wPlayerMapX]
	sub SKY_MEW_X + 4 - WILD_LAIR_MON_RANGE
	cp WILD_LAIR_MON_RANGE * 2 + 1
	jr nc, .done
	ld hl, wWildMonSpecies
	ld c, NUM_WILD_MONS
.find_mew
	ld a, [hli]
	cp MEW
	jr z, .done
	dec c
	jr nz, .find_mew
	ld hl, wWildMonSpecies
.find_slot
	ld a, [hli]
	and a
	jr nz, .next_slot
	push hl
	push bc
	farcall WildIsSlotReserved
	pop bc
	pop hl
	jr nc, .got_slot
.next_slot
	inc c
	ld a, c
	cp NUM_WILD_MONS
	jr nz, .find_slot
.done
	scf
	ret

.got_slot
	ld a, c
	ld [wWildMonSlot], a
	ld c, LEGEND_MEW
	call WildSetLegend
	ld a, SKY_MEW_X + 4
	ld [wWildMonNewX], a
	ld a, SKY_MEW_Y + 4
	ld [wWildMonNewY], a
	ld a, SPRITEMOVEDATA_WILD_MON
	ld [wWildMonNewMovement], a
	farcall WildAddMon
	call WildRollShiny
	scf
	ret

WildTryBeast::
; A wild Pokemon is about to appear: [wTempWildMonSpecies], at level [wCurPartyLevel]. Rarely,
; make it a beast instead.
	call Random
	cp WILD_BEAST_CHANCE
	ret nc
	ld a, [wWildDungeonFloor]
	and a
	ret nz
	ld a, [wWildSky]
	and a
	ret nz
	ld a, [wPlayerState]
	cp PLAYER_DIVE
	ret z
	ld a, [wWildMonNewMovement]
	cp SPRITEMOVEDATA_WILD_MON
	ret nz
	call WildGetPlayerDistance
	cp WILD_BEAST_DISTANCE
	ccf
	ret nc
	call Random
	and %11
	cp NUM_WILD_BEASTS
	ret nc
	add NUM_WILD_LAIRS
	ld c, a
	call WildIsLegendAround
	ret nc
	ld a, [wWildMonSlot]
	inc a
	ld [wWildNewBeast], a
	jp WildSetLegend

WildGetBeast:
; Return carry if species a is a beast, and point hl to its roam_struct.
	sub RAIKOU
	cp SUICUNE - RAIKOU + 1
	ret nc
	ld hl, wRoamMon1
	ld bc, wRoamMon2 - wRoamMon1
	call AddNTimes
	scf
	ret

WildPrepareLegend::
; Set wBattleType for the visible Pokemon that's about to be battled: [wTempWildMonSpecies], at
; level [wCurPartyLevel].
	xor a ; BATTLETYPE_NORMAL
	ld [wBattleType], a
	ld a, [wTempWildMonSpecies]
	call WildGetBeast
	ret nc
	ld a, BATTLETYPE_ROAMING
	ld [wBattleType], a
	ld a, [wTempWildMonSpecies]
	cp [hl]
	ret z ; it has HP and DVs from the last time
	ld [hli], a
	ld a, [wCurPartyLevel]
	ld [hli], a
	ld a, GROUP_N_A
	ld [hli], a
	assert GROUP_N_A == MAP_N_A
	ld [hli], a
	ld [hl], 0
	ret

WildIsShinyBeast:
; If the Pokemon with species a is a beast that was battled before, return carry, and z if it's
; shiny.
	push af
	call WildGetBeast
	pop bc
	ret nc
	ld a, b
	cp [hl]
	jr nz, .no
	ld bc, wRoamMon1HP - wRoamMon1
	add hl, bc
	ld a, [hli]
	and a
	ret z
	ld a, [hli]
	and WILD_SHINY_MASK
	cp WILD_SHINY_DVS
	scf
	ret nz
	ld a, [hl]
	cp SPDSPCDV_SHINY
	scf
	ret
.no
	and a
	ret

WildEndLegendBattle::
; Called at the end of every battle, while its variables are still there.
	ld a, [wLinkMode]
	and a
	ret nz
	ld a, [wBattleMode]
	dec a ; WILD_BATTLE
	ret nz
	ld a, [wTempEnemyMonSpecies]
	ld hl, wWildHoOh
	ld c, 0
	cp HO_OH
	jr z, .got_legend
	call WildFindLegend
	ret nc
	call WildGetLegendState
.got_legend
	ld a, [wBattleResult]
	and ~BATTLERESULT_BITMASK
	jr nz, .not_won
	assert WIN == 0
	ld a, [wEnemyMonHP]
	ld b, a
	ld a, [wEnemyMonHP + 1]
	or b
	jr z, .leaves
	ld [hl], WILD_LEGEND_CAUGHT
	ret

.not_won
	cp LOSE
	ret z
	ld a, c
	cp LEGEND_MEW
	jr z, .leaves
	cp NUM_WILD_LAIRS
	ret nc ; beasts just run somewhere else
.leaves
	ld a, [wCurDay]
	inc a
	ld [hl], a
	ret

WildMakeLair::
; Fill wOverworldMapBlocks with the lair below the current dungeon.
	ld hl, wOverworldMapBlocks
	ld bc, WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE
	ld a, DUNGEON_ROCK
	call ByteFill
	call WildGetLair
	ld a, c
	ld hl, WildLairBlocks
	assert WILDS_AREA_SIZE * WILDS_AREA_SIZE == $100
	add h
	ld h, a
	ld de, wOverworldMapBlocks + MAP_CONNECTION_PADDING_WIDTH * (WILDS_BUFFER_SIZE + 1)
	ld a, WILDS_AREA_SIZE
.row
	push af
	ld bc, WILDS_AREA_SIZE
	call CopyBytes
	ld a, e
	add WILDS_BUFFER_SIZE - WILDS_AREA_SIZE
	ld e, a
	jr nc, .no_carry
	inc d
.no_carry
	pop af
	dec a
	jr nz, .row
	ret

INCLUDE "data/wild/legends.asm"
INCLUDE "data/wild/lairs.asm"
