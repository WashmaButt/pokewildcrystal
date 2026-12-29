; Building, like in PokeWilds: on the surface, the player can put fences, paths and furniture on any
; open ground, and take them back.
;
; BUILD in the START menu shows a list. After that, a frame marks the place in front of the player: A
; puts the piece there, or removes what's there. START shows the list again, and SELECT ends it.
; Anything else that happens, such as a battle, ends it too.
;
; All pieces are in sWildBuilds, with their place in the world. Like sWildHomes, that's a working
; copy: sSavedWildBuilds is what the save file has. WildGenerateMap calls WildPrepareBuilds to put the
; ones in the area in wWildBuildGrid; see engine/tilesets/wilds_builds.asm for how they're shown.

DEF BUILD_CURSOR_TILE EQU $f8 ; in VRAM bank 1, like the emotes

WildOpenBuilds:
	push af
	ld a, BANK(sWildBuilds)
	call OpenSRAM
	pop af
	ret

WildClearBuilds::
	call WildOpenBuilds
	ld hl, sWildBuilds
	ld bc, sWildBuildsEnd - sWildBuilds
	xor a
	call ByteFill
	jp CloseSRAM

WildSaveBuilds::
	call WildOpenBuilds
	assert BANK(sWildBuilds) == BANK(sSavedWildBuilds)
	ld hl, sWildBuilds
	ld de, sSavedWildBuilds
	ld bc, sWildBuildsEnd - sWildBuilds
	call CopyBytes
	call WildGetBuildsCheck
	ld a, c
	ld [sSavedWildBuildsCheck], a
	ld a, b
	ld [sSavedWildBuildsCheck + 1], a
	jp CloseSRAM

WildLoadBuilds::
; Saves from older versions don't have any.
	xor a
	ld [wWildBuildPiece], a
	call WildClearBuilds
	call WildGetBuildsCheck
	call WildOpenBuilds
	ld a, [sSavedWildBuildsCheck]
	cp c
	jr nz, .done
	ld a, [sSavedWildBuildsCheck + 1]
	cp b
	jr nz, .done
	ld hl, sSavedWildBuilds
	ld de, sWildBuilds
	ld bc, sWildBuildsEnd - sWildBuilds
	call CopyBytes
.done
	jp CloseSRAM

WildGetBuildsCheck:
; Return in bc what should be in sSavedWildBuildsCheck. An older version may have started another
; game in this save file, so this depends on the player.
	ld a, [wPlayerID]
	xor LOW(WILD_BUILDS_CHECK_VALUE)
	ld c, a
	ld a, [wPlayerID + 1]
	xor HIGH(WILD_BUILDS_CHECK_VALUE)
	ld b, a
	ret

WildPrepareBuilds::
; Put the pieces of the area and its border in wWildBuildGrid, and clear the ground there. The grid also
; has the blocks around those, as fences depend on their neighbors.
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildBuildGrid)
	ldh [rWBK], a
	ld hl, wWildBuildGrid
	ld bc, wWildBuildCopies - wWildBuildGrid
	xor a
	call ByteFill
	ld a, 1
	ldh [rWBK], a
	ld hl, wWildBuildFlags
	res WILD_BUILD_SHOWN_F, [hl]
	res WILD_BUILD_FAILED_F, [hl]
	ld a, [wWildOriginX]
	sub MAP_CONNECTION_PADDING_WIDTH + 1
	ld [wWildGenX], a
	ld a, [wWildOriginY]
	sub MAP_CONNECTION_PADDING_WIDTH + 1
	ld [wWildGenY], a

	call WildOpenBuilds
	ld hl, sWildBuilds
	ld bc, NUM_WILD_BUILDS
.loop
	ld a, [hli]
	assert WILD_BUILD_KIND == 0 && WILD_BUILD_X == 1 && WILD_BUILD_Y == 2
	and a
	jr z, .next
	ld a, [wWildGenX]
	ld d, a
	ld a, [hl]
	sub d
	cp WILDS_BUFFER_SIZE + 2
	jr nc, .next
	ld d, a
	inc hl
	ld a, [wWildGenY]
	ld e, a
	ld a, [hld]
	sub e
	cp WILDS_BUFFER_SIZE + 2
	call c, .Add
.next
	inc hl
	inc hl
	dec bc
	ld a, b
	or c
	jr nz, .loop
	call CloseSRAM
	pop af
	ldh [rWBK], a
	ret

