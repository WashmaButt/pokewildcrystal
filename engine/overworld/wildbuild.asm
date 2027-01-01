; Building, like in PokeWilds: on the surface, the player can put fences, paths and furniture on any
; open ground, and take them back.
;
; BUILD in the START menu shows a list. After that, a frame marks the place in front of the player: A
; puts the piece there. With REMOVE, there's a cross instead, and A takes back what's there. START shows
; the list again, and SELECT ends it. Anything else that happens, such as a battle, ends it too.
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
	ld hl, sWildCrops
	ld bc, NUM_WILD_CROPS * WILD_CROP_LENGTH
	assert BANK(sWildCrops) == BANK(sWildBuilds)
	xor a
	call ByteFill
	call CloseSRAM
	farcall WildClearPads
	ret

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
	call CloseSRAM
	farcall WildSaveCrops
	farcall WildSavePads
	ret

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
	call CloseSRAM
	farcall WildLoadCrops
	farcall WildLoadPads
	ret

WildReturnOldBuilds:
; Called after loading a save from an older version. There was furniture outside, and walls. Take those
; back.
	call WildOpenBuilds
	ld hl, sWildBuilds
	ld bc, NUM_WILD_BUILDS
.loop
	ld a, [hl]
	srl a
	srl a
	cp BUILD_GATE ; it was a stone wall
	jr z, .return
	cp OLD_NUM_BUILDS + 1
	jr c, .next
.return
	ld [hl], 0
	push hl
	push bc
	ld hl, .Costs
	sub BUILD_GATE
	jr z, .got_cost
	sub OLD_NUM_BUILDS - BUILD_GATE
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
	xor a
	ld c, (wWildBuildCopies - wWildBuildGrid) / 16
	assert (wWildBuildCopies - wWildBuildGrid) / 16 < $100
.clear_loop ; it's large, and this is faster than ByteFill
rept 16
	ld [hli], a
endr
	dec c
	jr nz, .clear_loop
	ld bc, (wWildBuildCopies - wWildBuildGrid) % 16
	call ByteFill
	ld a, 1
	ldh [rWBK], a
	ld hl, wWildBuildFlags
	res WILD_BUILD_SHOWN_F, [hl]
	res WILD_BUILD_FAILED_F, [hl]
	xor a
	ld [wWildDoorCount], a
	ld a, BANK(wWildLampCount)
	ldh [rWBK], a
	xor a
	ld [wWildLampCount], a
	ld a, BANK(wWildRipeCropCount)
	ldh [rWBK], a
	xor a
	ld [wWildRipeCropCount], a
	inc a
	ldh [rWBK], a
	ld a, [wWildOriginX]
	sub MAP_CONNECTION_PADDING_WIDTH + 1
	ld [wWildGenX], a
	ld a, [wWildOriginY]
	sub MAP_CONNECTION_PADDING_WIDTH + 1
	ld [wWildGenY], a

	call WildOpenBuilds
	ld hl, sWildBuilds
	ld de, WILD_BUILD_LENGTH
	ld bc, NUM_WILD_BUILDS ; WildIsBuildEntryHere needs to know how many are left
	assert NUM_WILD_BUILDS % 8 == 0
	assert WILD_BUILD_KIND == 0 && WILD_BUILD_X == 1 && WILD_BUILD_Y == 2
.loop
rept 8
	ld a, [hl]
	and a
	call nz, .Check
	add hl, de
	dec bc
endr
	ld a, b
	or c
	jr nz, .loop
	pop af
	ldh [rWBK], a
	ret

.Check:
; Add the piece at hl if it's near. Preserves bc, de and hl.
	push de
	inc hl
	ld a, [wWildGenX]
	ld d, a
	ld a, [hl]
	sub d
	cp WILDS_BUFFER_SIZE + 2
	jr nc, .far
	ld d, a
	inc hl
	ld a, [wWildGenY]
	ld e, a
	ld a, [hld]
	sub e
	cp WILDS_BUFFER_SIZE + 2
	call c, .CheckPage
.far
	dec hl
	pop de
	ret

