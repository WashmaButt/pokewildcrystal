; Harvesting, like in PokeWilds: Pokemon can cut trees, smash rocks, and dig where the ground
; looks different. Like the other field moves of the generated world, they can do that because
; of their type or species. A Pokemon that knows the move can do it too.
;
; What was harvested is gone until the daily reset, or until NUM_WILD_HARVESTS other places
; were harvested. The game only remembers where that was: WildGenerateMap makes the same
; blocks as always, and then WildRemoveHarvested replaces those with bare ground.

WildTryHarvest::
; Called when the player presses A. Return carry if there's something to harvest.
	call WildFindHarvest
	ret nc
	call WildFindHarvester
	ld hl, WildHarvestScript
	jr c, .script
	ld a, [wWildWeakMon]
	and a
	jr nz, .weak
; Don't tell about every patch of ground.
	ld a, [wWildHarvestTool]
	cp HARVEST_DIG
	jr z, .no
; There's always an apricorn that the player can reach.
	ld a, [wWildHarvestLoot]
	cp NUM_APRICORN_LOOTS
	ld hl, WildPickApricornScript
	jr c, .script
; The player finds out about other plants without help.
	ld a, [wWildHarvestTool]
	cp HARVEST_SMASH
	jr nz, .no
	ld hl, WildCantSmashScript
.script
	ld a, BANK(WildHarvestScript)
	call CallScript
	scf
	ret

.weak
; The player can still pick an apricorn. WildPickApricornScript tells about the tree when there are none left.
	ld a, [wWildHarvestLoot]
	cp NUM_APRICORN_LOOTS
	ld hl, WildPickApricornScript
	jr c, .script
	ld a, BANK(WildTooWeakScript)
	ld hl, WildTooWeakScript
	call CallScript
	scf
	ret

.no
	and a
	ret

WildHarvestFromMenu::
; Called from the party menu, when a Pokemon uses the move of HARVEST_* tool c. Return carry
; if there's something to harvest with it.
	ld a, c
	cp HARVEST_CUT
	jr nz, .no_tree
	push bc
	farcall WildCutTreeFromMenu
	pop bc
	ret c
.no_tree
	push bc
	call WildFindHarvest
	pop bc
	ret nc
	ld a, [wWildHarvestTool]
	cp c
	jr nz, .no
	farcall WildIsStrongEnough
	jr nc, WildQueueTooWeakScript
	ld hl, WildHarvestFromMenuScript
	call QueueScript
	ld a, TRUE
	ld [wFieldMoveSucceeded], a
	scf
	ret

.no
	and a
	ret

WildQueueTooWeakScript::
; Return carry.
	ld a, BANK(WildTooWeakFromMenuScript)
	ld hl, WildTooWeakFromMenuScript
	call FarQueueScript
	ld a, TRUE
	ld [wFieldMoveSucceeded], a
	scf
	ret

WildFindHarvest:
; Return carry if there's something to harvest in front of the player, with its HARVEST_* and
; LOOT_* in wWildHarvestTool and wWildHarvestLoot, and its size in wWildHarvestSize.
	call CheckWilds
	ret nc
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr z, .no
	call WildGetHarvestTileCoord
	push af
	call GetBlockLocation
	call WildGetHarvestID
	call WildLookUpHarvest
	pop bc ; b = collision
	jr nc, .no
	ld a, [hl]
	swap a
	and HARVEST_TOOL_MASK
	ld [wWildHarvestSize], a
	ld a, [hli]
	and HARVEST_TOOL_MASK
	ld [wWildHarvestTool], a
	ld c, a
	ld a, [hl]
	ld [wWildHarvestLoot], a
; The player can only dig in the ground, and what's on it is in the way, but for tall grass.
	ld a, b
	cp COLL_TALL_GRASS
	ld a, c
	jr z, .grass
	cp HARVEST_DIG
	ld a, COLL_FLOOR
	jr z, .got_collision
	ld a, COLL_WALL
.got_collision
	cp b
	scf
	ret z
.no
	and a
	ret
.grass
	cp HARVEST_CUT
	scf
	ret z
	jr .no

WildGetHarvestTileCoord:
; GetFacingTileCoord, but if there's a part of a tree from another block, return a place in that one.
	call GetFacingTileCoord
	push af
	ld a, [wMapTileset]
	cp TILESET_WILDS
	jr nz, .done
	call GetBlockLocation
	ld a, [hl]
	cp WILDS_SWAMP_GROUND
	jr nz, .done
	pop af
	cp COLL_WALL
	push af
	jr nz, .done ; the water next to it
	push de
	call WildGetHarvestID
	ld a, e
	pop de
	sub LOW(WILDS_TREE_PART_SKINS)
	cp 4
	jr nc, .done
	cp 2
	jr z, .left
	inc e
	inc e
	cp 3
	jr nz, .done
.left
	inc d
	inc d
.done
	pop af
	ret

WildLookUpHarvest:
; Point hl to the tool and loot for ID de. Return carry if there are any.
	ld hl, WildHarvests
.loop
	ld a, [hli]
	ld c, a
	and [hl]
	inc a
	ret z ; end
	ld a, [hli]
	cp d
	jr nz, .next
	ld a, c
	cp e
	scf
	ret z
.next
	inc hl
	inc hl
	assert HARVEST_LENGTH == 4
	jr .loop

WildGetHarvestID:
; Return the ID for WildHarvests of the block at hl in de.
	ld a, [wMapTileset]
	sub TILESET_WILDS_UG_ROCK
	jr nc, .underground
	ld a, [wMapTileset]
	ld de, -1
	cp TILESET_WILDS_PAVILION
	ret z
	cp TILESET_WILDS_SKY_FOG
	jr nc, .not_shrine
	cp TILESET_WILDS_SKY_SHRINE_ICE
	ret nc
