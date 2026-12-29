; Houses that the player can build on the surface, and enter.
;
; A house takes 3x3 to 5x4 cells, and has the style of the biome its door is in (WildHouseStyles). All
; are in sWildHouses, with their furniture. That's a working copy, like sWildBuilds.
; Outside, WildPrepareBuilds adds their cells to wWildBuildGrid.
; Inside, there's one map for all of them, WILDS_HOUSE. Its blocks are made of the furniture's cells
; whenever that changes: a block's metatile and collision are in WRAM, at wHouseMetatiles and
; wHouseCollision, instead of in the ROM.

WildOpenHouses:
	push af
	ld a, BANK(sWildHouses)
	call OpenSRAM
	pop af
	ret

WildClearHouses::
	call WildOpenHouses
	ld hl, sWildHouses
	ld bc, sWildHousesEnd - sWildHouses
	xor a
	call ByteFill
	jp CloseSRAM

WildSaveHouses::
	call WildOpenHouses
	assert BANK(sWildHouses) == BANK(sSavedWildHouses)
	ld hl, sWildHouses
	ld de, sSavedWildHouses
	ld bc, sWildHousesEnd - sWildHouses
	call CopyBytes
	call WildGetHousesCheck
	ld a, c
	ld [sSavedWildHousesCheck], a
	ld a, b
	ld [sSavedWildHousesCheck + 1], a
	jp CloseSRAM

WildLoadHouses::
; Saves from older versions don't have any.
	call WildClearHouses
	call WildGetHousesCheck
	call WildOpenHouses
	ld a, [sSavedWildHousesCheck]
	cp c
	jr nz, .done
	ld a, [sSavedWildHousesCheck + 1]
	cp b
	jr nz, .done
	ld hl, sSavedWildHouses
	ld de, sWildHouses
	ld bc, sWildHousesEnd - sWildHouses
	call CopyBytes
.done
	jp CloseSRAM

WildGetHousesCheck:
; like WildGetBuildsCheck
	ld a, [wPlayerID]
	xor LOW(WILD_HOUSES_CHECK_VALUE)
	ld c, a
	ld a, [wPlayerID + 1]
	xor HIGH(WILD_HOUSES_CHECK_VALUE)
	ld b, a
	ret

WildIsInHouse:
; Return carry if the player is inside of a house.
	ld a, [wMapGroup]
	cp GROUP_WILDS_HOUSE
	jr nz, .no
	ld a, [wMapNumber]
	cp MAP_WILDS_HOUSE
	jr nz, .no
	scf
	ret
.no
	and a
	ret

WildGetHouseSize:
; Set wWildHouseWidth, wWildHouseHeight and wWildHousePart for size a (from 1 up). Return the column of
; the door in a. Preserves bc and de.
	push bc
	ld hl, .Sizes - 5
	ld bc, 5
	call AddNTimes
	pop bc
	ld a, [hli]
	ld [wWildHouseWidth], a
	ld a, [hli]
	ld [wWildHouseHeight], a
	ld a, [hli]
	ld [wWildHousePart], a
	ld a, [hli]
	ld [wWildHousePart + 1], a
	ld a, [hl]
	ret

.Sizes: ; width, height, HOUSE_* of the cells, column of the door
	table_width 5
	db 3, 3
	dw .Small
	db 1
	db 4, 3
	dw .Medium
	db 1
	db 5, 4
	dw .Large
	db 2
	assert_table_length NUM_HOUSE_SIZES

.Small:
	db HOUSE_ROOF_TOP_LEFT,    HOUSE_ROOF_TOP,    HOUSE_ROOF_TOP_RIGHT
	db HOUSE_ROOF_BOTTOM_LEFT, HOUSE_ROOF_BOTTOM, HOUSE_ROOF_BOTTOM_RIGHT
	db HOUSE_WALL_LEFT,        HOUSE_DOOR,        HOUSE_WALL_RIGHT
.Medium:
	db HOUSE_ROOF_TOP_LEFT,    HOUSE_ROOF_TOP,    HOUSE_ROOF_TOP,    HOUSE_ROOF_TOP_RIGHT
	db HOUSE_ROOF_BOTTOM_LEFT, HOUSE_ROOF_BOTTOM, HOUSE_ROOF_BOTTOM, HOUSE_ROOF_BOTTOM_RIGHT
	db HOUSE_WALL_LEFT,        HOUSE_DOOR,        HOUSE_WINDOW,      HOUSE_WALL_RIGHT
.Large:
	db HOUSE_ROOF_TOP_LEFT,    HOUSE_ROOF_TOP,    HOUSE_ROOF_TOP,    HOUSE_ROOF_TOP,    HOUSE_ROOF_TOP_RIGHT
	db HOUSE_ROOF_BOTTOM_LEFT, HOUSE_ROOF_BOTTOM, HOUSE_ROOF_BOTTOM, HOUSE_ROOF_BOTTOM, HOUSE_ROOF_BOTTOM_RIGHT
	db HOUSE_WALL_LEFT,        HOUSE_WINDOW,      HOUSE_WALL,        HOUSE_WINDOW,      HOUSE_WALL_RIGHT
	db HOUSE_WALL_LEFT,        HOUSE_WALL,        HOUSE_DOOR,        HOUSE_WALL,        HOUSE_WALL_RIGHT