.Add:
; Add the piece at hl - 1. It's in block d, a of the grid. Preserves bc and hl.
	push bc
	push hl
	ld e, a
	push hl
	dec hl
	ld b, [hl]
; row and column of the cell
	ld a, b
	and 1
	sla d
	or d
	ld d, a
	ld a, b
	rrca
	and 1
	sla e
	or e
	cp WILD_BUILD_GRID_HEIGHT
	jr nc, .skip
; a * WILD_BUILD_GRID_WIDTH + d
	rrca
	rrca
	ld e, a
	and %00111111
	add HIGH(wWildBuildGrid)
	ld h, a
	ld a, e
	and %11000000
	or d
	ld l, a
	assert LOW(wWildBuildGrid) == 0 && WILD_BUILD_GRID_WIDTH == 1 << 6
	ld a, b
	srl a
	srl a
	ld c, a ; BUILD_*
	ld a, BANK(wWildBuildGrid)
	ldh [rWBK], a
	ld [hl], c
	ld b, 0
	ld hl, wWildBuildSkins
	add hl, bc
	ld [hl], TRUE
	ld a, 1
	ldh [rWBK], a
	ld hl, wWildBuildFlags
	set WILD_BUILD_SHOWN_F, [hl]
	pop hl
	ld d, [hl]
	inc hl
	ld e, [hl]
	farcall WildClearHarvestBlock
	pop hl
	pop bc
	ret

.skip
	pop hl
	pop hl
	pop bc
	ret

WildCanBuildHere:
; Return carry if the player is on the surface.
	call CheckWilds
	ret nc
	ld a, [wMapTileset]
	cp TILESET_WILDS
	jr nz, .no
	ld a, [wPlayerState]
	cp PLAYER_SURF
	ret c
	assert PLAYER_NORMAL < PLAYER_SURF && PLAYER_RUN < PLAYER_SURF
	cp PLAYER_RIDE
	scf
	ret z
.no
	and a
	ret

WildGetFacingCell:
; Return the block of the world in front of the player in d, e, and the cell within it in c.
	call GetFacingTileCoord
	; fallthrough

WildGetCell:
; Likewise for map coordinates d, e.
	ld a, d
	and 1
	ld c, a
	ld a, e
	and 1
	add a
	or c
	ld c, a
	ld a, d
	sub 4
	sra a
	ld d, a
	ld a, [wWildOriginX]
	add d
	ld d, a
	ld a, e
	sub 4
	sra a
	ld e, a
	ld a, [wWildOriginY]
	add e
	ld e, a
	ret

WildFindBuild:
; Return carry if there's a piece in cell c of block d, e, with its BUILD_* in a and its address in
; hl. SRAM has to be open. Preserves c and de.
	ld b, c
	push bc
	ld hl, sWildBuilds
	ld bc, NUM_WILD_BUILDS
.loop
	ld a, [hli]
	and a
	jr z, .next_x
	ld a, [hli]
	cp d
	jr nz, .next_y
	ld a, [hl]
	cp e
	jr nz, .next_y
	dec hl
	dec hl
	pop af ; cell
	push af
	xor [hl]
	and %11
	jr z, .found
	inc hl
	inc hl
	jr .next_y
.next_x
	inc hl
.next_y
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
	srl a
	srl a
	scf
	ret

WildFindFreeBuild:
; Return carry and the address of a free entry in hl if there is one. SRAM has to be open.
; Preserves de.
	push de
	ld hl, sWildBuilds
	ld bc, NUM_WILD_BUILDS
	ld de, WILD_BUILD_LENGTH
.loop
	ld a, [hl]
	and a
	jr z, .found
	add hl, de
	dec bc
	ld a, b
	or c
	jr nz, .loop
	pop de
	ret ; carry isn't set

.found
	pop de
	scf
	ret

WildGetFacingBuild:
; Return carry if there's a piece in front of the player, like WildFindBuild. This opens SRAM.
	call WildGetFacingCell
	call WildOpenBuilds
	jr WildFindBuild

WildTryBuild::
; Called when the player presses A. Return carry if that was for the building mode.
	ld a, [wWildBuildPiece]
	and a
	ret z
	call WildCanBuildHere
	ret nc
	ld hl, wWildBuildFlags
	set WILD_BUILD_BUSY_F, [hl]
	call WildGetFacingBuild
	call CloseSRAM ; preserves f
	ld hl, .RemoveScript
	jr c, .got_script
	call WildCheckBuildSpot
	ld hl, .NoRoomScript
	jr nc, .got_script
	call WildCheckBuildMaterials
	ld hl, .NoMaterialsScript
	jr nc, .got_script
	ld hl, .PlaceScript
