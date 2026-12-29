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
	call WildReturnOldBuilds
.done
	jp CloseSRAM

WildReturnOldBuilds:
; In a previous version, there was furniture outside, and walls. Take those back.
	ld hl, sWildBuilds
	ld bc, NUM_WILD_BUILDS
.loop
	ld a, [hl]
	srl a
	srl a
	cp BUILD_STONE_WALL
	jr z, .return
	cp NUM_BUILDS + 1
	jr c, .next
.return
	ld [hl], 0
	push hl
	push bc
	ld hl, .Costs
	sub BUILD_STONE_WALL
	jr z, .got_cost
	sub NUM_BUILDS - BUILD_STONE_WALL
	add a
	ld c, a
	ld b, 0
	add hl, bc
.got_cost
	ld a, [hli]
	ld b, a
	ld c, [hl]
	call WildAddMaterials
	call WildOpenBuilds
	pop bc
	pop hl
.next
	inc hl
	inc hl
	inc hl
	assert WILD_BUILD_LENGTH == 3
	dec bc
	ld a, b
	or c
	jr nz, .loop
	ret

.Costs: ; wood, stone
	db 0, 1 ; stone wall
	db 3, 0 ; table
	db 6, 0 ; bed
	db 3, 6 ; PC
	db 3, 9 ; link machine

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
	call WildAddHouses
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
	ld e, a
	ld a, b
	srl a
	srl a
	ld c, a ; BUILD_*
	call WildSetGridCell
	ld a, BANK(wWildBuildSkins)
	ldh [rWBK], a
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

WildSetGridCell:
; Put c in cell d, e of wWildBuildGrid. Preserves bc.
; e * WILD_BUILD_GRID_WIDTH + d
	ld a, e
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
	ld a, BANK(wWildBuildGrid)
	ldh [rWBK], a
	ld [hl], c
	ld a, 1
	ldh [rWBK], a
	ret

WildCanBuildHere:
; Return carry if the player is on the surface, or inside of a house.
	call WildIsInHouse
	ret c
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
	call WildIsInHouse
	jr nc, .outside
	call WildTryFurniture
	jr .got_script

.outside
	call WildFindFacingHouse
	call CloseSRAM ; preserves f
	ld hl, WildRemoveHouseScript
	jr c, .got_script
	call WildGetFacingBuild
	call CloseSRAM
	ld hl, .RemoveScript
	jr c, .got_script
	ld a, [wWildBuildPiece]
	cp FIRST_BUILD_HOUSE
	jr c, .piece
	call WildCheckBuildMaterials
	ld hl, WildNoBuildMaterialsScript
	jr nc, .got_script
	ld hl, WildPlaceHouseScript
	jr .got_script

.piece
	call WildCheckBuildSpot
	ld hl, .NoRoomScript
	jr nc, .got_script
	call WildCheckBuildMaterials
	ld hl, WildNoBuildMaterialsScript
	jr nc, .got_script
	ld hl, .PlaceScript
.got_script
	ld a, BANK(.PlaceScript)
	call CallScript
	scf
	ret

.PlaceScript:
	callasm WildPlacePiece
	iffalse WildBuildFailedScript
	end

.RemoveScript:
	callasm WildRemovePiece
	end

.NoRoomScript:
	playsound SFX_WRONG
	end

WildNoBuildMaterialsScript:
	playsound SFX_WRONG
	opentext
	writetext .NoMaterialsText
	waitbutton
	closetext
	callasm WildLoadBuildCursor
	end

.NoMaterialsText:
	text "You need more"
	line "WOOD or STONE."
	done

WildBuildFailedScript:
	playsound SFX_WRONG
	opentext
	writetext .FailedText
	waitbutton
	closetext
	callasm WildLoadBuildCursor
	end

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
	call WildPayForBuild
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

WildPayForBuild:
; Take the materials for wWildBuildPiece.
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
	jp CloseSRAM

WildRemovePiece:
; Take back the piece in front of the player, and what it's made of.
	call WildGetFacingBuild
	ret nc
	ld [hl], 0
	call WildReturnMaterials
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

WildReturnMaterials:
; Give the player what BUILD_* a costs.
	call WildGetBuildCost
	; fallthrough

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
	line "on the surface and"
	cont "in your houses."
	done

WildBuildMenu:
; Choose wWildBuildPiece from the list.
	call WildIsInHouse
	ld de, .Outside
	jr nc, .got_list
	ld de, .Inside
.got_list
	ld hl, wCurMartCount
	ld c, 0 ; place of the current one in the list
	ld a, [de]
	inc de
	ld [hli], a
	ld b, a
	push bc
.list_loop
	ld a, [de]
	inc de
	ld [hli], a
	push hl
	ld hl, wWildBuildPiece
	cp [hl]
	pop hl
	jr nz, .next
	pop af
	push af
	sub b
	ld c, a
.next
	dec b
	jr nz, .list_loop
	ld [hl], -1
	pop af
	ld b, a ; length
	push bc

	hlcoord 0, 0
	lb bc, 10, 18
	call Textbox
	call SpeechTextbox
	ld hl, .MenuHeader
	call CopyMenuHeader
	pop bc
	ld a, b
	sub 4
	ld b, a
	ld a, c
	sub b
	jr c, .cursor_at_top