.CheckPage:
; Add the piece at hl - 1, unless it's on another page.
	push af
	dec hl
	call WildIsBuildEntryHere
	inc hl
	jr z, .is_here
	pop af
	ret
.is_here
	pop af
	; fallthrough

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
	jp nc, .skip
	ld e, a
	ld a, b
	srl a
	srl a
	ld c, a ; BUILD_*
	cp BUILD_GARDEN
	call z, .AddCrop
	ld a, c
	cp BUILD_LAMP
	jr nz, .no_lamp
	farcall WildAddLamp
.no_lamp
	ld a, c
	cp FIRST_BUILD_PART + BUILD_DOOR - BUILD_ROOF
	call nc, .AddDoor
	call WildSetGridCell
	ld a, c
	ld c, PAD_BUILD_SKIN
	cp BUILD_TELEPORT_PAD
	jr z, .got_skin
	ld c, a
	sub FIRST_BUILD_PART
	jr c, .got_skin
; The parts have three skins for each style.
	ld b, NUM_BUILDS + 1
.style_loop
	cp NUM_HOUSE_PARTS
	jr c, .got_style
	sub NUM_HOUSE_PARTS
	inc b
	inc b
	inc b
	assert HOUSE_STYLE_SKINS == 3
	jr .style_loop
.got_style
	cp BUILD_DOOR - FIRST_BUILD_PART
	jr nz, .got_part
	dec a ; the same as for windows
.got_part
	add b
	ld c, a
.got_skin
	pop hl
	ld d, [hl]
	dec hl
	ld b, [hl]
	inc hl
	inc hl
	ld e, [hl]
	push bc
	push de
	farcall WildClearCliff
	pop de
	push de
	farcall WildClearHarvestBlock
	pop de
	push de
	farcall WildClearSwampPlants
	pop de
	pop bc
	ld a, c
	sub BUILD_GARDEN
	cp BUILD_LAMP - BUILD_GARDEN + 1
	call c, .AddFence
	ld a, c
	cp BUILD_GATE + 1
	call c, .AddFence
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
	pop bc
	ret

.skip
	pop hl
	pop hl
	pop bc
	ret

.AddCrop:
; Return in c what the garden at hl looks like. Preserves de.
	push de
	ld c, [hl]
	inc hl
	ld d, [hl]
	inc hl
	ld e, [hl]
	farcall WildGetCropLook
	pop de
	ret

.AddFence:
; Return in c the skin for fence, gate, lamp or garden c in block d, e of the world, and count what's below it.
	push bc
	farcall WildGetHarvestBlock
	pop bc
	ret nc
	ld e, [hl]
	farcall WildGetFenceGround
	ld a, c
	cp BUILD_GARDEN
	jr c, .no_garden
	cp BUILD_LAMP
	jr z, .no_garden
	ld d, l
	jr .got_ground
.no_garden
	ld a, e
	and a
	assert WILD_FENCE_OTHER == 0
	jr z, .got_ground
; fence, gate or lamp on green ground
	ld a, c
	cp BUILD_LAMP
	ld c, GREEN_BUILD_SKIN + 2
	jr z, .got_art
	add GREEN_BUILD_SKIN - BUILD_FENCE
	assert BUILD_GATE == BUILD_FENCE + 1
	ld c, a
	jr .got_art
.got_ground
	ld a, d
	and a
	jr z, .got_art
; Swamps have both grounds: water, and mud with that of the usual ones.
	cp FENCE_ART_GROUND_1
	jr nz, .no_swamp
	ld a, BANK(wWildBuildSkins)
	ldh [rWBK], a
	ld b, 0
	ld hl, wWildBuildSkins
	add hl, bc
	ld [hl], TRUE
	ld a, 1
	ldh [rWBK], a
.no_swamp
	ld a, c
	cp BUILD_LAMP
	ld a, d
	jr z, .lamp
	ld a, c
	cp BUILD_GARDEN
	ld a, d
	jr nc, .garden
	dec a
	add a
	add NUM_BUILDS + NUM_HOUSE_STYLES * HOUSE_STYLE_SKINS
	add c
	jr .got_fence_skin