WildSetHouseCorner:
; Set wWildHouseLeft and wWildHouseTop for a door in cell d, e of a house whose door is in column a.
	ld b, a
	ld a, d
	ld [wWildHouseDoorX], a
	sub b
	ld [wWildHouseLeft], a
	ld a, [wWildHouseHeight]
	dec a
	ld b, a
	ld a, e
	ld [wWildHouseDoorY], a
	sub b
	ld [wWildHouseTop], a
	ret

WildLocateHouse:
; Set the variables of the house at hl for cells that count from block b, c of the world. Return carry
; if it's near that, or up to 28 blocks after it. Preserves bc, de and hl.
	push hl
	push de
	push bc
	ld a, [hli]
	and a
	jr z, .done
	push af
	ld a, [hli]
	sub b
	ld d, a
	add 4
	cp 32
	jr nc, .far
	ld a, [hl]
	sub c
	ld e, a
	add 4
	cp 32
	jr nc, .far
	pop af
	srl a
	rl d
	srl a
	rl e
	call WildGetHouseSize
	call WildSetHouseCorner
	scf
	jr .done

.far
	pop af
	and a
.done
	pop bc
	pop de
	pop hl
	ret

WildFindHouseAt:
; Return carry and the address in hl if there's a house in cell d, e (map coordinates like those of
; objects). This sets its variables too. SRAM has to be open. Preserves de.
	ld a, [wWildOriginX]
	sub 2
	ld b, a
	ld a, [wWildOriginY]
	sub 2
	ld c, a
	ld hl, sWildHouses
	ld a, NUM_WILD_HOUSES
.loop
	push af
	call WildLocateHouse
	jr nc, .next
	push hl
	ld hl, wWildHouseLeft
	ld a, d
	sub [hl]
	ld hl, wWildHouseWidth
	cp [hl]
	jr nc, .not_here
	ld hl, wWildHouseTop
	ld a, e
	sub [hl]
	ld hl, wWildHouseHeight
	cp [hl]
	jr nc, .not_here
	pop hl
	pop af
	scf
	ret

.not_here
	pop hl
.next
	push bc
	ld bc, WILD_HOUSE_LENGTH
	add hl, bc
	pop bc
	pop af
	dec a
	jr nz, .loop
	and a
	ret

WildAddHouses:
; Called by WildPrepareBuilds. Put the houses in the grid, which starts at block wWildGenX, wWildGenY.
	call WildOpenHouses
	ld a, [wWildGenX]
	ld b, a
	ld a, [wWildGenY]
	ld c, a
	ld hl, sWildHouses
	ld a, NUM_WILD_HOUSES
.loop
	push af
	call WildLocateHouse
	jr nc, .next
	push bc
	push hl
	ld bc, WILD_HOUSE_BIOME
	add hl, bc
	call .Add
	pop hl
	pop bc
.next
	ld de, WILD_HOUSE_LENGTH
	add hl, de
	pop af
	dec a
	jr nz, .loop
	jp CloseSRAM

.Add:
; a = its style
	ld c, [hl]
	ld b, 0
	ld hl, WildHouseStyles
	add hl, bc
	ld a, [hl]
	push af
; first look
	ld hl, .FirstLooks
	ld c, a
	add hl, bc
	ld c, [hl]
	ld a, [wWildHouseTop]
	ld e, a
	ld a, [wWildHouseHeight]
	ld b, a
.row
	push bc
	ld a, [wWildHouseLeft]
	ld d, a
	ld a, [wWildHouseWidth]
	ld b, a
.column
	call .Cell
	inc d
	dec b
	jr nz, .column
	pop bc
	inc e
	dec b
	jr nz, .row

; Load its skins.
	pop af
	ld hl, wWildBuildSkins + 1 + NUM_BUILDS
	ld bc, HOUSE_STYLE_SKINS
	call AddNTimes
	ld a, BANK(wWildBuildSkins)
	ldh [rWBK], a
	ld a, TRUE
rept HOUSE_STYLE_SKINS
	ld [hli], a
endr
	ld a, 1
	ldh [rWBK], a
	ld hl, wWildBuildFlags
	set WILD_BUILD_SHOWN_F, [hl]
	ret

.Cell:
; Put the next part, with look c + HOUSE_*, in cell d, e of the grid.
	push bc
	ld hl, wWildHousePart
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [hli]
	add c
	ld c, a
	ld a, l
	ld [wWildHousePart], a
	ld a, h
	ld [wWildHousePart + 1], a
	ld a, d
	cp (WILDS_BUFFER_SIZE + 2) * 2
	jr nc, .outside
	ld a, e
	cp WILD_BUILD_GRID_HEIGHT
	jr nc, .outside
	push de
	call WildSetGridCell
	pop de
; Nothing grows there.
	push de
	ld a, [wWildGenX]
	srl d
	add d
	ld d, a
	ld a, [wWildGenY]
	srl e
	add e
	ld e, a
	farcall WildClearHarvestBlock
	pop de
.outside
	pop bc
	ret

.FirstLooks:
for n, NUM_HOUSE_STYLES
	db BUILD_LOOK_HOUSE + n * NUM_HOUSE_PARTS
endr
	assert BUILD_LOOK_HOUSE + NUM_HOUSE_STYLES * NUM_HOUSE_PARTS <= $100

