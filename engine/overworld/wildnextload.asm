; When the blocks of the next area are done (see engine/overworld/wildnextarea.asm), the generator also gets
; everything else ready that would take a while when the player enters it: what was harvested there, the
; skins, the palettes and the tiles. Then WildTakeLoadedArea only has to copy the blocks.
;
; The player still sees the current area, so its skins and tiles stay where they are, next to the new ones:
; - wWildSkinMarks has WILD_SKIN_SHOWN_F for the skins that the current area needs.
; - wWildSlotFlags has WILD_SLOT_NEEDED_F for its slots. If there isn't enough room for all tiles, the next area
;   can take those that it doesn't need itself, but then the new tiles are only copied when the player gets there
;   (see WildCopyNextTiles).
; - Meanwhile, wWildSlotTiles and wWildTileSlots are for the next area. wWildSavedSlotTiles and
;   wWildSavedTileSlots have what the current one needs of them, and WildForgetLoadedArea restores that if
;   the player goes somewhere else.
;
; Some areas don't get this, so WildGenerateMap does it all in the usual way: those that have pieces that the
; player has built or that show one, and those that need too many skins or tiles.

DEF WILDS_IS_NEXT = TRUE
REDEF WILDS_PREFIX EQUS "WildNext"
REDEF WILDS_BLOCKS EQUS "wWildLoadBlocks"
REDEF WILDS_HASHES EQUS "wWildLoadHashes"
REDEF WILDS_COLORS EQUS "wWildNextColors"
INCLUDE "engine/tilesets/wilds_light.asm"

WildLoadNextArea::
	ld a, [wWildSky]
	and a
	ret nz
	ld a, [wMapTileset]
	cp TILESET_WILDS
	ret nz

; Something here needs the place of the usual stack. Nothing returns to what's there.
	ld sp, wWildLoadStackBottom
	ld hl, WildFinishNextArea
	push hl
	ld hl, wWildNextDirection
	set WILD_NEXT_LOADING_F, [hl]

	ld hl, wWildNextBlocks
	ld de, wWildLoadBlocks
	lb bc, BANK(wWildNextBlocks), BANK(wWildLoadBlocks)
	call WildCopyBlocks
	ld hl, wWildNextBlocks
	ld de, wWildSavedNextBlocks
	call WildCopyBlocks
	ld hl, wWildNextHashes
	ld de, wWildLoadHashes
	call WildCopyBlocks

; Do what WildGenerateSurface would do.
	farcall WildCheckNextShrine
	ret c
	ld a, BANK(wWildLoadBlocks)
	ldh [rWBK], a
	call WildNextClearForestEdge
	call WildHarvestNextArea
	ld a, [wMapNumber] ; that of the next area
	cp MAP_WILDS_CAMP
	jr nz, .no_camp
	ld a, BANK(wWildLoadBlocks)
	ldh [rWBK], a
	farcall WildPlaceNextCamp
.no_camp
	call WildWaitForIdleTime
	call WildStartAtomic
	farcall WildHasNextBuilds
	push af
	call WildEndAtomic
	pop af
	ret c
	xor a
	ld [wWildNextColors], a
	ld a, BANK(wWildLoadBlocks)
	ldh [rWBK], a
	call WildNextCheckColors
	call WildNextPlaceSwampTrees

	call WildSaveTables
; Now do what WildLoadSkins would do.
	xor a
	ld [wWildPlainSkins], a
	ld [wWildSlotQueueLength], a
	farcall WildChooseNextSkins
	jr c, .failed
	call WildCheckSpareSkins
	jr c, .failed
	xor a
	ld [wWildNumLateSlots], a
	farcall WildChooseMixPalettes
	farcall WildKeepSlotsFar
	farcall WildKeepMixSlots
.assign_loop
	farcall WildAssignSlotsFar
	jr nc, .assigned
	farcall WildStopKeepingScreen
	jr nc, .assign_loop
	jr .failed
.assigned
	farcall WildDrawMixes
	farcall WildCopyNextTiles
	ld hl, wWildNextDirection
	set WILD_NEXT_LOADED_F, [hl]
	ret