.got_script
	ld a, BANK(.PlaceScript)
	call CallScript
	scf
	ret

.PlaceScript:
	callasm WildPlacePiece
	iffalse .Failed
	end

.RemoveScript:
	callasm WildRemovePiece
	end

.NoRoomScript:
	playsound SFX_WRONG
	end

.NoMaterialsScript:
	playsound SFX_WRONG
	opentext
	writetext .NoMaterialsText
	waitbutton
	closetext
	callasm WildLoadBuildCursor
	end

.Failed:
	playsound SFX_WRONG
	opentext
	writetext .FailedText
	waitbutton
	closetext
	callasm WildLoadBuildCursor
	end

.NoMaterialsText:
	text "You need more"
	line "WOOD or STONE."
	done

.FailedText:
	text "There's no room"
	line "for more here."
	done

WildCheckBuildSpot:
; Return carry if there can be a piece in front of the player.
	call GetFacingTileCoord
	cp COLL_FLOOR
	jr z, .free
	cp COLL_TALL_GRASS
	jr nz, .no
.free
	xor a
	ldh [hMapObjectIndex], a
	farcall IsNPCAtCoord
	jr c, .no
	farcall WildIsCampfireAt
	ccf
	ret
.no
	and a
	ret

WildGetBuildCost:
; Return what BUILD_* a costs in b (wood) and c (stone). Preserves de.
	ld c, a
	ld b, 0
	ld hl, WildBuildCosts - 2
	add hl, bc
	add hl, bc
	ld b, [hl]
	inc hl
	ld c, [hl]
	ret

WildCheckBuildMaterials:
; Return carry if the player has the materials for wWildBuildPiece.
	ld a, [wWildBuildPiece]
	call WildGetBuildCost
	call WildOpenBuilds
	ld a, [sWildWood]
	cp b
	jr c, .no
	ld a, [sWildStone]
	cp c
	jr c, .no
	call CloseSRAM
	scf
	ret
.no
	call CloseSRAM
	and a
	ret

WildPlacePiece:
; Put wWildBuildPiece in front of the player. Set wScriptVar if it worked.
	call WildGetFacingCell
	call WildOpenBuilds
	push bc
	call WildFindFreeBuild
	pop bc
	jr nc, .failed
	ld a, [wWildBuildPiece]
	add a
	add a
	or c
	ld [hli], a
	ld a, d
	ld [hli], a
	ld [hl], e
	call CloseSRAM
	farcall WildGenerateMap
	ld a, [wWildBuildFlags]
	bit WILD_BUILD_FAILED_F, a
	jr nz, .too_many
	ld a, [wWildBuildPiece]
	call WildGetBuildCost
	call WildOpenBuilds
	ld hl, sWildWood
	ld a, [hl]
	sub b
	ld [hli], a
	assert sWildWood + 1 == sWildStone
	ld a, [hl]
	sub c
	ld [hl], a
	call CloseSRAM
	ld de, SFX_PLACE_PUZZLE_PIECE_DOWN
	call PlaySFX
	call WildRedrawBuilds
	ld a, TRUE
	ld [wScriptVar], a
	ret

.too_many
	call WildGetFacingBuild
	ld [hl], 0
	call CloseSRAM
	farcall WildGenerateMap
	call WildRedrawBuilds
.failed
	call CloseSRAM
	xor a
	ld [wScriptVar], a
	ret

WildRemovePiece:
; Take back the piece in front of the player, and what it's made of.
	call WildGetFacingBuild
	ret nc
	ld [hl], 0
	call WildGetBuildCost
	call WildAddMaterials
	farcall WildGenerateMap
	ld de, SFX_STRENGTH
	call PlaySFX
	; fallthrough

WildRedrawBuilds:
	farcall WildRedrawMap
	; fallthrough

WildLoadBuildCursor:
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	ld de, WildBuildCursorGFX
	ld hl, vTiles0 tile BUILD_CURSOR_TILE
	lb bc, BANK(WildBuildCursorGFX), 1
	call Get2bpp
	pop af
	ldh [rVBK], a
	ret

