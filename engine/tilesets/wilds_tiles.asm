; Tiles of the wilds.
;
; The wilds have many more tiles than fit in VRAM: WildsTiles in the ROM has up to 768 of
; them, and there's room for 255 "slots" on the surface. When an area has been generated,
; WildLoadSkins finds out which tiles it needs, border included, and copies the ones that
; aren't in VRAM yet to slots that the area doesn't need.
; The screen never shows anything outside of the area and its border, so the tiles on
; the screen stay where they are when the player walks into the next area. That's why any
; biomes can be next to each other, and no border needs tiles of its own.
;
; A block's look is its "skin": 16 tiles with an attribute each. Skins $00-$ff belong to the
; block with the same ID. Blocks can have more of them to choose from, by their position in
; the world (see WildBlockVariants); the game treats them all the same.
; wWildBlockSkins has an index into the loaded skins for every block of the area. They're
; in wWildSkinTiles and wWildSkinAttributes, with the tile IDs of their slots.

INCLUDE "data/tilesets/wilds_variants.asm"

WildGetMudMask:
; Return the mask of the corners with mud of the loaded skin at index a, which belongs to the ground or a
; detail of a swamp. Preserves de and hl.
	ld c, a
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildSkinList)
	ldh [rWBK], a
	ld b, HIGH(wWildSkinList)
	assert LOW(wWildSkinList) == 0
	ld a, [bc]
	ld c, a
	pop af
	ldh [rWBK], a
	ld a, c
	cp LOW(WILDS_MUD_SKIN)
	jr z, .mud
	cp WILDS_SWAMP_GROUND + WILDS_DETAIL
	jr z, .mud
	sub LOW(WILDS_MUD_SHORE_SKINS) - 1
	cp %1111
	ret c
	xor a
	ret
.mud
	ld a, %1111
	ret
	assert LOW(WILDS_MUD_SHORE_SKINS) > WILDS_SWAMP_GROUND + WILDS_DETAIL && LOW(WILDS_MUD_SHORE_SKINS) > LOW(WILDS_MUD_SKIN)

WildLoadSkins::
; Choose a skin for every block in wOverworldMapBlocks, and get their tiles into VRAM.
; wWildBlockSkins has the hashes of the blocks.
	ldh a, [rWBK]
	push af
	xor a
	ld [wWildPlainSkins], a
	ld [wWildSlotQueueLength], a
	farcall WildCheckColors
	farcall WildPlaceSwampTrees
	call .Load
.check
	jr nc, .done
; There are too many tiles. Start over with fewer of them.
	ld hl, wWildPlainSkins
	ld a, [hl]
	cp WILDS_NO_LIGHT
	scf
	jr z, .done
	inc [hl]
	farcall WildCopyQueuedTiles
	call .TryAgain
	jr .check

.done
	push af
	farcall WildCopyQueuedTiles
	call WildRemoveOldSkins
	call WildShowBuilds
	pop af
	call c, WildForgetSkins ; what's missing would be missing in the next area, too
	pop af
	ldh [rWBK], a
	ret

.TryAgain:
	xor a
	ld [wWildSlotQueueLength], a
	farcall WildRestoreHashes
; The tiles of skins that weren't new are all there. Others may be incomplete, or have lost some.
	lb de, 1 << WILD_SKIN_USED_F | 1 << WILD_SKIN_NEW_F, 1 << WILD_SKIN_USED_F
	call WildRemoveSkins
.Load:
; Return carry if something doesn't fit.
	call WildChooseSkins
	ret c
	ld a, [wWildNextSkin]
	dec a
	ret z ; no skin is new, so all tiles are there
	call WildKeepSlots
	jp WildAssignSlots

WildForgetSkins:
	ld a, BANK(wWildSkinIndexes)
	ldh [rWBK], a
	ld hl, wWildSkinIndexes
	ld bc, NUM_WILDS_SKINS
	xor a
	jp ByteFill

