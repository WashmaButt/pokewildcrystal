; Berry trees in the generated world, and clams on the sea floor.
;
; Where the trees are and what they bear only depends on the world. The last trees that
; were picked are remembered until the daily reset, or until too many others were picked.

WildTryBerryTree::
; Called when the player presses A in front of a berry tree.
	ld a, BANK(WildBerryTreeScript)
	ld hl, WildBerryTreeScript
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
	ld hl, wWildSeed
	call WildCheckSeaFloor
	jr z, .every_block
	call WildHashBerryCell
	jr .got_hash
.every_block
	call WildHashBerryCell.block
.got_hash
	ld l, a
	pop af
	call .GetItem
	ld [wScriptVar], a
	ret

.GetItem:
; Return the item for hash l in row a.
	ld h, a
	ld a, l
	and NUM_WILD_BERRIES - 1
	add h
	add LOW(WildBerries)
	ld l, a
	adc HIGH(WildBerries)
	sub l
	ld h, a
	ld a, [hl]
	ret

WildCheckBerrySpot::
; Return z if the block at d, e in the world can have a berry tree. hl = the seed.
	ld a, e
	and WILD_BERRY_CELL_SIZE - 1
	cp WILD_BERRY_SPOTS_WIDTH
	jr nc, .no
	ld c, a
	add a
	add c
	assert WILD_BERRY_SPOTS_WIDTH == 3
	ld c, a
	ld a, d
	and WILD_BERRY_CELL_SIZE - 1
	cp WILD_BERRY_SPOTS_WIDTH
	jr nc, .no
	add c
	ld c, a
	call WildHashBerryCell
; The low bits choose the berry.
	assert NUM_WILD_BERRIES == 8
	rrca
	rrca
	rrca
	and %11111
	cp c
	ret

.no
	or 1
	ret

WildHashBerryCell:
; Return a hash of the cell with block d, e in a. hl = the seed.
	ld a, d
	and -WILD_BERRY_CELL_SIZE
	ld d, a
	ld a, e
	and -WILD_BERRY_CELL_SIZE
	ld e, a
.block
	ld a, [hli]
	ld b, a
	inc hl
	inc hl
	ld a, [hl]
	xor e
	ld h, HIGH(WildPermutation)
	ld l, a
	ld a, b
	xor [hl]
	xor d
	ld l, a
	ld a, [hl]
	ret

DEF WILD_BERRY_OUTLINE_TILE EQU WILD_WEATHER_TILE + 6
DEF WILD_BERRY_TILE         EQU WILD_WEATHER_TILE + 7

; in pixels from the tree
DEF WILD_BERRY_X EQU 3
DEF WILD_BERRY_Y EQU 6

; The tree and the berry are the ones of Polished Crystal (https://github.com/Rangi42/polishedcrystal).
WildDrawBerry::
; Draw the berries on the trees that are ripe.
	ld c, FALSE
	ld hl, wWildTreeNearby
	call .SetNearby
	call WildDrawTreeBerry
	farcall WildDrawRipeCrops
	ret

.SetNearby:
; Write c to hl. Return what was there in c.
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildTreeNearby)
	ldh [rWBK], a
	ld a, [hl]
	ld [hl], c
	ld c, a
	pop af
	ldh [rWBK], a
	ret

WildDrawTreeBerry:
; Draw a berry on the tree on the screen, if there's one and it wasn't picked.
	call CheckWilds
	ret nc
	call WildCheckSeaFloor
	ret z
	ld a, [wWildDungeonFloor]
	and a
	ret nz
; The cell of the last column and row on the screen is the only one that can have it there.
	ld a, [wPlayerMapX]
	call .GetLastBlock
	ld hl, wWildOriginX
	add [hl]
	ld d, a
	ld a, [wPlayerMapY]
	call .GetLastBlock
	ld hl, wWildOriginY
	add [hl]
	ld e, a
	ld hl, wWildSeed
	call WildHashBerryCell
	ld c, a
	rrca
	rrca
	rrca
	and %11111
	cp WILD_BERRY_SPOTS_WIDTH * WILD_BERRY_SPOTS_WIDTH
	ret nc
.row
	sub WILD_BERRY_SPOTS_WIDTH
	jr c, .got_row
	inc e
	jr .row
.got_row
	add WILD_BERRY_SPOTS_WIDTH
	add d
	ld hl, wWildOriginX
	sub [hl]
	ld d, a
	ld a, e
	ld hl, wWildOriginY
	sub [hl]
	ld e, a

