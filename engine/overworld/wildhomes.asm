; Pokemon of the player that live in the world, and their eggs. The surface, the sky and the
; underground have a box of their own for up to NUM_WILD_HOMES of them. All three are in sWildHomes,
; with the data the original game keeps for a Pokemon in the Day-Care, plus where they live. Like
; the current box, that's a working copy: sSavedWildHomes and sSavedOtherWildHomes are what the save
; file has.
;
; Homes have numbers from 0 to NUM_ALL_WILD_HOMES - 1. wWildHomeFirst is the first one of the box
; that's being worked with (see WildCheckHomeLayer).
;
; The variables of the Day-Care, which this game doesn't have otherwise, are only used to work
; with one or two of them.

WildGetHomePointer:
; Point hl to home a in sWildHomes. Preserves de.
	push bc
	ld hl, sWildHomes
	ld bc, WILD_HOME_LENGTH
	call AddNTimes
	pop bc
	ret

WildOpenHomes:
	push af
	ld a, BANK(sWildHomes)
	call OpenSRAM
	pop af
	ret

WildReadSlotHome:
; Like WildReadHome, for the Pokemon in slot c.
	ld b, 0
	ld hl, wWildHomeSlots
	add hl, bc
	ld a, [hl]
	; fallthrough

WildReadHome:
; Copy the place of home a to wWildHomeX, and set wWildHomeIndex to a. Return the flags in a, and
; nz if someone lives there. Preserves bc and de.
	ld [wWildHomeIndex], a
	push bc
	push de
	call WildOpenHomes
	call WildGetHomePointer
	ld bc, WILD_HOME_X
	add hl, bc
	ld de, wWildHomeX
	ld bc, WILD_HOME_LENGTH - WILD_HOME_X
	call CopyBytes
	call CloseSRAM
	pop de
	pop bc
	ld a, [wWildHomeFlags]
	bit WILD_HOME_USED_F, a
	ret

WildLoadHome:
; Copy the Pokemon in home a to de: wBreedMon1Nickname, wBreedMon2Nickname or wEggMonNickname.
	call WildOpenHomes
	call WildGetHomePointer
	ld bc, WILD_HOME_X
	call CopyBytes
	jp CloseSRAM

WildGetFirstHome:
; Start a loop with WildNextHome: set wWildHomeIndex to wWildHomeFirst, and point hl to the
; coordinates of that home in sWildHomes. Preserves bc and de.
	ld a, [wWildHomeFirst]
	ld [wWildHomeIndex], a
	call WildGetHomePointer
	push bc
	ld bc, WILD_HOME_X
	add hl, bc
	pop bc
	ret

WildFindFreeHome:
; Return carry and the first free home of the box at wWildHomeFirst in a if there is one.
	ld a, [wWildHomeFirst]
	ld e, a
	call WildOpenHomes
	call WildGetHomePointer
	ld bc, WILD_HOME_FLAGS
	add hl, bc
	ld bc, WILD_HOME_LENGTH
	ld d, NUM_WILD_HOMES
.loop
	bit WILD_HOME_USED_F, [hl]
	jr z, .found
	add hl, bc
	inc e
	dec d
	jr nz, .loop
	call CloseSRAM
	and a
	ret
.found
	call CloseSRAM
	ld a, e
	scf
	ret

WildAddHome:
; Put the Pokemon at hl in a free home of the box at wWildHomeFirst, at wWildHomeX. Return carry if
; there was one.
	push hl
	call WildFindFreeHome
	pop de
	ret nc
	call WildOpenHomes
	call WildGetHomePointer
	push hl
	ld h, d
	ld l, e
	pop de
	ld bc, WILD_HOME_X
	call CopyBytes
	ld hl, wWildHomeX
	ld bc, WILD_HOME_LENGTH - WILD_HOME_X
	call CopyBytes
	call CloseSRAM
	scf
	ret

WildDeleteHome:
; Nobody lives in home [wWildHomeIndex] anymore.
	ld a, [wWildHomeIndex]
	call WildOpenHomes
	call WildGetHomePointer
	ld bc, WILD_HOME_FLAGS
	add hl, bc
	ld [hl], 0
	jp CloseSRAM

WildSetHomeDay::
; Remember that home [wWildHomeIndex] had a gift today.
	ld a, [wWildHomeIndex]
	call WildOpenHomes
	call WildGetHomePointer
	ld bc, WILD_HOME_DAY
	add hl, bc
	ld a, [wCurDay]
	ld [hl], a
	jp CloseSRAM