WildRemoveOldSkins:
; Make room for the next area: remove the loaded skins that this one doesn't use. Preserves de.
	push de
	lb de, 1 << WILD_SKIN_USED_F, 1 << WILD_SKIN_USED_F
	call WildRemoveSkins
	pop de
	ret

WildRemoveSkins:
; Remove the loaded skins whose WILD_SKIN_*_F in d aren't e.
	ld c, NUM_WILDS_LOADED_SKINS - 1
.loop
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	ld b, HIGH(wWildSkinMarks)
	assert LOW(wWildSkinMarks) == 0
	ld a, [bc]
	and d
	cp e
	jr z, .next
	call WildGetSkinIndex
	jr nz, .next
	ld [hl], 0
.next
	dec c
	jr nz, .loop
	ret

WildGetSkinIndex:
; Return z if there's a skin at index c, and its entry in wWildSkinIndexes in hl.
	ld a, BANK(wWildSkinList)
	ldh [rWBK], a
	ld b, HIGH(wWildSkinList)
	assert LOW(wWildSkinList) == 0
	ld a, [bc]
	ld l, a
	inc b
	ld a, [bc]
	add HIGH(wWildSkinIndexes)
	assert LOW(wWildSkinIndexes) == 0
	ld h, a
	ld a, BANK(wWildSkinIndexes)
	ldh [rWBK], a
	ld a, [hl]
	cp c
	ret

WildChooseSkins:
; Fill wWildBlockSkins, load the skins that are new, and mark all that are used.
; Skins of the last area stay where they are, with their tiles in the same slots.
; Return carry if there are too many.
	xor a
	ld [wWildSkinsRemoved], a
	inc a
	ld [wWildNextSkin], a
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	ld hl, wWildSkinMarks
	ld bc, NUM_WILDS_LOADED_SKINS
	xor a
	call ByteFill

	ld hl, wOverworldMapBlocks
	ld bc, wWildBlockSkins
.loop
	ld d, HIGH(WildBlockVariants)
	assert LOW(WildBlockVariants) == 0
	ld e, [hl]
	ld a, [de]
	and a
	jr nz, .look
.plain
	ld a, [wWildPlainSkins]
	cp WILDS_SIMILAR_BLOCKS
	call nc, WildGetSimilarBlock
	ld d, HIGH(wWildSkinIndexes)
.got_skin
; This is what WildUseSkin does if the skin is loaded, as most are.
	ld a, [de]
	and a
	jr z, .new_skin
	push hl
	ld h, HIGH(wWildSkinMarks)
	ld l, a
	set WILD_SKIN_USED_F, [hl]
	pop hl
.got_index
	ld [bc], a
	inc bc
	inc hl
	ld a, l
	cp LOW(wOverworldMapBlocks + WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE)
	jr nz, .loop
	ld a, h
	cp HIGH(wOverworldMapBlocks + WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE)
	jr nz, .loop
	jr .done

.new_skin
	call WildUseSkin
	ret c
	jr .got_index

.look
	add a
	assert WILDS_SPECIAL_BLOCK == 1 << 7
	jr nc, .variants
	ld a, e
	cp WILDS_BLOCK_LAVA_SHORE
	jr z, .lava_shore
	cp WILDS_SWAMP_GROUND
	jr z, .swamp
	cp WILDS_DEEP_FOREST_GROUND
	jp z, .deep_forest
	cp WILDS_DEEP_FOREST_TREES
	jp z, .deep_forest_tree
	cp WILDS_DEEP_FOREST_LARGE_TREE
	jp z, .deep_forest_tree
	cp WILDS_BIOME_BLOCKS + BIOME_GRASSLAND * NUM_WILDS_BIOME_BLOCKS + WILDS_DETAIL
	jp nz, .swamp_tree
	jp .flowers

.got_look
; Choose the variant of block e, if it has any.
	ld d, HIGH(WildBlockVariants)
	ld a, [de]
	add a ; without WILDS_SPECIAL_BLOCK
	jr z, .plain
