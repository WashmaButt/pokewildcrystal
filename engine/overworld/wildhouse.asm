; Houses that the player can build on the surface, and enter.
;
; They consist of parts in sWildBuilds, like fences: roof, wall, window and door, in one of the styles
; HOUSE_*. A whole house only puts several of these there.
;
; A part is inside of the building if it's a roof, or if there are only parts above it until a roof.
; A door that isn't is only an opening in a wall. All parts inside that touch each other are one
; building, and its room has the same shape: each part is a block. The room is on the map WILDS_HOUSE,
; which is made when the player enters. Its blocks, with their metatiles and collision, and its warps
; are in WRAM instead of in the ROM. If the building is larger than the map, the room shows the part of
; it that's around the door.
;
; Furniture is in sWildFurniture, with its place in the world. So it stays where it is when the player
; adds something to the building.
; That's a working copy, like sWildBuilds.

WildOpenHouses:
	push af
	ld a, BANK(sWildFurniture)
	call OpenSRAM
	pop af
	ret

WildClearHouses::
	call WildOpenHouses
	ld hl, sWildFurniture
	ld bc, WILD_HOUSES_SIZE
	xor a
	call ByteFill
	jp CloseSRAM

WildSaveHouses::
	call WildOpenHouses
	assert BANK(sWildFurniture) == BANK(sSavedWildFurniture)
	ld hl, sWildFurniture
	ld de, sSavedWildFurniture
	ld bc, WILD_HOUSES_SIZE
	call CopyBytes
	ld bc, WILD_HOUSES_CHECK_VALUE
	call WildGetHousesCheck
	ld a, c
	ld [sSavedWildHousesCheck], a
	ld a, b
	ld [sSavedWildHousesCheck + 1], a
	jp CloseSRAM

WildLoadHouses::
; Called after WildLoadBuilds.
	call WildClearHouses
	ld bc, WILD_HOUSES_CHECK_VALUE
	call WildGetHousesCheck
	call WildOpenHouses
	ld hl, sSavedWildHousesCheck
	call .Compare
	jr nz, .older
	ld hl, sSavedWildFurniture
	ld de, sWildFurniture
	ld bc, WILD_HOUSES_SIZE
	call CopyBytes
	jp CloseSRAM

.older
; The materials were somewhere else.
	call WildOpenBuilds
	ld a, [sOldWildWood]
	ld b, a
	ld a, [sOldWildStone]
	ld c, a
	call WildAddMaterials
	call WildReturnOldBuilds
	ld bc, OLD_WILD_HOUSES_CHECK_VALUE
	call WildGetHousesCheck
	call WildOpenHouses
	ld hl, sOldSavedWildHousesCheck
	call .Compare
	call z, WildConvertOldHouses
	jp CloseSRAM

.Compare:
	ld a, [hli]
	cp c
	ret nz
	ld a, [hl]
	cp b
	ret

WildGetHousesCheck:
; Turn the value bc into what's in the save. Another game may have been in there, so this depends on
; the player.
	ld a, [wPlayerID]
	xor c
	ld c, a
	ld a, [wPlayerID + 1]
	xor b
	ld b, a
	ret

WildConvertOldHouses:
; Build the houses of an older version out of parts, and give back what their furniture had cost.
	ld a, [wWildOriginX]
	push af
	ld a, [wWildOriginY]
	push af
	ld hl, sOldSavedWildHouses
	ld a, NUM_OLD_WILD_HOUSES
.loop
	push af
	call WildOpenHouses
	push hl
	ld a, [hli]
	and a
	jr z, .next
	ld c, a
	ld a, [hli]
	ld [wWildOriginX], a
	ld a, [hli]
	ld [wWildOriginY], a
	ld b, [hl] ; biome
	inc hl
	push hl
; the door, if the area started at its block
	ld a, c
	and 1
	add 4
	ld d, a
	ld a, c
	srl a
	and 1
	add 4
	ld e, a
	ld a, c
	srl a
	srl a
	call WildGetHouseSize
	push bc
	call WildSetHouseCorner
	pop bc
	ld a, b
	cp BIOME_BEACH + 1
	jr c, .got_biome
	xor a
.got_biome
	call WildGetBiomeStyle
	call WildStampHouse
	pop hl
	ld b, OLD_HOUSE_ROOM_SIZE
.furniture_loop
	push bc
	call WildOpenHouses
	ld a, [hli]
	push hl
	call WildFindFurniture
	jr nc, .next_furniture
	and a ; only once for each
	jr nz, .next_furniture
	ld a, c
	call WildReturnMaterials
.next_furniture
	pop hl
	pop bc
	dec b
	jr nz, .furniture_loop
.next
	pop hl
	ld bc, OLD_WILD_HOUSE_LENGTH
	add hl, bc
	pop af
	dec a
	jr nz, .loop
	pop af
	ld [wWildOriginY], a
	pop af
	ld [wWildOriginX], a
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

.Sizes: ; width, height, parts, column of the door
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

.Small: ; costs: see WildBuildCosts
	db BUILD_ROOF,   BUILD_ROOF,   BUILD_ROOF
	db BUILD_ROOF,   BUILD_ROOF,   BUILD_ROOF
	db BUILD_WALL,   BUILD_DOOR,   BUILD_WALL
.Medium:
	db BUILD_ROOF,   BUILD_ROOF,   BUILD_ROOF,   BUILD_ROOF
	db BUILD_ROOF,   BUILD_ROOF,   BUILD_ROOF,   BUILD_ROOF
	db BUILD_WALL,   BUILD_DOOR,   BUILD_WINDOW, BUILD_WALL
.Large:
	db BUILD_ROOF,   BUILD_ROOF,   BUILD_ROOF,   BUILD_ROOF,   BUILD_ROOF
	db BUILD_ROOF,   BUILD_ROOF,   BUILD_ROOF,   BUILD_ROOF,   BUILD_ROOF
	db BUILD_WALL,   BUILD_WINDOW, BUILD_WALL,   BUILD_WINDOW, BUILD_WALL
	db BUILD_WALL,   BUILD_WALL,   BUILD_DOOR,   BUILD_WALL,   BUILD_WALL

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

WildStampHouse:
; Add the parts of the house in the variables to sWildBuilds, in style a. Return carry if there was room
; for all.
	add a
	add a
	assert NUM_HOUSE_PARTS == 1 << 2
	ld b, a
	call WildOpenBuilds
	ld a, [wWildHouseTop]
	ld e, a
	ld a, [wWildHouseHeight]
	ld c, a
.row
	push bc
	ld a, [wWildHouseLeft]
	ld d, a
	ld a, [wWildHouseWidth]
	ld c, a