.not_shrine
	cp TILESET_WILDS_SKY
	jr z, .sky
	cp TILESET_WILDS_GROTTO
	jr z, .grotto
	jr nc, .sky ; the other kinds of islands
	sub TILESET_WILDS
	jr z, .surface
	ld e, [hl]
	ld d, HIGH(HARVEST_SEA)
	assert TILESET_WILDS_SEA == TILESET_WILDS + 1
	dec a
	ret z
	assert TILESET_WILDS_CAVE == TILESET_WILDS_SEA + 1
	assert DUNGEON_CAVE == 0
	dec a
	swap a
	add a
	assert HARVEST_DUNGEON == $300
	inc d
	ld b, a
	ld a, e
	cp DUNGEON_LAIR_BLOCKS
	jr nc, .nothing
	or b
	ld e, a
	ret
.nothing
	ld d, HIGH(-1)
	ret

.underground
	add HIGH(HARVEST_UNDERGROUND)
	ld d, a
	ld a, [hl]
	cp UNDERGROUND_LIT_SPECIAL
	jr nz, .got_block
	ld a, UNDERGROUND_BIOME_BLOCKS + DUNGEON_SPECIAL
.got_block
	ld e, a
	cp UNDERGROUND_BIOME_BLOCKS
	ret nc
; The rock between the rooms is always the same.
	ld d, HIGH(HARVEST_DUNGEON)
	assert DUNGEON_CAVE == 0
	ret

.sky
	ld e, [hl]
	ld d, HIGH(HARVEST_SKY)
	ret

.grotto
	ld e, [hl]
	ld d, HIGH(HARVEST_GROTTO)
	ret

.surface
	ld de, wWildBlockSkins - wOverworldMapBlocks
	add hl, de
	ld l, [hl]
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildSkinList)
	ldh [rWBK], a
	ld h, HIGH(wWildSkinList)
	assert LOW(wWildSkinList) == 0
	ld e, [hl]
	inc h
	ld d, [hl]
	pop af
	ldh [rWBK], a
; Trees have the same ID with light around them.
	ld a, d
	assert HIGH(WILDS_LIT_TREE_SKINS) == 1
	dec a
	ret nz
	ld a, e
	sub LOW(WILDS_LIT_TREE_SKINS)
	cp NUM_WILDS_LIT_TREE_SKINS
	ret nc
	ld de, WILDS_DEEP_FOREST_TREES
	assert WILDS_LIT_TREES == 0
	sub %1111
	ret c
	ld de, $12b
	assert WILDS_LIT_BUSHES == 1
	sub %1111
	ret c
	inc e
	assert WILDS_LIT_TREE_BUSHES == 2
	sub %1111
	ret c
	ld de, WILDS_DEEP_FOREST_LARGE_TREE
	assert WILDS_LIT_LARGE_TREE == 3
	ret

WildFindHarvester:
; Return carry if someone in the party can use wWildHarvestTool, and is strong enough for wWildHarvestSize.
; Set wCurPartyMon to that Pokemon. Otherwise, set wWildWeakMon if there's someone who isn't strong enough.
	xor a
	ld [wWildWeakMon], a
	call WildGetHarvestTool
	ld a, [hli]
	ld b, a ; type
	ld a, [hli]
	ld c, a ; move
	ld a, [hli]
	ld h, [hl]
	ld l, a ; species
	xor a
.loop
	ld [wCurPartyMon], a
	push bc
	push hl
	call .Check
	jr nc, .cannot
	farcall WildIsStrongEnough
.cannot
	pop hl
	pop bc
	ret c
	ld a, [wPartyCount]
	ld e, a
	ld a, [wCurPartyMon]
	inc a
	cp e
	jr c, .loop
	and a
	ret

.Check:
	push hl
	ld a, [wCurPartyMon]
	ld e, a
	ld d, 0
	ld hl, wPartySpecies
	add hl, de
	ld a, [hl]
	pop hl
	cp EGG
	jr z, .no
	ld [wCurSpecies], a
	push bc
	ld de, 1
	call IsInArray
	pop bc
	ret c
	push bc
	call GetBaseData
	pop bc
	ld a, [wBaseType1]
	cp b
	jr z, .yes
	ld a, [wBaseType2]
	cp b
	jr z, .yes
	push bc
	ld a, [wCurPartyMon]
	ld hl, wPartyMon1Moves
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	pop bc
	ld b, NUM_MOVES
.move_loop
	ld a, [hli]
	cp c
	jr z, .yes
	dec b
	jr nz, .move_loop
.no
	and a
	ret

.yes
	scf
	ret

WildGetHarvestTool:
; Return the entry of wWildHarvestTool in WildHarvestTools.
	ld a, [wWildHarvestTool]
	ld hl, WildHarvestTools
	ld bc, 5
	jp AddNTimes

WildCantSmashScript:
	opentext
	writetext WildCanBeSmashedText
	waitbutton
	closetext
	end

WildPickApricornScript:
	callasm WildPickApricorn
	iffalse .None
	ifequal -1, .PackIsFull
	callasm WildCheckFastMoves
	iftrue .Fast
	readmem wCurItem
	getitemname STRING_BUFFER_3, USE_SCRIPT_VAR
	callasm WildPickEffect
	opentext
	writetext WildPickedApricornText
	playsound SFX_ITEM
	waitsfx
	waitbutton
	closetext
	end

.Fast:
	playsound SFX_GRASS_RUSTLE
	callasm WildPickEffect
	callasm WildPopUpItem
	end

.None:
	readmem wWildWeakMon
	iffalse .NobodyIsWeak
	farsjump WildTooWeakScript
.NobodyIsWeak:
	callasm WildCheckFastMoves
	iftrue .FastNone
	opentext
	writetext WildNoApricornText
	waitbutton
	closetext
	end

.FastNone:
	callasm WildPopUpNoneLeft
	end

.PackIsFull:
	callasm WildCheckFastMoves
	iftrue WildHarvestScript.FastFull
	opentext
	writetext WildHarvestPackIsFullText
	waitbutton
	closetext
	end

WildPickApricorn:
; Give one apricorn of the tree in front of the player, once a day. Set wScriptVar to it, to
; FALSE if it was picked, or to -1 if there's no room.
	call WildGetFacingHarvest
	call WildGetHarvestCoords
	ld hl, wWildHarvests
	ld c, NUM_WILD_HARVESTS