WildHouseStyles:
; for each biome where something can be built
	table_width 1
	db HOUSE_CLAY_TILES ; BIOME_GRASSLAND
	db HOUSE_CLAY_TILES ; BIOME_FOREST
	db HOUSE_SANDSTONE  ; BIOME_DESERT
	db HOUSE_SNOWY_LOGS ; BIOME_SNOWFIELD
	db HOUSE_CLAY_TILES ; BIOME_HIGHLANDS
	db HOUSE_SANDSTONE  ; BIOME_SAVANNA
	db HOUSE_CLAY_TILES ; BIOME_DEEP_FOREST
	db HOUSE_CLAY_TILES ; BIOME_SWAMP
	db HOUSE_CLAY_TILES ; BIOME_GRAVEYARD
	db HOUSE_SANDSTONE  ; BIOME_VOLCANO
	db HOUSE_SANDSTONE  ; BIOME_BEACH
	assert_table_length BIOME_BEACH + 1

WildChooseHouseSpot:
; Set the variables for house BUILD_* wWildBuildPiece in front of the player.
	ld a, [wWildBuildPiece]
	sub FIRST_BUILD_HOUSE - 1
	call WildGetHouseSize
	push af
	call GetFacingTileCoord
	ld a, [wPlayerDirection]
	and %1100
	assert DOWN == 0
	jr z, .down
	cp LEFT << 2
	jr z, .left
	cp RIGHT << 2
	jr z, .right
; up: the player is in front of the door
	jr .got_door

.down
	ld a, [wWildHouseHeight]
	dec a
	add e
	ld e, a
	jr .got_door

.left
	ld a, [wWildHouseWidth]
	ld b, a
	pop af
	push af
	add d
	inc a
	sub b
	ld d, a
	jr .got_door

.right
	pop af
	push af
	add d
	ld d, a
.got_door
	pop af
	jp WildSetHouseCorner

WildPlaceHouseScript:
	callasm WildPlaceHouse
	iffalse .Failed
	ifequal 2, .NoRoom
	ifequal 3, .TooMany
	ifequal 4, .InTheWay
	end

.Failed:
	sjump WildBuildFailedScript

.NoRoom:
	playsound SFX_WRONG
	opentext
	writetext .NoRoomText
	waitbutton
	closetext
	callasm WildLoadBuildCursor
	end

.InTheWay:
	playsound SFX_WRONG
	opentext
	writetext .InTheWayText
	waitbutton
	closetext
	callasm WildLoadBuildCursor
	end

.TooMany:
	playsound SFX_WRONG
	opentext
	writetext .TooManyText
	waitbutton
	closetext
	callasm WildLoadBuildCursor
	end

.NoRoomText:
	text "There isn't enough"
	line "open ground."
	done

.InTheWayText:
	text "Someone's standing"
	line "in the way."
	done

.TooManyText:
	text "You have {d:NUM_WILD_HOUSES} houses"
	line "already."
	done

WildPlaceHouse:
; Set wScriptVar to 1 if it worked, 0 if there are too many tiles, 2 if there's no open ground, 3 if
; there are too many houses, and 4 if a Pokemon is there.
	call WildChooseHouseSpot
	ld a, 2
	ld [wScriptVar], a
	call .CheckSpot
	ret nc
	call WildOpenHouses
	ld hl, sWildHouses
	ld bc, WILD_HOUSE_LENGTH
	ld d, NUM_WILD_HOUSES
.find_loop
	ld a, [hl]
	and a
	jr z, .found
	add hl, bc
	dec d
	jr nz, .find_loop
	call CloseSRAM
	ld a, 3
	jp .done

.found
	push hl
	call ByteFill ; bc = WILD_HOUSE_LENGTH, a = 0
	call .GetBiome
	push af
	ld a, [wWildHouseDoorX]
	ld d, a
	ld a, [wWildHouseDoorY]
	ld e, a
	call WildGetCell
	pop af
	ld b, a
	pop hl
	push hl
	ld a, [wWildBuildPiece]
	sub FIRST_BUILD_HOUSE - 1
	add a
	add a
	or c
	ld [hli], a
	assert WILD_HOUSE_KIND == 0 && WILD_HOUSE_X == 1 && WILD_HOUSE_Y == 2 && WILD_HOUSE_BIOME == 3
	ld a, d
	ld [hli], a
	ld a, e
	ld [hli], a
	ld [hl], b
	call CloseSRAM
	farcall WildGenerateMap
	ld a, [wWildBuildFlags]
	bit WILD_BUILD_FAILED_F, a
	jr nz, .too_many_tiles
	pop hl
	call WildPayForBuild
	ld de, SFX_PLACE_PUZZLE_PIECE_DOWN
	call PlaySFX
	call WildRedrawBuilds
	ld a, 1
	jr .done

.too_many_tiles
	call WildOpenHouses
	pop hl
	ld [hl], 0
	call CloseSRAM
	farcall WildGenerateMap
	call WildRedrawBuilds
	xor a
.done
	ld [wScriptVar], a
	ret

.CheckSpot:
; Return carry if the ground is free, and also in front of the door.
	ld a, [wWildHouseDoorX]
	ld d, a
	ld a, [wWildHouseDoorY]
	ld e, a
	inc e
	call GetCoordTileCollision_PreserveDE
	call WildIsOpenGround
	ret nc
	ld a, [wWildHouseTop]
	ld e, a
	ld a, [wWildHouseHeight]
	ld b, a