.column
	push bc
	push de
	ld hl, wWildHousePart
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [hli]
	add b
	add a
	add a
	ld b, a
	ld a, l
	ld [wWildHousePart], a
	ld a, h
	ld [wWildHousePart + 1], a
	call WildGetCell ; preserves b
	ld a, b
	or c
	call WildAddBuild
	pop de
	pop bc
	jr nc, .full
	inc d
	dec c
	jr nz, .column
	pop bc
	inc e
	dec c
	jr nz, .row
	call CloseSRAM
	scf
	ret

.full
	pop bc
	call CloseSRAM
	and a
	ret

WildAddBuild:
; Add an entry with the first byte a and block d, e to sWildBuilds. Return carry if there was room. SRAM
; has to be open.
	push af
	call WildFindFreeBuild
	jr nc, .full
	pop af
	ld [hli], a
	assert WILD_BUILD_KIND == 0 && WILD_BUILD_X == 1 && WILD_BUILD_Y == 2
	ld a, d
	ld [hli], a
	ld [hl], e
	scf
	ret

.full
	pop af
	and a
	ret

WildUnstampHouse:
; Remove all pieces from the place of the house in the variables.
	call WildOpenBuilds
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
	push bc
	push de
	call WildGetCell
	call WildFindBuild
	jr nc, .next
	ld [hl], 0
.next
	pop de
	pop bc
	inc d
	dec b
	jr nz, .column
	pop bc
	inc e
	dec b
	jr nz, .row
	jp CloseSRAM

WildGetBiomeStyle:
; Return the style of houses in biome a in a. Preserves the other registers.
	push hl
	push bc
	ld c, a
	ld b, 0
	ld hl, WildHouseStyles
	add hl, bc
	ld a, [hl]
	pop bc
	pop hl
	ret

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

WildGetBuildStyle:
; Return the HOUSE_* for a part at map coordinates d, e in a. Preserves de.
	ld a, [wWildBuildStyle]
	cp NUM_HOUSE_STYLES + 1
	jr nc, .auto
	and a
	jr z, .auto
	dec a
	ret

.auto
; It's the same as next to it. Otherwise, it depends on the biome.
	dec e
	call .Look
	inc e
	ret c
	inc e
	call .Look
	dec e
	ret c
	dec d
	call .Look
	inc d
	ret c
	inc d
	call .Look
	dec d
	ret c

; the biome there, or if that's in another area, the player's
	ld a, [wXCoord]
	push af
	ld a, [wYCoord]
	push af
	push de
	ld a, d
	sub 4
	cp WILDS_AREA_SIZE * 2
	jr nc, .got_place
	ld b, a
	ld a, e
	sub 4
	cp WILDS_AREA_SIZE * 2
	jr nc, .got_place
	ld [wYCoord], a
	ld a, b
	ld [wXCoord], a
.got_place
	farcall WildUpdateBiome
	pop de
	pop af
	ld [wYCoord], a
	pop af
	ld [wXCoord], a
	ld a, [wWildBiome]
	cp BIOME_BEACH + 1
	jr c, WildGetBiomeStyle
	xor a
	jr WildGetBiomeStyle

.Look:
; Return carry and the style in a if there's a part at d, e.
	push de
	call WildGetCell
	call WildOpenBuilds
	call WildFindBuild
	call CloseSRAM ; preserves af
	pop de
	ret nc
	sub FIRST_BUILD_PART
	cp NUM_HOUSE_STYLES * NUM_HOUSE_PARTS
	ret nc
	srl a
	srl a
	scf
	ret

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

.NoRoomText:
	text "There isn't enough"
	line "open ground."
	done

.InTheWayText:
	text "Someone's standing"
	line "in the way."
	done

WildPlaceHouse:
; Set wScriptVar to 1 if it worked, 0 if there are too many pieces or tiles, 2 if there's no open ground,
; and 4 if a Pokemon is there.
	call WildChooseHouseSpot
	ld a, 2
	ld [wScriptVar], a
	call .CheckSpot
	ret nc
	ld a, [wWildHouseDoorX]
	ld d, a
	ld a, [wWildHouseDoorY]
	ld e, a
	call WildGetBuildStyle
	call WildStampHouse
	jr nc, .failed
	farcall WildGenerateMap
	ld a, [wWildBuildFlags]
	bit WILD_BUILD_FAILED_F, a
	jr nz, .failed
	call WildPayForBuild
	ld de, SFX_PLACE_PUZZLE_PIECE_DOWN
	call PlaySFX
	call WildRedrawBuilds
	ld a, 1
	jr .done

.failed
	call WildUnstampHouse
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
	push de
	call WildGetCell
	call WildOpenBuilds
	call WildFindBuild
	call CloseSRAM ; preserves f
	pop de
	ccf
	ret

.no
	and a
	ret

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
	text "Take the building"
	line "down, with every-"
	cont "thing inside?"
	done

WildIsFacingHouse:
; Return carry if what's in front of the player is inside of a building.
	call WildGetFacingCell
	; fallthrough

WildIsInsidePart:
; Return carry if cell c of block d, e is a part inside of a building. Preserves c and de.
	push de
	push bc
	call WildOpenBuilds
.loop
	call WildFindBuild ; preserves c and de
	jr nc, .no
	sub FIRST_BUILD_PART
	cp NUM_HOUSE_STYLES * NUM_HOUSE_PARTS
	jr nc, .no
	and NUM_HOUSE_PARTS - 1
	assert BUILD_ROOF == FIRST_BUILD_PART
	jr z, .yes
; up
	ld a, c
	xor 1 << 1
	ld c, a
	bit 1, c
	jr z, .loop
	dec e
	jr .loop

.yes
	scf
	jr .done
.no
	and a
.done
	call CloseSRAM
	pop bc
	pop de
	ret

WildRemoveHouse:
; Take down the building in front of the player, and give back what it was made of.
	call WildGetFacingCell
	call WildMapBuilding
	ret nc
	call WildOpenBuilds
	ld hl, sWildBuilds
	ld bc, NUM_WILD_BUILDS
.loop
	ld a, [hl]
	and a
	jr z, .next
	push bc
	push hl
	call .Check
	pop hl
	pop bc
.next
	inc hl
	inc hl
	inc hl
	assert WILD_BUILD_LENGTH == 3
	dec bc
	ld a, b
	or c
	jr nz, .loop
; and the furniture
	call WildOpenHouses
	ld hl, sWildFurniture
	ld bc, NUM_WILD_FURNITURE
.furniture_loop
	push bc
	push hl
	call .CheckFurniture
	pop hl
	pop bc
	inc hl
	inc hl
	inc hl
	assert WILD_FURNITURE_LENGTH == 3
	dec bc
	ld a, b
	or c
	jr nz, .furniture_loop
	call CloseSRAM
	farcall WildGenerateMap
	ld de, SFX_STRENGTH
	call PlaySFX
	jp WildRedrawBuilds

.Check:
; Remove the entry at hl if it belongs to the building.
	push hl
	call WildGetBuildGridCell
	call .IsInBuilding
	pop hl
	ret nc
	ld a, [hl]
	ld [hl], 0
	srl a
	srl a
	call WildReturnMaterials
	jp WildOpenBuilds