.loop
	ld a, [hli]
	cp HARVEST_PICKED
	ld a, [hli]
	jr nz, .next
	cp d
	jr nz, .next
	ld a, [hl]
	cp e
	jr nz, .next
	call WildIsHarvestHere
	jr z, .picked
.next
	inc hl
	dec c
	jr nz, .loop
	push de
	ld a, [wWildHarvestLoot]
	ld hl, WildHarvestLoot
	ld bc, LOOT_LENGTH
	call AddNTimes
	ld a, [hl]
	call WildTakeLoot.ReceiveOne
	pop de
	ld a, -1
	jr nc, .done
	ld b, HARVEST_PICKED
	call WildRememberHarvest.got_coords
	ld a, [wCurItem]
	jr .done
.picked
	xor a
.done
	ld [wScriptVar], a
	ret

WildHarvestFromMenuScript:
	refreshmap
	special UpdateTimePals
	callasm WildCheckFastMoves
	iffalse WildHarvestScript.GotMon
	closetext
	sjump WildHarvestScript.Fast

WildHarvestScript:
	callasm WildCheckFastMoves
	iftrue .Fast
	opentext
.GotMon:
	callasm WildTakeLoot
	iffalse .PackIsFull
	callasm WildGetHarvestNames
	writetext WildUsedHarvestMoveText
	promptbutton
	callasm WildRemoveHarvest
	refreshmap
	callasm WildHarvestEffect
	special WaitSFX
	readmem wWildHarvestItem
	iffalse .Other
	getitemname STRING_BUFFER_3, USE_SCRIPT_VAR
	callasm WildGetHarvestQuantity
	opentext
	writetext WildHarvestedText
	playsound SFX_ITEM
	waitsfx
	readmem wWildHarvestOtherItem
	iffalse .Materials
	promptbutton
	getitemname STRING_BUFFER_3, USE_SCRIPT_VAR
	writetext WildHarvestedMoreText
	playsound SFX_ITEM
	waitsfx
.Materials:
	callasm WildHarvestMaterials
	iffalse .Done
	ifequal 2, .Stone
	promptbutton
	writetext WildHarvestedWoodText
	sjump .Done

.Stone:
	promptbutton
	writetext WildHarvestedStoneText
.Done:
	waitbutton
	closetext
	end

.Other:
	opentext
	readmem wWildHarvestOtherItem
	iffalse .Nothing
	ifequal HARVEST_FOSSIL, .Fossil
	ifequal HARVEST_SUMMIT, .Summit
	getitemname STRING_BUFFER_3, USE_SCRIPT_VAR
	readmem wWildHarvestLoot
	ifequal LOOT_SUMMIT, .Treasure
	writetext WildDugUpText
.FoundItem:
	playsound SFX_ITEM
	waitsfx
	sjump .Materials

.Treasure:
	writetext WildTreasureText
	sjump .FoundItem

.Nothing:
	writetext WildDugUpNothingText
	sjump .Materials

.Fossil:
	writetext WildDugUpFossilText
	waitbutton
	closetext
	callasm WildReviveFossil
	farsjump WildFossilScript

.Summit:
	writetext WildSummitGuardText
	waitbutton
	closetext
	callasm WildCallSummitGuard
	farsjump WildFossilScript

.PackIsFull:
	writetext WildHarvestPackIsFullText
	waitbutton
	closetext
	end

.Fast:
	callasm WildTakeLoot
	iffalse .FastFull
	callasm WildRemoveHarvest
	callasm WildRedrawMap
	callasm WildHarvestEffect
	readmem wWildHarvestOtherItem
	ifequal HARVEST_FOSSIL, .FastFossil
	ifequal HARVEST_SUMMIT, .FastSummit
	callasm WildPopUpLoot
	callasm WildHarvestMaterials
	callasm WildPopUpMaterials
	end

.FastFull:
	callasm WildPopUpNoRoom
	end

.FastFossil:
	opentext
	sjump .Fossil

.FastSummit:
	opentext
	sjump .Summit

WildHarvestMaterials:
	farcall WildGiveMaterials
	ret

WildHarvestedWoodText:
	text "And {d:WILD_WOOD_PER_TREE} WOOD to"
	line "build with!"
	done

WildHarvestedStoneText:
	text "And {d:WILD_STONE_PER_ROCK} STONE to"
	line "build with!"
	done

WildTakeLoot:
; Choose what the player finds and put it in the pack. Set wScriptVar to FALSE if there's no
; room.
	ld a, [wWildHarvestLoot]
	ld hl, WildHarvestLoot
	ld bc, LOOT_LENGTH
	call AddNTimes
	ld a, [hli]
	ld [wWildHarvestItem], a
	ld b, [hl]
	inc hl
	call Random
	and [hl]
	inc hl
	add b
	ld [wWildHarvestQuantity], a
	call Random
	cp [hl]
	inc hl
	jr c, .other
	xor a
	jr .got_other
.other
	call Random
	and NUM_LOOT_ITEMS - 1
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]
.got_other
	ld [wWildHarvestOtherItem], a

	ld a, [wWildHarvestItem]
	and a
	jr z, .no_item
	ld b, a
	ld a, [wWildHarvestQuantity]
	call .Receive
	jr nc, .full
; If there's no room for the other item, there is none.
	ld a, [wWildHarvestOtherItem]
	and a
	jr z, .done
	call .ReceiveOne
	jr c, .done
	xor a
	ld [wWildHarvestOtherItem], a
	jr .done

.no_item
	ld a, [wWildHarvestOtherItem]
	and a
	jr z, .done
	cp HARVEST_FOSSIL
	jr z, .done
	cp HARVEST_SUMMIT
	jr z, .done
	call .ReceiveOne
	jr nc, .full
.done
	ld a, TRUE
	ld [wScriptVar], a
	ret

.full
	xor a
	ld [wScriptVar], a
	ret

.ReceiveOne:
	ld b, a
	ld a, 1
.Receive:
; Give a of item b.
	ld [wItemQuantityChange], a
	ld a, b
	ld [wCurItem], a
	jp ReceiveItem