.failed
; WildGenerateMap has to do it all.
	call WildStartAtomic
	farcall WildSwapNextPalettes
	call WildForgetLoadedArea
	call WildEndAtomic
	ld hl, wWildSavedNextBlocks
	ld de, wWildNextBlocks
	lb bc, BANK(wWildSavedNextBlocks), BANK(wWildNextBlocks)
	; fallthrough

WildCopyBlocks:
; Copy an area from hl in WRAM bank b to de in bank c. Preserves bc.
	ld a, WILDS_BUFFER_SIZE
.row_loop
	push af
	push bc
	ld a, b
	ldh [rWBK], a
	push de
	ld de, wWildMixSlots
	call .Copy
	pop de
	pop bc
	push bc
	ld a, c
	ldh [rWBK], a
	push hl
	ld hl, wWildMixSlots
	call .Copy
	pop hl
	pop bc
	pop af
	dec a
	jr nz, .row_loop
	ret

.Copy:
	ld c, WILDS_BUFFER_SIZE / 2
.loop
rept 2
	ld a, [hli]
	ld [de], a
	inc de
endr
	dec c
	jr nz, .loop
	ret

WildWaitForIdleTime:
; Return when there's at least a frame left until the overworld has to go on, or after a few tries.
	ld b, 4
.loop
	ld a, [wWildNextState]
	cp WILD_NEXT_WORKING
	ret nz
	push bc
	call WildYield
	pop bc
	ld a, [wOverworldDelay]
	cp 2
	ret nc
	dec b
	jr nz, .loop
	ret

WildHarvestNextArea:
; WildRemovePickedBerries only knows wOverworldMapBlocks, so exchange them for a moment.
	ld a, BANK(wWildSavedMapBlocks)
	ldh [rWBK], a
	ld hl, wOverworldMapBlocks
	ld de, wWildSavedMapBlocks
	call WildCopyArea
	call WildWaitForIdleTime
	call WildStartAtomic
	ld a, BANK(wWildLoadBlocks)
	ldh [rWBK], a
	ld hl, wWildLoadBlocks
	ld de, wOverworldMapBlocks
	call WildCopyArea
	ld a, 1
	ldh [rWBK], a
	farcall WildRemovePickedBerries
	ld a, BANK(wWildLoadBlocks)
	ldh [rWBK], a
	ld hl, wOverworldMapBlocks
	ld de, wWildLoadBlocks
	call WildCopyArea
	ld hl, wWildSavedMapBlocks
	ld de, wOverworldMapBlocks
	call WildCopyArea
	jp WildEndAtomic

WildCopyArea:
; Copy an area from hl to de.
	ld c, WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE / 4
WildCopyFours:
.loop
rept 4
	ld a, [hli]
	ld [de], a
	inc de
endr
	dec c
	jr nz, .loop
	ret

WildSaveTables:
; Find out what the current area needs, and save its entries.
	ld a, BANK(wWildSlotFlags)
	ldh [rWBK], a
	ld hl, wWildSlotFlags
	ld bc, $100
	xor a
	call ByteFill
	ld hl, wWildSavedTileSlots
	ld bc, NUM_WILDS_TILES
	xor a
	call ByteFill

	call .FindEdgeSkins

; the slots of all tiles of its skins
	ld c, NUM_WILDS_LOADED_SKINS - 1
.skin_loop
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	ld b, HIGH(wWildSkinMarks)
	assert LOW(wWildSkinMarks) == 0
	ld a, [bc]
	and a
	call nz, .Skin
	dec c
	jr nz, .skin_loop

; Those of animated tiles always stay where they are.
	ld a, BANK(wWildSlotFlags)
	ldh [rWBK], a
	ld hl, wWildSlotFlags
FOR n, NUM_WILDS_SHORE_TILES
	ld l, WILDS_BANK_1_SLOTS + WILDS_SHORE_TILE + n
	ld [hl], 1 << WILD_SLOT_NEEDED_F