.CheckFurniture:
; Likewise for furniture. Its first cell is enough.
	push hl
	inc hl
	inc hl
	assert WILD_FURNITURE_KIND == 2
	ld a, [hld]
	dec hl
	and a
	jr z, .no_furniture
; There are two cells of the room for each one of the building.
	ld b, a
	rrca
	and 1
	ld c, a
	ld a, b
	rrca
	rrca
	and 1 << 1
	or c
	call WildGetGridCell
	call .IsInBuilding
.no_furniture
	pop hl
	ret nc
	inc hl
	inc hl
	jp WildReturnFurnitureEntry

.IsInBuilding:
; Return carry if there was carry, and column d, row e of the grid belongs to the building.
	ret nc
	call WildGetGridAddress
	ld a, BANK(wWildBuildGrid)
	ldh [rWBK], a
	ld a, [hl]
	ld b, a
	ld a, 1
	ldh [rWBK], a
	bit HOUSE_CELL_IN_BUILDING_F, b
	scf
	ret nz
	and a
	ret

WildRemovePart:
; Remove the piece in cell c of block d, e. Parts below it may not be inside of a building
; anymore, so give back the furniture there, too.
	push bc
	push de
	call WildIsInsidePart
	pop de
	pop bc
	push af
	push bc
	push de
	call WildOpenBuilds
	call WildFindBuild
	call WildRemoveBuildEntry
	pop de
	pop bc
	pop af
	ret nc
.loop
; down
	ld a, c
	xor 1 << 1
	ld c, a
	bit 1, c
	jr nz, .got_cell
	inc e
.got_cell
	call WildOpenBuilds
	call WildFindBuild
	call CloseSRAM ; preserves af
	ret nc
	sub FIRST_BUILD_PART
	cp NUM_HOUSE_STYLES * NUM_HOUSE_PARTS
	ret nc
	and NUM_HOUSE_PARTS - 1
	assert BUILD_ROOF == FIRST_BUILD_PART
	ret z
	push bc
	push de
	call WildReturnCellFurniture
	pop de
	pop bc
	jr .loop

WildRemoveBuildEntry:
; Remove the piece at hl. Give back what it was made of, and the furniture there.
	ld a, [hl]
	ld [hl], 0
	inc hl
	ld d, [hl]
	inc hl
	ld e, [hl]
	ld c, a
	srl a
	srl a
	push bc
	push de
	push af
	call WildReturnMaterials
	pop af
	pop de
	pop bc
	sub FIRST_BUILD_PART
	cp NUM_HOUSE_STYLES * NUM_HOUSE_PARTS
	ret nc
	; fallthrough

WildReturnCellFurniture:
; Cell c (bits 0 and 1) of block d, e isn't there anymore. Give back the furniture that was on it, or on
; the row below, where there's a wall now. Preserves c and de.
	push bc
	call WildOpenHouses
; Count from the block before, like .IsThere does. The 2 is for how it compares.
	ld a, c
	and 1
	add a
	add 4 + 2
	ld [wWildHouseLeft], a
	ld a, c
	and 1 << 1
	add 4 + 2
	ld [wWildHouseTop], a
	ld hl, sWildFurniture + WILD_FURNITURE_KIND
	ld bc, NUM_WILD_FURNITURE
.loop
	ld a, [hl]
	and a
	jr nz, .check
.next
	inc hl
	inc hl
	inc hl
	assert WILD_FURNITURE_LENGTH == 3
	dec bc
	ld a, b
	or c
	jr nz, .loop
	pop bc
	jp CloseSRAM

.check
	push hl
	push bc
	call .IsThere
	pop bc
	pop hl
	jr nc, .next
	push hl
	push bc
	push de
	call WildReturnFurnitureEntry
	pop de
	pop bc
	pop hl
	jr .next

.IsThere:
; Return carry if furniture hl reaches the cell. Preserves de.
	push de
	ld a, [hld]
	push af
	assert WILD_FURNITURE_Y == WILD_FURNITURE_X + 1 && WILD_FURNITURE_KIND == WILD_FURNITURE_X + 2
; Is it in one of the blocks around that one? If so, count from the first of those.
	ld a, [hld]
	sub e
	inc a
	cp 3
	jr nc, .too_far
	add a
	add a
	ld e, a
	ld a, [hl]
	sub d
	inc a
	cp 3
	jr nc, .too_far
	add a
	add a
	ld d, a
	pop af
	ld l, a
	and %11
	add d
	ld d, a
	ld a, l
	rrca
	rrca
	and %11
	add e
	ld e, a
	ld a, l
	swap a
	and $f
	call WildGetFurnitureEntry
	inc hl
	ld a, [wWildHouseLeft]
	sub d
	dec a
	ld d, a
	ld a, [hli] ; width
	cp d
	jr c, .no
	ld a, [wWildHouseTop]
	sub e
	ld e, a
	ld a, [hl] ; height
	inc a
	cp e
.no
	ccf
	pop de
	ret

.too_far
	pop af
	pop de
	and a
	ret

WildReturnFurnitureEntry:
; Remove the furniture whose WILD_FURNITURE_KIND is at hl, and give back what it was made of.
	ld a, [hl]
	ld [hl], 0
	swap a
	and $f
	add FIRST_BUILD_FURNITURE - 1
	call WildReturnMaterials
	jp WildOpenHouses

; The building

	const_def 6
	const HOUSE_CELL_IN_BUILDING_F ; 6: connected with the first one
	const HOUSE_CELL_INSIDE_F      ; 7
DEF BUILDING_GRID_X EQU 16 ; blocks before the first one
DEF BUILDING_GRID_Y EQU 12

WildGetBuildGridCell:
; Return carry if the entry of sWildBuilds at hl is in the grid, with its column in d and its row in e.
; Preserves bc.
	ld a, [hli]
	; fallthrough

WildGetGridCell:
; Likewise for cell a (bits 0 and 1) of the block whose coordinates are at hl.
	push af
	ld a, [wWildGenX]
	ld d, a
	ld a, [hli]
	sub d
	cp WILD_BUILD_GRID_WIDTH / 2
	jr nc, .no
	ld d, a
	ld a, [wWildGenY]
	ld e, a
	ld a, [hl]
	sub e
	cp (WILD_BUILD_GRID_HEIGHT + 1) / 2
	jr nc, .no
	ld e, a
	pop af
	srl a
	rl d
	srl a
	rl e
	ld a, e
	cp WILD_BUILD_GRID_HEIGHT
	ret

.no
	pop af
	and a
	ret

WildGetGridAddress:
; Return the address of column d and row e of wWildBuildGrid in hl. Preserves the other registers.
	push af
	ld a, e
	rrca
	rrca
	ld l, a
	and %00111111
	add HIGH(wWildBuildGrid)
	ld h, a
	ld a, l
	and %11000000
	or d
	ld l, a
	pop af
	ret