WildGetPlayerBlock:
; Return the block of the world where the player is in d, e.
	ld a, [wXCoord]
	srl a
	ld d, a
	ld a, [wWildOriginX]
	add d
	ld d, a
	ld a, [wYCoord]
	srl a
	ld e, a
	ld a, [wWildOriginY]
	add e
	ld e, a
	call WildGetBlockPage
	ld [wWildHomeNearPage], a
	ret

WildGetHomeBlock:
; Return the block of wWildHomeX in d, e.
	ld hl, wWildHomeX
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld e, a
	assert wWildHomeFlags == wWildHomeY + 1
	ld a, [hl]
	assert WILD_HOME_PAGE_F == 2
	rrca
	rrca
	and WILDS_PAGE_MASK
	ld [wWildHomeNearPage], a
	ret

WildIsHomeNear:
; Return carry if someone lives up to b blocks from d, e on page wWildHomeNearPage. hl points to the coordinates of the home
; in sWildHomes, c is 2 * b + 1. Preserves bc, de and hl.
	push hl
	ld a, [hli]
	sub d
	add b
	cp c
	jr nc, .done
	ld a, [hli]
	sub e
	add b
	cp c
	jr nc, .done
; Its coordinates may be past the edge of the page.
	push bc
	dec hl
	ld a, [hld]
	sub e
	call .IsPastEdge
	add a
	ld b, a
	ld a, [hli]
	inc hl
	sub d
	call .IsPastEdge
	or b
	ld b, a
	ld a, [wWildHomeNearPage]
	xor b
	ld b, a
	ld a, [hl]
	assert WILD_HOME_PAGE_F == 2
	rrca
	rrca
	xor b
	and WILDS_PAGE_MASK
	pop bc
	jr nz, .done ; without carry
	ld a, [hl]
	assert WILD_HOME_USED_F == 7
	rla
.done
	pop hl
	ret

.IsPastEdge:
; like in WildGetBlockPage
	rla
	adc 0
	and 1
	ret

WildIsHomeShown:
; Return carry if home a is on the map. Preserves bc, de and hl.
	push hl
	push bc
	ld b, a
	ld c, 0
.loop
	push bc
	call WildIsResident
	pop bc
	jr nc, .next
	push bc
	ld a, b
	ld b, 0
	ld hl, wWildHomeSlots
	add hl, bc
	pop bc
	cp [hl]
	scf
	jr z, .done
.next
	inc c
	ld a, c
	cp NUM_HOME_SLOTS
	jr nz, .loop
	and a
.done
	pop bc
	pop hl
	ret

WildCheckHomeSlots:
; Return carry if the free slots should be kept for those who live nearby. Preserves bc.
	push bc
	call WildCheckHomeLayer
	jr nc, .done
	call WildGetPlayerBlock
	call WildOpenHomes
	xor a
	ld [wWildHomeCount], a
	call WildGetFirstHome
	lb bc, WILD_HOME_KEEP_DISTANCE, 2 * WILD_HOME_KEEP_DISTANCE + 1
.loop
	call WildIsHomeNear
	jr nc, .next
	ld a, [wWildHomeIndex]
	call WildIsHomeShown
	jr c, .next
	ld a, [wWildHomeCount]
	inc a
	ld [wWildHomeCount], a
.next
	call WildNextHome
	jr nz, .loop
	call CloseSRAM

	ld hl, wWildMonSpecies
	ld c, NUM_HOME_SLOTS
	ld b, 0
.slot_loop
	ld a, [hli]
	and a
	jr nz, .taken
	inc b
.taken
	dec c
	jr nz, .slot_loop
	ld a, [wWildHomeCount]
	and a
	jr z, .done
	cp b
	ccf
.done
	pop bc
	ret

WildNextHome:
; Go to the next home in the loops: hl and wWildHomeIndex. Return z after the last one.
	ld a, WILD_HOME_LENGTH
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [wWildHomeIndex]
	inc a
	ld [wWildHomeIndex], a
	push hl
	ld hl, wWildHomeFirst
	sub [hl]
	pop hl
	cp NUM_WILD_HOMES
	ret

WildUpdateHomes:
; Put those who live on the screen on the map. They leave it like wild Pokemon.
	call WildCheckHomeLayer
	ret nc
	call WildGetPlayerBlock
	call WildGetFirstHome
	lb bc, 4, 2 * 4 + 1
.loop
	call WildOpenHomes
	call WildIsHomeNear
	call CloseSRAM ; preserves the flags
	jr nc, .next
	ld a, [wWildHomeIndex]
	call WildIsHomeShown
	jr c, .next
	push hl
	push de
	push bc
	ld a, [wWildHomeIndex]
	push af
	call .Show
	pop af
	ld [wWildHomeIndex], a
	pop bc
	pop de
	pop hl