.variants
; a = row of WildVariantSkins * 2; the hash chooses the column
	add a
	add a
	sub NUM_WILDS_VARIANTS
	assert NUM_WILDS_VARIANTS == 8
	ld d, a
	ld a, [wWildPlainSkins]
	and a
	jr nz, .plain
	ld a, [bc]
	rra
	and NUM_WILDS_VARIANTS - 1
	or d
	push de
	ld d, HIGH(WildVariantSkins)
	ld e, a
	assert LOW(WildVariantSkins) == 0
	ld a, [de]
	pop de
	and a
	jr z, .plain
	ld e, a
	ld d, HIGH(wWildSkinIndexes + $100)
	jr .got_skin

.done
; Berry trees also need the skin of the picked one.
	ld b, NUM_WILDS_BERRY_TREES
	ld de, wWildSkinIndexes + WILDS_BLOCK_BERRY_TREE
.berry_loop
	ld a, [de]
	and a
	jr z, .no_berries
	push de
	ld a, e
	add NUM_WILDS_BERRY_TREES
	ld e, a
	call WildUseSkin
	pop de
	ret c
.no_berries
	inc e
	dec b
	jr nz, .berry_loop
	jp WildUseBuildSkins

.lava_shore
; The hash is the mask of its corners.
	ld a, [bc]
	add LOW(WILDS_LAVA_SHORE_SKINS) - 1
	ld e, a
	assert HIGH(WILDS_LAVA_SHORE_SKINS) == HIGH(WILDS_LAVA_SHORE_SKINS + 13) && HIGH(WILDS_LAVA_SHORE_SKINS) == 1
	ld d, HIGH(wWildSkinIndexes + $100)
	jp .got_skin

.swamp
; The hash has the mask of the corners with mud if its highest bit is set (see WildPlaceBlocks).
	ld a, [bc]
	bit 7, a
	jp z, .flowers
	and %1111
	jr z, .tree_part
	add LOW(WILDS_MUD_SHORE_SKINS) - 1
	cp LOW(WILDS_MUD_SHORE_SKINS) + 14
	jr nz, .got_mud
	ld a, LOW(WILDS_MUD_SKIN)
.got_mud
	ld e, a
	assert HIGH(WILDS_MUD_SHORE_SKINS) == HIGH(WILDS_MUD_SHORE_SKINS + 13) && HIGH(WILDS_MUD_SHORE_SKINS) == 1
	assert HIGH(WILDS_MUD_SKIN) == 1
	ld d, HIGH(wWildSkinIndexes + $100)
	jp .got_skin

.tree_part
; A tree next to it is larger than a block (see WildPlaceSwampTrees).
	ld a, [bc]
	swap a
	and %111
	cp 5
	jr nc, .got_look
	add LOW(WILDS_TREE_PART_SKINS) - 1
.got_tree
	ld e, a
	assert HIGH(WILDS_TREE_PART_SKINS) == 1 && HIGH(WILDS_CYPRESS_SKIN) == 1
	ld d, HIGH(wWildSkinIndexes + $100)
	jp .got_skin

.deep_forest
; The hash has the mask of the corners in the light, if there's any (see WildPlaceForestLight).
	ld a, [wWildPlainSkins]
	cp WILDS_NO_LIGHT
	jr z, .got_look
	ld a, [bc]
	sub WILDS_LIGHT_HASH
	jr z, .got_look
	cp %1111
	jr c, .got_light
	jp nz, .got_look
	ld e, WILDS_FOREST_GROUND ; it looks the same
	jp .got_look
.got_light
	add LOW(WILDS_LIGHT_SKINS) - 1
	ld e, a
	assert HIGH(WILDS_LIGHT_SKINS) == HIGH(WILDS_LIGHT_SKINS + 13) && HIGH(WILDS_LIGHT_SKINS) == 1
	ld d, HIGH(wWildSkinIndexes + $100)
	jp .got_skin