WildMapBuilding:
; Put the parts around cell c of block d, e in wWildBuildGrid: BUILD_* - FIRST_BUILD_PART + 1, and the
; bits above. If the cell is inside of a building, find all of it, set wWildBuildingLeft and so on, and
; return carry.
	push bc
	ld a, d
	sub BUILDING_GRID_X
	ld [wWildGenX], a
	ld a, e
	sub BUILDING_GRID_Y
	ld [wWildGenY], a
	ld a, BANK(wWildBuildGrid)
	ldh [rWBK], a
	ld hl, wWildBuildGrid
	ld bc, WILD_BUILD_GRID_SIZE
	xor a
	call ByteFill
	ld a, 1
	ldh [rWBK], a

	call WildOpenBuilds
	ld hl, sWildBuilds
	ld bc, NUM_WILD_BUILDS
.build_loop
	ld a, [hl]
	cp FIRST_BUILD_PART << 2
	jr c, .next_build
	push bc
	push hl
	srl a
	srl a
	sub FIRST_BUILD_PART
	and NUM_HOUSE_PARTS - 1
	inc a
	ld c, a
	call WildGetBuildGridCell
	call c, WildSetGridCell
	pop hl
	pop bc
.next_build
	inc hl
	inc hl
	inc hl
	assert WILD_BUILD_LENGTH == 3
	dec bc
	ld a, b
	or c
	jr nz, .build_loop
	call CloseSRAM

	ld a, BANK(wWildBuildGrid)
	ldh [rWBK], a
; What's inside?
	ld hl, wWildBuildGrid
	ld de, wWildBuildGrid - WILD_BUILD_GRID_WIDTH
	ld bc, WILD_BUILD_GRID_SIZE
.inside_loop
	ld a, [hl]
	and a
	jr z, .next_cell
	dec a
	assert BUILD_ROOF == FIRST_BUILD_PART
	jr z, .inside
	ld a, d
	cp HIGH(wWildBuildGrid)
	jr c, .next_cell
	ld a, [de]
	bit HOUSE_CELL_INSIDE_F, a
	jr z, .next_cell
.inside
	set HOUSE_CELL_INSIDE_F, [hl]
.next_cell
	inc hl
	inc de
	dec bc
	ld a, b
	or c
	jr nz, .inside_loop

; Start with the first one.
	pop bc
	ld a, c
	and 1
	add BUILDING_GRID_X * 2
	ld d, a
	srl c
	ld a, c
	and 1
	add BUILDING_GRID_Y * 2
	ld e, a
	ld hl, wWildBuildingLeft
	ld a, d
	ld [hli], a
	ld [hli], a
	ld a, e
	ld [hli], a
	ld [hl], a
	call WildGetGridAddress
	bit HOUSE_CELL_INSIDE_F, [hl]
	jr z, .not_inside
	ld de, wWildHouseStack
	call .Visit
.loop
; Take a cell from the stack, and look at its neighbors.
	ld a, e
	cp LOW(wWildHouseStack)
	jr nz, .not_empty
	ld a, d
	cp HIGH(wWildHouseStack)
	jr z, .done
.not_empty
	dec de
	ld a, [de]
	ld h, a
	dec de
	ld a, [de]
	ld l, a
	and WILD_BUILD_GRID_WIDTH - 1
	jr z, .no_left
	dec hl
	call .Visit
	inc hl
.no_left
	ld a, l
	cpl
	and WILD_BUILD_GRID_WIDTH - 1
	jr z, .no_right
	inc hl
	call .Visit
	dec hl
.no_right
	ld bc, -WILD_BUILD_GRID_WIDTH
	add hl, bc
	ld a, h
	cp HIGH(wWildBuildGrid)
	call nc, .Visit
	ld bc, 2 * WILD_BUILD_GRID_WIDTH
	add hl, bc
	ld a, h
	cp HIGH(wWildBuildGrid + WILD_BUILD_GRID_SIZE)
	jr c, .has_below
	jr nz, .loop
	ld a, l
	cp LOW(wWildBuildGrid + WILD_BUILD_GRID_SIZE)
	jr nc, .loop
.has_below
	call .Visit
	jr .loop

.done
	ld a, 1
	ldh [rWBK], a
	scf
	ret

.not_inside
	ld a, 1
	ldh [rWBK], a
	and a
	ret

.Visit:
; If the cell at hl is inside and hasn't been found yet, put it on the stack at de. Preserves hl.
	ld a, [hl]
	and 1 << HOUSE_CELL_INSIDE_F | 1 << HOUSE_CELL_IN_BUILDING_F
	cp 1 << HOUSE_CELL_INSIDE_F
	ret nz
	ld a, d
	cp HIGH(wWildHouseStackEnd - 1)
	jr c, .has_room
	ld a, e
	cp $fe
	ret nc
.has_room
	set HOUSE_CELL_IN_BUILDING_F, [hl]
	ld a, l
	ld [de], a
	inc de
	ld a, h
	ld [de], a
	inc de
	push hl
	ld a, l
	and WILD_BUILD_GRID_WIDTH - 1
	ld b, a
	add hl, hl
	add hl, hl
	ld a, h
	and WILD_BUILD_GRID_WIDTH - 1
	ld c, a
	assert LOW(wWildBuildGrid) == 0 && HIGH(wWildBuildGrid) & $f == 0
	ld hl, wWildBuildingLeft
	ld a, b
	call .Limit
	ld a, c
	call .Limit
	pop hl
	ret

.Limit:
; Update the minimum and the maximum at hl with a.
	cp [hl]
	jr nc, .not_lower
	ld [hl], a
.not_lower
	inc hl
	cp [hl]
	jr c, .not_higher
	ld [hl], a
.not_higher
	inc hl
	ret

WildSetRoom:
; Choose what the room behind the door in cell c of block d, e shows. Return carry if there's one, with
; the room's first column and row of wWildBuildGrid in d, e, and the player's coordinates at the door in
; wWildHouseDoorX and Y.
	push bc
	call WildMapBuilding
	pop bc
	ret nc
	ld a, c
	and 1
	add BUILDING_GRID_X * 2
	ld d, a
	ld a, c
	srl a
	and 1
	add BUILDING_GRID_Y * 2
	ld e, a
	push de

	ld a, BANK(wWildBuildingLeft)
	ldh [rWBK], a
	ld hl, wWildBuildingLeft
	lb bc, WILDS_HOUSE_WIDTH, WILDS_HOUSE_WIDTH / 2
	call .GetStart
	ld d, a
	ld hl, wWildBuildingTop
	lb bc, WILDS_HOUSE_HEIGHT, WILDS_HOUSE_HEIGHT - 1
	push de
	ld d, e
	call .GetStart
	pop de
	ld e, a
	ld a, 1
	ldh [rWBK], a

	ld a, [wWildGenX]
	ld b, a
	ld a, d
	srl a
	add b
	ld hl, wWildRoomX
	ld [hli], a
	assert wWildRoomHalfX == wWildRoomX + 1
	ld a, d
	and 1
	ld [hl], a
	ld a, [wWildGenY]
	ld b, a
	ld a, e
	srl a
	add b
	ld hl, wWildRoomY
	ld [hli], a
	assert wWildRoomHalfY == wWildRoomY + 1
	ld a, e
	and 1
	ld [hl], a

	pop bc
	ld a, b
	sub d
	add a
	ld [wWildHouseDoorX], a
	ld a, c
	sub e
	add a
	inc a
	ld [wWildHouseDoorY], a
	scf
	ret