.lamp
	add NUM_BUILDS + NUM_HOUSE_STYLES * HOUSE_STYLE_SKINS + (NUM_FENCE_ARTS - 1) * 2
	jr .got_fence_skin
.garden
	add a
	add d
	add NUM_BUILDS + NUM_HOUSE_STYLES * HOUSE_STYLE_SKINS + (NUM_FENCE_ARTS - 1) * 3 - 3 + 1 - BUILD_GARDEN
	add c
.got_fence_skin
	ld c, a
.got_art
	ld d, 0
	ld hl, wWildFenceGrounds
	add hl, de
	ld a, BANK(wWildFenceGrounds)
	ldh [rWBK], a
	inc [hl]
	jr nz, .counted
	dec [hl]
.counted
	ld a, 1
	ldh [rWBK], a
	ret

.AddDoor:
; If the part c in cell d, e of the grid is a door in the area, add it to the list. Preserves bc and de.
	sub FIRST_BUILD_PART
	and NUM_HOUSE_PARTS - 1
	cp BUILD_DOOR - FIRST_BUILD_PART
	ret nz
	ld a, d
	sub (MAP_CONNECTION_PADDING_WIDTH + 1) * 2
	cp WILDS_AREA_SIZE * 2
	ret nc
	ld a, e
	sub (MAP_CONNECTION_PADDING_WIDTH + 1) * 2
	cp WILDS_AREA_SIZE * 2
	ret nc
	ld hl, wWildDoorCount
	ld a, [hl]
	cp MAX_WILD_DOORS + 1
	ret nc
	inc [hl]
	cp MAX_WILD_DOORS
	ret z
	push bc
	add a
	ld c, a
	ld b, 0
	ld hl, wWildDoors
	add hl, bc
	pop bc
	ld a, d
	sub (MAP_CONNECTION_PADDING_WIDTH + 1) * 2
	ld [hli], a
	ld a, e
	sub (MAP_CONNECTION_PADDING_WIDTH + 1) * 2
	ld [hl], a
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

WildGetFacingCell::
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
	call WildIsBuildHere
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
	ld c, b
	and a
	ret

.found
	pop bc
	ld c, b
	ld a, [hl]
	srl a
	srl a
	scf
	ret

WildFindFreeBuild:
; Return carry and the address of a free entry in hl if there is one, and how many entries are left in
; bc. SRAM has to be open. Preserves de.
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
	call WildGetFacingBuild
	call CloseSRAM
	ld a, [wWildBuildPiece]
	jr nc, .nothing_there
	cp FIRST_BUILD_REMOVAL
	ld hl, WildBuildOccupiedScript
	jr c, .got_script
	cp BUILD_REMOVE
	ld hl, .RemoveScript
	jr z, .got_script
	call WildIsFacingHouse
	ld hl, .NoRoomScript
	jr nc, .got_script
	ld hl, WildRemoveHouseScript
	jr .got_script

.nothing_there
	cp FIRST_BUILD_REMOVAL
	ld hl, .NoRoomScript
	jr nc, .got_script
	call WildCheckBuildSpot
	ld hl, .NoRoomScript
	jr nc, .got_script
	call WildCheckBuildMaterials
	ld hl, WildNoBuildMaterialsScript
	jr nc, .got_script
	ld hl, .PlaceScript
	ld a, [wWildBuildPiece]
	cp BUILD_TELEPORT_PAD
	jr nz, .got_script
	farcall WildHasPadRoom
	ld hl, .TooManyPadsScript
	jr nc, .got_script
	ld hl, .PlacePadScript
.got_script
	ld a, BANK(.PlaceScript)
	call CallScript
	scf
	ret

.PlaceScript:
	callasm WildPlacePiece
	iffalse WildBuildFailedScript
	end

.PlacePadScript:
	callasm WildPlacePiece
	iffalse WildBuildFailedScript
	farsjump WildNewPadScript

.TooManyPadsScript:
	farsjump WildTooManyPadsScript

.RemoveScript:
	callasm WildRemovePiece
	end