.next
	call WildNextHome
	jr nz, .loop
	ret

.Show:
	ld a, [wWildHomeIndex]
	call WildReadHome
	ret z
	call WildGetHomeCoord
	ret nc
	call WildIsNearScreen
	ret nc
; Next to its home is fine too.
	ld hl, .Offsets
	ld b, 5
.offset_loop
	ld a, [hli]
	add d
	ld d, a
	ld a, [hli]
	add e
	ld e, a
	push hl
	call WildCheckFree
	pop hl
	jr c, .got_place
	dec b
	jr nz, .offset_loop
	ret

.got_place
	call .GetSlot
	ret nc
	ld b, 0
	ld hl, wWildHomeSlots
	add hl, bc
	ld a, [wWildHomeIndex]
	ld [hl], a

	push bc
	push de
	call WildOpenHomes
	call WildGetHomePointer
	ld bc, WILD_HOME_MON
	add hl, bc
	ld a, [hl]
	call CloseSRAM
	ld [wWildHomeCount], a
	call GetCoordTileCollision
	pop de
	pop bc
	cp COLL_WATER
	ld b, SPRITEMOVEDATA_SWIMMING_WILD_MON
	jr z, .got_movement
	ld b, SPRITEMOVEDATA_WILD_MON
.got_movement
	ld a, [wWildHomeFlags]
	bit WILD_HOME_EGG_F, a
	ld a, [wWildHomeCount] ; the species
	jr z, .got_species
	ld b, SPRITEMOVEDATA_STANDING_DOWN
	ld a, EGG
.got_species
	jp WildAddResident

.Offsets:
; from the one before
	db  0,  0
	db  1,  0
	db -2,  0
	db  1,  1
	db  0, -2

.GetSlot:
; Return a slot in c and carry if there's one for a Pokemon at d, e. Preserves de.
	ld c, 0
.free_loop
	ld b, 0
	ld hl, wWildMonSpecies
	add hl, bc
	ld a, [hl]
	and a
	scf
	ret z
	inc c
	ld a, c
	cp NUM_HOME_SLOTS
	jr nz, .free_loop

; A wild one makes room.
	ld c, 0
.wild_loop
	call WildIsResident
	ccf
	ret c
	inc c
	ld a, c
	cp NUM_HOME_SLOTS
	jr nz, .wild_loop

; So does one that's farther from the player.
	push de
	call .GetDistanceToPlayer
	inc a
	ld l, a ; the longest distance so far
	ld h, -1 ; its slot
	ld c, 0
.home_loop
	push bc
	push hl
	call WildGetResidentStruct
	jr nc, .no_struct
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, [hli]
	ld d, a
	ld e, [hl]
	call .GetDistanceToPlayer
	pop hl
	pop bc
	cp l
	jr c, .next_slot
	jr z, .next_slot
	ld l, a
	ld h, c
	jr .next_slot
.no_struct
	pop hl
	pop bc
.next_slot
	inc c
	ld a, c
	cp NUM_HOME_SLOTS
	jr nz, .home_loop
	pop de
	ld c, h
	ld a, c
	cp NUM_HOME_SLOTS
	ret

.GetDistanceToPlayer:
; Return the number of steps from d, e to the player in a. Preserves c and hl.
	ld a, [wPlayerMapX]
	sub d
	jr nc, .got_x
	cpl
	inc a
.got_x
	ld b, a
	ld a, [wPlayerMapY]
	sub e
	jr nc, .got_y
	cpl
	inc a
.got_y
	add b
	ret

WildFindMate:
; Look for someone living close to wWildHomeX who can have an egg with the Pokemon in wBreedMon1,
; which lives in home [wWildHomeIndex]. Return carry and put them in wBreedMon2 if there is one.
	ld a, [wWildHomeIndex]
	push af
	call WildGetHomeBlock
	call WildGetFirstHome
	lb bc, WILD_PAIR_DISTANCE, 2 * WILD_PAIR_DISTANCE + 1
.loop
	call WildOpenHomes
	call WildIsHomeNear
	call CloseSRAM ; preserves the flags
	jr nc, .next
	pop af
	push af
	push hl
	ld hl, wWildHomeIndex
	cp [hl]
	pop hl
	jr z, .next ; it's the same one
	push hl
	push de
	push bc
	call .Check
	pop bc
	pop de
	pop hl
	jr c, .found
.next
	call WildNextHome
	jr nz, .loop
	pop af
	ld [wWildHomeIndex], a
	and a
	ret
.found
	pop af
	ld [wWildHomeIndex], a
	scf
	ret