.row
	ld a, [wWildHouseLeft]
	ld d, a
	ld a, [wWildHouseWidth]
	ld c, a
.column
	push bc
	push de
	call WildIsSpotFree
	pop de
	pop bc
	ret nc
	inc d
	dec c
	jr nz, .column
	inc e
	dec b
	jr nz, .row
	scf
	ret

.GetBiome:
; Return the biome at the door in a. If the door is in another area, that's the player's.
	ld hl, wXCoord
	ld a, [hli]
	assert wXCoord == wYCoord + 1
	push af
	ld a, [wYCoord]
	push af
	ld a, [wWildHouseDoorX]
	sub 4
	cp WILDS_AREA_SIZE * 2
	jr nc, .got_place
	ld b, a
	ld a, [wWildHouseDoorY]
	sub 4
	cp WILDS_AREA_SIZE * 2
	jr nc, .got_place
	ld [wYCoord], a
	ld a, b
	ld [wXCoord], a
.got_place
	farcall WildUpdateBiome
	pop af
	ld [wYCoord], a
	pop af
	ld [wXCoord], a
	ld a, [wWildBiome]
	cp BIOME_BEACH + 1
	ret c
	xor a
	ret

GetCoordTileCollision_PreserveDE:
	push de
	call GetCoordTileCollision
	pop de
	ret

WildIsOpenGround:
; Return carry if something can be on a tile with collision a.
	and a
	assert COLL_FLOOR == 0
	jr z, .yes
	cp COLL_TALL_GRASS
	jr z, .yes
	and a
	ret
.yes
	scf
	ret

WildIsSpotFree:
; Return carry if nothing is in cell d, e. Set wScriptVar to 4 if someone is.
	call GetCoordTileCollision_PreserveDE
	call WildIsOpenGround
	ret nc
	push de
	xor a
	ldh [hMapObjectIndex], a
	farcall IsNPCAtCoord
	pop de
	jr nc, .nobody
	ld a, 4 ; for WildPlaceHouse
	ld [wScriptVar], a
	and a
	ret

.nobody
	push de
	farcall WildIsCampfireAt
	pop de
	jr c, .no
; paths, and doors
	call WildOpenHouses
	call WildFindHouseAt_KeepVariables
	jr c, .close
	call WildGetCell
	call WildOpenBuilds
	call WildFindBuild
.close
	call CloseSRAM
	ccf
	ret

.no
	and a
	ret

WildFindHouseAt_KeepVariables:
	ld hl, wWildHouseLeft
rept 3
	ld a, [hli]
	ld c, [hl]
	ld b, a
	inc hl
	push bc
endr
	call WildFindHouseAt
	ld hl, wWildHouseLeft + 5
	assert wWildHouseDoorY == wWildHouseLeft + 5
rept 3
	pop bc
	ld a, c
	ld [hld], a
	ld a, b
	ld [hld], a
endr
	ret

WildFindFacingHouse:
; Like WildFindHouseAt, for what's in front of the player. This opens SRAM.
	call GetFacingTileCoord
	call WildOpenHouses
	jp WildFindHouseAt

WildRemoveHouseScript:
	opentext
	writetext .Text
	yesorno
	closetext
	iffalse .End
	callasm WildRemoveHouse
.End:
	callasm WildLoadBuildCursor
	end

.Text:
	text "Take the house"
	line "down, with every-"
	cont "thing inside?"
	done

WildRemoveHouse:
; Take down the house in front of the player, and give back what it was made of.
	call WildFindFacingHouse
	jp nc, CloseSRAM
	ld a, [hl]
	ld [hl], 0
	srl a
	srl a
	add FIRST_BUILD_HOUSE - 1
	push af
	push hl
; Is the bed in there?
	call WildGetHouseIndex
	ld hl, sWildBedHouse
	cp [hl]
	jr nz, .not_bed
	ld [hl], 0
.not_bed
	pop hl
	ld bc, WILD_HOUSE_ROOM
	add hl, bc
	ld b, HOUSE_ROOM_WIDTH * HOUSE_ROOM_HEIGHT
.loop
	push bc
	call WildOpenHouses
	ld a, [hli]
	push hl
	call WildFindFurniture
	jr nc, .next
	and a ; only once for each
	jr nz, .next
	ld a, c
	call WildReturnMaterials
.next
	pop hl
	pop bc
	dec b
	jr nz, .loop
	pop af
	call WildReturnMaterials
	farcall WildGenerateMap
	ld de, SFX_STRENGTH
	call PlaySFX
	jp WildRedrawBuilds

WildGetHouseIndex:
; Return 1 to NUM_WILD_HOUSES in a for the house at hl.
	ld de, sWildHouses
	ld bc, WILD_HOUSE_LENGTH
	ld a, 1
.loop
	push af
	ld a, d
	cp h
	jr nz, .next
	ld a, e
	cp l
	jr z, .found
.next
	ld a, e
	add c
	ld e, a
	ld a, d
	adc b
	ld d, a
	pop af
	inc a
	cp NUM_WILD_HOUSES + 1
	jr nz, .loop
	xor a
	ret

.found
	pop af
	ret