.NoRoomScript:
	playsound SFX_WRONG
	end

WildBuildOccupiedScript:
	playsound SFX_WRONG
	opentext
	writetext .OccupiedText
	waitbutton
	closetext
	callasm WildLoadBuildCursor
	end

.OccupiedText:
	text "Choose REMOVE to"
	line "take that back."
	done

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
	jr z, .free
	ld c, a
	farcall WildIsSwampWater
	jr nc, .no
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
	cp BUILD_PARTS_END
	jr nc, .got_id
	sub FIRST_BUILD_PART
	jr c, .no_part
; It doesn't depend on the style.
	and NUM_HOUSE_PARTS - 1
.no_part
	add FIRST_BUILD_PART
.got_id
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
	call WildOpenHouses
	ld hl, sWildWood
	ld a, b
	call .Check
	jr c, .no
	assert sWildStone == sWildWood + 2
	ld a, c
	call .Check
	jr c, .no
	call CloseSRAM
	scf
	ret
.no
	call CloseSRAM
	and a
	ret

.Check:
; Return carry if the number at hl is less than a.
	push bc
	ld b, a
	ld a, [hli]
	and a
	ld a, [hli]
	jr nz, .enough ; carry isn't set
	cp b
.enough
	pop bc
	ret

WildPlacePiece:
; Put wWildBuildPiece in front of the player. Set wScriptVar if it worked.
	call GetFacingTileCoord
	ld a, [wWildBuildPiece]
	cp FIRST_BUILD_PART
	jr c, .got_piece
	cp BUILD_PARTS_END
	jr nc, .got_piece
	call WildGetBuildStyle
	add a
	add a
	assert NUM_HOUSE_PARTS == 1 << 2
	ld hl, wWildBuildPiece
	add [hl]
.got_piece
	add a
	add a
	ld b, a
	call WildGetCell ; preserves b
	ld a, b
	or c
	call WildOpenBuilds
	call WildAddBuild
	call CloseSRAM ; preserves f
	jr nc, .failed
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
	xor a
	ld [wScriptVar], a
	ret

WildPayForBuild:
; Take the materials for wWildBuildPiece.
	ld a, [wWildBuildPiece]
	call WildGetBuildCost
	call WildOpenHouses
	ld hl, sWildWood + 1
	ld a, [hl]
	sub b
	ld [hld], a
	jr nc, .got_wood
	dec [hl]
.got_wood
	ld hl, sWildStone + 1
	ld a, [hl]
	sub c
	ld [hld], a
	jr nc, .got_stone
	dec [hl]
.got_stone
	jp CloseSRAM

WildRemovePiece:
; Take back the piece in front of the player, and what it's made of.
	call WildGetFacingBuild
	call CloseSRAM ; preserves f
	ret nc
	call WildRemovePart
	farcall WildGenerateMap
	ld de, SFX_STRENGTH
	call PlaySFX
	; fallthrough

WildRedrawBuilds::
	farcall WildRedrawMap
	call WildIsInHouse
	jr c, WildLoadBuildCursor ; rooms have palettes of their own
	farcall WildReloadPals
	; fallthrough

WildLoadBuildCursor:
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	ld de, WildBuildCursorGFX
	ld a, [wWildBuildPiece]
	cp FIRST_BUILD_REMOVAL
	jr c, .got_gfx
	ld de, WildRemoveCursorGFX
.got_gfx
	ld hl, vTiles0 tile BUILD_CURSOR_TILE
	lb bc, BANK(WildBuildCursorGFX), 1
	call Get2bpp
	pop af
	ldh [rVBK], a
	ret

WildReturnPiece::
; Give the player what BUILD_* c costs.
	ld a, c
	; fallthrough

WildReturnMaterials:
; Give the player what BUILD_* a costs.
	call WildGetBuildCost
	; fallthrough

WildAddMaterials::
; Give the player b wood and c stone.
	call WildOpenHouses
	ld hl, sWildWood
	ld a, b
	call .Add
	ld hl, sWildStone
	ld a, c
	call .Add
	jp CloseSRAM

