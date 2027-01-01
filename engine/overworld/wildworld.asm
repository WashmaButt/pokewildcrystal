; What's special about the size of the generated world. It has 512x512 blocks, which are 32x32 areas;
; see home/wild_page.asm for the coordinates.
;
; Which areas the player has been to is in sWildExplored and so on. Like sWildBuilds, those and the pages
; of the player's buildings are working copies.

DEF WILDS_VERSION EQU 5 ; increase this when older worlds can't be kept: their players get new ones
DEF WILDS_EXPLORED_SIZE EQU WILDS_WORLD_AREAS / 8

WildInitWorld::
; Pick a seed for a new game. Try again if the camp turns out to be shut in, or if there's too
; little to make balls from.
	ld a, WILDS_VERSION
	ld [wWildVersion], a
	ld a, TRUE
	ld [wWildHasHeights], a
	ld a, GROUP_WILDS_CAMP
	ld [wMapGroup], a
	ld a, MAP_WILDS_CAMP
	ld [wMapNumber], a
.try
	ld hl, wWildSeed
	ld b, 4
.seed_loop
	call Random
	ld [hli], a
	dec b
	jr nz, .seed_loop
	farcall WildGenerateMap
	call WildCountOpenBlocks
	cp WILDS_MIN_OPEN_BLOCKS
	jr c, .try
	farcall WildCheckCampHarvests
	jr nc, .try
	ret

WildCountOpenBlocks:
; Return in a how many blocks can be walked to from the camp, up to 255.
; Blocks that are only partly open are ignored. Overwrites wOverworldMapBlocks.
DEF OPEN_BLOCKS EQUS "(wOverworldMapBlocks + WILDS_BUFFER_SIZE + 1)"
DEF INNER_SIZE EQU WILDS_BUFFER_SIZE - 2

; Turn blocks into 0 (closed) or 1 (open).
	ld hl, wOverworldMapBlocks
	ld bc, WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE
.convert_loop
	ld a, [hl]
	call .IsOpen
	ld [hli], a
	dec bc
	ld a, b
	or c
	jr nz, .convert_loop

; Close the outermost blocks, so the search stays inside.
	ld hl, wOverworldMapBlocks
	ld de, WILDS_BUFFER_SIZE - 1
	ld b, WILDS_BUFFER_SIZE
	xor a
.sides_loop
	ld [hl], a
	add hl, de
	ld [hli], a
	dec b
	jr nz, .sides_loop
	ld hl, wOverworldMapBlocks
	call .CloseRow
	ld hl, wOverworldMapBlocks + WILDS_BUFFER_SIZE * (WILDS_BUFFER_SIZE - 1)
	call .CloseRow

; Spread 2 (reached) from the camp until nothing changes.
	ld a, 2
	ld [wOverworldMapBlocks + WILDS_CENTER_BLOCK], a
	ld e, 1 ; reached blocks
.sweep
	ld d, FALSE ; found any?
	ld hl, OPEN_BLOCKS
	ld b, INNER_SIZE
.row
	ld c, INNER_SIZE
.column
	ld a, [hl]
	dec a
	jr nz, .next
	call .IsNextToReached
	jr nz, .next
	ld [hl], 2
	ld d, TRUE
	inc e
	jr nz, .next
	dec e ; stay at 255
.next
	inc hl
	dec c
	jr nz, .column
	inc hl
	inc hl
	dec b
	jr nz, .row
	ld a, d
	and a
	jr nz, .sweep
	ld a, e
	ret

.IsNextToReached:
; Return z if a block beside hl was reached.
	push hl
	push bc
	dec hl
	ld a, [hli]
	cp 2
	jr z, .found
	inc hl
	ld a, [hld]
	cp 2
	jr z, .found
	ld bc, WILDS_BUFFER_SIZE
	add hl, bc
	ld a, [hl]
	cp 2
	jr z, .found
	ld bc, -2 * WILDS_BUFFER_SIZE
	add hl, bc
	ld a, [hl]
	cp 2
.found
	pop bc
	pop hl
	ret

.CloseRow:
	ld b, WILDS_BUFFER_SIZE
	xor a
.close_loop
	ld [hli], a
	dec b
	jr nz, .close_loop
	ret

