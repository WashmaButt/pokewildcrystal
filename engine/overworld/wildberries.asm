; Berry trees in the generated world, and clams on the sea floor.
;
; Which berry a tree bears only depends on the world and the place. The last trees that
; were picked are remembered until the daily reset, or until too many others were picked.

WildTryBerryTree::
; Called when the player presses A in front of a berry tree.
	ld a, BANK(.Script)
	ld hl, .Script
	call CallScript
	scf
	ret

.Script:
	opentext
	callasm WildGetBerryTree
	iffalse .Picked
	getitemname STRING_BUFFER_3, USE_SCRIPT_VAR
	writetext WildHeyItsFruitText
	promptbutton
	callasm WildPickBerries
	iffalse .PackIsFull
	writetext .HarvestText
	playsound SFX_ITEM
	waitsfx
	itemnotify
	closetext
	callasm WildMarkPickedTree
	refreshmap
	end

.PackIsFull:
	writetext WildFruitPackIsFullText
	waitbutton
	closetext
	end

.Picked:
	callasm .CheckClam
	iftrue .EmptyClam
	writetext .PickedText
	waitbutton
	closetext
	end

.EmptyClam:
	writetext .EmptyClamText
	waitbutton
	closetext
	end

.CheckClam:
	xor a
	ld [wScriptVar], a
	call WildCheckSeaFloor
	ret nz
	inc a
	ld [wScriptVar], a
	ret

.EmptyClamText:
	text_far _WildEmptyClamText
	text_end

.HarvestText:
	text_far _WildBerryHarvestText
	text_end

.PickedText:
	text_far _WildBerryPickedText
	text_end

WildHeyItsFruitText:
	text_far _HeyItsFruitText
	text_end

WildFruitPackIsFullText:
	text_far _FruitPackIsFullText
	text_end

WildGetBerryTree:
; Set wScriptVar to the item of the tree in front of the player, or FALSE if it was picked.
	xor a
	ld [wScriptVar], a
	call GetFacingTileCoord
	push de
	call GetBlockLocation
	pop de
	call WildCheckSeaFloor
	ld a, [hl]
	jr z, .sea_floor
	sub WILDS_BLOCK_BERRY_TREE
	cp NUM_WILDS_BERRY_TREES
	ret nc
	jr .got_row
.sea_floor
	cp WILDS_SEA_CLAM
	ret nz
	ld a, NUM_WILDS_BERRY_TREES
.got_row
	add a
	add a
	add a
	assert NUM_WILD_BERRIES == 8
	push af
	call WildGetFacingBlock
	ld h, HIGH(WildPermutation)
	ld a, [wWildSeed + 3]
	xor e
	ld l, a
	ld a, [wWildSeed]
	xor [hl]
	xor d
	ld l, a
	ld a, [hl]
	and NUM_WILD_BERRIES - 1
	ld l, a
	pop af
	add l
	add LOW(WildBerries)
	ld l, a
	adc HIGH(WildBerries)
	sub l
	ld h, a
	ld a, [hl]
	ld [wScriptVar], a
	ret

WildGetFacingBlock:
; Turn map coordinates d, e into the block's coordinates in the world.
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

WildPickBerries:
; Give a few of item [wScriptVar] to the player. Set wScriptVar to FALSE if there's no room.
	ld a, [wScriptVar]
	ld [wCurItem], a
	call WildCheckSeaFloor
	ld a, 1
	jr z, .got_quantity
.random
	call Random
	and 3
	cp WILD_BERRY_MAX_HARVEST - WILD_BERRY_MIN_HARVEST + 1
	jr nc, .random
	add WILD_BERRY_MIN_HARVEST
.got_quantity
	ld [wItemQuantityChange], a
	ld hl, wStringBuffer4
	add '0'
	ld [hli], a
	ld [hl], '@'
	ld hl, wNumItems
	call ReceiveItem
	ld a, TRUE
	jr c, .done
	xor a
.done
	ld [wScriptVar], a
	ret

WildMarkPickedTree:
; Remember the tree in front of the player, and replace its block with the picked one.
	call GetFacingTileCoord
	push de
	call GetBlockLocation
	call WildCheckSeaFloor
	ld a, NUM_WILDS_BERRY_TREES
	jr nz, .got_offset
	ld a, 1
.got_offset
	add [hl]
	ld [hl], a
	pop de
	call WildGetFacingBlock
	ld a, [wWildBerryPickIndex]
	ld c, a
	inc a
	assert NUM_WILD_BERRY_PICKS == 8
	and NUM_WILD_BERRY_PICKS - 1
	ld [wWildBerryPickIndex], a
	ld b, 0
	ld hl, wWildBerryPicks
	add hl, bc
	add hl, bc
	ld a, d
	ld [hli], a
	ld [hl], e
	ret

WildRemovePickedBerries:
; Replace the remembered trees in wOverworldMapBlocks.
	ld hl, wWildBerryPicks
	ld b, NUM_WILD_BERRY_PICKS
.loop
	push bc
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld e, a
	push hl
	or d
	jr z, .next ; none
	ld a, [wWildOriginX]
	ld b, a
	ld a, d
	sub b
	add MAP_CONNECTION_PADDING_WIDTH
	cp WILDS_BUFFER_SIZE
	jr nc, .next
	ld d, a
	ld a, [wWildOriginY]
	ld b, a
	ld a, e
	sub b
	add MAP_CONNECTION_PADDING_WIDTH
	cp WILDS_BUFFER_SIZE
	jr nc, .next
	ld bc, WILDS_BUFFER_SIZE
	ld hl, wOverworldMapBlocks
	call AddNTimes
	ld c, d
	ld b, 0
	add hl, bc
	call WildCheckSeaFloor
	ld a, [hl]
	jr z, .sea_floor
	sub WILDS_BLOCK_BERRY_TREE
	cp NUM_WILDS_BERRY_TREES
	jr nc, .next
	add WILDS_BLOCK_BERRY_TREE + NUM_WILDS_BERRY_TREES
	ld [hl], a
	jr .next
.sea_floor
	cp WILDS_SEA_CLAM
	jr nz, .next
	inc [hl]
.next
	pop hl
	pop bc
	dec b
	jr nz, .loop
	ret

WildBerries:
	table_width NUM_WILD_BERRIES
	db BERRY, BERRY, BERRY, PSNCUREBERRY, PRZCUREBERRY, BITTER_BERRY, MINT_BERRY, GOLD_BERRY         ; BIOME_GRASSLAND
	db BERRY, BERRY, MYSTERYBERRY, MYSTERYBERRY, PSNCUREBERRY, MINT_BERRY, MIRACLEBERRY, GOLD_BERRY ; BIOME_FOREST
	db ICE_BERRY, ICE_BERRY, BURNT_BERRY, BURNT_BERRY, BERRY, MYSTERYBERRY, MIRACLEBERRY, GOLD_BERRY ; BIOME_SNOWFIELD
	db PEARL, PEARL, PEARL, STARDUST, STARDUST, BIG_PEARL, STAR_PIECE, WATER_STONE                  ; clams
	assert_table_length NUM_WILDS_BERRY_TREES + 1