WildGetHarvestNames:
	call WildGetHarvestTool
	inc hl
	ld a, [hl]
	push af
	farcall GetPartyNickname ; to wStringBuffer3
	pop af
	ld [wNamedObjectIndex], a
	jp GetMoveName ; to wStringBuffer1

WildGetHarvestQuantity:
	ld hl, wStringBuffer4
	ld a, [wWildHarvestQuantity]
	add '0'
	ld [hli], a
	ld [hl], '@'
	ret

WildCallSummitGuard:
	ld hl, WildPitMons
	ld a, [wWildDungeonFloor]
	and a
	jr nz, WildWakeUpMon
	ld hl, WildSummitMons
	ld a, [wWildSky]
	and a
	jr z, WildWakeUpMon
	ld hl, WildSkySummitMons
	jr WildWakeUpMon

WildReviveFossil:
	ld hl, WildFossilMons
	; fallthrough

WildWakeUpMon:
; Choose one of the four Pokemon at hl.
	push hl
	farcall ChooseWildsEncounter ; for the level
	call Random
	and %11
	ld c, a
	ld b, 0
	pop hl
	add hl, bc
	ld a, [hl]
	ld [wTempWildMonSpecies], a
	xor a
	assert BATTLETYPE_NORMAL == 0
	ld [wBattleType], a
	ret

WildRemoveHarvest:
; Remove what's in front of the player.
	call WildGetHarvestTool
	inc hl
	inc hl
	inc hl
	inc hl
	ld e, [hl]
	ld d, 0
	call PlaySFX
	call WildGetFacingHarvest
	call WildRememberHarvest
; This also loads the tiles of the ground, and what was harvested long ago can grow back.
	farcall WildGenerateMap
	ret

WildGetFacingHarvest:
; Return the block in front of the player in d, e.
	call WildGetHarvestTileCoord
	ld a, d
	sub 4
	sra a
	ld d, a
	ld a, e
	sub 4
	sra a
	ld e, a
	ret

WildGetHarvestCoords:
; Turn block d, e of the current area or floor into the coordinates for wWildHarvests.
	call WildGetHarvestOrigin
	ld a, b
	add d
	ld d, a
	ld a, c
	add e
	ld e, a
	ret

WildIsHarvestHere::
; Return z if block d, e is on the page of the entry of wWildHarvests where c are left, including
; itself. Preserves all other registers.
	push hl
	push bc
	ld a, NUM_WILD_HARVESTS
	sub c
	ld c, a
	ld b, 0
	ld hl, wWildHarvestPages
	add hl, bc
	ld a, [hl]
	call WildIsBlockNear
	pop bc
	pop hl
	ret

WildRememberHarvest:
; Remember that block d, e of the current area or floor was harvested.
	call WildGetHarvestCoords
	call WildGetHarvestPlace
	ld b, a
.got_coords
	push bc
	ld a, [wWildHarvestIndex]
	cp NUM_WILD_HARVESTS
	jr c, .got_index
	xor a
.got_index
	ld c, a
	inc a
	ld [wWildHarvestIndex], a
	ld b, 0
	ld hl, wWildHarvestPages
	add hl, bc
	call WildGetBlockPage
	ld [hl], a
	ld hl, wWildHarvests
	add hl, bc
	add hl, bc
	add hl, bc
	pop bc
	ld a, b
	ld [hli], a
	ld a, d
	ld [hli], a
	ld [hl], e
	ret

WildGetHarvestOrigin::
; Return in b, c what makes the blocks of a dungeon's floor different from those of others: they
; count from the entrance's place in the world.
	ld a, [wWildDungeonFloor]
	and a
	jr z, .outside
	ld a, [wMapTileset]
	cp TILESET_WILDS_UG_ROCK
	jr c, .dungeon
.outside
	ld a, [wWildOriginX]
	ld b, a
	ld a, [wWildOriginY]
	ld c, a
	ret

.dungeon
	ld a, [wWildDungeonX]
	ld b, a
	ld a, [wWildDungeonY]
	ld c, a
	ret

WildGetHarvestPlace:
; Return a different number in a for the surface, the sea floor, and each floor of each type of
; dungeon. It's never 0, but the lair below three floors may be like the surface: nothing can be
; harvested in there. Preserves bc, de and hl.
; All biomes of the underground are the same place.
	ld a, [wMapTileset]
	cp TILESET_WILDS_UG_ROCK
	ld a, TILESET_WILDS_UG_ROCK
	ret nc
	ld a, [wWildDungeonFloor]
	rrca
	rrca
	push hl
	ld hl, wMapTileset
	or [hl]
	pop hl
	assert DUNGEON_MIN_FLOORS + 1 < 4 && TILESET_WILDS_RUINS < HARVEST_SHAKEN
	assert TILESET_WILDS_UG_ROCK < HARVEST_SHAKEN
	assert HARVEST_SHAKEN < HARVEST_PICKED
	ret

WildRemoveHarvested::
; Replace the blocks in wOverworldMapBlocks that were harvested.
	ld hl, wWildHarvests
	ld b, NUM_WILD_HARVESTS
.loop
	push bc
	call WildGetHarvestPlace
	cp [hl]
	inc hl
	ld d, [hl]
	inc hl
	ld e, [hl]
	inc hl
	push hl
	ld c, b
	call z, .Check
	pop hl
	pop bc
	dec b
	jr nz, .loop
	jr .Campfire

.Check:
	call WildIsHarvestHere
	ret nz
	jr WildClearHarvestBlock

.Campfire:
; Nothing grows over the campfire.
	farcall WildIsCampfireInLayer
	ret nc
	ld a, [wWildCampfireX]
	ld d, a
	ld a, [wWildCampfireY]
	ld e, a
	ld a, [wWildCampfirePage]
	call WildIsBlockNear
	ret nz
	call WildGetHarvestBlock
	ret nc
	ld a, [wMapTileset]
	cp TILESET_WILDS
	jr nz, WildClearBlock
	ld e, [hl]
	ld d, 0
	push hl
	ld h, d
	ld l, e
	add hl, hl
	add hl, hl
	ld a, [wWildCampfireFlags]
	and %11
	ld e, a
	add hl, de
	ld de, TilesetWildsColl
	add hl, de
	ld a, BANK(TilesetWildsColl)
	call GetFarByte
	pop hl
	cp COLL_WALL
	ret nz
	jr WildClearBlock