.GetStart:
; hl = first and last column of the building, b = columns of the room, c = those before the door, d = the
; door's. Return the first column of the room in a.
	ld a, [hli]
	push af
	ld a, [hl]
	sub b
	inc a
	ld b, a ; the last possible one
	pop af
	cp b
	ret nc ; everything has room
	push af
	ld a, d
	sub c
	ld c, a
	pop af
	cp c
	ret nc
	ld a, c
	cp b
	ret c
	ld a, b
	ret

WildGetRoomDoor:
; Return the block of the door that the player has taken in d, e, and the cell within it in c.
	ld a, [wWildDungeonX]
	add 4
	ld d, a
	ld a, [wWildDungeonY]
	add 4 - 1
	ld e, a
	jp WildGetCell

WildCheckDoor::
; Return carry if the player has walked into the door of a house.
	call CheckWilds
	ret nc
	ld a, [wWildDoorCount]
	and a
	ret z
	ld b, a
	ld a, [wMapTileset]
	cp TILESET_WILDS
	jr nz, .no
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr z, .no
	cp PLAYER_SURF
	jr z, .no
	ld a, [wXCoord]
	ld d, a
	ld a, [wYCoord]
	ld e, a
	ld a, b
	cp MAX_WILD_DOORS + 1
	jr nc, .search
	ld hl, wWildDoors
.loop
	ld a, [hli]
	cp d
	ld a, [hli]
	jr nz, .next
	cp e
	jr z, .search
.next
	dec b
	jr nz, .loop
.no
	and a
	ret

.search
	inc d
	inc d
	inc d
	inc d
	inc e
	inc e
	inc e
	inc e
	call WildGetCell
	call WildIsRoomDoor
	ret nc
	ld a, BANK(.Script)
	ld hl, .Script
	call CallScript
	scf
	ret

.Script:
	playsound SFX_ENTER_DOOR
	callasm .Enter
	newloadmap MAPSETUP_WARP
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
	call WildGetRoomDoor
	call WildSetRoom
	call WildGoToRoomDoor
	ld hl, wPlayerSpriteSetupFlags
	ld a, [hl]
	and ~%11
	or 1 << PLAYERSPRITESETUP_CUSTOM_FACING_F | UP
	ld [hl], a
	ld a, SPAWN_N_A
	ld [wDefaultSpawnpoint], a
	ld a, GROUP_WILDS_HOUSE
	ld [wMapGroup], a
	ld a, MAP_WILDS_HOUSE
	ld [wMapNumber], a
	ret

WildGoToRoomDoor:
	ld a, [wWildHouseDoorX]
	ld [wXCoord], a
	ld a, [wWildHouseDoorY]
	ld [wYCoord], a
	ret

WildIsRoomDoor:
; Return carry if there's a door in cell c of block d, e, with a room behind it. Preserves c and de.
	call WildOpenBuilds
	call WildFindBuild
	call CloseSRAM
	ret nc
	sub FIRST_BUILD_PART
	cp NUM_HOUSE_STYLES * NUM_HOUSE_PARTS
	ret nc
	and NUM_HOUSE_PARTS - 1
	cp BUILD_DOOR - FIRST_BUILD_PART
	jr nz, .no
; If the building goes on below, it isn't possible to leave through this one.
	push bc
	push de
	ld a, c
	xor 1 << 1
	ld c, a
	bit 1, c
	jr nz, .got_cell_below
	inc e
.got_cell_below
	call WildOpenBuilds
	call WildFindBuild
	call CloseSRAM ; preserves af
	pop de
	pop bc
	jp nc, WildIsInsidePart
	sub FIRST_BUILD_PART
	cp NUM_HOUSE_STYLES * NUM_HOUSE_PARTS
	jp nc, WildIsInsidePart
.no
	and a
	ret

WildLeaveHouse::
; Called when the player takes a warp. If that's one out of a house, put them in front of its door. If
; it's the one back from the Cable Club, put them at the door inside.
	ld a, [wMapGroup]
	cp GROUP_WILDS
	ret nz
	assert GROUP_WILDS == GROUP_WILDS_HOUSE
	ld a, [wMapNumber]
	cp MAP_WILDS_HOUSE
	jr z, .enter
	cp MAP_WILDS
	ret nz
	ld hl, wWildDungeonType
	ld a, [hl]
	cp WILD_IN_HOUSE
	ret nz
	ld [hl], WILD_LEFT_HOUSE
	ld a, [wXCoord]
	ld d, a
	ld a, [wYCoord]
	ld e, a
	call WildRoomToWorld
	srl c
	ld a, c
	and 1
	ld b, a ; right half of the block?
	ld a, d
	and -WILDS_AREA_SIZE
	ld [wWildOriginX], a
	ld a, d
	and WILDS_AREA_SIZE - 1
	add a
	or b
	ld [wXCoord], a
; one cell below
	bit 2, c
	ld b, 1
	jr z, .upper_half
	dec b
	inc e
.upper_half
	ld a, e
	and -WILDS_AREA_SIZE
	ld [wWildOriginY], a
	ld a, e
	and WILDS_AREA_SIZE - 1
	add a
	or b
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

.enter
	call WildGetRoomDoor
	call WildSetRoom
	jp WildGoToRoomDoor

WildHasWarpCoords::
; Return carry if the player's coordinates have been set already, and there's no warp to get them from.
	ld a, [wMapGroup]
	cp GROUP_WILDS
	jr nz, .no
	ld a, [wMapNumber]
	cp MAP_WILDS_HOUSE
	jr z, .yes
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
.yes
	scf
	ret

.left_house
	ld [hl], 0
	scf
	ret

.no
	and a
	ret