WildAddMaterials:
; Give the player b wood and c stone.
	call WildOpenBuilds
	ld hl, sWildWood
	ld a, b
	call .Add
	ld a, c
	call .Add
	jp CloseSRAM

.Add:
	add [hl]
	jr nc, .got_sum
	ld a, MAX_BUILD_MATERIAL
.got_sum
	ld [hli], a
	ret

WildGiveMaterials::
; The player has harvested wWildHarvestLoot. Set wScriptVar to 1 if there's also wood, 2 if there's also
; stone, or else 0.
	ld a, [wWildHarvestTool]
	lb bc, 0, WILD_STONE_PER_ROCK
	cp HARVEST_SMASH
	ld d, 2
	jr z, .give
	lb bc, WILD_WOOD_PER_TREE, 0
	dec d
	cp HARVEST_CUT
	jr nz, .none
	ld a, [wWildHarvestLoot]
	cp NUM_APRICORN_LOOTS
	jr nc, .none
.give
	ld a, d
	ld [wScriptVar], a
	jr WildAddMaterials

.none
	xor a
	ld [wScriptVar], a
	ret

WildUpdateBuildMode::
; Something happens. That ends the building mode, unless it's part of it.
	ld hl, wWildBuildFlags
	bit WILD_BUILD_BUSY_F, [hl]
	res WILD_BUILD_BUSY_F, [hl]
	ret nz
	xor a
	ld [wWildBuildPiece], a
	ret

WildTryBuildMenu::
; Called when the player presses START or SELECT. Return carry if that was for the building mode.
	ld a, [wWildBuildPiece]
	and a
	ret z
	ldh a, [hJoyPressed]
	bit B_PAD_SELECT, a
	jr nz, .stop
	bit B_PAD_START, a
	ret z ; carry isn't set
	ld hl, wWildBuildFlags
	set WILD_BUILD_BUSY_F, [hl]
	ld a, BANK(WildBuildMenuScript)
	ld hl, WildBuildMenuScript
	call CallScript
	scf
	ret

.stop
	xor a
	ld [wWildBuildPiece], a
	ld a, BANK(.StopScript)
	ld hl, .StopScript
	call CallScript
	scf
	ret

.StopScript:
	playsound SFX_MENU
	end

WildQueueBuildMenu::
; Called from the START menu.
	ld a, BANK(WildBuildMenuScript)
	ld hl, WildBuildMenuScript
	jp FarQueueScript

WildBuildMenuScript:
	callasm .CheckPlace
	iffalse .NotHere
	opentext
	callasm WildBuildMenu
	closetext
	callasm WildLoadBuildCursor
	end

.NotHere:
	opentext
	writetext .NotHereText
	waitbutton
	closetext
	end

.CheckPlace:
	call WildCanBuildHere
	ld a, TRUE
	jr c, .got_place
	xor a
.got_place
	ld [wScriptVar], a
	ret

.NotHereText:
	text "You can only build"
	line "on the surface."
	done

WildBuildMenu:
; Choose wWildBuildPiece from the list.
	ld hl, wCurMartCount
	ld a, NUM_BUILDS
	ld [hli], a
	ld a, 1
.list_loop
	ld [hli], a
	inc a
	cp NUM_BUILDS + 1
	jr nz, .list_loop
	ld [hl], -1

	hlcoord 0, 0
	lb bc, 10, 18
	call Textbox
	call SpeechTextbox
	ld hl, .MenuHeader
	call CopyMenuHeader
	ld a, [wWildBuildPiece]
	and a
	jr z, .first
	dec a
.first
	ld b, a ; how far down the list it is
	sub NUM_BUILDS - 4
	jr c, .cursor_at_top
; the last ones are never at the top
	inc a
	ld [wMenuCursorPosition], a
	ld a, NUM_BUILDS - 4
	jr .got_scroll
.cursor_at_top
	ld a, 1
	ld [wMenuCursorPosition], a
	ld a, b
.got_scroll
	ld [wMenuScrollPosition], a
	call UpdateSprites ; hides them behind the text
	call ScrollingMenu
	ld a, [wMenuJoypad]
	cp PAD_A
	ld a, [wMenuSelection]
	jr z, .chosen
	xor a
.chosen
	ld [wWildBuildPiece], a
	ret

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 1, 1, 18, TEXTBOX_Y - 2
	dw .MenuData
	db 1 ; default option