WildClearHarvestBlock::
; Replace block d, e of the world with bare ground, if it can be harvested.
	call WildGetHarvestBlock
	ret nc
WildClearBlock:
	call WildGetBareGround
	ret z
	ld d, a
	ld a, [wMapTileset]
	cp TILESET_WILDS_SKY_JUNGLE
	ld a, d
	jr z, .jungle
	ld [hl], a
	ret

.jungle
; The upper half of a tree is in the block above. There can be other trees in both blocks.
	ld a, [hl]
	cp JUNGLE_TREES
	jr z, .trees
	cp JUNGLE_TREE + 1
	jr z, .tree
	cp JUNGLE_PALM + 1
	jr z, .tree
	ld [hl], d
	ret
.trees
	ld d, JUNGLE_TREE
.tree
	ld [hl], d
	ld de, -WILDS_BUFFER_SIZE
	add hl, de
	ld a, h
	cp HIGH(wOverworldMapBlocks)
	ret c
	ld d, SKY_GROUND
	ld a, [hl]
	cp JUNGLE_TREE
	jr z, .got_upper_half
	cp JUNGLE_PALM
	jr z, .got_upper_half
	cp JUNGLE_TREES
	ret nz
	ld d, JUNGLE_TREE + 1
.got_upper_half
	ld [hl], d
	ret
	assert LOW(wOverworldMapBlocks) == 0

WildClearCliff::
; Block d, e of the world has a piece in cell b (see WILD_BUILD_KIND). Nothing can be built on a cliff, but there may
; be one now where an older version had flat ground. If so, replace it with bare ground.
	push bc
	call WildGetHarvestBlock
	pop bc
	ret nc
	ld a, [hl]
	sub WILDS_CLIFF_BLOCKS
	ld e, WILDS_BIOME_BLOCKS + BIOME_HIGHLANDS * NUM_WILDS_BIOME_BLOCKS + WILDS_GROUND
	cp NUM_WILDS_CLIFF_BLOCKS
	jr c, .got_ground
	sub NUM_WILDS_CLIFF_BLOCKS
	ld e, WILDS_BIOME_BLOCKS + BIOME_SNOWFIELD * NUM_WILDS_BIOME_BLOCKS + WILDS_GROUND
	cp NUM_WILDS_CLIFF_BLOCKS
	jr c, .got_ground
	sub NUM_WILDS_CLIFF_BLOCKS
	ld e, WILDS_BIOME_BLOCKS + BIOME_VOLCANO * NUM_WILDS_BIOME_BLOCKS + WILDS_GROUND
	cp NUM_WILDS_CLIFF_BLOCKS
	ret nc
.got_ground
	cp WILDS_CLIFF_ENTRANCE
	ret z ; caves have to keep their entrance
	inc a ; the mask of the cells with a cliff
	ld d, a
	ld a, b
	and %11
	inc a
.cell_loop
	srl d
	dec a
	jr nz, .cell_loop
	ret nc
	ld [hl], e
	ret

WildClearSwampPlants::
; Block d, e of the world has a piece. If it's the water of a swamp, clear what floats there.
	call WildGetHarvestBlock
	ret nc
	ld a, [hl]
	cp WILDS_SWAMP_GROUND
	jr z, .swamp
	sub WILDS_GRASS_BLOCKS + BIOME_SWAMP * NUM_WILDS_GRASS_BLOCKS
	cp NUM_WILDS_GRASS_BLOCKS
	ret nc
.swamp
	ld de, wWildBlockSkins - wOverworldMapBlocks
	add hl, de
	bit 7, [hl]
	ret nz ; mud
	ld [hl], $f0 ; no tree can reach into it, either (see WildPlaceSwampTrees)
	ret

WildGetHarvestBlock:
; Point hl to the block d, e of the world. Return carry if it's in wOverworldMapBlocks.
	call WildGetHarvestOrigin
	ld a, d
	sub b
	add MAP_CONNECTION_PADDING_WIDTH
	cp WILDS_BUFFER_SIZE
	ret nc
	ld d, a
	ld a, e
	sub c
	add MAP_CONNECTION_PADDING_WIDTH
	cp WILDS_BUFFER_SIZE
	ret nc
	ld hl, wOverworldMapBlocks
	ld bc, WILDS_BUFFER_SIZE
	call AddNTimes
	ld c, d
	ld b, 0
	add hl, bc
	scf
	ret

WildGetBareGround:
; Return the block to replace the one at hl with in a, or z if it can't be harvested.
; Preserves hl.
	ld a, [wMapTileset]
	cp TILESET_WILDS_UG_ROCK
	jr nc, .underground
	sub TILESET_WILDS
	ld b, [hl]
	jp z, .surface
	assert TILESET_WILDS_SEA == TILESET_WILDS + 1
	dec a
	jp z, .sea
	cp TILESET_WILDS_SKY - TILESET_WILDS_SEA
	jp z, .sky
	jr nc, .grotto
	ld a, b
	cp DUNGEON_BOULDER
	jr z, .floor
	cp DUNGEON_ROUGH_FLOOR
	jr z, .floor
	cp DUNGEON_VEIN
	jr z, .floor
	cp DUNGEON_SPECIAL
	jp nz, .no
.floor
	ld a, DUNGEON_FLOOR
	and a
	ret

.underground
; Everything that WildHarvests has can be harvested.
	push hl
	call WildGetHarvestID
	call WildLookUpHarvest
	pop hl
	jp nc, .no
	ld a, [hl]
	cp UNDERGROUND_BIOME_BLOCKS
	jr c, .floor
	cp UNDERGROUND_LIT_SPECIAL
	ld a, UNDERGROUND_LIGHT_BLOCKS + %1111
	jr z, .got_ground
	ld a, UNDERGROUND_BIOME_BLOCKS + DUNGEON_FLOOR