; the last ones are never at the top
	inc a
	ld [wMenuCursorPosition], a
	ld a, b
	jr .got_scroll
.cursor_at_top
	ld a, 1
	ld [wMenuCursorPosition], a
	ld a, c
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

.Outside:
	db .OutsideEnd - @ - 1
	db BUILD_SMALL_HOUSE
	db BUILD_MEDIUM_HOUSE
	db BUILD_LARGE_HOUSE
	db BUILD_FENCE
	db BUILD_HEDGE
	db BUILD_DIRT_PATH
	db BUILD_STONE_PATH
	db BUILD_WOOD_FLOOR
.OutsideEnd

.Inside:
	db NUM_FURNITURE
for n, NUM_FURNITURE
	db FIRST_BUILD_FURNITURE + n
endr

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
	li "SMALL HOUSE"
	li "MEDIUM HOUSE"
	li "LARGE HOUSE"
	li "TABLE"
	li "STOOL"
	li "BED"
	li "PC"
	li "LINK MACHINE"
	li "BOOKSHELF"
	li "TV"
	assert_list_length NUM_BUILD_ITEMS

WildBuildCosts:
; wood, stone
	table_width 2
	db  1,  0 ; BUILD_FENCE
	db  0,  1 ; BUILD_STONE_WALL
	db  1,  0 ; BUILD_HEDGE
	db  0,  0 ; BUILD_DIRT_PATH
	db  0,  1 ; BUILD_STONE_PATH
	db  1,  0 ; BUILD_WOOD_FLOOR
	db 20, 10 ; BUILD_SMALL_HOUSE
	db 35, 20 ; BUILD_MEDIUM_HOUSE
	db 60, 35 ; BUILD_LARGE_HOUSE
	db  3,  0 ; BUILD_TABLE
	db  1,  0 ; BUILD_STOOL
	db  6,  0 ; BUILD_BED
	db  3,  6 ; BUILD_PC
	db  3,  9 ; BUILD_LINK_MACHINE
	db  8,  0 ; BUILD_BOOKSHELF
	db  3,  5 ; BUILD_TV
	assert_table_length NUM_BUILD_ITEMS

WildUseBuild::
; Called when the player presses A. Return carry if there's something they have built that does
; something.
	call WildIsInHouse
	ret nc
	jp WildUseFurniture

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
	ld a, [wWildBuildPiece]
	cp FIRST_BUILD_FURNITURE
	jr nc, .furniture
	cp FIRST_BUILD_HOUSE
	jr nc, .house
	call GetFacingTileCoord
	ld hl, wWildHouseLeft
	ld a, d
	ld [hli], a
	ld a, e
	ld [hli], a
	assert wWildHouseTop == wWildHouseLeft + 1 && wWildHouseWidth == wWildHouseLeft + 2
	ld a, 1
	ld [hli], a
	ld [hl], a
	assert wWildHouseHeight == wWildHouseLeft + 3
	jr .got_place

.house
	call WildChooseHouseSpot
	jr .got_place

.furniture
	call WildChooseFurnitureSpot
	ld hl, wWildHouseLeft
	ld a, [hl]
	add 4
	ld [hli], a
	ld a, [hl]
	add 4
	ld [hl], a

.got_place
; The player is in column and row 4 of the screen.
	ld a, [wXCoord]
	ld b, a
	ld a, [wWildHouseLeft]
	sub b
	ld d, a
	ld a, [wYCoord]
	ld b, a
	ld a, [wWildHouseTop]
	sub b
	ld e, a
	farcall WildGetSpritePlace
	ld c, OAM_BANK1 | PAL_OW_RED
	call .Corner
	ld a, [wWildHouseWidth]
	call .GetOffset
	add d
	ld d, a
	ld c, OAM_BANK1 | PAL_OW_RED | OAM_XFLIP
	call .Corner
	ld a, [wWildHouseHeight]
	call .GetOffset
	add e
	ld e, a
	ld c, OAM_BANK1 | PAL_OW_RED | OAM_XFLIP | OAM_YFLIP
	call .Corner
	ld a, [wWildHouseWidth]
	call .GetOffset
	ld b, a
	ld a, d
	sub b
	ld d, a
	ld c, OAM_BANK1 | PAL_OW_RED | OAM_YFLIP
	jr .Corner

.GetOffset:
; Return the distance between the corners of a cells in a.
	swap a
	sub 8
	ret

.Corner:
; Add the sprite at d, e with attributes c.
	ldh a, [hUsedSpriteIndex]
	cp OAM_SIZE
	ret nc
	ld l, a
	ld h, HIGH(wShadowOAM)
	ld a, e
	ld [hli], a
	ld a, d
	ld [hli], a
	ld a, BUILD_CURSOR_TILE
	ld [hli], a
	ld a, c
	ld [hli], a
	ld a, l
	ldh [hUsedSpriteIndex], a
	ret

WildBuildCursorGFX:
	dw `33333000
	dw `31113000
	dw `31333000
	dw `31300000
	dw `33300000
	dw `00000000
	dw `00000000
	dw `00000000