ENDR
	ld l, $03 ; WILDS_FLOWER_TILE
	ld [hl], 1 << WILD_SLOT_NEEDED_F
	ld l, $14 ; WILDS_WATER_TILE
	ld [hl], 1 << WILD_SLOT_NEEDED_F

	ld c, 0
.slot_loop
	ld a, BANK(wWildSlotFlags)
	ldh [rWBK], a
	ld h, HIGH(wWildSlotFlags)
	ld l, c
	ld a, [hl]
	and a
	ld de, 0
	jr z, .got_tile
	ld a, BANK(wWildSlotTiles)
	ldh [rWBK], a
	ld h, HIGH(wWildSlotTiles)
	assert LOW(wWildSlotTiles) == 0
	ld e, [hl]
	inc h
	ld d, [hl]
.got_tile
	ld a, BANK(wWildSavedSlotTiles)
	ldh [rWBK], a
	ld h, HIGH(wWildSavedSlotTiles)
	ld l, c
	ld [hl], e
	inc h
	ld [hl], d
	ld a, d
	or e
	jr z, .next_slot
	bit WILDS_MIXED_TILE_F, d
	jr nz, .next_slot
	ld hl, wWildSavedTileSlots
	add hl, de
	ld [hl], c
.next_slot
	inc c
	jr nz, .slot_loop

; The tables are for both areas from now on.
	ld hl, wWildVolcanoColors
	ld de, wWildNextColors
	ld a, [hl]
	and 1 << WILD_SWAMP_TEXT_F
	ld b, a
	ld a, [de]
	or b
	ld [de], a
	ld a, BANK(wWildExtraPalettes)
	ldh [rWBK], a
	ld hl, wWildExtraPalettes
	ld de, wWildNextExtraPalettes
	ld c, 8 / 4
	call WildCopyFours
	call WildStartAtomic
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	ld hl, wWildSkinMarks + 1
	ld c, NUM_WILDS_LOADED_SKINS - 1
.mark_loop
	ld a, [hl]
	and a
	jr z, .next_mark
	and ~(1 << WILD_SKIN_USED_F | 1 << WILD_SKIN_NEW_F) ; keep the bits of solid pieces
	or 1 << WILD_SKIN_SHOWN_F
	ld [hl], a
.next_mark
	inc l
	dec c
	jr nz, .mark_loop
	ld hl, wWildNextDirection
	set WILD_NEXT_SHARED_F, [hl]
	farcall WildSwapNextPalettes
	jp WildEndAtomic

.Skin:
; Set the flags for the slots of skin c. Preserves c.
	push bc
	ld a, c
	swap a
	ld b, a
	and $f0
	ld l, a
	ld a, b
	and $f
	add HIGH(wWildSkinTiles)
	assert wWildSkinTiles == wWildSkinAttributes && LOW(wWildSkinTiles) == 0
	ld h, a
	ld de, wWildMixSlots
	ld a, BANK(wWildSkinTiles)
	ldh [rWBK], a
	push hl
	ld c, WILDS_SKIN_SIZE / 2 / 4
	call WildCopyFours
	pop hl
	ld a, BANK(wWildSkinAttributes)
	ldh [rWBK], a
	ld de, wWildMixSlots
	ld b, WILDS_SKIN_SIZE / 2
.tile_loop
; the opposite of wild_slot_tile in engine/tilesets/wilds_tiles.asm
	ld a, [hli]
	bit B_BG_BANK1, a
	jr z, .next_tile
	ld a, [de]
	cp WILDS_EXTRA_SLOTS - WILDS_BANK_1_SLOTS
	jr c, .got_place
	sub WILDS_EXTRA_TILES - (WILDS_EXTRA_SLOTS - WILDS_BANK_1_SLOTS)
.got_place
	add WILDS_BANK_1_SLOTS
	ld [de], a
.next_tile
	inc e
	dec b
	jr nz, .tile_loop
	ld a, BANK(wWildSlotFlags)
	ldh [rWBK], a
	pop bc
	push bc
	ld hl, wWildEdgeSkins
	assert BANK(wWildEdgeSkins) == BANK(wWildSlotFlags)
	ld b, 0
	add hl, bc
	ld c, [hl]
	ld de, wWildMixSlots
	ld h, HIGH(wWildSlotFlags)
	assert LOW(wWildSlotFlags) == 0
	ld b, WILDS_SKIN_SIZE / 2