WildCheckDoor::
; Return carry if the player has walked into the door of a house.
	call CheckWilds
	ret nc
	ld a, [wMapTileset]
	cp TILESET_WILDS
	jr nz, .no
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr z, .no
	call WildOpenHouses
	ld a, [wXCoord]
	add 4
	ld d, a
	ld a, [wYCoord]
	add 4
	ld e, a
	call WildFindHouseAt
	call CloseSRAM ; preserves f
	ret nc
	ld a, [wWildHouseDoorX]
	cp d
	jr nz, .no
	ld a, [wWildHouseDoorY]
	cp e
	jr nz, .no
	ld a, BANK(.Script)
	ld hl, .Script
	call CallScript
	scf
	ret

.no
	and a
	ret

.Script:
	playsound SFX_ENTER_DOOR
	callasm .Enter
	warpfacing UP, WILDS_HOUSE, 5, 7
	end

.Enter:
; The way out leads to the place in front of the door.
	ld a, [wXCoord]
	ld [wWildDungeonX], a
	ld a, [wYCoord]
	inc a
	ld [wWildDungeonY], a
	ld a, WILD_IN_HOUSE
	ld [wWildDungeonType], a
	ret

WildLeaveHouse::
; Called when the player takes a warp. If that's the one out of a house, put them in front of it.
	ld a, [wMapGroup]
	cp GROUP_WILDS
	ret nz
	ld a, [wMapNumber]
	cp MAP_WILDS
	ret nz
	ld hl, wWildDungeonType
	ld a, [hl]
	cp WILD_IN_HOUSE
	ret nz
	ld [hl], WILD_LEFT_HOUSE
	ld a, [wWildDungeonX]
	ld [wXCoord], a
	ld a, [wWildDungeonY]
	cp WILDS_AREA_SIZE * 2
	jr nz, .got_y
; It's in the next area.
	ld hl, wWildOriginY
	ld a, [hl]
	add WILDS_AREA_SIZE
	ld [hl], a
	xor a
.got_y
	ld [wYCoord], a
; Which map is that?
	ld a, [wWildOriginX]
	ld hl, wWildOriginY
	or [hl]
	ld a, MAP_WILDS
	jr nz, .got_map
	ld a, MAP_WILDS_CAMP
.got_map
	ld [wMapNumber], a
	ret

WildHasWarpCoords::
; Return carry if the player's coordinates have been set already, and there's no warp to get them from.
	ld a, [wMapGroup]
	cp GROUP_WILDS
	jr nz, .no
	ld a, [wMapNumber]
	cp MAP_WILDS_CAMP
	jr z, .surface
	cp MAP_WILDS
	jr nz, .no
.surface
	ld b, a
	ld hl, wWildDungeonType
	ld a, [hl]
	cp WILD_LEFT_HOUSE
	jr z, .left_house
	ld a, b
	cp MAP_WILDS
	jr nz, .no
	scf
	ret

.left_house
	ld [hl], 0
	scf
	ret

.no
	and a
	ret

WildUseBedSpawn::
; Called when the player is sent back to the camp. If they have slept in a bed that's still there, go
; there instead.
	ld a, [wMapGroup]
	cp GROUP_WILDS_CAMP
	ret nz
	ld a, [wMapNumber]
	cp MAP_WILDS_CAMP
	ret nz
	call WildOpenHouses
	ld a, [sWildBedHouse]
	and a
	jp z, CloseSRAM
	dec a
	ld hl, sWildHouses
	ld bc, WILD_HOUSE_LENGTH
	call AddNTimes
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	and -WILDS_AREA_SIZE
	ld [wWildOriginX], a
	ld a, b
	and WILDS_AREA_SIZE - 1
	srl c
	adc a
	ld [wWildDungeonX], a
	ld a, [hl]
	ld b, a
	and -WILDS_AREA_SIZE
	ld [wWildOriginY], a
	ld a, b
	and WILDS_AREA_SIZE - 1
	srl c
	adc a
	inc a
	ld [wWildDungeonY], a
	ld a, WILD_IN_HOUSE
	ld [wWildDungeonType], a
	ld a, MAP_WILDS_HOUSE
	ld [wMapNumber], a
	assert GROUP_WILDS_HOUSE == GROUP_WILDS_CAMP
	xor a
	ld [wWildDungeonFloor], a
	ld [wWildSky], a
	ld a, [sWildBedX]
	ld [wXCoord], a
	ld d, a
	ld a, [sWildBedY]
	ld [wYCoord], a
	ld e, a
	call CloseSRAM
; There may be something else there by now.
	push de
	call WildEnterRoom
	pop de
	call WildGetRoomCell
	cp ROOM_FLOOR
	ret z
	ld a, 5
	ld [wXCoord], a
	ld a, 7
	ld [wYCoord], a
	ret

WildEnterRoom:
; Set wWildHouse to the house the player is in, or 0 if it's gone.
	ld a, [wWildDungeonX]
	add 4
	ld d, a
	ld a, [wWildDungeonY]
	add 4 - 1
	ld e, a
	call WildOpenHouses
	call WildFindHouseAt
	call CloseSRAM
	jr c, .got_house
	ld hl, 0
.got_house
	ld a, l
	ld [wWildHouse], a
	ld a, h
	ld [wWildHouse + 1], a
	ret

; Inside