.IsOpen:
; Return whether most of block a can be walked on in a.
	cp WILDS_LARGE_TREE_BLOCKS
	jr nc, .closed
	cp WILDS_GRASS_BLOCKS
	jr nc, .open
	cp WILDS_CLIFF_BLOCKS
	jr nc, .closed
	cp WILDS_BIOME_BLOCKS + BIOME_VOLCANO * NUM_WILDS_BIOME_BLOCKS + WILDS_DETAIL
	jr z, .closed ; lava
	cp WILDS_BLOCK_BEACH
	jr c, .shore
	cp WILDS_BIOME_BLOCKS
	jr c, .open
	assert WILDS_BIOME_BLOCKS % NUM_WILDS_BIOME_BLOCKS == 0
	and NUM_WILDS_BIOME_BLOCKS - 1
	cp WILDS_TREES
	jr z, .closed
.open
	ld a, 1
	ret

.shore
	cp WILDS_BLOCK_SHALLOWS + 1
	jr nc, .closed
	cp WILDS_BLOCK_SHORE + 1
	jr nc, .open
.closed
	xor a
	ret

WildMarkExplored::
; Remember that the player has been in the current area.
	call WildOpenWorld
	ld a, [wWildOriginX]
	ld d, a
	ld a, [wWildOriginY]
	ld e, a
	ld a, [wWildPage]
	call WildGetArea
	call WildGetExploredFlag
	or [hl]
	ld [hl], a
	jp CloseSRAM

WildOpenWorld:
	ld a, BANK(sWildExplored)
	jp OpenSRAM

WildGetArea::
; Turn block d, e of page a into its area: 0 to 31. Preserves bc and hl.
	push bc
	rrca
	assert WILDS_PAGE_X_F == 0 && WILDS_PAGE_Y_F == 1
	ld b, a
	ld a, d
	call .Convert
	ld d, a
	ld a, b
	rrca
	ld a, e
	call .Convert
	ld e, a
	pop bc
	ret

.Convert:
	assert WILDS_AREA_SIZE == 16
	rra
	rra
	rra
	rra
	and 32 - 1
	ret

WildIsAreaExplored::
; Return nz if the player has been in area d, e of this part of the world. This is called from any WRAM
; bank. Preserves de.
	call WildOpenWorld
	call WildGetExploredFlag
	and [hl]
	jp CloseSRAM ; preserves af

WildIsMapTileExplored::
; Likewise for any of the 2x2 areas from 2 * d, 2 * e.
	call WildOpenWorld
	push de
	sla d
	sla e
	call WildGetExploredFlag
	ld b, a
	add a
	or b ; two areas next to each other are always in the same byte
	ld b, a
	and [hl]
	jr nz, .done
	ld de, 32 / 8
	add hl, de
	ld a, b
	and [hl]
.done
	pop de
	jp CloseSRAM ; preserves af

WildGetExploredFlag:
; Point hl to the byte with the flag of area d, e, and return its bit in a. Preserves de.
	call WildGetExploredFlags
	push de
	ld a, d
	and 7
	inc a
	ld b, a
	ld a, d
	srl a
	srl a
	srl a
	ld d, 0
	sla e
	sla e
	assert WILDS_WORLD_AREAS == 32 * 32
	or e
	ld e, a
	add hl, de
	pop de
	ld a, 1
.loop
	dec b
	ret z
	add a
	jr .loop

WildGetExploredFlags:
; Point hl to the flags for this part of the world. Preserves the other registers but a.
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildSky)
	ldh [rWBK], a
	ld hl, sWildSkyExplored
	ld a, [wWildSky]
	and a
	jr nz, .got_flags
	ld hl, sWildUndergroundExplored
	ld a, [wMapTileset]
	cp TILESET_WILDS_UG_ROCK
	jr nc, .got_flags
	ld hl, sWildExplored
.got_flags
	pop af
	ldh [rWBK], a
	ret

WildCountExplored::
; Return in bc how many areas of this part of the world the player has been to.
	call WildOpenWorld
	call WildGetExploredFlags
	ld bc, 0
	ld d, WILDS_EXPLORED_SIZE
.byte
	ld a, [hli]
.bit
	add a
	jr nc, .next_bit
	inc bc
.next_bit
	jr nz, .bit
	dec d
	jr nz, .byte
	jp CloseSRAM

WildClearWorld::
; for a new game
	call WildOpenWorld
	ld hl, sWildBuildPages
	ld bc, sWildExploredEnd - sWildBuildPages
	xor a
	call ByteFill
	ld a, BANK(sWildFurniturePages)
	call OpenSRAM
	ld hl, sWildFurniturePages
	ld bc, sWildFurniturePagesEnd - sWildFurniturePages
	xor a
	call ByteFill
	jp CloseSRAM