.flag_loop
	ld a, [de]
	inc e
	ld l, a
	ld a, [hl]
	or c
	ld [hl], a
	dec b
	jr nz, .flag_loop
	pop bc
	ret

.FindEdgeSkins:
; Fill wWildEdgeSkins with the flags for the slots of each skin. The next area has the same blocks where the
; player leaves this one, but the gradients can have other palettes, and so other tiles.
	ld a, BANK(wWildEdgeSkins)
	ldh [rWBK], a
	ld hl, wWildEdgeSkins
	ld bc, NUM_WILDS_LOADED_SKINS
	ld a, 1 << WILD_SLOT_NEEDED_F
	call ByteFill
	ld a, [wWildNextDirection]
	and WILD_NEXT_DIRECTION_MASK
	ld hl, wWildBlockSkins
	lb bc, 2 * MAP_CONNECTION_PADDING_WIDTH + 1, WILDS_BUFFER_SIZE
	cp UP
	jr z, .edge_row
	ld hl, wWildBlockSkins + (WILDS_AREA_SIZE - 1) * WILDS_BUFFER_SIZE
	cp DOWN
	jr z, .edge_row
	ld hl, wWildBlockSkins
	lb bc, WILDS_BUFFER_SIZE, 2 * MAP_CONNECTION_PADDING_WIDTH + 1
	cp LEFT
	jr z, .edge_row
	ld hl, wWildBlockSkins + WILDS_AREA_SIZE - 1
.edge_row
	push bc
	push hl
.edge_column
	ld a, [hli]
	push hl
	ld l, a
	ld h, HIGH(wWildSkinMarks)
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	bit WILD_SKIN_MIXED_F, [hl]
	jr z, .next_edge_block
	ld a, BANK(wWildEdgeSkins)
	ldh [rWBK], a
	ld h, 0
	ld de, wWildEdgeSkins
	add hl, de
	ld [hl], 1 << WILD_SLOT_NEEDED_F | 1 << WILD_SLOT_EDGE_F
.next_edge_block
	pop hl
	dec c
	jr nz, .edge_column
	pop hl
	ld bc, WILDS_BUFFER_SIZE
	add hl, bc
	pop bc
	dec b
	jr nz, .edge_row
	ret

WildCheckSpareSkins:
; Return carry if the next area has too many skins, even without the current one.
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	ld hl, wWildSkinMarks + 1
	lb bc, 0, NUM_WILDS_LOADED_SKINS + NUM_WILDS_SPARE_SKINS - 1
.loop
	ld a, [hli]
	rra
	assert WILD_SKIN_USED_F == 0
	ld a, b
	adc 0
	ld b, a
	dec c
	jr nz, .loop
	cp NUM_WILDS_LOADED_SKINS
	ccf
	ret

_WildMoveSpareSkin::
	ld a, c
	call WildGetSpareSkin
	ld d, h
	ld e, l
	ld hl, wWildSkinTiles
	ld b, BANK(wWildSkinTiles)
	call .Copy
	ld hl, wWildSkinAttributes
	ld b, BANK(wWildSkinAttributes)
.Copy:
	push de
	ld a, b
	ldh [rWBK], a
	ld de, wWildMixSlots
	ld c, WILDS_SKIN_SIZE / 2 / 4
	call WildCopyFours
	pop de
	ld a, BANK(wWildSpareSkins)
	ldh [rWBK], a
	ld hl, wWildMixSlots
	ld c, WILDS_SKIN_SIZE / 2 / 4
	jp WildCopyFours

WildGetSpareSkin:
; Point hl to the place of the loaded skin a in wWildSpareSkins.
	sub NUM_WILDS_LOADED_SKINS
	ld l, a
	ld h, 0
	ld bc, wWildSpareSkins
rept 5
	add hl, hl
endr
	assert WILDS_SKIN_SIZE == 1 << 5
	add hl, bc
	ret