; d, e = block coordinates in the map
	ld a, d
	add MAP_CONNECTION_PADDING_WIDTH
	cp WILDS_BUFFER_SIZE
	ret nc
	ld b, a
	ld a, e
	add MAP_CONNECTION_PADDING_WIDTH
	cp WILDS_BUFFER_SIZE
	ret nc
	push bc
	push de
	ld e, b
	ld d, 0
	ld hl, wOverworldMapBlocks
	add hl, de
	ld bc, WILDS_BUFFER_SIZE
	call AddNTimes
	pop de
	pop bc
	ld a, [hl]
	sub WILDS_BLOCK_BERRY_TREE
	cp NUM_WILDS_BERRY_TREES
	ret nc

	push de
	add a
	add a
	add a
	assert NUM_WILD_BERRIES == 8
	ld l, c
	call WildGetBerryTree.GetItem
	ld c, a
	ld hl, wWildTreeNearbyItem
	call WildDrawBerry.SetNearby
	pop de

; The tree is in the lower left cell of its block. Turn that into pixels on the screen, where
; the player's cell (or the one they are walking to) is at 64, 64 once they arrive.
	ld a, [wPlayerMapX]
	ld b, a
	ld a, d
	add a
	add 4 + 4
	sub b
	swap a
	and $f0
	ld d, a
	ld a, [wBGMapAnchor]
	and TILEMAP_WIDTH - 1
	add a
	add a
	add a
	add d
	ld d, a
	ld hl, hSCX
	sub [hl]
	ld hl, wPlayerStepVectorX ; not added to hSCX yet
	sub [hl]
	ld d, a

	ld a, [wPlayerMapY]
	ld b, a
	ld a, e
	add a
	add 4 + 4 + 1
	sub b
	swap a
	and $f0
	ld e, a
	ld hl, wBGMapAnchor
	ld a, [hli]
	and -TILEMAP_WIDTH
	rrca
	rrca
	ld b, a
	ld a, [hl]
	and HIGH(TILEMAP_AREA - 1)
	rrca
	rrca
	or b
	add e
	ld e, a
	ld hl, hSCY
	sub [hl]
	ld hl, wPlayerStepVectorY
	sub [hl]
	add WILD_BERRY_Y + OAM_Y_OFS
	cp SCREEN_HEIGHT_PX + OAM_Y_OFS
	ret nc
	ld e, a
	ld a, d
	add WILD_BERRY_X + OAM_X_OFS
	cp SCREEN_WIDTH_PX + OAM_X_OFS
	ret nc
	ld d, a
	push de
	ld b, e
	ld c, d
	farcall WildIsSpriteVisible
	pop de
	ret nc
; It needs its color now, which the trees in gardens also use.
	ld c, TRUE
	ld hl, wWildTreeNearby
	call WildDrawBerry.SetNearby
	ld hl, wWildTreeNearbyItem
	call WildDrawBerry.SetNearby
	ld a, c
	ld hl, wWildTreeBerry
	cp [hl]
	jr z, .got_color
	ld [hli], a
	assert wWildTreeBerry + 1 == wWildTreeBerryChanged
	ld [hl], TRUE
.got_color
	lb bc, WILD_BERRY_OUTLINE_TILE, PAL_OW_EMOTE
	call WildAddSprite
	lb bc, WILD_BERRY_TILE, PAL_OW_TREE
	jp WildAddSprite

.GetLastBlock:
; a = coordinate of the player in the map, plus 4
	add 6 - 4
	sra a
	ret

WildGetBerryColor::
; Return the address of the color of [wWildTreeBerry] in hl. The colors are those of the
; same berries in later games.
	ld a, [wWildTreeBerry]
	ld b, a
	ld hl, .Colors
.loop
	ld a, [hli]
	cp b
	ret z
	inc a
	ret z
	inc hl
	inc hl
	jr .loop

.Colors:
	dbw BERRY,        palred 08 + palgreen 17 + palblue 31 ; Oran
	dbw PSNCUREBERRY, palred 31 + palgreen 15 + palblue 23 ; Pecha
	dbw PRZCUREBERRY, palred 31 + palgreen 04 + palblue 03 ; Cheri
	dbw BITTER_BERRY, palred 31 + palgreen 19 + palblue 15 ; Persim
	dbw MINT_BERRY,   palred 16 + palgreen 08 + palblue 27 ; Chesto
	dbw MYSTERYBERRY, palred 31 + palgreen 13 + palblue 02 ; Leppa
	dbw ICE_BERRY,    palred 03 + palgreen 23 + palblue 22 ; Rawst
	dbw BURNT_BERRY,  palred 31 + palgreen 31 + palblue 18 ; Aspear
	dbw MIRACLEBERRY, palred 14 + palgreen 29 + palblue 08 ; Lum
	dbw GOLD_BERRY,   palred 31 + palgreen 25 + palblue 03 ; Sitrus
	dbw -1,           0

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
	ld d, h
	ld e, l
	farcall WildUpdateSkin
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
; Replace the remembered trees in wOverworldMapBlocks, and everything that was harvested.
	farcall WildRemoveHarvested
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