WildSaveWorld::
	call WildOpenWorld
	ld hl, sWildBuildPages
	ld de, sSavedWildBuildPages
	ld bc, sWildExploredEnd - sWildBuildPages
	call CopyBytes
	call WildGetWorldCheck
	ld a, c
	ld [sSavedWildWorldCheck], a
	ld a, b
	ld [sSavedWildWorldCheck + 1], a
	ld a, BANK(sWildFurniturePages)
	call OpenSRAM
	ld hl, sWildFurniturePages
	ld de, sSavedWildFurniturePages
	ld bc, sWildFurniturePagesEnd - sWildFurniturePages
	call CopyBytes
	jp CloseSRAM

WildLoadWorld::
; Called after everything else is loaded. Saves from older versions had a smaller world, with another
; terrain. That's gone, so the player gets a new one.
	call WildClearWorld
	ld a, [wWildVersion]
	cp WILDS_VERSION
	call nz, WildForgetOldPlaces
	ld hl, wWildHasHeights
	ld a, [hl]
	and a
	ld [hl], TRUE
	call z, WildForgetLairs
	call WildGetWorldCheck
	call WildOpenWorld
	ld a, [sSavedWildWorldCheck]
	cp c
	jp nz, WildReturnOldWorld
	ld a, [sSavedWildWorldCheck + 1]
	cp b
	jp nz, WildReturnOldWorld
	ld hl, sSavedWildBuildPages
	ld de, sWildBuildPages
	ld bc, sWildExploredEnd - sWildBuildPages
	call CopyBytes
	ld a, BANK(sWildFurniturePages)
	call OpenSRAM
	ld hl, sSavedWildFurniturePages
	ld de, sWildFurniturePages
	ld bc, sWildFurniturePagesEnd - sWildFurniturePages
	call CopyBytes
	jp CloseSRAM

WildGetWorldCheck:
; Return in bc what should be in sSavedWildWorldCheck. It depends on the player, like the one for builds.
	ld a, [wPlayerID]
	xor LOW(WILD_WORLD_CHECK_VALUE)
	ld c, a
	ld a, [wPlayerID + 1]
	xor HIGH(WILD_WORLD_CHECK_VALUE)
	ld b, a
	ret

WildForgetOldPlaces:
; Forget all places in an older version's world. Which legendary Pokemon were caught stays the same.
; WildCheckPlayerStuck does the rest.
	xor a
	ld hl, wWildPage
	ld bc, wWildBerryPickPages + NUM_WILD_BERRY_PICKS - wWildPage
	call ByteFill
	ld [wWildShrineLastPage], a
	call WildForgetLairs
	ld hl, wWildBerryPicks
	ld bc, NUM_WILD_BERRY_PICKS * 2
	call ByteFill
	ld hl, wWildHarvests
	ld bc, NUM_WILD_HARVESTS * 3
	call ByteFill
	ld [wWildShrineX], a
	ld [wWildShrineY], a
	ld [wWildShrineTries], a
	ld [wWildShrineLastArea], a
	ld [wWildCampfireFlags], a
	ret

WildForgetLairs:
; Terraces have moved the entrances of caves, so the ones that lead to legendary Pokemon may be gone. Let the
; game choose others. Which ones were caught stays the same. Return 0 in a.
	xor a
	ld hl, wWildLairPages
	ld bc, wWildShrineLastPage - wWildLairPages
	call ByteFill
	ld hl, wWildLairs
	ld bc, NUM_WILD_LAIRS * 2
	call ByteFill
	ld hl, wWildLairTries
	ld bc, NUM_DUNGEON_TYPES + 2 ; and wWildLastTry
	assert wWildLastTry == wWildLairTries + NUM_DUNGEON_TYPES
	call ByteFill
	ld hl, wWildNavelRock
	ld [hli], a
	ld [hl], a
	ret

WildReturnOldWorld:
; Give back what everything that the player had built has cost, and what was planted.
	farcall WildClearPads
	call WildOpenWorld
	ld hl, sWildBuilds
	ld bc, NUM_WILD_BUILDS
.build_loop
	ld a, [hl]
	ld [hl], 0
	srl a
	srl a
	call nz, .ReturnPiece
rept WILD_BUILD_LENGTH
	inc hl
endr
	dec bc
	ld a, b
	or c
	jr nz, .build_loop

	ld hl, sWildCrops
	ld bc, NUM_WILD_CROPS
.crop_loop
	bit 7, [hl]
	ld [hl], 0
	push hl
	push bc
	jr z, .next_crop
	inc hl
	inc hl
	inc hl
	ld a, [hl] ; WILD_CROP_ITEM
	ld [wCurItem], a
	ld a, 1
	ld [wItemQuantityChange], a
	call CloseSRAM
	call ReceiveItem
	call WildOpenWorld