.deep_forest_tree
; There may be light around it.
	ld a, [bc]
	bit WILDS_LIT_TREE_HASH_F, a
	jp z, .got_look
	ld a, [wWildPlainSkins]
	cp WILDS_NO_LIGHT
	jp z, .got_look
	cp WILDS_NO_VARIANTS
	ld a, [bc]
	jr c, .got_lit_tree
	jr nz, .small_tree
	ld a, e
	cp WILDS_DEEP_FOREST_LARGE_TREE
	ld a, [bc]
	jr z, .got_lit_tree
.small_tree
	assert WILDS_LIT_TREES == 0
	and %1111
.got_lit_tree
	and %111111
	ld e, a
	swap a
	and %11
	cpl
	inc a
	add e ; look * 15 + mask
	add LOW(WILDS_LIT_TREE_SKINS) - 1
	ld e, a
	assert HIGH(WILDS_LIT_TREE_SKINS) == HIGH(WILDS_LIT_TREE_SKINS + NUM_WILDS_LIT_TREE_SKINS - 1) && HIGH(WILDS_LIT_TREE_SKINS) == 1
	ld d, HIGH(wWildSkinIndexes + $100)
	jp .got_skin

.swamp_tree
; The highest bits of the hash say if there's room for a cypress or a large tree.
	ld a, [bc]
	add a
	ld e, WILDS_SWAMP_TREES
	jp nc, .got_look
	add a
	ld e, WILDS_SWAMP_LARGE_TREE
	ld d, HIGH(wWildSkinIndexes)
	jp c, .got_skin
	ld a, LOW(WILDS_CYPRESS_SKIN)
	jr .got_tree

.flowers
; There are none near volcanoes, which need their palette. Those of water lilies have it, too.
	ld a, [wWildVolcanoColors]
	and WILD_VOLCANO_MASK
	jp z, .got_look
	res 0, e
	assert WILDS_DETAIL == WILDS_GROUND + 1 && WILDS_BIOME_BLOCKS & 1 == 0 && WILDS_SWAMP_GROUND & 1 == 0
	jp .plain

WildGetSimilarBlock:
; If block e is a large tree or a detail, replace it with one that's needed anyway and has the same collision.
	ld a, e
	sub WILDS_LARGE_TREE_BLOCKS
	jr nc, .large_tree
	ld a, e
	cp WILDS_BIOME_BLOCKS
	ret c
	cp WILDS_BIOME_BLOCKS + BIOME_SAVANNA * NUM_WILDS_BIOME_BLOCKS ; there, some of them are solid
	ret nc
	and NUM_WILDS_BIOME_BLOCKS - 1
	assert WILDS_BIOME_BLOCKS % NUM_WILDS_BIOME_BLOCKS == 0 && WILDS_DETAIL == WILDS_GROUND + 1
	dec a
	ret nz
	dec e
	ret

.large_tree
	push hl
	add LOW(.SmallTrees)
	ld l, a
	adc HIGH(.SmallTrees)
	sub l
	ld h, a
	ld e, [hl]
	pop hl
	ret

.SmallTrees: ; in the order of WildBiomeLargeTrees
	db WILDS_BIOME_BLOCKS + BIOME_GRASSLAND * NUM_WILDS_BIOME_BLOCKS + WILDS_TREES
	db WILDS_BIOME_BLOCKS + BIOME_FOREST * NUM_WILDS_BIOME_BLOCKS + WILDS_TREES
	db WILDS_BIOME_BLOCKS + BIOME_DEEP_FOREST * NUM_WILDS_BIOME_BLOCKS + WILDS_TREES
	db WILDS_BIOME_BLOCKS + BIOME_SAVANNA * NUM_WILDS_BIOME_BLOCKS + WILDS_TREES
	db WILDS_BIOME_BLOCKS + BIOME_SWAMP * NUM_WILDS_BIOME_BLOCKS + WILDS_TREES
	db WILDS_BIOME_BLOCKS + BIOME_GRAVEYARD * NUM_WILDS_BIOME_BLOCKS + WILDS_TREES