.Check:
	inc hl
	inc hl
	call WildOpenHomes
	ld a, [hl]
	call CloseSRAM
	bit WILD_HOME_EGG_F, a
	ret nz
	ld a, [wWildHomeIndex]
	ld de, wBreedMon2Nickname
	call WildLoadHome
	farcall CheckBreedmonCompatibility
	ld a, [wBreedingCompatibility]
	and a
	ret z
	inc a ; 255
	ret z
	scf
	ret

WildTryEgg::
; Every 256 steps, some pair in the world may have an egg. The odds are those of the Day-Care.
	ld a, NUM_ALL_WILD_HOMES
	call RandomRange
	ld b, NUM_ALL_WILD_HOMES
.loop
	push bc
	push af
	call .IsParent
	jr c, .found
	pop af
	pop bc
	inc a
	cp NUM_ALL_WILD_HOMES
	jr c, .got_next
	xor a
.got_next
	dec b
	jr nz, .loop
	ret

.found
	pop af
	pop bc
	ld a, [wBreedingCompatibility]
	cp 230
	ld b, 31 percent + 1
	jr nc, .got_chance
	cp 170
	ld b, 16 percent
	jr nc, .got_chance
	cp 110
	ld b, 12 percent
	jr nc, .got_chance
	ld b, 4 percent
.got_chance
	call Random
	cp b
	ret nc
; One at a time in one place
	call .IsEggNear
	ret c
	call WildFindFreeHome
	ret nc

	ld a, 1 << DAYCAREMAN_HAS_MON_F
	ld [wDayCareMan], a
	assert DAYCAREMAN_HAS_MON_F == DAYCARELADY_HAS_MON_F
	ld [wDayCareLady], a
	farcall DayCare_InitBreeding ; makes wEggMon
	xor a
	ld [wDayCareMan], a
	ld [wDayCareLady], a
	ld [wStepsToEgg], a ; 256
	ld hl, wWildHomeFlags
	set WILD_HOME_EGG_F, [hl]
	ld hl, wEggMonNickname
	jp WildAddHome

.IsParent:
; Return carry if the one in home a has a mate. Set wWildHomeFirst to their box.
	call WildReadHome
	ret z
	bit WILD_HOME_EGG_F, a
	ret nz
	ld a, [wWildHomeIndex]
	ld de, wBreedMon1Nickname
	call WildLoadHome
	ld a, [wWildHomeIndex]
	ld b, -NUM_WILD_HOMES
.box_loop
	ld c, a
	ld a, b
	add NUM_WILD_HOMES
	ld b, a ; the first home of the next box
	ld a, c
	sub NUM_WILD_HOMES
	jr nc, .box_loop
	ld a, b
	ld [wWildHomeFirst], a
	jp WildFindMate

.IsEggNear:
	call WildGetHomeBlock
	call WildOpenHomes
	call WildGetFirstHome
	lb bc, WILD_PAIR_DISTANCE, 2 * WILD_PAIR_DISTANCE + 1
.egg_loop
	call WildIsHomeNear
	jr nc, .next_egg
	push hl
	inc hl
	inc hl
	bit WILD_HOME_EGG_F, [hl]
	pop hl
	jr nz, .egg
.next_egg
	call WildNextHome
	jr nz, .egg_loop
	call CloseSRAM
	and a
	ret
.egg
	call CloseSRAM
	scf
	ret

WildClearHomes::
; for a new game
	call WildOpenHomes
	ld hl, sWildHomes
	ld bc, NUM_ALL_WILD_HOMES * WILD_HOME_LENGTH
	xor a
	call ByteFill
	jp CloseSRAM

	assert WILD_HOMES_SURFACE == 0
DEF sOtherWildHomes EQUS "sWildHomes + NUM_WILD_HOMES * WILD_HOME_LENGTH"

WildSaveHomes::
	ld hl, sWildHomes
	ld de, sSavedWildHomes
	lb bc, BANK(sWildHomes), BANK(sSavedWildHomes)
	ld a, NUM_WILD_HOMES
	call WildCopyHomes
	ld a, BANK(sSavedWildHomes)
	call OpenSRAM
	ld hl, sSavedWildHomesCheck
	ld a, LOW(WILD_HOMES_CHECK_VALUE)
	ld [hli], a
	ld [hl], HIGH(WILD_HOMES_CHECK_VALUE)
	call CloseSRAM

	ld hl, sOtherWildHomes
	ld de, sSavedOtherWildHomes
	lb bc, BANK(sWildHomes), BANK(sSavedOtherWildHomes)
	ld a, NUM_ALL_WILD_HOMES - NUM_WILD_HOMES
	call WildCopyHomes
	call WildGetOtherHomesCheck
	ld a, BANK(sSavedOtherWildHomes)
	call OpenSRAM
	ld a, c
	ld [sSavedOtherWildHomesCheck], a
	ld a, b
	ld [sSavedOtherWildHomesCheck + 1], a
	jp CloseSRAM