WildIsRoomStuck::
; Called when a saved game goes on. Return carry if the player is in a room, but not on its floor. An
; older version had other rooms.
	call WildIsInHouse
	ret nc
	call WildMakeRoomBlocks
	ld a, [wXCoord]
	ld d, a
	ld a, [wYCoord]
	ld e, a
	call WildGetRoomCell
	cp ROOM_FLOOR
	jr z, .no
	cp ROOM_MAT
	jr z, .no
	cp ROOM_STOOL
	jr z, .no
	xor a
	ld [wWildDungeonType], a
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
	ld hl, sWildBedDoor
	ld a, [hli]
	and a
	jp z, CloseSRAM
	and %11
	ld c, a
	ld d, [hl]
	inc hl
	ld e, [hl]
	push bc
	push de
	ld hl, sWildBed
	ld d, [hl]
	inc hl
	ld e, [hl]
	inc hl
	ld c, [hl]
	call WildFindFurnitureEntry
	call CloseSRAM ; preserves af
	pop de
	pop bc
	ret nc
	cp BUILD_BED - FIRST_BUILD_FURNITURE + 1
	ret nz
	call WildIsRoomDoor
	ret nc

	ld a, d
	and -WILDS_AREA_SIZE
	ld [wWildOriginX], a
	ld a, e
	and -WILDS_AREA_SIZE
	ld [wWildOriginY], a
	ld a, c
	and 1
	ld b, a
	ld a, d
	and WILDS_AREA_SIZE - 1
	add a
	or b
	ld [wWildDungeonX], a
	ld a, c
	srl a
	ld b, a
	ld a, e
	and WILDS_AREA_SIZE - 1
	add a
	or b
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
	call WildMakeRoomBlocks
	call WildOpenHouses
	ld hl, sWildBedPlayer
	call WildWorldToRoom
	call CloseSRAM ; preserves f
	jp nc, WildGoToRoomDoor
; There may be something else there by now.
	call WildGetRoomCell
	cp ROOM_FLOOR
	jp nz, WildGoToRoomDoor
	ld a, d
	ld [wXCoord], a
	ld a, e
	ld [wYCoord], a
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

WildGetFurnitureEntry:
; Return the entry of WildFurniture for the a-th kind (from 1 up) in hl. Preserves the other registers.
	push af
	push bc
	dec a
	ld c, a
	ld b, 0
	ld hl, WildFurniture
rept 4
	add hl, bc
endr
	pop bc
	pop af
	ret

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

WildRoomToWorld:
; Return the place of cell d, e of the room in the world: the block in d, e, and the lower four bits of
; WILD_FURNITURE_KIND in c. Preserves b.
	push bc
	ld hl, wWildRoomX
	call .Convert
	ld c, a
	push de
	ld d, e
	assert wWildRoomY == wWildRoomX + 2
	call .Convert
	ld b, d
	pop de
	ld e, b
	add a
	add a
	or c
	pop bc
	ld c, a
	ret

.Convert:
; Turn cell d into a block, and the cell within that in a.
	push bc
	ld a, [hli]
	ld b, a
	ld a, [hli]
	add a
	add d
	ld c, a
	srl a
	srl a
	add b
	ld d, a
	ld a, c
	and %11
	pop bc
	ret

WildWorldToRoom:
; Return the cell of the room for the entry of sWildFurniture at hl in d, e, and carry if it's in the
; room. SRAM has to be open. Preserves hl.
	push hl
	ld a, [wWildRoomX]
	ld d, a
	ld a, [hli]
	sub d
	cp WILDS_HOUSE_WIDTH / 2 + 1
	jr nc, .no
	add a
	add a
	ld d, a
	ld a, [wWildRoomY]
	ld e, a
	ld a, [hli]
	sub e
	cp WILDS_HOUSE_HEIGHT / 2 + 1
	jr nc, .no
	add a
	add a
	ld e, a
	ld a, [hl]
	and %11
	or d
	ld d, a
	ld a, [hl]
	and %1100
	rrca
	rrca
	or e
	ld e, a
; if the room starts at a block's second cell
	ld hl, wWildRoomHalfX
	ld a, d
	sub [hl]
	sub [hl]
	ld d, a
	ld hl, wWildRoomHalfY
	ld a, e
	sub [hl]
	sub [hl]
	ld e, a
	pop hl
	cp HOUSE_ROOM_HEIGHT
	ret nc
	ld a, d
	cp HOUSE_ROOM_WIDTH
	ret

.no
	pop hl
	and a
	ret

WildFindFurnitureEntry:
; Return carry if there's furniture at block d, e, cell c (like WildRoomToWorld), with its kind (from 1
; up) in a and the address of its WILD_FURNITURE_KIND in hl. SRAM has to be open.
	ld a, c
	and $f
	push af
	ld hl, sWildFurniture
	ld bc, NUM_WILD_FURNITURE
.loop
	ld a, [hli]
	cp d
	ld a, [hli]
	jr nz, .next
	cp e
	jr nz, .next
	ld a, [hl]
	and a
	jr z, .next
	pop af
	push af
	xor [hl]
	and $f
	jr z, .found
.next
	inc hl
	dec bc
	ld a, b
	or c
	jr nz, .loop
	pop bc
	and a
	ret

.found
	pop bc
	ld a, [hl]
	swap a
	and $f
	scf
	ret

WildAddFurniture:
; Put the a-th kind of furniture (from 1 up) at block d, e, cell c. Return carry if there was room for it.
	swap a
	or c
	push af
	call WildOpenHouses
	ld hl, sWildFurniture + WILD_FURNITURE_KIND
	ld bc, NUM_WILD_FURNITURE
.loop
	ld a, [hl]
	and a
	jr z, .found
	inc hl
	inc hl
	inc hl
	assert WILD_FURNITURE_LENGTH == 3
	dec bc
	ld a, b
	or c
	jr nz, .loop
	pop af
	call CloseSRAM
	and a
	ret

.found
	pop af
	ld [hld], a
	ld a, e
	ld [hld], a
	ld [hl], d
	call CloseSRAM
	scf
	ret

WildGetRoomCell:
; Return ROOM_* of cell d, e of the room in a. Preserves bc and de.
	ld a, d
	cp HOUSE_ROOM_WIDTH
	jr nc, .nothing
	ld a, e
	cp HOUSE_ROOM_HEIGHT
	jr nc, .nothing
; the block
	assert WILDS_HOUSE_WIDTH + 2 * MAP_CONNECTION_PADDING_WIDTH == 16
	srl a
	swap a
	ld l, a
	ld a, d
	srl a
	add l
	ld l, a
	ld h, 0
	push bc
	ld bc, wOverworldMapBlocks + MAP_CONNECTION_PADDING_WIDTH * 16 + MAP_CONNECTION_PADDING_WIDTH
	add hl, bc
	ld l, [hl]
	ld h, 0
	add hl, hl
	add hl, hl
; and the cell within it
	ld a, e
	and 1
	add a
	ld c, a
	ld a, d
	and 1
	or c
	or l
	ld l, a
	ld bc, wHouseCells
	add hl, bc
	pop bc
	ld a, [hl]
	ret

.nothing
	ld a, ROOM_NOTHING
	ret

WildMakeRoom::
; Called when a map that isn't in the wilds has been loaded. Make the room of a house.
	call WildIsInHouse
	ret nc
	; fallthrough