WildRoomCells:
; four tiles, collision
	table_width 5
	db $23, $22, $25, $15, COLL_WALL ; ROOM_TABLE_1
	db $22, $24, $15, $35, COLL_WALL ; ROOM_TABLE_2
	db $33, $32, $1c, $40, COLL_WALL ; ROOM_TABLE_3
	db $32, $34, $40, $1d, COLL_WALL ; ROOM_TABLE_4
	db $02, $03, $12, $13, COLL_FLOOR ; ROOM_STOOL
	db $28, $29, $38, $39, COLL_WALL ; ROOM_BED_1
	db $48, $49, $58, $59, COLL_WALL ; ROOM_BED_2
	db $11, $11, $20, $21, COLL_WALL ; ROOM_PC_1
	db $30, $31, $0c, $0d, COLL_WALL ; ROOM_PC_2
	db $80, $81, $82, $83, COLL_WALL ; ROOM_LINK
	db $0e, $0f, $1e, $1f, COLL_WALL ; ROOM_BOOKSHELF_1
	db $0e, $0f, $2e, $2f, COLL_WALL ; ROOM_BOOKSHELF_2
	db $2e, $2f, $18, $19, COLL_WALL ; ROOM_BOOKSHELF_3
	db $08, $09, $3a, $3b, COLL_WALL ; ROOM_BOOKSHELF_4
	db $11, $11, $06, $07, COLL_WALL ; ROOM_TV_1
	db $16, $17, $08, $09, COLL_WALL ; ROOM_TV_2
	db $44, $44, $44, $44, COLL_WALL ; ROOM_NOTHING
	db $11, $11, $11, $11, COLL_WALL ; ROOM_WALL
	db $2c, $2d, $11, $11, COLL_WALL ; ROOM_WINDOW
	db $01, $01, $01, $01, COLL_FLOOR ; ROOM_FLOOR
	db $04, $04, $14, $14, COLL_WARP_CARPET_DOWN ; ROOM_MAT
	assert_table_length NUM_ROOM_CELLS

WildFurniture:
; first cell, width, height, flags
	table_width 4
	db ROOM_TABLE_1,     2, 2, 0 ; BUILD_TABLE
	db ROOM_STOOL,       1, 1, 0 ; BUILD_STOOL
	db ROOM_BED_1,       1, 2, 0 ; BUILD_BED
	db ROOM_PC_1,        1, 2, FURNITURE_AT_WALL ; BUILD_PC
	db ROOM_LINK,        1, 1, 0 ; BUILD_LINK_MACHINE
	db ROOM_BOOKSHELF_1, 2, 2, FURNITURE_AT_WALL ; BUILD_BOOKSHELF
	db ROOM_TV_1,        1, 2, FURNITURE_AT_WALL ; BUILD_TV
	assert_table_length NUM_FURNITURE

WildFindFurniture:
; Return carry if cell ROOM_* a is furniture, with its BUILD_* in c, the number of the cell within it in
; a, and its entry in WildFurniture in hl. Preserves de.
	and a
	ret z
	cp ROOM_NOTHING
	ret nc
	ld b, a
	ld c, FIRST_BUILD_FURNITURE + NUM_FURNITURE - 1
	ld hl, WildFurniture + (NUM_FURNITURE - 1) * 4
.loop
	ld a, b
	sub [hl]
	jr nc, .found
	dec hl
	dec hl
	dec hl
	dec hl
	dec c
	jr .loop

.found
	scf
	ret