WildUseSkin:
; Mark the skin whose entry in wWildSkinIndexes is de, and load it if it isn't.
; Return its index in a, or carry if there's no room. Preserves bc, de and hl.
	ld a, [de]
	and a
	jr z, .new
	push hl
	ld h, HIGH(wWildSkinMarks)
	ld l, a
	set WILD_SKIN_USED_F, [hl]
	pop hl
	ret

.new
	push hl
	push bc
	ld a, [wWildNextSkin]
	ld c, a
.find_loop
	ld a, c
	cp NUM_WILDS_LOADED_SKINS
	jr nc, .full
	call WildGetSkinIndex
	jr nz, .found
	inc c
	jr .find_loop

.full
; There's no room next to the skins of the last area. Remove those that haven't been used
; again so far; any that are still to come will be loaded again.
	ld a, [wWildSkinsRemoved]
	and a
	jr nz, .none_left
	inc a
	ld [wWildSkinsRemoved], a
	call WildRemoveOldSkins
	ld a, BANK(wWildSkinIndexes)
	ldh [rWBK], a
	ld c, 1
	jr .find_loop

.none_left
	pop bc
	pop hl
	scf
	ret

.found
	ld a, c
	ld [de], a
	ld h, HIGH(wWildSkinMarks)
	ld l, c
	ld [hl], 1 << WILD_SKIN_USED_F | 1 << WILD_SKIN_NEW_F
	ld a, BANK(wWildSkinList)
	ldh [rWBK], a
	ld h, HIGH(wWildSkinList)
	ld [hl], e
	inc h
	ld a, d
	sub HIGH(wWildSkinIndexes)
	ld [hl], a
	ld a, BANK(wWildSkinIndexes)
	ldh [rWBK], a
	ld a, c
	inc a
	ld [wWildNextSkin], a
	dec a
	pop bc
	pop hl
	and a
	ret

WildGetSkinAddress:
; Return the address of the skin at index c in hl. This leaves the list's WRAM bank on.
; Those of WILDS_LIT_TREE_SKINS are copied to wWildSkinBuffer.
	ld a, BANK(wWildSkinList)
	ldh [rWBK], a
	ld b, HIGH(wWildSkinList)
	ld a, [bc]
	ld l, a
	inc b
	ld a, [bc]
	ld h, a
	ld de, -WILDS_LIT_TREE_SKINS
	add hl, de
	jr c, .lit_tree
	ld de, WILDS_LIT_TREE_SKINS
	add hl, de
	ld de, WildSkins
.get_address
rept 5
	add hl, hl
endr
	assert WILDS_SKIN_SIZE == 1 << 5
	add hl, de
	ret

.lit_tree
	ld de, WildLitTreeSkins
	call .get_address
	ld de, wWildSkinBuffer
	push de
	ld bc, WILDS_SKIN_SIZE
	ld a, BANK(WildLitTreeSkins)
	call FarCopyBytes
	pop hl
	ret

MACRO wild_slot_page
; Point d to the page of wWildTileSlots for the tile whose second byte is a.
	rrca
	rrca
	rrca
	assert WILDS_TILE_HIGH_MASK == %11 << 3
	and %11
	add HIGH(wWildTileSlots)
	assert LOW(wWildTileSlots) == 0
	ld d, a
ENDM

MACRO wild_tile_slot
; Point de to the entry in wWildTileSlots of the next tile of the skin at hl.
; Return the second byte of the tile in b.
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld b, a
	rrca
	rrca
	rrca
	assert WILDS_TILE_HIGH_MASK == %11 << 3
	and %11
	add HIGH(wWildTileSlots)
	assert LOW(wWildTileSlots) == 0
	ld d, a