WildMakeRoomBlocks:
; Make the blocks and warps of the room behind the door that the player has taken. Return carry if there
; were too many different ones.
	ld a, BANK(wWildRoomCells)
	ldh [rWBK], a
	call .ClearCells
	ld a, 1
	ldh [rWBK], a
	call WildGetRoomDoor
	call WildSetRoom
	jr nc, .no_room
	ld a, BANK(wWildRoomCells)
	ldh [rWBK], a
	call .ClearCells
	call .Structure
	call .Furniture
.no_room
	ld a, BANK(wWildRoomCells)
	ldh [rWBK], a
	call .Warps
	call .Blocks
	ld a, 1
	ldh [rWBK], a
	ret

.ClearCells:
	push de
	ld hl, wWildRoomCells
	ld bc, HOUSE_ROOM_WIDTH * HOUSE_ROOM_HEIGHT
	ld a, ROOM_NOTHING
	call ByteFill
	pop de
	ret

.Structure:
; Make the walls and the floor. The room starts at column d and row e of the grid.
	ld bc, wWildRoomCells
	ld a, WILDS_HOUSE_HEIGHT
.structure_row
	push af
	push de
	ld a, WILDS_HOUSE_WIDTH
.structure_column
	push af
	call .Part
	inc bc
	inc bc
	inc d
	pop af
	dec a
	jr nz, .structure_column
	ld hl, HOUSE_ROOM_WIDTH
	add hl, bc
	ld b, h
	ld c, l
	pop de
	inc e
	pop af
	dec a
	jr nz, .structure_row
	ret

.Part:
; Make the four cells at bc for column d, row e of the grid. Preserves bc and de.
	call .IsInBuilding
	ret nc
	ld a, [hl]
	push af
	dec e
	call .IsInBuilding
	inc e
	ld h, b
	ld l, c
	jr c, .floor_above
; the wall at the back, with some windows
	ld a, ROOM_WALL
	ld [hli], a
	bit 0, d
	jr z, .got_wall
	ld a, ROOM_WINDOW
.got_wall
	ld [hl], a
	jr .got_upper_half

.floor_above
	ld a, ROOM_FLOOR
	ld [hli], a
	ld [hl], a
.got_upper_half
	push de
	ld de, HOUSE_ROOM_WIDTH - 1
	add hl, de
	pop de
	pop af
	and ~(1 << HOUSE_CELL_IN_BUILDING_F | 1 << HOUSE_CELL_INSIDE_F)
	cp BUILD_DOOR - FIRST_BUILD_PART + 1
	jr nz, .no_door
	push hl
	inc e
	call .IsInBuilding
	dec e
	pop hl
	ld a, ROOM_MAT
	jr nc, .got_lower_half
.no_door
	ld a, ROOM_FLOOR
.got_lower_half
	ld [hli], a
	ld [hl], a
	ret

.IsInBuilding:
; Return carry if column d, row e of the grid belongs to the building, and its address in hl.
	ld a, d
	cp WILD_BUILD_GRID_WIDTH
	ret nc
	ld a, e
	cp WILD_BUILD_GRID_HEIGHT
	ret nc
	call WildGetGridAddress
	bit HOUSE_CELL_IN_BUILDING_F, [hl]
	scf
	ret nz
	and a
	ret

.Furniture:
	call WildOpenHouses
	ld a, 1
	ldh [rWBK], a
	ld hl, sWildFurniture
	ld bc, NUM_WILD_FURNITURE
.furniture_loop
	inc hl
	inc hl
	ld a, [hld]
	assert WILD_FURNITURE_KIND == 2
	dec hl
	and a
	jr z, .next_furniture
	call WildWorldToRoom ; preserves bc and hl
	jr nc, .next_furniture
	push bc
	push hl
	inc hl
	inc hl
	ld a, [hl]
	swap a
	and $f
	call WildGetFurnitureEntry
	ld a, BANK(wWildRoomCells)
	ldh [rWBK], a
	inc hl
	ld a, [hld] ; width
	add d
	cp HOUSE_ROOM_WIDTH + 1
	call c, .Stamp
	ld a, 1
	ldh [rWBK], a
	pop hl
	pop bc
.next_furniture
	inc hl
	inc hl
	inc hl
	assert WILD_FURNITURE_LENGTH == 3
	dec bc
	ld a, b
	or c
	jr nz, .furniture_loop
	jp CloseSRAM

.Stamp:
; Put the furniture of entry hl in cell d, e and those after it, but not where there's no room.
	ld a, [hli]
	ld c, a ; first cell
	ld a, [hli]
	ld b, a ; width
	ld a, [hl] ; height
	push af
; e * HOUSE_ROOM_WIDTH + d
	ld l, e
	ld h, 0
	ld e, d
	ld d, h
	push de
	ld d, h
	ld e, l
	add hl, hl
	add hl, hl
	add hl, de
	add hl, hl
	add hl, hl
	assert HOUSE_ROOM_WIDTH == (4 + 1) * 4
	pop de
	add hl, de
	ld de, wWildRoomCells
	add hl, de
	pop af
.stamp_row
	push af
	push bc
	push hl
.stamp_column
	ld a, h
	cp HIGH(wWildRoomCells + HOUSE_ROOM_WIDTH * HOUSE_ROOM_HEIGHT) + 1
	jr nc, .skip
	ld a, [hl]
	cp ROOM_NOTHING
	jr z, .skip
	ld [hl], c
.skip
	inc hl
	inc c
	dec b
	jr nz, .stamp_column
	ld a, c
	pop hl
	pop bc
	ld c, a
	ld de, HOUSE_ROOM_WIDTH
	add hl, de
	pop af
	dec a
	jr nz, .stamp_row
	ret

.Warps:
; Each mat has two warps.
	ld hl, wWildRoomCells
	ld bc, wHouseWarps
	ld e, 0
	xor a
	ld [wHouseNumBlocks], a ; not in use yet: the number of warps
.warp_row
	ld d, 0
.warp_column
	ld a, [hl]
	cp ROOM_MAT
	call z, .Warp
	inc hl
	inc d
	ld a, d
	cp HOUSE_ROOM_WIDTH
	jr nz, .warp_column
	inc e
	ld a, e
	cp HOUSE_ROOM_HEIGHT
	jr nz, .warp_row
	ld a, 1
	ldh [rWBK], a
	ld a, [wHouseNumBlocks]
	ld [wCurMapWarpEventCount], a
	ld hl, wCurMapWarpEventsPointer
	ld a, LOW(wHouseWarps)
	ld [hli], a
	ld [hl], HIGH(wHouseWarps)
	ld a, BANK(wWildRoomCells)
	ldh [rWBK], a
	ret

.Warp:
	ld a, [wHouseNumBlocks]
	cp MAX_HOUSE_DOORS * 2
	jr nc, .no_mat
	inc a
	ld [wHouseNumBlocks], a
	ld a, e
	ld [bc], a
	inc bc
	ld a, d
	ld [bc], a
	inc bc
	ld a, 1
	ld [bc], a
	inc bc
	ld a, GROUP_WILDS
	ld [bc], a
	inc bc
	ld a, MAP_WILDS
	ld [bc], a
	inc bc
	ret