.Add:
; Add a to the number at hl. Preserves bc.
	push bc
	ld b, [hl]
	inc hl
	add [hl]
	ld c, a
	jr nc, .no_carry
	inc b
.no_carry
	ld a, c
	sub LOW(MAX_BUILD_MATERIAL)
	ld a, b
	sbc HIGH(MAX_BUILD_MATERIAL)
	jr c, .got_sum
	ld bc, MAX_BUILD_MATERIAL
.got_sum
	ld a, c
	ld [hld], a
	ld [hl], b
	pop bc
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
.menu_loop
	call ScrollingMenu
	ld a, [wMenuJoypad]
	cp PAD_LEFT
	jr z, .last_style
	cp PAD_RIGHT
	jr z, .next_style
	cp PAD_A
	ld a, [wMenuSelection]
	jr z, .chosen
	xor a
.chosen
	ld [wWildBuildPiece], a
	ret

.last_style
	call .HasStyle
	jr nc, .got_style
	ld a, [wWildBuildStyle]
	and a
	jr nz, .not_first
	ld a, NUM_HOUSE_STYLES + 1
.not_first
	dec a
	jr .set_style

.next_style
	call .HasStyle
	jr nc, .got_style
	ld a, [wWildBuildStyle]
	inc a
	cp NUM_HOUSE_STYLES + 1
	jr c, .set_style
	xor a
.set_style
	ld [wWildBuildStyle], a
.got_style
	ld a, [wMenuCursorY]
	ld [wMenuCursorPosition], a
	jr .menu_loop

.HasStyle:
; Return carry if the current entry comes in several styles.
	ld a, [wMenuSelection]
	sub FIRST_BUILD_PART
	cp NUM_HOUSE_PARTS
	ret

.Outside:
	db .OutsideEnd - @ - 1
	db BUILD_REMOVE
	db BUILD_REMOVE_HOUSE
	db BUILD_ROOF
	db BUILD_WALL
	db BUILD_WINDOW
	db BUILD_DOOR
	db BUILD_FENCE
	db BUILD_GATE
	db BUILD_HEDGE
	db BUILD_DIRT_PATH
	db BUILD_STONE_PATH
	db BUILD_WOOD_FLOOR
	db BUILD_GARDEN
	db BUILD_LAMP
	db BUILD_TELEPORT_PAD
.OutsideEnd

.Inside:
	db 1 + NUM_FURNITURE
	db BUILD_REMOVE
for n, NUM_FURNITURE
	db FIRST_BUILD_FURNITURE + n
endr

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 1, 1, 18, TEXTBOX_Y - 2
	dw .MenuData
	db 1 ; default option

.MenuData:
	db SCROLLINGMENU_DISPLAY_ARROWS | SCROLLINGMENU_ENABLE_FUNCTION3 | SCROLLINGMENU_ENABLE_LEFT | SCROLLINGMENU_ENABLE_RIGHT ; flags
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
; Print what the piece costs, what the player has, and the style at the top.
	call SpeechTextbox
	ld a, [wMenuSelection]
	ld de, .RemoveString
	cp BUILD_REMOVE
	jr z, .removal
	ld de, .RemoveHouseString
	cp BUILD_REMOVE_HOUSE
	jr nz, .no_removal
.removal
	hlcoord 1, 14
	call PlaceString
	hlcoord 1, 0
	ld de, .NoStyleString
	jp PlaceString

.no_removal
	hlcoord 1, 14
	ld de, .TitleString
	call PlaceString
	hlcoord 1, 0
	ld de, .NoStyleString
	push hl
	call PlaceString
	pop hl
	call .HasStyle
	jr nc, .no_style
	ld a, [wWildBuildStyle]
	cp NUM_HOUSE_STYLES + 1
	jr c, .valid_style
	xor a
	ld [wWildBuildStyle], a
.valid_style
	push hl
	ld hl, .StyleStrings
	call GetNthString
	ld d, h
	ld e, l
	pop hl
	call PlaceString