.MenuData:
	db SCROLLINGMENU_DISPLAY_ARROWS | SCROLLINGMENU_ENABLE_FUNCTION3 ; flags
	db 5, 0 ; rows, columns
	db SCROLLINGMENU_ITEMS_NORMAL ; item format
	dbw 0, wCurMartCount
	dba .PrintName
	dba .PrintCost
	dba .UpdateText

.PrintName:
	push de
	ld a, [wMenuSelection]
	dec a
	ld hl, WildBuildNames
	call GetNthString
	ld d, h
	ld e, l
	pop hl
	jp PlaceString

.PrintCost:
	ret

.UpdateText:
; Print what the piece costs, and what the player has.
	call SpeechTextbox
	hlcoord 1, 14
	ld de, .TitleString
	call PlaceString
	ld a, [wMenuSelection]
	lb bc, 0, 0
	cp -1
	call nz, WildGetBuildCost
	call WildOpenBuilds
	ld a, [sWildWood]
	ld [wWildCraftPage], a
	ld a, [sWildStone]
	ld [wWildCraftCursor], a
	call CloseSRAM
	ld a, b
	ld [wWildCraftScroll], a
	ld a, c
	ld [wWildCraftNumber], a
	hlcoord 7, 14
	ld de, wWildCraftPage
	call .PrintNumber
	hlcoord 7, 16
	ld de, wWildCraftCursor
	call .PrintNumber
	ld a, [wMenuSelection]
	cp -1
	ret z
	hlcoord 15, 14
	ld de, wWildCraftScroll
	call .PrintNumber
	hlcoord 15, 16
	ld de, wWildCraftNumber
.PrintNumber:
	lb bc, 1, 3
	jp PrintNum

.TitleString:
	db   "WOOD      NEED"
	next "STONE     NEED@"

WildBuildNames:
	list_start
	li "WOOD FENCE"
	li "STONE WALL"
	li "HEDGE"
	li "DIRT PATH"
	li "PAVING"
	li "WOOD FLOOR"
	li "TABLE"
	li "BED"
	li "PC"
	li "LINK MACHINE"
	assert_list_length NUM_BUILDS

WildBuildCosts:
; wood, stone
	table_width 2
	db  1,  0 ; BUILD_FENCE
	db  0,  1 ; BUILD_STONE_WALL
	db  1,  0 ; BUILD_HEDGE
	db  0,  0 ; BUILD_DIRT_PATH
	db  0,  1 ; BUILD_STONE_PATH
	db  1,  0 ; BUILD_WOOD_FLOOR
	db  3,  0 ; BUILD_TABLE
	db  6,  0 ; BUILD_BED
	db  3,  6 ; BUILD_PC
	db  3,  9 ; BUILD_LINK_MACHINE
	assert_table_length NUM_BUILDS

WildUseBuild::
; Called when the player presses A. Return carry if there's something they have built that does
; something. A bed also works while they stand on it.
	call WildCanBuildHere
	ret nc
	call WildGetFacingBuild
	jr nc, .under_player
	cp BUILD_BED
	assert BUILD_BED + 1 == BUILD_PC && BUILD_PC + 1 == BUILD_LINK_MACHINE
	jr nc, .got_build
.under_player
	ld a, [wPlayerMapX]
	ld d, a
	ld a, [wPlayerMapY]
	ld e, a
	call WildGetCell
	call WildFindBuild
	jr nc, .none
	cp BUILD_BED
	jr nz, .none
.got_build
	cp BUILD_BED
	jr z, .bed
	call CloseSRAM
	ld hl, .PCScript
	cp BUILD_PC
	jr z, .script
	ld hl, .LinkScript
	cp BUILD_LINK_MACHINE
	jr z, .script
	and a
	ret

.none
	call CloseSRAM
	and a
	ret

.bed
; The player will wake up in it after losing a battle.
	ld de, sWildBed
	ld bc, WILD_BUILD_LENGTH
	call CopyBytes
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
; The way out leads back here (see WildLeaveCableClub).
	ld a, [wXCoord]
	ld [wWildDungeonX], a
	ld a, [wYCoord]
	ld [wWildDungeonY], a
	ld a, WILD_IN_CABLE_CLUB
	ld [wWildDungeonType], a
	ld a, 1
	ld [wBackupWarpNumber], a
	ld a, GROUP_WILDS
	ld [wBackupMapGroup], a
	ld a, MAP_WILDS
	ld [wBackupMapNumber], a
	ret