WildPlaceSpareSkins:
; Move the skins in wWildSpareSkins to places that are free now. WildCheckSpareSkins has counted them.
	ld b, FALSE ; are there any?
	lb de, 1, NUM_WILDS_LOADED_SKINS
.loop
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	ld h, HIGH(wWildSkinMarks)
	assert LOW(wWildSkinMarks) == 0
	ld l, e
	ld a, [hl]
	and a
	jr z, .next
	ld [hl], 0
	ld b, a
; d = the next free place
	ld l, d
.find_loop
	ld a, [hl]
	and a
	jr z, .found
	inc l
	jr .find_loop
.found
	ld [hl], b
	ld d, l
	call .Move
	ld b, TRUE
.next
	inc e
	ld a, e
	cp NUM_WILDS_LOADED_SKINS + NUM_WILDS_SPARE_SKINS
	jr nz, .loop
	ld a, b
	and a
	ret z

	ld hl, wWildBlockSkins
	ld bc, WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE
	ld d, HIGH(wWildMixSlots)
.block_loop
	ld a, [hl]
	cp NUM_WILDS_LOADED_SKINS
	jr c, .next_block
	sub NUM_WILDS_LOADED_SKINS - LOW(wWildMixSlots)
	assert HIGH(wWildMixSlots) == HIGH(wWildMixSlots + NUM_WILDS_SPARE_SKINS)
	ld e, a
	ld a, [de]
	ld [hl], a
.next_block
	inc hl
	dec bc
	ld a, b
	or c
	jr nz, .block_loop
	ret

.Move:
; Move skin e, with the marks b, to place d. Preserves de.
	ld a, e
	sub NUM_WILDS_LOADED_SKINS - LOW(wWildMixSlots)
	ld l, a
	ld h, HIGH(wWildMixSlots)
	ld [hl], d
	push de
	push bc
	ld a, BANK(wWildSpareSkins)
	ldh [rWBK], a
	ld a, e
	call WildGetSpareSkin
	ld a, d
	push de
	swap a
	ld b, a
	and $f0
	ld e, a
	ld a, b
	and $f
	add HIGH(wWildSkinTiles)
	assert wWildSkinTiles == wWildSkinAttributes
	ld d, a
	push de
	ld de, wWildSkinBuffer
	ld c, WILDS_SKIN_SIZE / 4
	call WildCopyFours
	pop de
	push de
	ld hl, wWildSkinBuffer
	ld a, BANK(wWildSkinTiles)
	ldh [rWBK], a
	ld c, WILDS_SKIN_SIZE / 2 / 4
	call WildCopyFours
	pop de
	ld a, BANK(wWildSkinAttributes)
	ldh [rWBK], a
	ld c, WILDS_SKIN_SIZE / 2 / 4
	call WildCopyFours
	pop de
	ld a, BANK(wWildSkinList)
	ldh [rWBK], a
	ld h, HIGH(wWildSkinList)
	ld l, e
	ld a, [hl]
	ld l, d
	ld [hl], a
	inc h
	ld l, e
	ld a, [hl]
	ld l, d
	ld [hl], a
	pop bc
	bit WILD_SKIN_MIXED_F, b
	jr nz, .moved
	ld c, d
	call WildPointToSkinIndex
	ld [hl], c
.moved
	pop de
	ret

WildRestartNextArea::
; Something else needs wWildGenRows. That's no problem if the area's blocks are done. Preserves bc and de.
	ld a, [wWildNextDirection]
	bit WILD_NEXT_LOADING_F, a
	ret nz
	ld a, [wWildNextState]
	cp WILD_NEXT_PAUSED
	ret nz
	xor a ; WILD_NEXT_NONE
	ld [wWildNextState], a
	ret

WildCancelNextArea::
	xor a ; WILD_NEXT_NONE
	ld [wWildNextState], a
	ld a, [wWildNextDirection]
	bit WILD_NEXT_SHARED_F, a
	jr z, .done
	call WildForgetLoadedArea
.done
	ld a, [wWildNextDirection]
	and WILD_NEXT_DIRECTION_MASK
	ld [wWildNextDirection], a