.no_mat
	ld [hl], ROOM_FLOOR
	ret

.Blocks:
; Give the same block to all places with the same cells. Block 0 is all around.
	ld hl, wHouseCells
	ld a, ROOM_NOTHING
rept 4
	ld [hli], a
endr
	ld a, 1
	ld [wHouseNumBlocks], a
	ld bc, wHouseCells
	call .AddMetatile
	ld hl, wWildRoomCells
	ld de, wOverworldMapBlocks + MAP_CONNECTION_PADDING_WIDTH * 16 + MAP_CONNECTION_PADDING_WIDTH
	ld b, WILDS_HOUSE_HEIGHT
	xor a ; no carry yet
	push af
.block_row
	ld c, WILDS_HOUSE_WIDTH
.block_column
	push bc
	push de
	call .FindBlock
	pop de
	pop bc
	jr nc, .has_block
	pop af
	scf
	push af
	xor a
.has_block
	ld [de], a
	inc de
	inc hl
	inc hl
	dec c
	jr nz, .block_column
	push bc
	ld bc, HOUSE_ROOM_WIDTH
	add hl, bc
	pop bc
	ld a, e
	add 2 * MAP_CONNECTION_PADDING_WIDTH
	ld e, a
	jr nc, .no_carry
	inc d
.no_carry
	dec b
	jr nz, .block_row
	pop af
	ret

.FindBlock:
; Return the block for the four cells at hl in a, or carry if there's no room for it. Preserves hl.
	push hl
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ld de, HOUSE_ROOM_WIDTH - 1
	add hl, de
	ld a, [hli]
	ld d, a
	ld e, [hl]
	ld hl, wHouseCells
	ld a, [wHouseNumBlocks]
.find_loop
	push af
	push hl
	ld a, [hli]
	cp b
	jr nz, .not_same
	ld a, [hli]
	cp c
	jr nz, .not_same
	ld a, [hli]
	cp d
	jr nz, .not_same
	ld a, [hl]
	cp e
	jr z, .same
.not_same
	pop hl
	inc hl
	inc hl
	inc hl
	inc hl
	pop af
	dec a
	jr nz, .find_loop
; a new one
	ld a, [wHouseNumBlocks]
	cp NUM_HOUSE_BLOCKS
	jr nc, .full
	inc a
	ld [wHouseNumBlocks], a
	push hl
	ld a, b
	ld [hli], a
	ld a, c
	ld [hli], a
	ld a, d
	ld [hli], a
	ld [hl], e
	pop bc
	call .AddMetatile
	ld a, [wHouseNumBlocks]
	dec a
	pop hl
	and a
	ret

.full
	pop hl
	scf
	ret

.same
	pop hl
	pop af
	ld b, a
	ld a, [wHouseNumBlocks]
	sub b
	pop hl
	and a
	ret

.AddMetatile:
; Make the metatile and the collision of the block whose cells are at bc.
	ld a, 4
.metatile_loop
	push af
	ld a, [bc]
	push bc
	ld hl, WildRoomCells - 5
	ld bc, 5
	call AddNTimes
	pop bc
	push hl
; Cell n of wHouseCells: its first tile is at 4 * (n & ~3) + 8 * (n & 2) / 2 + 2 * (n & 1).
	ld hl, -wHouseCells
	add hl, bc
	ld a, l
	and 1
	add a
	ld e, a
	ld a, l
	and 2
	add a
	add a
	or e
	ld e, a
	ld d, 0
	push hl
	ld a, l
	and ~%11
	ld l, a
	add hl, hl
	add hl, hl
	add hl, de
	ld de, wHouseMetatiles
	add hl, de
	ld d, h
	ld e, l
	pop hl
	push bc
	ld bc, wHouseCollision
	add hl, bc
	pop bc
	push hl
	ld hl, sp + 2
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	inc de
	inc de
	inc de
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	ld a, [hl]
	pop hl
	ld [hl], a
	pop hl
	inc bc
	pop af
	dec a
	jr nz, .metatile_loop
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
	ld a, [wWildBuildPiece]
	jr c, .occupied
	cp FIRST_BUILD_REMOVAL
	ld hl, .NoRoomScript
	ret nc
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

.occupied
	cp FIRST_BUILD_REMOVAL
	ld hl, .RemoveScript
	ret nc
	ld hl, WildBuildOccupiedScript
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
	iffalse WildBuildFailedScript
	end

.RemoveScript:
	callasm .Remove
	end

.Place:
	call WildChooseFurnitureSpot
	call .GetSpot
	ld a, [wWildBuildPiece]
	sub FIRST_BUILD_FURNITURE - 1
	call WildAddFurniture
	jr nc, .failed
	call WildMakeRoomBlocks
	jr c, .too_many
	call WildPayForBuild
	ld de, SFX_PLACE_PUZZLE_PIECE_DOWN
	call PlaySFX
	call WildRedrawBuilds
	ld a, TRUE
	ld [wScriptVar], a
	ret

.too_many
	call WildChooseFurnitureSpot
	call .GetSpot
	call WildOpenHouses
	call WildFindFurnitureEntry
	jr nc, .not_there
	ld [hl], 0
.not_there
	call CloseSRAM
	call WildMakeRoomBlocks
.failed
	xor a
	ld [wScriptVar], a
	ret

.GetSpot:
	ld a, [wWildHouseLeft]
	ld d, a
	ld a, [wWildHouseTop]
	ld e, a
	jp WildRoomToWorld

.Remove:
	call WildFindFacingFurniture
	ret nc
	call WildReturnFurnitureEntry
	call CloseSRAM
	ld de, SFX_STRENGTH
	call PlaySFX
	call WildMakeRoomBlocks
	jp WildRedrawBuilds

WildFindFacingFurniture:
; Return carry if there's furniture in front of the player, with its entry like WildFindFurnitureEntry and
; the place of that in the world in d, e and c. This opens SRAM.
	call WildGetFacingRoomCell
	call WildFindFurniture
	ret nc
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
	ld d, a
	call WildRoomToWorld
	push bc
	call WildOpenHouses
	call WildFindFurnitureEntry
	pop bc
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
	call WildFindFacingFurniture
	jr nc, .no_entry
	ld hl, sWildBed
	ld a, d
	ld [hli], a
	ld a, e
	ld [hli], a
	ld [hl], c
	ld a, [wXCoord]
	ld d, a
	ld a, [wYCoord]
	ld e, a
	call WildRoomToWorld
	ld hl, sWildBedPlayer
	ld a, d
	ld [hli], a
	ld a, e
	ld [hli], a
	ld [hl], c
	call WildGetRoomDoor
	ld hl, sWildBedDoor
	ld a, c
	or 1 << 7
	ld [hli], a
	ld a, d
	ld [hli], a
	ld [hl], e
.no_entry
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