.next_crop
	pop bc
	ld hl, WILD_CROP_LENGTH
	pop de
	add hl, de
	dec bc
	ld a, b
	or c
	jr nz, .crop_loop

	ld a, BANK(sWildFurniture)
	call OpenSRAM
	xor a
	ld [sWildBedDoor], a
	ld hl, sWildFurniture + WILD_FURNITURE_KIND
	ld bc, NUM_WILD_FURNITURE
.furniture_loop
	ld a, [hl]
	ld [hl], 0
	swap a
	and $f
	jr z, .next_furniture
	add FIRST_BUILD_FURNITURE - 1
	call .Return
	ld a, BANK(sWildFurniture)
	call OpenSRAM
.next_furniture
rept WILD_FURNITURE_LENGTH
	inc hl
endr
	dec bc
	ld a, b
	or c
	jr nz, .furniture_loop

; The player's Pokemon now live at the camp.
	ld a, BANK(sWildHomes)
	call OpenSRAM
	ld hl, sWildHomes
	ld c, NUM_ALL_WILD_HOMES
.home_loop
	push hl
	ld de, WILD_HOME_FLAGS
	add hl, de
	bit WILD_HOME_USED_F, [hl]
	pop hl
	push hl
	call nz, .MoveHome
	pop hl
	ld de, WILD_HOME_LENGTH
	add hl, de
	dec c
	jr nz, .home_loop
	jp CloseSRAM

.ReturnPiece:
	call .Return
	assert BANK(sWildBuilds) == BANK(sWildExplored)
	jp WildOpenWorld

.Return:
; Give back what BUILD_* a has cost, and close SRAM. Preserves bc and hl.
	push hl
	push bc
	ld c, a
	farcall WildReturnPiece
	pop bc
	pop hl
	ret

.MoveHome:
; Home NUM_ALL_WILD_HOMES - c is at hl. Preserves bc.
	ld a, c
	cp NUM_ALL_WILD_HOMES - NUM_WILD_HOMES + 1
	jr nc, .got_home
; It was above the clouds or underground. It comes to the surface if there's room.
	push bc
	push hl
	ld hl, sWildHomes
	ld c, NUM_ALL_WILD_HOMES
.free_loop
	push hl
	ld de, WILD_HOME_FLAGS
	add hl, de
	bit WILD_HOME_USED_F, [hl]
	pop hl
	jr z, .found
	ld de, WILD_HOME_LENGTH
	add hl, de
	dec c
	ld a, c
	cp NUM_ALL_WILD_HOMES - NUM_WILD_HOMES
	jr nz, .free_loop
	pop hl
	pop bc
	jr .got_home

.found
	ld d, h
	ld e, l
	pop hl
	ld a, c
	push hl
	push de
	push af
	ld bc, WILD_HOME_LENGTH
	call CopyBytes
	pop af
	pop de
	pop hl
	ld bc, WILD_HOME_FLAGS
	add hl, bc
	ld [hl], 0
	ld h, d
	ld l, e
	pop bc
	push bc
	ld c, a
	call .got_home
	pop bc
	ret

.got_home
	ld a, NUM_ALL_WILD_HOMES
	sub c
.box_loop
	sub NUM_WILD_HOMES
	jr nc, .box_loop
	add NUM_WILD_HOMES
	add a
	add LOW(.CampBlocks)
	ld e, a
	adc HIGH(.CampBlocks)
	sub e
	ld d, a
	push hl
	ld h, d
	ld l, e
	ld d, [hl]
	inc hl
	ld e, [hl]
	pop hl
	push bc
	ld bc, WILD_HOME_X
	add hl, bc
	pop bc
	ld [hl], d
	inc hl
	ld [hl], e
	inc hl
	assert WILD_HOME_FLAGS == WILD_HOME_Y + 1
	ld a, [hl]
	and ~(WILDS_PAGE_MASK << WILD_HOME_PAGE_F)
	ld [hl], a
	ret

.CampBlocks:
; open ground around the camp's Pokemon Center
	table_width 2
	db  5,  8
	db 10,  8
	db  6,  9
	db  9,  9
	db  5,  7
	db 10,  7
	db  5, 10
	db 10, 10
	db  7, 10
	db  8, 10
	db  5,  9
	db 10,  9
	db  6, 10
	db  9, 10
	db  6,  8
	db  9,  8
	db  7,  9
	db  8,  9
	db  5,  6
	db 10,  6
	assert_table_length NUM_WILD_HOMES