.got_ground
	and a
	ret

.grotto
	cp TILESET_WILDS_GROTTO - TILESET_WILDS_SEA
	jp c, .no ; nothing grows on the pavilion
	jr nz, .other_sky
	ld a, b
	ld b, GROTTO_LIGHT + %1111
	cp GROTTO_LIT_CRYSTALS
	jr z, .got_sky_ground
	cp WILDS_SEA_BOULDER
	jr z, .sea_floor
	cp WILDS_SEA_RIPPLES
	jr z, .sea_floor
	sub GROTTO_BOULDER
	assert GROTTO_CRYSTALS == GROTTO_BOULDER + 1
	cp 4
	jr c, .sea_floor
	jp .no

.other_sky
; Everything that WildHarvests has can be harvested. Feathers aren't in there: the player picks
; them up by walking on them (see WildTryFeather).
	ld a, b
	ld b, SKY_SAND
	cp SKY_FEATHER
	jr z, .got_sky_ground
	ld b, SKY_GROUND
	cp JUNGLE_TRAP
	jr z, .got_sky_ground
	cp JUNGLE_TRAP + 1
	jr z, .got_sky_ground
	ld b, SKY_WATER + %1111 ; ice
	cp ICE_LAKE_CRYSTAL
	jr z, .got_sky_ground
	cp ICE_LAKE_CRYSTAL + 1
	jr z, .got_sky_ground
	cp ICE_LAKE_PILLAR
	jr z, .got_sky_ground
	push hl
	call WildGetHarvestID
	call WildLookUpHarvest
	pop hl
	jr nc, .no
	ld a, [hl]
	ld b, SKY_SAND
	cp SKY_ROCK
	jr z, .got_sky_ground
	cp JUNGLE_BOULDER
	jr z, .got_sky_ground
	cp JUNGLE_MUD_BUSHES
	jr z, .got_sky_ground
	ld b, SKY_GROUND
	jr .got_sky_ground

.sky
	ld a, b
	ld b, SKY_SAND
	cp SKY_ROCK
	jr z, .got_sky_ground
	cp SKY_FEATHER
	jr z, .got_sky_ground
	cp SKY_BEACH_PALM
	jr z, .got_sky_ground
	cp SKY_BIG_ROCK
	jr z, .got_sky_ground
	ld b, SKY_GROUND
	jr nc, .got_sky_ground ; the mossy rocks, bushes and pines
	cp SKY_PALM
	jr c, .no
	cp SKY_TUFTS
	jr nc, .no
.got_sky_ground
	ld a, b
	and a
	ret

.sea
	ld a, b
	cp WILDS_SEA_BOULDER
	jr z, .sea_floor
	cp WILDS_SEA_RIPPLES
	jr nz, .no
.sea_floor
	ld a, WILDS_SEA_FLOOR
	and a
	ret

.surface
	ld a, b
	cp WILDS_BLOCK_SNOWY_TREE
	jr z, .snow
	cp WILDS_BLOCK_SUMMIT
	jr z, .snow
	cp WILDS_BLOCK_BEACH
	jr c, .no
	cp WILDS_BIOME_BLOCKS
	jr c, .beach
	cp WILDS_CLIFF_BLOCKS
	jr c, .biome
	sub WILDS_LARGE_TREE_BLOCKS
	jr c, .no
	push hl
	ld c, a
	ld b, 0
	ld hl, .LargeTreeGrounds
	add hl, bc
	ld a, [hl]
	pop hl
	and a
	ret

.biome
	assert NUM_WILDS_BIOME_BLOCKS == 4 && WILDS_BIOME_BLOCKS % 4 == 0 && WILDS_GROUND == 0
	and -NUM_WILDS_BIOME_BLOCKS
	ret

.beach
	ld a, WILDS_BLOCK_BEACH
	and a
	ret

.snow
	ld a, WILDS_BIOME_BLOCKS + BIOME_SNOWFIELD * NUM_WILDS_BIOME_BLOCKS
	and a
	ret

.no
	xor a
	ret

.LargeTreeGrounds:
; the same order as in WildBiomeLargeTrees
	table_width 1
	db WILDS_BIOME_BLOCKS + BIOME_GRASSLAND   * NUM_WILDS_BIOME_BLOCKS
	db WILDS_BIOME_BLOCKS + BIOME_FOREST      * NUM_WILDS_BIOME_BLOCKS
	db WILDS_BIOME_BLOCKS + BIOME_DEEP_FOREST * NUM_WILDS_BIOME_BLOCKS
	db WILDS_BIOME_BLOCKS + BIOME_SAVANNA     * NUM_WILDS_BIOME_BLOCKS
	db WILDS_BIOME_BLOCKS + BIOME_SWAMP       * NUM_WILDS_BIOME_BLOCKS
	db WILDS_BIOME_BLOCKS + BIOME_GRAVEYARD   * NUM_WILDS_BIOME_BLOCKS
	assert_table_length NUM_WILDS_LARGE_TREES

WildTryFeather::
; Called above the clouds, all the time. If the player walks on a feather, pick it up and return
; carry. It stays there while the PACK is full.
	ld a, [wPlayerState]
	and a
	assert PLAYER_NORMAL == 0
	ret nz
	ld a, [wMapTileset]
	cp TILESET_WILDS_SKY
	jr z, .in_sky
	cp TILESET_WILDS_SKY_JUNGLE
	jp c, .no
	cp TILESET_WILDS_SKY_FIRE + 1
	jp nc, .no
.in_sky
; It's in the upper left cell of the block.
	ld a, [wXCoord]
	rrca
	ld d, a
	ld a, [wYCoord]
	rrca
	ld e, a
	or d
	bit 7, a
	jr nz, .no
	push de
	ld hl, wOverworldMapBlocks + MAP_CONNECTION_PADDING_WIDTH * WILDS_BUFFER_SIZE + MAP_CONNECTION_PADDING_WIDTH
	ld a, e
	ld bc, WILDS_BUFFER_SIZE
	call AddNTimes
	pop de
	ld c, d
	ld b, 0
	add hl, bc
	ld a, [hl]
	ld c, a
	ld a, [wMapTileset]
	cp TILESET_WILDS_SKY_FIRE
	ld a, c
	jr z, .fire_island
	lb de, LOOT_CHARCOAL, STORM_STUMP
	cp STORM_CHARCOAL
	jr z, .charcoal
	jr .no_charcoal