.LinkText:
	text "It's linked to the"
	line "CABLE CLUB."

	para "Go there to trade"
	line "or battle?"
	done

WildLeaveCableClub::
; Called when the player takes a warp. If that's the one out of the Cable Club, put them back in front
; of the machine.
	ld a, [wMapGroup]
	cp GROUP_WILDS
	ret nz
	ld a, [wMapNumber]
	cp MAP_WILDS
	ret nz
	ld hl, wWildDungeonType
	ld a, [hl]
	cp WILD_IN_CABLE_CLUB
	ret nz
	ld [hl], WILD_LEFT_CABLE_CLUB
	ld a, [wWildDungeonX]
	ld [wXCoord], a
	ld a, [wWildDungeonY]
	ld [wYCoord], a
	; fallthrough

WildSetAreaMap:
; Set wMapNumber for the area at wWildOriginX, wWildOriginY.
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
	cp MAP_WILDS_POKECENTER_1F
	jr z, .no
	ld hl, wWildDungeonType
	ld b, [hl]
	cp MAP_WILDS_CAMP
	jr nz, .yes
	ld a, b
	cp WILD_LEFT_CABLE_CLUB
	jr nz, .no
.yes
	ld a, b
	cp WILD_LEFT_CABLE_CLUB
	jr nz, .done
	ld [hl], 0
.done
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
	call WildOpenBuilds
	ld hl, sWildBed
	ld a, [hli]
	ld b, a
	ld d, [hl]
	inc hl
	ld e, [hl]
	and a
	jr z, .none
	push bc
	and %11
	ld c, a
	call WildFindBuild
	pop bc
	jr nc, .none
	cp BUILD_BED
	jr nz, .none
	call CloseSRAM
	ld a, d
	and -WILDS_AREA_SIZE
	ld [wWildOriginX], a
	ld a, b
	and 1
	ld c, a
	ld a, d
	and WILDS_AREA_SIZE - 1
	add a
	or c
	ld [wXCoord], a
	ld a, e
	and -WILDS_AREA_SIZE
	ld [wWildOriginY], a
	ld a, b
	and %10
	rrca
	ld c, a
	ld a, e
	and WILDS_AREA_SIZE - 1
	add a
	or c
	ld [wYCoord], a
	jp WildSetAreaMap

.none
	jp CloseSRAM

WildDrawBuildCursor::
; Draw a frame around the place in front of the player.
	ld a, [wWildBuildPiece]
	and a
	ret z
	ld a, [wPlayerStepFlags]
	and a
	ret nz ; it would jump around
	ld a, [wStateFlags]
	bit TEXT_STATE_F, a
	ret nz
	ld a, [wPlayerDirection]
	and %1100
	rrca
	rrca
	ld e, a
	ld d, 0
	ld hl, .Places
	add hl, de
	add hl, de
	ld a, [hli]
	ld e, [hl]
	ld d, a
	farcall WildGetSpritePlace
	ld hl, .Sprites
	ld a, 4
.loop
	push af
	ldh a, [hUsedSpriteIndex]
	cp OAM_SIZE
	jr nc, .full
	ld c, a
	ld b, HIGH(wShadowOAM)
	ld a, [hli]
	add e
	ld [bc], a
	inc c
	ld a, [hli]
	add d
	ld [bc], a
	inc c
	ld a, BUILD_CURSOR_TILE
	ld [bc], a
	inc c
	ld a, [hli]
	ld [bc], a
	inc c
	ld a, c
	ldh [hUsedSpriteIndex], a
	pop af
	dec a
	jr nz, .loop
	ret

.full
	pop af
	ret

.Places: ; the player is in column and row 4
	db 4, 5 ; down
	db 4, 3 ; up
	db 3, 4 ; left
	db 5, 4 ; right

.Sprites: ; y, x, attributes
	db 0, 0, OAM_BANK1 | PAL_OW_RED
	db 0, 8, OAM_BANK1 | PAL_OW_RED | OAM_XFLIP
	db 8, 0, OAM_BANK1 | PAL_OW_RED | OAM_YFLIP
	db 8, 8, OAM_BANK1 | PAL_OW_RED | OAM_XFLIP | OAM_YFLIP

WildBuildCursorGFX:
	dw `33333000
	dw `31113000
	dw `31333000
	dw `31300000
	dw `33300000
	dw `00000000
	dw `00000000
	dw `00000000
