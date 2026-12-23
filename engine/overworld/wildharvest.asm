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
; Don't tell about every patch of ground.
	ld a, [wWildHarvestTool]
	cp HARVEST_DIG
	jr z, .no
	ld hl, WildCantHarvestScript
.script
	ld a, BANK(WildHarvestScript)
	call CallScript
	scf
	ret

.no
	and a
	ret

WildHarvestFromMenu::
; Called from the party menu, when a Pokemon uses the move of HARVEST_* tool c. Return carry
; if there's something to harvest with it.
	push bc
	call WildFindHarvest
	pop bc
	ret nc
	ld a, [wWildHarvestTool]
	cp c
	jr nz, .no
	ld hl, WildHarvestFromMenuScript
	call QueueScript
	ld a, TRUE
	ld [wFieldMoveSucceeded], a
	scf
	ret

.no
	and a
	ret

WildFindHarvest:
; Return carry if there's something to harvest in front of the player, with its HARVEST_* and
; LOOT_* in wWildHarvestTool and wWildHarvestLoot.
	call CheckWilds
	ret nc
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr z, .no
	call GetFacingTileCoord
	push af
	call GetBlockLocation
	call WildGetHarvestID
	pop bc ; b = collision
	ld hl, WildHarvests
.loop
	ld a, [hli]
	ld c, a
	and [hl]
	inc a
	jr z, .no ; end
	ld a, [hli]
	cp d
	jr nz, .next
	ld a, c
	cp e
	jr z, .found
.next
	inc hl
	inc hl
	assert HARVEST_LENGTH == 4
	jr .loop

.found
	ld a, [hli]
	ld [wWildHarvestTool], a
	ld c, a
	ld a, [hl]
	ld [wWildHarvestLoot], a
; The player can only dig in the ground, and what's on it is in the way.
	ld a, c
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

WildGetHarvestID:
; Return the ID for WildHarvests of the block at hl in de.
	ld a, [wMapTileset]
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
	or e
	ld e, a
	inc d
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
	ret

WildFindHarvester:
; Return carry if someone in the party can use wWildHarvestTool, and set wCurPartyMon.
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

WildCantHarvestScript:
	opentext
	readmem wWildHarvestTool
	ifequal HARVEST_SMASH, .Rock
	writetext WildCanBeCutText
	sjump .Done
.Rock:
	writetext WildCanBeSmashedText
.Done:
	waitbutton
	closetext
	end

WildHarvestFromMenuScript:
	refreshmap
	special UpdateTimePals
	sjump WildHarvestScript.GotMon

WildHarvestScript:
	opentext
.GotMon:
	callasm WildTakeLoot
	iffalse .PackIsFull
	callasm WildGetHarvestNames
	writetext WildUsedHarvestMoveText
	promptbutton
	callasm WildRemoveHarvest
	refreshmap
	readmem wWildHarvestTool
	ifnotequal HARVEST_SMASH, .no_quake
	earthquake 16
.no_quake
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
	iffalse .Done
	promptbutton
	getitemname STRING_BUFFER_3, USE_SCRIPT_VAR
	writetext WildHarvestedMoreText
	playsound SFX_ITEM
	waitsfx
.Done:
	waitbutton
	closetext
	end

.Other:
	opentext
	readmem wWildHarvestOtherItem
	iffalse .Nothing
	ifequal HARVEST_FOSSIL, .Fossil
	getitemname STRING_BUFFER_3, USE_SCRIPT_VAR
	writetext WildDugUpText
	playsound SFX_ITEM
	waitsfx
	sjump .Done

.Nothing:
	writetext WildDugUpNothingText
	sjump .Done

.Fossil:
	writetext WildDugUpFossilText
	waitbutton
	closetext
	callasm WildReviveFossil
	randomwildmon ; uses wTempWildMonSpecies
	startbattle
	reloadmapafterbattle
	end

.PackIsFull:
	writetext WildHarvestPackIsFullText
	waitbutton
	closetext
	end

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
	ld hl, wNumItems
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

WildReviveFossil:
	farcall ChooseWildsEncounter ; for the level
	call Random
	and %11
	ld c, a
	ld b, 0
	ld hl, WildFossilMons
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
	call GetFacingTileCoord
	ld a, d
	sub 4
	sra a
	ld d, a
	ld a, e
	sub 4
	sra a
	ld e, a
	call WildRememberHarvest
; This also loads the tiles of the ground, and what was harvested long ago can grow back.
	farcall WildGenerateMap
	ret

WildRememberHarvest:
; Remember that block d, e of the current area or floor was harvested.
	call WildGetHarvestOrigin
	ld a, b
	add d
	ld d, a
	ld a, c
	add e
	ld e, a
	ld a, [wWildHarvestIndex]
	cp NUM_WILD_HARVESTS
	jr c, .got_index
	xor a
.got_index
	ld c, a
	inc a
	ld [wWildHarvestIndex], a
	ld b, 0
	ld hl, wWildHarvests
	add hl, bc
	add hl, bc
	add hl, bc
	call WildGetHarvestPlace
	ld [hli], a
	ld a, d
	ld [hli], a
	ld [hl], e
	ret

WildGetHarvestOrigin:
; Return in b, c what makes the blocks of a dungeon's floor different from those of others: they
; count from the entrance's place in the world.
	ld a, [wWildDungeonFloor]
	and a
	jr nz, .dungeon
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
; dungeon. It's never 0. Preserves bc, de and hl.
	ld a, [wWildDungeonFloor]
	rrca
	rrca
	push hl
	ld hl, wMapTileset
	or [hl]
	pop hl
	assert DUNGEON_MIN_FLOORS + 1 < 4 && TILESET_WILDS_RUINS < 1 << 6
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
	call z, .Remove
	pop hl
	pop bc
	dec b
	jr nz, .loop

; Nothing grows over the campfire.
	ld a, [wMapTileset]
	cp TILESET_WILDS
	ret nz
	ld a, [wWildCampfireFlags]
	bit WILD_CAMPFIRE_LIT_F, a
	ret z
	ld a, [wWildCampfireX]
	ld d, a
	ld a, [wWildCampfireY]
	ld e, a
	call WildGetHarvestBlock
	ret nc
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
	jr .got_block

.Remove:
	call WildGetHarvestBlock
	ret nc
.got_block
	call WildGetBareGround
	ret z
	ld [hl], a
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
	sub TILESET_WILDS
	ld b, [hl]
	jr z, .surface
	assert TILESET_WILDS_SEA == TILESET_WILDS + 1
	dec a
	jr z, .sea
	ld a, b
	cp DUNGEON_BOULDER
	jr z, .floor
	cp DUNGEON_ROUGH_FLOOR
	jr z, .floor
	cp DUNGEON_SPECIAL
	jr nz, .no
.floor
	ld a, DUNGEON_FLOOR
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

WildDugUpFossilText:
	text "It's an old"
	line "fossil…"

	para "…It's moving!"
	done

WildHarvestPackIsFullText:
	text "The PACK is full…"
	done

WildCanBeCutText:
	text "A #MON could"
	line "CUT this."

	para "Any GRASS-type"
	line "can do it."
	done

WildCanBeSmashedText:
	text "A #MON could"
	line "SMASH this rock."

	para "Any ROCK-type"
	line "can do it."
	done

INCLUDE "data/wild/wild_harvests.asm"