ENDM

WildKeepSlots:
; Mark the slots whose tiles are still needed.
	ld a, BANK(wWildSlotMarks)
	ldh [rWBK], a
	ld hl, wWildSlotMarks
	ld bc, $100
	xor a
	call ByteFill
	ld a, 1
	ld [wWildSlotMarks], a ; slot 0 isn't used, so that 0 can mean none

; Some tiles always have the same slots, because they're animated.
	ld hl, WildAnimatedTiles
.animated_loop
	ld a, [hli]
	and a
	jr z, .animated_done
	ld c, a ; tile
	ld a, [hli]
	ld b, a ; slot
	push hl
	ld a, BANK(wWildSlotMarks)
	ldh [rWBK], a
	ld e, b
	ld d, HIGH(wWildSlotMarks)
	ld a, 1
	ld [de], a
	ld a, BANK(wWildTileSlots)
	ldh [rWBK], a
	ld h, HIGH(wWildTileSlots)
	ld l, c
	ld a, [hl]
	cp b
	jr z, .animated_next
	ld a, b
	ld d, 0
	ld e, c
	call WildSetSlot
.animated_next
	pop hl
	jr .animated_loop
.animated_done

	ld c, NUM_WILDS_LOADED_SKINS - 1
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
.skin_loop
	ld b, HIGH(wWildSkinMarks)
	ld a, [bc]
	and a
	jr z, .next_skin
	push bc
	call WildGetSkinAddress
	ld c, WILDS_SKIN_SIZE / 2
.tile_loop
	wild_tile_slot
	ld a, [de]
	ld e, a
	ld a, BANK(wWildSlotMarks)
	ldh [rWBK], a
	ld d, HIGH(wWildSlotMarks)
	assert LOW(wWildSlotMarks) == 0
	ld a, 1
	ld [de], a
	ld a, BANK(wWildTileSlots)
	ldh [rWBK], a
	dec c
	jr nz, .tile_loop
	pop bc
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
.next_skin
	dec c
	jr nz, .skin_loop
	ret

WildAssignSlots:
; Find slots for the other tiles, and fill wWildSkinTiles and wWildSkinAttributes for the
; new skins.
; Return carry if there are too many tiles.
	ld a, 1
	ld [wWildNextLowSlot], a
	ld a, $ff
	ld [wWildNextHighSlot], a
	ld c, NUM_WILDS_LOADED_SKINS - 1
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
.skin_loop
	ld b, HIGH(wWildSkinMarks)
	ld a, [bc]
	bit WILD_SKIN_NEW_F, a
	jr z, .next_skin
	push bc
	ld a, c
	ld [wWildSkin], a
	call WildGetSkinAddress

; bc = place for the attributes
	ld a, [wWildSkin]
	swap a
	ld b, a
	and $f0
	ld c, a
	ld a, b
	and $f
	add HIGH(wWildSkinAttributes)
	ld b, a
.tile_loop
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	and ~(WILDS_TILE_HIGH_MASK)
	ld [bc], a
	ld a, d
	wild_slot_page
	ld a, [de]
	and a
	jr z, .new_tile
.got_slot
	cp WILDS_BANK_1_SLOTS
	jr nc, .bank_1
.got_tile
	ld e, a
	ld a, BANK(wWildSkinTiles)
	ldh [rWBK], a
	assert wWildSkinTiles == wWildSkinAttributes
	ld a, e
	ld [bc], a
	ld a, BANK(wWildSkinAttributes)
	ldh [rWBK], a
	inc c
	ld a, c
	and WILDS_SKIN_SIZE / 2 - 1
	jr nz, .tile_loop

	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	pop bc
.next_skin
	dec c
	jr nz, .skin_loop
	and a
	ret