WildGetRoomCell:
; Return ROOM_* of cell d, e of the room in a, and its address in hl (0 if there's no house). Preserves
; bc and de.
	push bc
	ld hl, 0
	ld a, d
	cp HOUSE_ROOM_WIDTH
	jp nc, .nothing
	ld a, e
	cp HOUSE_ROOM_HEIGHT
	jp nc, .nothing
	ld hl, wWildHouse
	ld a, [hli]
	ld h, [hl]
	ld l, a
	or h
	ld b, 1 ; the smallest
	jr z, .got_size
	call WildOpenHouses
	ld b, [hl]
	srl b
	srl b
	push bc
	ld bc, WILD_HOUSE_ROOM
	add hl, bc
	ld a, e
	ld c, HOUSE_ROOM_WIDTH
	ld b, 0
	call AddNTimes
	ld c, d
	add hl, bc
	pop bc
	ld a, [hl]
	call CloseSRAM ; preserves a
	and a
	jr nz, .got_cell
.got_size
; The room is one cell wider on each side, and one higher, in the next larger house.
	ld a, NUM_HOUSE_SIZES
	sub b
	ld b, a
	ld a, d
	cp b
	jr c, .nothing
	ld a, HOUSE_ROOM_WIDTH - 1
	sub d
	cp b
	jr c, .nothing
	ld a, e
	cp b
	jr c, .nothing
	jr z, .wall
	cp HOUSE_ROOM_HEIGHT - 1
	jr nz, .floor
	ld a, d
	cp 5
	jr z, .mat
	cp 6
	jr z, .mat
.floor
	ld a, ROOM_FLOOR
	jr .got_cell

.mat
	ld a, ROOM_MAT
	jr .got_cell

.wall
	ld a, d
	and 3
	cp 3
	ld a, ROOM_WINDOW
	jr z, .got_cell
	ld a, ROOM_WALL
	jr .got_cell

.nothing
	ld a, ROOM_NOTHING
.got_cell
	pop bc
	ret

WildMakeRoom::
; Called when a map that isn't in the wilds has been loaded. Make the blocks for the inside of a house.
	call WildIsInHouse
	ret nc
	call WildEnterRoom
	; fallthrough

WildMakeRoomBlocks:
; block 0, which is all around
	lb de, -HOUSE_ROOM_WIDTH, -HOUSE_ROOM_HEIGHT
	ld bc, wHouseMetatiles
	call .Cells
	ld a, 1
	ld hl, wOverworldMapBlocks + MAP_CONNECTION_PADDING_WIDTH * (WILDS_HOUSE_WIDTH + 2 * MAP_CONNECTION_PADDING_WIDTH) + MAP_CONNECTION_PADDING_WIDTH
	ld e, 0
.row
	ld d, 0
.column
	ld [hli], a
	push af
	push hl
	push de
	call .Block
	pop de
	pop hl
	pop af
	inc a
	inc d
	inc d
	push af
	ld a, d
	cp HOUSE_ROOM_WIDTH
	jr z, .next_row
	pop af
	jr .column

.next_row
	ld bc, 2 * MAP_CONNECTION_PADDING_WIDTH
	add hl, bc
	pop af
	inc e
	inc e
	push af
	ld a, e
	cp HOUSE_ROOM_HEIGHT
	jr z, .done
	pop af
	jr .row

.done
	pop af
	ret

.Block:
; Make block a from the four cells from d, e.
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld bc, wHouseMetatiles
	add hl, bc
	ld b, h
	ld c, l
.Cells:
; bc = the metatile
	call .Cell
	inc d
	inc bc
	inc bc
	call .Cell
	dec d
	inc e
	ld hl, 2 * METATILE_WIDTH - 2
	add hl, bc
	ld b, h
	ld c, l
	call .Cell
	inc d
	inc bc
	inc bc
	; fallthrough

.Cell:
; Put cell d, e at bc.
	call WildGetRoomCell
	push de
	push bc
	ld hl, WildRoomCells - 5
	ld bc, 5
	call AddNTimes
	pop bc
	push bc
	ld a, [hli]
	ld [bc], a
	inc bc
	ld a, [hli]
	ld [bc], a
	inc bc
	inc bc
	inc bc
	ld a, [hli]
	ld [bc], a
	inc bc
	ld a, [hli]
	ld [bc], a
	pop bc
	push bc
	push hl
; The offset in wHouseMetatiles is 16 * block + 8 * row + 2 * column, and the one in wHouseCollision is
; 4 * block + 2 * row + column.
	ld hl, -wHouseMetatiles
	add hl, bc
	ld a, l
	and 2
	rrca
	ld e, a
	ld a, l
	and 8
	rrca
	rrca
	or e
	ld e, a
	ld a, l
	and $f0
	ld l, a
rept 2
	srl h
	rr l
endr
	ld d, 0
	add hl, de
	ld de, wHouseCollision
	add hl, de
	ld d, h
	ld e, l
	pop hl
	ld a, [hl]
	ld [de], a
	pop bc
	pop de
	ret

WildGetFacingRoomCell:
; Return ROOM_* in front of the player in a, and its coordinates in d, e.
	call GetFacingTileCoord
	ld a, d
	sub 4
	ld d, a
	ld a, e
	sub 4
	ld e, a
	jp WildGetRoomCell

WildGetFurniture:
; Set the variables for furniture BUILD_* a. Return its first cell in c and its flags in b.
	sub FIRST_BUILD_FURNITURE
	ld c, a
	ld b, 0
	ld hl, WildFurniture
rept 4
	add hl, bc
endr
	ld c, [hl]
	inc hl
	ld a, [hli]
	ld [wWildHouseWidth], a
	ld a, [hli]
	ld [wWildHouseHeight], a
	ld b, [hl]
	ret

WildChooseFurnitureSpot:
; Set the variables for furniture wWildBuildPiece in front of the player. Return what WildGetFurniture
; does.
	ld a, [wWildBuildPiece]
	call WildGetFurniture
	push bc
	call WildGetFacingRoomCell
	ld a, [wPlayerDirection]
	and %1100
	ld c, a
; It starts at the cell in front of the player, or ends there.
	cp LEFT << 2
	ld a, d
	jr nz, .got_left
	ld hl, wWildHouseWidth
	inc a
	sub [hl]
.got_left
	ld [wWildHouseLeft], a
	ld a, c
	and a
	assert DOWN == 0
	ld a, e
	jr z, .got_top
	ld hl, wWildHouseHeight
	inc a
	sub [hl]
.got_top
	ld [wWildHouseTop], a
	pop bc
	ret

WildTryFurniture:
; Called when the player presses A in the building mode. Return the script in hl.
	call WildGetFacingRoomCell
	call WildFindFurniture
	ld hl, .RemoveScript
	ret c
	call .CheckSpot
	ld hl, .AtWallScript
	bit 0, a
	ret nz
	and a
	ld hl, .NoRoomScript
	ret nz
	call WildCheckBuildMaterials
	ld hl, .PlaceScript
	ret c
	ld hl, WildNoBuildMaterialsScript
	ret

.CheckSpot:
; Return 0 in a if there's room, 1 if there isn't and this has to be at the wall, or else 2.
	call WildChooseFurnitureSpot
	ld a, b
	and FURNITURE_AT_WALL
	ld a, ROOM_FLOOR
	jr z, .got_first_row
	ld a, ROOM_WALL
.got_first_row
	ld c, a
	ld a, [wWildHouseTop]
	ld e, a
	ld a, [wWildHouseHeight]
	ld b, a
.row
	push bc
	ld a, [wWildHouseLeft]
	ld d, a
	ld a, [wWildHouseWidth]
	ld b, a
.column
	call WildGetRoomCell
	cp ROOM_WINDOW
	jr nz, .got_cell
	ld a, ROOM_WALL
.got_cell
	cp c
	jr nz, .not_free
	inc d
	dec b
	jr nz, .column
	pop bc
	ld c, ROOM_FLOOR
	inc e
	dec b
	jr nz, .row
	xor a
	ret

.not_free
	ld a, c
	pop hl
	cp ROOM_WALL
	ld a, 1
	ret z
	inc a
	ret

.NoRoomScript:
	playsound SFX_WRONG
	end

.AtWallScript:
	playsound SFX_WRONG
	opentext
	writetext .AtWallText
	waitbutton
	closetext
	callasm WildLoadBuildCursor
	end

.AtWallText:
	text "That goes at the"
	line "back wall. Stand"
	cont "one step from it."
	done

.PlaceScript:
	callasm .Place
	end

.RemoveScript:
	callasm .Remove
	end

.Place:
	call WildChooseFurnitureSpot
	ld a, c
	call .Fill
	call WildPayForBuild
	ld de, SFX_PLACE_PUZZLE_PIECE_DOWN
.redraw
	call PlaySFX
	call WildMakeRoomBlocks
	jp WildRedrawBuilds

.Remove:
	call WildGetFacingRoomCell
	call WildFindFurniture
	ret nc
	push bc
	push af
	ld a, c
	call WildGetFurniture
	pop af
; Find its first cell.
.find_loop
	ld hl, wWildHouseWidth
	cp [hl]
	jr c, .got_row
	sub [hl]
	dec e
	jr .find_loop

.got_row
	ld b, a
	ld a, d
	sub b
	ld [wWildHouseLeft], a
	ld a, e
	ld [wWildHouseTop], a
	xor a
	call .Fill
	pop bc
	ld a, c
	call WildReturnMaterials
	ld de, SFX_STRENGTH
	jr .redraw

.Fill:
; Fill the cells of the furniture with a and those after it, or with 0.
	ld c, a
	ld a, [wWildHouseTop]
	ld e, a
	ld a, [wWildHouseHeight]
	ld b, a
.fill_row
	push bc
	ld a, [wWildHouseLeft]
	ld d, a
	ld a, [wWildHouseWidth]
	ld b, a
.fill_column
	call WildGetRoomCell
	ld a, h
	or l
	jr z, .no_house
	call WildOpenHouses
	ld [hl], c
	call CloseSRAM
.no_house
	ld a, c
	and a
	jr z, .next
	inc c
.next
	inc d
	dec b
	jr nz, .fill_column
	ld a, c
	pop bc
	ld c, a
	inc e
	dec b
	jr nz, .fill_row
	ret

WildUseFurniture:
; Called when the player presses A inside of a house. Return carry if there's something that does
; something.
	call WildGetFacingRoomCell
	call WildFindFurniture
	ret nc
	ld a, c
	ld hl, .PCScript
	cp BUILD_PC
	jr z, .script
	ld hl, .LinkScript
	cp BUILD_LINK_MACHINE
	jr z, .script
	ld hl, .BookshelfScript
	cp BUILD_BOOKSHELF
	jr z, .script
	ld hl, .TVScript
	cp BUILD_TV
	jr z, .script
	cp BUILD_BED
	jr z, .bed
	and a
	ret

.bed
; The player will wake up here after losing a battle.
	ld hl, wWildHouse
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call WildGetHouseIndex
	call WildOpenHouses
	ld [sWildBedHouse], a
	ld a, [wXCoord]
	ld [sWildBedX], a
	ld a, [wYCoord]
	ld [sWildBedY], a
	call CloseSRAM
	ld a, BANK(WildBedScript)
	ld hl, WildBedScript
	jr .got_script
.script
	ld a, BANK(.PCScript)
.got_script
	call CallScript
	scf
	ret

.PCScript:
	jumpstd PCScript

.BookshelfScript:
	jumpstd PictureBookshelfScript

.TVScript:
	opentext
	writetext .TVText
	waitbutton
	closetext
	end

.TVText:
	text "There's nothing"
	line "on but static."
	done

.LinkScript:
	opentext
	writetext .LinkText
	yesorno
	closetext
	iffalse .End
	callasm .EnterCableClub
	playsound SFX_WARP_TO
	warpfacing UP, POKECENTER_2F, 1, 6
.End:
	end

.EnterCableClub:
; The way out leads to the door of the house.
	ld a, 1
	ld [wBackupWarpNumber], a
	ld a, GROUP_WILDS_HOUSE
	ld [wBackupMapGroup], a
	ld a, MAP_WILDS_HOUSE
	ld [wBackupMapNumber], a
	ret

.LinkText:
	text "It's linked to the"
	line "CABLE CLUB."

	para "Go there to trade"
	line "or battle?"
	done