; The generator has used its place, but WildShowChanges looks at this.
	xor a
	ld [wWildNumLateSlots], a
	ret

WildForgetLoadedArea::
; The player goes somewhere else, or something may change the area. Remove the skins and the tiles that only
; the next one needs.
	ldh a, [rWBK]
	push af
	ld hl, wWildSavedSlotTiles
	ld de, wWildSlotTiles
	lb bc, BANK(wWildSlotTiles), 2 * $100 / 16
	call .Restore
	ld hl, wWildSavedTileSlots
	ld de, wWildTileSlots
	lb bc, BANK(wWildTileSlots), NUM_WILDS_TILES / 16
	assert NUM_WILDS_TILES % 16 == 0
	call .Restore
; Until now, the animations have used the saved entries.
	ld hl, wWildNextDirection
	res WILD_NEXT_SHARED_F, [hl]
	res WILD_NEXT_LOADED_F, [hl]

	ld a, BANK(wWildSkinIndexes)
	ldh [rWBK], a
	ld hl, wWildSkinIndexes
	ld bc, NUM_WILDS_SKINS
	xor a
	call ByteFill
	ld c, NUM_WILDS_LOADED_SKINS + NUM_WILDS_SPARE_SKINS - 1
.skin_loop
	ld b, HIGH(wWildSkinMarks)
	assert BANK(wWildSkinMarks) == BANK(wWildSkinIndexes)
	ld a, [bc]
	bit WILD_SKIN_SHOWN_F, a
	jr nz, .keep
	xor a
	ld [bc], a
	jr .next_skin
.keep
	and ~(1 << WILD_SKIN_SHOWN_F | 1 << WILD_SKIN_NEW_F)
	or 1 << WILD_SKIN_USED_F
	ld [bc], a
	bit WILD_SKIN_MIXED_F, a
	jr nz, .next_skin
	call WildPointToSkinIndex
	ld [hl], c
.next_skin
	dec c
	jr nz, .skin_loop

; There may have been other gradients.
	ld a, BANK(wWildMixesShown)
	ldh [rWBK], a
	ld hl, wWildMixesShown
	set 7, [hl]
	pop af
	ldh [rWBK], a
	ret

.Restore:
; Copy c * 16 bytes from hl to de in bank b.
	push bc
	push de
	ld a, BANK(wWildSavedSlotTiles)
	assert BANK(wWildSavedSlotTiles) == BANK(wWildSavedTileSlots)
	ldh [rWBK], a
	ld de, wWildMixSlots
	ld c, 16 / 4
	call WildCopyFours
	pop de
	pop bc
	ld a, b
	ldh [rWBK], a
	push bc
	push hl
	ld hl, wWildMixSlots
	ld c, 16 / 4
	call WildCopyFours
	pop hl
	pop bc
	dec c
	jr nz, .Restore
	ret

WildPointToSkinIndex:
; Point hl to the entry in wWildSkinIndexes for the loaded skin c, and turn on its bank.
	ld a, BANK(wWildSkinList)
	ldh [rWBK], a
	ld h, HIGH(wWildSkinList)
	assert LOW(wWildSkinList) == 0
	ld l, c
	ld a, [hl]
	inc h
	ld h, [hl]
	ld l, a
	ld a, h
	add HIGH(wWildSkinIndexes)
	assert LOW(wWildSkinIndexes) == 0
	ld h, a
	ld a, BANK(wWildSkinIndexes)
	ldh [rWBK], a
	ret

WildTakeLoadedArea::
; The player has entered the next area, and everything is ready.
	xor a ; WILD_NEXT_NONE
	ld [wWildNextState], a
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildLoadBlocks)
	ldh [rWBK], a
	ld hl, wWildLoadBlocks
	ld de, wOverworldMapBlocks
	call WildCopyArea
	assert wWildLoadHashes == wWildLoadBlocks + WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE
	assert wWildBlockSkins == wOverworldMapBlocks + WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE
	call WildCopyArea

; Remove the skins that only the last area needed.
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	ld c, NUM_WILDS_LOADED_SKINS - 1
	ld d, HIGH(wWildSkinMarks)