.bank_1
	ld e, a
	ld a, [bc]
	set B_BG_BANK1, a
	ld [bc], a
	ld a, e
	sub WILDS_BANK_1_SLOTS
	cp WILDS_EXTRA_SLOTS - WILDS_BANK_1_SLOTS
	jr c, .got_tile
	add WILDS_EXTRA_TILES - (WILDS_EXTRA_SLOTS - WILDS_BANK_1_SLOTS)
	jr .got_tile

.new_tile
	call WildAssignSlot
	jr nc, .got_slot
	pop bc
	ret

WildAssignSlot:
; Find a slot for the tile whose entry in wWildTileSlots is de. Return it in a, or carry
; if there is none. Preserves bc and hl.
; Sprites are hidden behind tiles with an ID from $60 up (see FIRST_REGULAR_TEXT_CHAR), so
; those slots are only for tiles that nothing can stand on.
	push hl
	push bc
	ld a, d
	sub HIGH(wWildTileSlots)
	ld d, a
; the bit of tile de
	push de
	ld a, e
	and %111
	ld c, a
rept 3
	srl d
	rr e
endr
	ld hl, WildBlockedTiles
	add hl, de
	ld a, [hl]
	inc c
.bit_loop
	rrca
	dec c
	jr nz, .bit_loop
	pop de
	ld a, BANK(wWildSlotMarks)
	ldh [rWBK], a
	jr nc, .low

	ld a, [wWildNextHighSlot]
	ld l, a
	ld h, HIGH(wWildSlotMarks)
.high_loop
	ld a, [hl]
	and a
	jr z, .got_high
	dec l
	ld a, l
	cp WILDS_BLOCKED_SLOTS - 1
	jr nz, .high_loop
	inc a
	ld [wWildNextHighSlot], a
.low
	ld a, [wWildNextLowSlot]
	ld l, a
	ld h, HIGH(wWildSlotMarks)
.low_loop
	ld a, l
	cp WILDS_BLOCKED_SLOTS
	jr z, .full
	ld a, [hl]
	and a
	jr z, .got_low
	inc l
	jr .low_loop

.full
	pop bc
	pop hl
	scf
	ret

.got_low
	ld a, l
	ld [wWildNextLowSlot], a
	jr .got_slot
.got_high
	ld a, l
	ld [wWildNextHighSlot], a
.got_slot
	ld [hl], 1
	call WildSetSlot
	pop bc
	pop hl
	and a
	ret

WildSetSlot:
; Put tile de in slot a, and in the queue for WildCopyQueuedTiles. Preserves a.
	ld l, a
	ld a, BANK(wWildSlotTiles)
	ldh [rWBK], a
; What was there before?
	ld h, HIGH(wWildSlotTiles)
	ld c, [hl]
	ld [hl], e
	inc h
	ld b, [hl]
	ld [hl], d
	ld a, l
	ld hl, wWildSlotQueueLength
	ld l, [hl]
	ld h, HIGH(wWildSlotQueue)
	assert LOW(wWildSlotQueue) == 0
	ld [hl], a
	ld hl, wWildSlotQueueLength
	inc [hl]

	ld h, a
	ld a, BANK(wWildTileSlots)
	ldh [rWBK], a
	ld a, h
	push af
	ld hl, wWildTileSlots
	add hl, bc
	cp [hl]
	jr nz, .no_old_tile
	ld [hl], 0
.no_old_tile
	ld hl, wWildTileSlots
	add hl, de
	pop af
	ld [hl], a
	ret

WildUpdateSkin::
; The block at de has changed to one that's in the list, such as a picked berry tree.
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildSkinIndexes)
	ldh [rWBK], a
	ld a, [de]
	ld h, HIGH(wWildSkinIndexes)
	ld l, a
	ld b, [hl]
	pop af
	ldh [rWBK], a
	ld hl, wWildBlockSkins - wOverworldMapBlocks
	add hl, de
	ld [hl], b
	ret

INCLUDE "engine/tilesets/wilds_builds.asm"