.fire_island
	lb de, LOOT_LAVA, SKY_SAND
	cp FIRE_TREASURE
	jr z, .charcoal
.no_charcoal
	cp SKY_FEATHER
	jr nz, .no
	push de
	ld a, LOOT_SKY_FEATHER
	ld [wWildHarvestLoot], a
	call WildTakeLoot
	pop de
	ld a, [wScriptVar]
	and a
	ret z
	call WildRememberHarvest
	ld a, BANK(WildFeatherScript)
	ld hl, WildFeatherScript
	call CallScript
	scf
	ret

.charcoal
; next to the stump of a tree that lightning burned down (see engine/overworld/wildstorm.asm), or where lava
; has been (see engine/overworld/wildflood.asm)
	push hl
	push de
	ld a, d
	ld [wWildHarvestLoot], a
	call WildTakeLoot
	pop de
	pop hl
	ld a, [wScriptVar]
	and a
	ret z
	ld [hl], e
; If there's only the other item, it's the first one.
	ld hl, wWildHarvestItem
	ld a, [hl]
	and a
	jr nz, .got_item
	ld a, [wWildHarvestOtherItem]
	ld [hl], a
	xor a
	ld [wWildHarvestOtherItem], a
.got_item
	ld a, BANK(WildCharcoalScript)
	ld hl, WildCharcoalScript
	call CallScript
	scf
	ret
.no
	and a
	ret

WildFeatherScript:
	callasm WildCheckFastMoves
	iffalse .Slow
	callasm .Update
	callasm WildRedrawMap
	playsound SFX_GRASS_RUSTLE
	callasm WildPopUpLoot
	end

.Slow:
	opentext
	readmem wWildHarvestItem
	getitemname STRING_BUFFER_3, USE_SCRIPT_VAR
	callasm WildGetHarvestQuantity
	writetext WildFeatherText
	playsound SFX_ITEM
	waitsfx
	readmem wWildHarvestOtherItem
	iffalse .Done
	promptbutton
	getitemname STRING_BUFFER_3, USE_SCRIPT_VAR
	writetext WildHarvestedMoreText
	playsound SFX_ITEM
	waitsfx
.Done:
	waitbutton
	closetext
	callasm .Update
	refreshmap
	end
.Update:
	farcall WildGenerateMap
	ret

WildRememberTrap::
; The player is in a bush with a VICTREEBEL, so it's gone (see engine/overworld/wildtraps.asm).
	ld a, [wXCoord]
	srl a
	ld d, a
	ld a, [wYCoord]
	srl a
	ld e, a
	push de
	ld hl, wOverworldMapBlocks + MAP_CONNECTION_PADDING_WIDTH * WILDS_BUFFER_SIZE + MAP_CONNECTION_PADDING_WIDTH
	ld bc, WILDS_BUFFER_SIZE
	call AddNTimes
	pop de
	ld c, d
	ld b, 0
	add hl, bc
	ld [hl], SKY_GROUND
	jp WildRememberHarvest

WildTakeTrapLoot::
; Set wScriptVar to what the VICTREEBEL had swallowed before, or to FALSE if there's no room.
	ld a, LOOT_VICTREEBEL
	jr WildTakeSingleLoot

WildTakeTreeLoot::
; Likewise, for a SUDOWOODO that looked like a tree (see engine/overworld/wildtree.asm).
	ld a, LOOT_SUDOWOODO
	; fallthrough
WildTakeSingleLoot:
	ld [wWildHarvestLoot], a
	call WildTakeLoot
	ld a, [wScriptVar]
	and a
	ret z
	ld a, [wWildHarvestOtherItem]
	ld [wScriptVar], a
	ret

WildCharcoalScript:
	callasm WildCheckFastMoves
	iffalse .Slow
	callasm WildRedrawMap
	playsound SFX_GRASS_RUSTLE
	callasm WildPopUpLoot
	end

.Slow:
	opentext
	readmem wWildHarvestItem
	getitemname STRING_BUFFER_3, USE_SCRIPT_VAR
	callasm WildGetHarvestQuantity
	callasm .IsStorm
	iftrue .Charcoal
	writetext WildLavaTreasureText
	sjump .GotText
.Charcoal:
	writetext WildCharcoalText
.GotText:
	playsound SFX_ITEM
	waitsfx
	readmem wWildHarvestOtherItem
	iffalse .Done
	promptbutton
	getitemname STRING_BUFFER_3, USE_SCRIPT_VAR
	writetext WildHarvestedMoreText
	playsound SFX_ITEM
	waitsfx
.Done:
	waitbutton
	closetext
	callasm WildRedrawMap
	end

.IsStorm:
	ld a, [wMapTileset]
	sub TILESET_WILDS_SKY_FIRE
	ld [wScriptVar], a
	ret

WildClearPlayerSpot::
; The player is somewhere they can't stand. If something has grown back there since the game was
; saved, remove it again. Otherwise, return carry.
	ld a, [wXCoord]
	srl a
	ld d, a
	ld a, [wYCoord]
	srl a
	ld e, a
	push de
	call WildGetHarvestOrigin
	ld a, d
	add b
	ld d, a
	ld a, e
	add c
	ld e, a
	call WildGetHarvestBlock
	pop de
	jr nc, .stuck
	push de
	call WildGetBareGround
	pop de
	jr z, .stuck
	call WildRememberHarvest
	and a
	ret

.stuck
	scf
	ret

WildCheckCampHarvests::
; Return carry if the player can walk to enough rocks and trees near the camp to make a few
; balls. Called after WildCountOpenBlocks, so blocks that can be reached are 2.
	xor a
	ld [wWildHarvestQuantity], a ; rocks
	ld [wWildHarvestItem], a     ; trees
	ld hl, wOverworldMapBlocks + WILDS_BUFFER_SIZE + 1
	ld b, WILDS_BUFFER_SIZE - 2