WildGetOtherHomesCheck:
; Return in bc what should be in sSavedOtherWildHomesCheck. A version that only knows the surface may
; have started another game in this save file, so this depends on the player.
	ld a, [wPlayerID]
	xor LOW(WILD_HOMES_CHECK_VALUE)
	ld c, a
	ld a, [wPlayerID + 1]
	xor HIGH(WILD_HOMES_CHECK_VALUE)
	ld b, a
	ret

WildLoadHomes::
; Saves from older versions don't have any, or only those on the surface.
	call WildClearHomes
	ld a, BANK(sSavedWildHomes)
	call OpenSRAM
	ld hl, sSavedWildHomesCheck
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call CloseSRAM
	ld a, l
	cp LOW(WILD_HOMES_CHECK_VALUE)
	jr nz, .no_surface
	ld a, h
	cp HIGH(WILD_HOMES_CHECK_VALUE)
	jr nz, .no_surface
	ld hl, sSavedWildHomes
	ld de, sWildHomes
	lb bc, BANK(sSavedWildHomes), BANK(sWildHomes)
	ld a, NUM_WILD_HOMES
	call WildCopyHomes
.no_surface

	call WildGetOtherHomesCheck
	ld a, BANK(sSavedOtherWildHomes)
	call OpenSRAM
	ld hl, sSavedOtherWildHomesCheck
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call CloseSRAM
	ld a, l
	cp c
	jr nz, .no_others
	ld a, h
	cp b
	jr nz, .no_others
	ld hl, sSavedOtherWildHomes
	ld de, sOtherWildHomes
	lb bc, BANK(sSavedOtherWildHomes), BANK(sWildHomes)
	ld a, NUM_ALL_WILD_HOMES - NUM_WILD_HOMES
	call WildCopyHomes
.no_others

; wWildHomeSlots isn't saved, so nobody knows who those on the map were. WildUpdateHomes puts them
; back.
	ld c, 0
.slot_loop
	call WildIsResident
	jr nc, .next_slot
	call WildSetNotShown
	farcall WildRemoveMon
.next_slot
	inc c
	ld a, c
	cp NUM_HOME_SLOTS
	jr nz, .slot_loop

	ld a, WILD_HOMES_SURFACE * NUM_WILD_HOMES
	ld [wWildHomeFirst], a

; The version before this one kept up to two Pokemon and an egg in the variables of the Day-Care.
	ld a, [wDayCareMan]
	bit DAYCAREMAN_HAS_MON_F, a
	ld hl, wBreedMon1Nickname
	ld de, wWildOldHome1
	ld b, 1 << WILD_HOME_USED_F
	call nz, .AddOldHome
	ld a, [wDayCareLady]
	bit DAYCARELADY_HAS_MON_F, a
	ld hl, wBreedMon2Nickname
	ld de, wWildOldHome2
	ld b, 1 << WILD_HOME_USED_F
	call nz, .AddOldHome
	ld a, [wDayCareMan]
	bit DAYCAREMAN_HAS_EGG_F, a
	ld hl, wEggMonNickname
	ld de, wWildOldHome1
	ld b, 1 << WILD_HOME_USED_F | 1 << WILD_HOME_EGG_F
	call nz, .AddOldHome
	xor a
	ld [wDayCareMan], a
	ld [wDayCareLady], a
	ret

.AddOldHome:
	push hl
	push bc
	ld h, d
	ld l, e
	ld de, wWildHomeX
	ld bc, WILD_HOME_LENGTH - WILD_HOME_X
	call CopyBytes
	pop bc
	ld a, [wWildHomeFlags]
	or b
	ld [wWildHomeFlags], a
	pop hl
	jp WildAddHome

WildCopyHomes:
; Copy a homes from b:hl to c:de. The banks may be different.
.loop
	push af
	push bc
	ld a, b
	call OpenSRAM
	push de
	ld de, wBoxPartialData
	ld bc, WILD_HOME_LENGTH
	call CopyBytes
	pop de
	pop bc
	push bc
	ld a, c
	call OpenSRAM
	push hl
	ld hl, wBoxPartialData
	ld bc, WILD_HOME_LENGTH
	call CopyBytes
	pop hl
	pop bc
	pop af
	dec a
	jr nz, .loop
	jp CloseSRAM