WildAnimatedTiles:
; tile, slot
	db WILDS_FLOWER_TILE, $03
	db WILDS_WATER_TILE, $14
for n, NUM_WILDS_SHORE_TILES
	db WILDS_SHORE_TILES + n, WILDS_BANK_1_SLOTS + WILDS_SHORE_TILE + n
endr
	db 0 ; end

WildSkins:
; 16 tiles: the low byte of the tile, then its attribute with the other two bits of the tile
; in WILDS_TILE_HIGH_MASK
	table_width WILDS_SKIN_SIZE
TilesetWildsMeta::
INCBIN "data/tilesets/wilds_metatiles.bin"
	assert_table_length NUM_WILDS_SKINS_USED
	assert NUM_WILDS_SKINS_USED <= NUM_WILDS_SKINS

WildBlockedTiles:
; a bit for each tile: whether nothing can stand on it
INCBIN "data/tilesets/wilds_blocked.bin"


SECTION "Wilds Tiles", ROMX, ALIGN[4]

WildsTiles:
TilesetWildsGFX::
INCBIN "gfx/tilesets/wilds.2bpp"

WildCopyQueuedTiles:
; Copy the tiles of the slots in wWildSlotQueue to VRAM. If the LCD is on, this copies a tile
; in each horizontal blank.
	ld a, [wWildSlotQueueLength]
	and a
	ret z
	ld c, a
	ldh a, [rVBK]
	push af
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildSlotQueue)
	ldh [rWBK], a
	ld de, wWildSlotQueue
.loop
	push bc
	push de
	ld a, [de]
	ld e, a
	ld d, HIGH(wWildSlotTiles)
	assert LOW(wWildSlotTiles) == 0
	ld a, [de]
	ld l, a
	inc d
	ld a, [de]
	ld h, a
	or l
	jp z, .next ; nothing there
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld bc, WildsTiles
	add hl, bc

; Find the slot's place in VRAM.
	ld a, e
	cp WILDS_BANK_1_SLOTS
	jr c, .bank_0
	sub WILDS_BANK_1_SLOTS
	cp WILDS_EXTRA_SLOTS - WILDS_BANK_1_SLOTS
	jr c, .got_tile
	add WILDS_EXTRA_TILES - (WILDS_EXTRA_SLOTS - WILDS_BANK_1_SLOTS)
.got_tile
	ld e, a
	ld a, 1
	jr .got_bank
.bank_0
	xor a
.got_bank
	ldh [rVBK], a
	ld a, e
	swap a
	ld b, a
	and $f0
	ldh [rVDMA_DEST_LOW], a
	ld a, b
	and $f
	bit 7, e
	jr nz, .tiles_1
	add HIGH(vTiles2 - vTiles0)
.tiles_1
	ldh [rVDMA_DEST_HIGH], a

	ldh a, [rLCDC]
	bit B_LCDC_ENABLE, a
	jr nz, .lcd_on
	ld a, h
	ldh [rVDMA_SRC_HIGH], a
	ld a, l
	ldh [rVDMA_SRC_LOW], a
	xor a ; right now
	ldh [rVDMA_LEN], a
	jr .next

.lcd_on
; An interrupt could change the ROM bank before the copy starts, so it's from WRAM0.
	ld de, wWildTileBuffer
rept TILE_SIZE
	ld a, [hli]
	ld [de], a
	inc e
endr
	ld a, HIGH(wWildTileBuffer)
	ldh [rVDMA_SRC_HIGH], a
	ld a, LOW(wWildTileBuffer)
	ldh [rVDMA_SRC_LOW], a
	ld a, VDMA_LEN_MODE_HBLANK
	ldh [rVDMA_LEN], a
.wait
	ldh a, [rVDMA_LEN]
	inc a
	jr nz, .wait

.next
	pop de
	pop bc
	inc e
	dec c
	jp nz, .loop
	pop af
	ldh [rWBK], a
	pop af
	ldh [rVBK], a
	ret