.no_style
	call WildOpenHouses
	hlcoord 7, 14
	ld de, sWildWood
	lb bc, 2, 3
	call PrintNum
	hlcoord 7, 16
	ld de, sWildStone
	lb bc, 2, 3
	call PrintNum
	call CloseSRAM
	ld a, [wMenuSelection]
	cp -1
	ret z
	call WildGetBuildCost
	ld a, b
	ld [wWildCraftScroll], a
	ld a, c
	ld [wWildCraftNumber], a
	hlcoord 15, 14
	ld de, wWildCraftScroll
	call .PrintNumber
	hlcoord 15, 16
	ld de, wWildCraftNumber
.PrintNumber:
	lb bc, 1, 3
	jp PrintNum

.RemoveString:
	db   "Take back a piece"
	next "and what it cost.@"

.RemoveHouseString:
	db   "Take down a whole"
	next "building.@"

.NoStyleString:
	db "────────────────@"

.StyleStrings:
	db "BIOME STYLE ▶@"
	db "CLAY TILES ▶@"
	db "SANDSTONE ▶@"
	db "SNOWY LOGS ▶@"

.TitleString:
	db   "WOOD      NEED"
	next "STONE     NEED@"

WildBuildNames:
	list_start
	li "WOOD FENCE"
	li "FENCE GATE"
	li "HEDGE"
	li "DIRT PATH"
	li "PAVING"
	li "WOOD FLOOR"
	li "GARDEN"
	li "" ; sprouts
	li "" ; berries
	li "LAMP"
rept FIRST_BUILD_PART - NUM_BUILDS - 1
	li "" ; unused
endr
	li "ROOF"
	li "WALL"
	li "WINDOW"
	li "DOOR"
rept BUILD_PARTS_END - BUILD_DOOR - 1
	li "" ; in the other styles
endr
	li "TELEPORT PAD"
	li "TABLE"
	li "STOOL"
	li "BED"
	li "PC"
	li "LINK MACHINE"
	li "BOOKSHELF"
	li "TV"
	li "FRIDGE"
	li "RED RUG"
	li "BLUE RUG"
	li "GREEN RUG"
	li "PLANT"
	li "CACTUS"
	li "FLOWERS"
	li "REMOVE"
	li "REMOVE HOUSE"
	assert_list_length NUM_BUILD_ITEMS

WildBuildCosts:
; wood, stone
	table_width 2
	db  1,  0 ; BUILD_FENCE
	db  2,  0 ; BUILD_GATE
	db  1,  0 ; BUILD_HEDGE
	db  0,  0 ; BUILD_DIRT_PATH
	db  0,  1 ; BUILD_STONE_PATH
	db  1,  0 ; BUILD_WOOD_FLOOR
	db  2,  0 ; BUILD_GARDEN
	db  0,  0 ; BUILD_SPROUTS
	db  0,  0 ; BUILD_BERRY_BUSH
	db  1,  4 ; BUILD_LAMP
	ds (FIRST_BUILD_PART - NUM_BUILDS - 1) * 2, 0 ; unused
	db  2,  1 ; BUILD_ROOF
	db  1,  2 ; BUILD_WALL
	db  2,  2 ; BUILD_WINDOW
	db  4,  0 ; BUILD_DOOR
	ds (BUILD_PARTS_END - BUILD_DOOR - 1) * 2, 0 ; in the other styles
	db  2, 10 ; BUILD_TELEPORT_PAD
	db  3,  0 ; BUILD_TABLE
	db  1,  0 ; BUILD_STOOL
	db  6,  0 ; BUILD_BED
	db  3,  6 ; BUILD_PC
	db  3,  9 ; BUILD_LINK_MACHINE
	db  8,  0 ; BUILD_BOOKSHELF
	db  3,  5 ; BUILD_TV
	db  1,  6 ; BUILD_FRIDGE
	db  1,  0 ; BUILD_RED_RUG
	db  1,  0 ; BUILD_BLUE_RUG
	db  1,  0 ; BUILD_GREEN_RUG
	db  2,  1 ; BUILD_PLANT
	db  2,  1 ; BUILD_CACTUS
	db  2,  0 ; BUILD_FLOWERS
	db  0,  0 ; BUILD_REMOVE
	db  0,  0 ; BUILD_REMOVE_HOUSE
	assert_table_length NUM_BUILD_ITEMS