.row
	ld c, WILDS_BUFFER_SIZE - 2
.column
	push bc
	push hl
	call .CountBlock
	pop hl
	pop bc
	inc hl
	dec c
	jr nz, .column
	inc hl
	inc hl
	dec b
	jr nz, .row
	ld a, [wWildHarvestQuantity]
	cp WILDS_MIN_CAMP_ROCKS
	ccf
	ret nc
	ld a, [wWildHarvestItem]
	cp WILDS_MIN_CAMP_TREES
	ccf
	ret

.CountBlock:
	call .CanReach
	ret nz
	call WildGetHarvestID.surface
	call WildLookUpHarvest
	ret nc
	ld a, [hli]
	cp HARVEST_SMALL << 4 | HARVEST_SMASH ; the first Pokemon may not be able to smash others
	jr z, .rock
	ld a, [hl]
	cp NUM_APRICORN_LOOTS
	ret nc
	ld hl, wWildHarvestItem
	inc [hl]
	ret
.rock
	ld hl, wWildHarvestQuantity
	inc [hl]
	ret

.CanReach:
; Return z if the block at hl, or one beside it, can be reached. Preserves hl.
	ld a, [hl]
	cp 2
	ret z
	push hl
	dec hl
	ld a, [hli]
	cp 2
	jr z, .can_reach
	inc hl
	ld a, [hl]
	cp 2
	jr z, .can_reach
	ld bc, WILDS_BUFFER_SIZE - 1
	add hl, bc
	ld a, [hl]
	cp 2
	jr z, .can_reach
	ld bc, -2 * WILDS_BUFFER_SIZE
	add hl, bc
	ld a, [hl]
	cp 2
.can_reach
	pop hl
	ret

WildChooseStarter::
; Choose the Pokemon that comes up to the player in a new game. It can smash rocks, so that the
; player can make balls from the start. They all know a damaging move at WILD_STARTER_LEVEL.
	farcall WildUpdateBiome
	ld a, [wWildBiome]
	assert BIOME_BEACH == NUM_CAMP_BIOMES - 1
	cp NUM_CAMP_BIOMES
	jr c, .got_biome
	ld a, BIOME_BEACH
.got_biome
	add a
	add a
	ld c, a
	call Random
	and %11
	add c
	ld c, a
	ld b, 0
	ld hl, WildStarters
	add hl, bc
	ld a, [hl]
	ld [wTempWildMonSpecies], a
	ret

WildStarters:
	table_width 4
	db GEODUDE,   RHYHORN,   SUDOWOODO,  LARVITAR   ; BIOME_GRASSLAND
	db GEODUDE,   RHYHORN,   SUDOWOODO,  SHUCKLE    ; BIOME_FOREST
	db GEODUDE,   RHYHORN,   SUDOWOODO,  LARVITAR   ; BIOME_DESERT
	db GEODUDE,   RHYHORN,   ONIX,       LARVITAR   ; BIOME_SNOWFIELD
	db GEODUDE,   RHYHORN,   ONIX,       LARVITAR   ; BIOME_HIGHLANDS
	db GEODUDE,   RHYHORN,   SUDOWOODO,  LARVITAR   ; BIOME_SAVANNA
	db GEODUDE,   ONIX,      SUDOWOODO,  SHUCKLE    ; BIOME_DEEP_FOREST
	db GEODUDE,   ONIX,      SUDOWOODO,  SHUCKLE    ; BIOME_SWAMP
	db GEODUDE,   ONIX,      LARVITAR,   SUDOWOODO  ; BIOME_GRAVEYARD
	db GEODUDE,   RHYHORN,   ONIX,       LARVITAR   ; BIOME_VOLCANO
	db GEODUDE,   ONIX,      CORSOLA,    SHUCKLE    ; BIOME_BEACH
	assert_table_length NUM_CAMP_BIOMES

WildUsedHarvestMoveText:
	text_ram wStringBuffer3
	text " used"
	line "@"
	text_ram wStringBuffer1
	text "!"
	done

WildHarvestedText:
	text "<PLAYER> found"
	line "@"
	text_ram wStringBuffer4
	text " @"
	text_ram wStringBuffer3
	text "!"
	done

WildFeatherText:
	text "A shiny feather!"

	para "<PLAYER> found"
	line "@"
	text_ram wStringBuffer4
	text " @"
	text_ram wStringBuffer3
	text "!"
	done

WildLavaTreasureText:
	text "The lava left"
	line "something behind."

	para "<PLAYER> found"
	line "@"
	text_ram wStringBuffer4
	text " @"
	text_ram wStringBuffer3
	text "!"
	done

WildCharcoalText:
	text "The fire is out."

	para "<PLAYER> found"
	line "@"
	text_ram wStringBuffer4
	text " @"
	text_ram wStringBuffer3
	text "!"
	done

WildHarvestedMoreText:
	text "There was also a"
	line "@"
	text_ram wStringBuffer3
	text "!"
	done

WildDugUpText:
	text "<PLAYER> dug up a"
	line "@"
	text_ram wStringBuffer3
	text "!"
	done

WildDugUpNothingText:
	text "There's nothing"
	line "here…"
	done

WildTreasureText:
	text "Inside it was a"
	line "@"
	text_ram wStringBuffer3
	text "!"
	done

WildSummitGuardText:
	text "Something was"
	line "resting there…"

	para "It's angry!"
	done

WildDugUpFossilText:
	text "It's an old"
	line "fossil…"

	para "…It's moving!"
	done

WildHarvestPackIsFullText:
	text "You can't carry"
	line "more than 255."
	done

WildPickedApricornText:
	text "<PLAYER> picked a"
	line "@"
	text_ram wStringBuffer3
	text "!"
	done

WildNoApricornText:
	text "There are no more"
	line "APRICORNS within"
	cont "reach today."
	done

WildCanBeSmashedText:
	text "A #MON could"
	line "SMASH this rock."

	para "Any ROCK-type"
	line "can do it."
	done

INCLUDE "data/wild/wild_harvests.asm"