.skin_loop
	ld e, c
	ld a, [de]
	bit WILD_SKIN_SHOWN_F, a
	jr z, .next_skin
	res WILD_SKIN_SHOWN_F, a
	bit WILD_SKIN_USED_F, a
	ld [de], a
	jr nz, .next_skin
	ld b, a
	xor a
	ld [de], a
	bit WILD_SKIN_MIXED_F, b
	call z, .RemoveSkin
.next_skin
	dec c
	jr nz, .skin_loop

	call WildPlaceSpareSkins

; its palettes
	ld hl, wWildVolcanoColors
	ld a, [hl]
	and 1 << WILD_SWAMP_TEXT_F
	ld b, a
	ld a, [wWildNextColors]
	and ~(1 << WILD_SWAMP_TEXT_F)
	or b
	ld [hl], a
	ld a, BANK(wWildExtraPalettes)
	ldh [rWBK], a
	ld hl, wWildNextExtraPalettes
	ld de, wWildExtraPalettes
	ld c, 8 / 4
	call WildCopyFours
	assert BANK(wWildMixNewTier) == BANK(wWildExtraPalettes)
	ld a, [wWildMixNewTier]
	ld [wWildMixOldTier], a

	ld hl, wWildNextDirection
	ld a, [hl]
	and WILD_NEXT_DIRECTION_MASK
	ld [hl], a
	xor a
	ld [wWildNumLateSlots], a
	ld a, [wWildNextVariables + (wWildSlotQueueLength - wUnusedMapBuffer)]
	ld [wWildSlotQueueLength], a
	and a
	call nz, .CopyLateTiles
	ld a, [wWildBuildFlags]
	bit WILD_BUILD_SHOWN_F, a
	jr z, .no_builds
	farcall WildForgetBuilds ; those of the last area
.no_builds
	ld hl, wWildBuildFlags
	res WILD_BUILD_FAILED_F, [hl]
	pop af
	ldh [rWBK], a
	ret

.RemoveSkin:
	call WildPointToSkinIndex
	ld [hl], 0
	ret

.CopyLateTiles:
; These have taken the slots of the last area. Those that are on the screen can only change along with it (see
; WildShowChanges).
	ld c, a
	ld a, BANK(wWildSlotFlags)
	ldh [rWBK], a
	ld hl, wWildSlotFlags
	xor a
.clear_loop
	ld [hl], a
	inc l
	jr nz, .clear_loop
	hlcoord 0, 0
	ld d, HIGH(wWildSlotFlags)
	ld b, SCREEN_AREA / 8
.screen_loop
rept 8
	ld e, [hl]
	inc hl
	ld a, 1
	ld [de], a
endr
	dec b
	jr nz, .screen_loop
	ld hl, wWildSlotQueue
	ld de, wWildLateSlots
.late_loop
	ld a, BANK(wWildSlotQueue)
	ldh [rWBK], a
	ld a, [hli]
	push hl
	ld b, a
; WildDrawLateTiles doesn't know the others, but nothing that changes has them.
	cp WILDS_BLOCKED_SLOTS
	jr nc, .next_late
	cp WILDS_BANK_1_SLOTS
	jr c, .got_tile
	sub WILDS_BANK_1_SLOTS
.got_tile
	ld l, a
	ld h, HIGH(wWildSlotFlags)
	ld a, BANK(wWildSlotFlags)
	ldh [rWBK], a
	ld a, [hl]
	and a
	jr z, .next_late
	ld hl, wWildNumLateSlots
	ld a, [hl]
	cp NUM_WILDS_LATE_SLOTS
	jr z, .next_late ; no room; one may see this one
	inc [hl]
	ld a, b
	ld [de], a
	inc de
.next_late
	pop hl
	dec c
	jr nz, .late_loop
	ld a, [wWildNumLateSlots]
	and a
	jr z, .no_late_tiles
	ld a, BANK(wWildMixesChanged)
	ldh [rWBK], a
	ld a, TRUE
	ld [wWildMixesChanged], a
.no_late_tiles
	farcall WildCopyQueuedTiles
	ret