WildUseBuild::
; Called when the player presses A. Return carry if there's something they have built that does
; something.
	call WildIsInHouse
	jp c, WildUseFurniture
	call WildCanBuildHere
	ret nc
	call WildGetFacingBuild
	call CloseSRAM ; preserves af
	ret nc
	cp BUILD_TELEPORT_PAD
	jr z, .pad
	cp BUILD_GARDEN
	jr nz, .no
	ld a, BANK(WildGardenScript)
	ld hl, WildGardenScript
	jr .got_script
.pad
	ld a, BANK(WildPadScript)
	ld hl, WildPadScript
.got_script
	call CallScript
	scf
	ret

.no
	and a
	ret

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
	cp FIRST_BUILD_REMOVAL
	jr nc, .one_cell
	cp FIRST_BUILD_FURNITURE
	jr nc, .furniture
.one_cell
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

WildRemoveCursorGFX: ; a quarter of a cross
	dw `33300000
	dw `31130000
	dw `31113000
	dw `03111300
	dw `00311130
	dw `00031113
	dw `00003111
	dw `00000311

WildAlignNewSprite::
; CopyObjectStruct puts the sprite of map object [hMapObjectIndex] where it belongs at the end of the
; player's step. If the player is still on the way, move it by what the screen has scrolled, or it
; would be shown up to a cell away from where the object is until it's gone.
	ld a, [wPlayerStepFlags]
	and a
	ret z
	bit PLAYERSTEP_STOP_F, a
	ret nz
	ldh a, [hMapObjectIndex]
	call GetMapObject
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	ret z
	call GetObjectStruct
	ld hl, OBJECT_SPRITE_X
	add hl, bc
	ld a, [wPlayerStepVectorX]
	ld d, a
	ldh a, [hSCX]
	call .Align
	assert OBJECT_SPRITE_Y == OBJECT_SPRITE_X + 1
	inc hl
	ld a, [wPlayerStepVectorY]
	ld d, a
	ldh a, [hSCY]
; fallthrough

.Align:
; It isn't scrolled by d yet in this frame. The screen is at a multiple of 16 between steps.
	add d
	and $f
	ret z
	bit 7, d
	jr z, .got_distance
	sub 16
.got_distance
	ld e, a
	ld a, [hl]
	sub e
	ld [hl], a
	ret

WildIsFencedIn::
; Return carry if the player has fenced in the point d, e, so that no wild Pokemon appears there. That's
; if something is in the way in all four directions, and at least two of them have a piece. From inside
; of a fence of any shape, this always finds it. Preserves de.
	ld a, [wWildBuildFlags]
	and 1 << WILD_BUILD_SHOWN_F
	ret z
	ld hl, .Directions
	lb bc, NUM_DIRECTIONS, 0 ; c = number of pieces
.direction_loop
	push de
	push bc
	ld b, MAX_YARD_SIZE
.step_loop
	ld a, d
	add [hl]
	ld d, a
	cp WILD_MON_COORD_LIMIT
	jr nc, .blocked ; it can't be seen from here
	inc hl
	ld a, e
	add [hl]
	dec hl
	ld e, a
	cp WILD_MON_COORD_LIMIT
	jr nc, .blocked
	push hl
	push bc
	push de
	call GetBlockLocation
	pop de
	call WildIsBuiltUp
	jr c, .piece
	push de
	call GetCoordTileCollision
	pop de
	call GetTilePermission
	and a ; LAND_TILE
	pop bc
	pop hl
	jr nz, .blocked
	dec b
	jr nz, .step_loop
	pop bc
	pop de
	and a
	ret

.piece
	pop bc
	pop hl
	pop bc
	inc c
	jr .next_direction

.blocked
	pop bc
.next_direction
	pop de
	inc hl
	inc hl
	dec b
	jr nz, .direction_loop
	ld a, c
	cp 2
	ccf
	ret

.Directions:
	db 0, 1
	db 0, -1
	db -1, 0
	db 1, 0
