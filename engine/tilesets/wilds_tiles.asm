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
; the world (see WildBlockVariants); the game treats them all the same. Blocks at the border of two
; biomes get skins that aren't in the ROM (see engine/tilesets/wilds_mixes.asm).
; wWildBlockSkins has an index into the loaded skins for every block of the area. They're
; in wWildSkinTiles and wWildSkinAttributes, with the tile IDs of their slots.

INCLUDE "data/tilesets/wilds_variants.asm"

LoadConnectedMapTileset::
; When the player goes from the sky to the pavilion of Mew or back, or from one biome of the
; underground to another, replace the tiles while the LCD is on. Only tiles that are the same in both
; are visible then.
	ld hl, wTilesetAddress
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ld a, [wTilesetBank]
	ld b, a
	push bc
	push de
	call LoadMapTileset
	pop de
	pop bc
	ld a, [wTilesetBank]
	cp b
	jr nz, .changed
	ld hl, wTilesetAddress
	ld a, [hli]
	cp e
	jr nz, .changed
	ld a, [hl]
	cp d
	ret z
.changed
	ld a, [wMapTileset]
	cp TILESET_WILDS_SKY
	jr z, .replace
	cp TILESET_WILDS_UG_ROCK
	jr nc, .replace
	cp TILESET_WILDS_PAVILION
	ret nz
.replace
	ld hl, wTilesetAddress
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wTilesetBank]
	ld e, a
	ldh a, [rWBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rWBK], a
	ld a, e
	ld de, wDecompressScratch
	call FarDecompress

	ldh a, [rVBK]
	push af
	ld a, BANK(vTiles2)
	ldh [rVBK], a
	ld hl, wDecompressScratch
	ld de, vTiles2
	ld c, $60
	call .Transfer
	ld a, BANK(vTiles5)
	ldh [rVBK], a
	ld hl, wDecompressScratch + $60 tiles
	ld de, vTiles5
	ld c, $80
	call .Transfer
	pop af
	ldh [rVBK], a
	pop af
	ldh [rWBK], a
	xor a
	ldh [hTileAnimFrame], a
	ret

.Transfer:
; Copy c tiles from hl to de, one in each line of a single frame.
	ld a, h
	ldh [rHDMA1], a
	ld a, l
	ldh [rHDMA2], a
	ld a, d
	and $1f
	ldh [rHDMA3], a
	ld a, e
	ldh [rHDMA4], a
	dec c
	set 7, c ; one tile for each HBlank
	di
.wait_frame
	ldh a, [rLY]
	and a
	jr nz, .wait_frame
	ld a, c
	ldh [rHDMA5], a
.wait_transfer
	ldh a, [rHDMA5]
	inc a
	jr nz, .wait_transfer
	ei
	ret

WildReloadTiles::
; Copy the tiles of all slots.
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildSlotQueue)
	ldh [rWBK], a
	ld hl, wWildSlotQueue
	ld a, 1
.loop
	ld [hli], a
	inc a
	jr nz, .loop
	dec a
	ld [wWildSlotQueueLength], a
	farcall WildCopyQueuedTiles
	pop af
	ldh [rWBK], a
	ret

LoadWildsMetatiles::
; Fill wSurroundingTiles, like LoadMetatiles.
	call WildsGetScreenSkins
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildSkinTiles)
	ldh [rWBK], a
	ld de, wSurroundingTiles
	ld b, SCREEN_META_HEIGHT
.row
	ld c, SCREEN_META_WIDTH
.column
	ld a, [hli]
	push hl
	push de
	swap a
	ld h, a
	and $f0
	ld l, a
	ld a, h
	and $f
	add HIGH(wWildSkinTiles)
	ld h, a
	assert LOW(wWildSkinTiles) == 0
rept METATILE_WIDTH - 1
rept METATILE_WIDTH
	ld a, [hli]
	ld [de], a
	inc de
endr
	ld a, e
	add SURROUNDING_WIDTH - METATILE_WIDTH
	ld e, a
	jr nc, .no_carry\@
	inc d
.no_carry\@
endr
rept METATILE_WIDTH
	ld a, [hli]
	ld [de], a
	inc de
endr
	pop de
	ld hl, METATILE_WIDTH
	add hl, de
	ld d, h
	ld e, l
	pop hl
	dec c
	jr nz, .column
	push bc
	ld bc, WILDS_BUFFER_SIZE - SCREEN_META_WIDTH
	add hl, bc
	push hl
	ld hl, SURROUNDING_WIDTH * (METATILE_WIDTH - 1)
	add hl, de
	ld d, h
	ld e, l
	pop hl
	pop bc
	dec b
	jr nz, .row
	pop af
	ldh [rWBK], a
	ret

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
	ld [wWildNumLateSlots], a
	farcall WildCheckColors
	farcall WildPlaceSwampTrees
	call .Load
	jr nc, .done
; There are too many tiles. Start over without the variants.
	farcall WildCopyQueuedTiles
	ld a, 1
	call .TryAgain
	jr nc, .done
; It's an area with a lot of biomes and pieces. Leave out more of what grows there, and some gradients.
	farcall WildCopyQueuedTiles
	ld a, 32
	call .LimitMixes
	ld a, 2
	call .TryAgain
	jr nc, .done
	farcall WildCopyQueuedTiles
	xor a
	call .LimitMixes
	ld a, 2
	call .TryAgain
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

.LimitMixes:
; The mixed blocks from this one up just get the ground of their biome.
	ld b, a
	ld a, BANK(wWildNumMixes)
	ldh [rWBK], a
	ld hl, wWildNumMixes
	ld a, [hl]
	cp b
	ret c
	ld [hl], b
	ret

.TryAgain:
	ld [wWildPlainSkins], a
	xor a
	ld [wWildSlotQueueLength], a
	farcall WildRestoreHashes
	call WildForgetSkins
.Load:
; Return carry if something doesn't fit.
	call WildChooseSkins
	ret c
	farcall WildChooseMixPalettes
	call WildKeepSlots
	ld a, [wWildPlainSkins]
	and a
	jr nz, .no_mixes_kept
	farcall WildKeepMixSlots
.no_mixes_kept
	call WildAssignSlots
	jr nc, .assigned
; Would they fit if the gradients on the screen didn't stay there?
	farcall WildStopKeepingScreen
	ret c
	call WildAssignSlots
	ret c
.assigned
	farcall WildDrawMixes
	and a
	ret

WildForgetSkins:
	ld a, BANK(wWildSkinIndexes)
	ldh [rWBK], a
	ld hl, wWildSkinIndexes
	ld bc, NUM_WILDS_SKINS
	xor a
	jp ByteFill

WildRemoveOldSkins:
; Make room for the next area: remove the loaded skins that this one doesn't use.
	ld c, NUM_WILDS_LOADED_SKINS - 1
.loop
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	ld b, HIGH(wWildSkinMarks)
	assert LOW(wWildSkinMarks) == 0
	ld a, [bc]
	and a
	jr nz, .next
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
	call WildReserveMixes
	ret c

	ld hl, wOverworldMapBlocks
	ld bc, wWildBlockSkins
.loop
	ld e, [hl]
	ld a, [bc]
	sub WILDS_FIRST_MIX
	cp WILDS_MIX_HASHES_END - WILDS_FIRST_MIX
	jp c, .maybe_mixed
.not_mixed
	ld a, e
	cp WILDS_BLOCK_LAVA_SHORE
	jp z, .lava_shore
	cp WILDS_SWAMP_GROUND
	jp z, .swamp
	cp WILDS_SWAMP_TREES
	jp z, .swamp_tree
	cp WILDS_SWAMP_LARGE_TREE
	jp z, .swamp_tree
	cp WILDS_BIOME_BLOCKS + BIOME_GRASSLAND * NUM_WILDS_BIOME_BLOCKS + WILDS_DETAIL
	jp z, .flowers
.got_look
	ld d, HIGH(WildBlockVariants)
	assert LOW(WildBlockVariants) == 0
	ld a, [de]
	and a
	jp nz, .variants
.plain
	ld a, [wWildPlainSkins]
	cp 2
	call z, WildGetSimilarBlock
	ld d, HIGH(wWildSkinIndexes)
.got_skin
	call WildUseSkin
	ret c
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

.maybe_mixed
; The generator has made it bare ground. Something else may have been put there since.
	ld a, e
	cp WILDS_BLOCK_BEACH
	jr z, .mixed
	sub WILDS_BIOME_BLOCKS
	cp WILDS_CLIFF_BLOCKS - WILDS_BIOME_BLOCKS
	jr nc, .not_mixed
	assert WILDS_BIOME_BLOCKS % NUM_WILDS_BIOME_BLOCKS == 0 && WILDS_GROUND == 0
	and NUM_WILDS_BIOME_BLOCKS - 1
	jr nz, .not_mixed
.mixed
	call WildHasBuilds
	jr nz, .left_out ; pieces have the palette of the ground
	ld a, BANK(wWildMixSkins)
	ldh [rWBK], a
	push hl
	ld hl, wWildNumMixes
	ld a, [bc]
	sub WILDS_FIRST_MIX
	cp [hl]
	pop hl
	jr nc, .left_out
	add LOW(wWildMixSkins)
	ld e, a
	ld d, HIGH(wWildMixSkins)
	assert HIGH(wWildMixSkins) == HIGH(wWildMixSkins + NUM_WILDS_MIXES - 1)
	ld a, [de]
	ld d, a
	ld a, BANK(wWildSkinIndexes)
	ldh [rWBK], a
	ld a, d
	jp .got_index

.left_out
	ld a, BANK(wWildSkinIndexes)
	ldh [rWBK], a
	ld a, e
	cp WILDS_SWAMP_GROUND
	jp nz, .got_look
; That would be water.
	ld de, wWildSkinIndexes + WILDS_MUD_SKIN
	jp .got_skin

.lava_shore
; The hash is the mask of its corners.
	ld a, [bc]
	add LOW(WILDS_LAVA_SHORE_SKINS) - 1
	ld e, a
	assert HIGH(WILDS_LAVA_SHORE_SKINS) == HIGH(WILDS_LAVA_SHORE_SKINS + 13) && HIGH(WILDS_LAVA_SHORE_SKINS) == 1
	ld d, HIGH(wWildSkinIndexes + $100)
	jr .got_skin

.swamp
; The hash has the mask of the corners with mud if its highest bit is set (see WildPlaceBlocks).
	ld a, [bc]
	bit 7, a
	jr z, .flowers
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
	jp nc, .got_look
	add LOW(WILDS_TREE_PART_SKINS) - 1
.got_tree
	ld e, a
	assert HIGH(WILDS_TREE_PART_SKINS) == 1 && HIGH(WILDS_CYPRESS_SKIN) == 1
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

.variants
; a = row of WildVariantSkins; the hash chooses the column
	ld d, a
	ld a, [wWildPlainSkins]
	and a
	jp nz, .plain
	ld a, d
	dec a
	add a
	add a
	add a
	assert NUM_WILDS_VARIANTS == 8
	ld d, a
	ld a, [bc]
	rra
	and NUM_WILDS_VARIANTS - 1
	add d
	push hl
	ld h, HIGH(WildVariantSkins)
	ld l, a
	assert LOW(WildVariantSkins) == 0
	ld a, [hl]
	pop hl
	and a
	jp z, .plain
	ld e, a
	ld d, HIGH(wWildSkinIndexes + $100)
	jp .got_skin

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
	call WildFindFreeSkin
	jr nc, .found
	pop bc
	pop hl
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
	pop bc
	pop hl
	and a
	ret

WildFindFreeSkin:
; Return an index for a new skin in c, or carry if there's no room. Preserves de.
	ld a, [wWildNextSkin]
	ld c, a
.find_loop
	ld a, c
	cp NUM_WILDS_LOADED_SKINS
	jr nc, .full
	call WildGetSkinIndex
	jr z, .next
; Mixed skins have no entry in wWildSkinIndexes.
	ld b, HIGH(wWildSkinMarks)
	ld a, [bc]
	and a
	jr z, .found
.next
	inc c
	jr .find_loop
.found
	ld a, c
	inc a
	ld [wWildNextSkin], a
	and a
	ret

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
	scf
	ret

WildReserveMixes:
; Find a place for the skin of each kind of mixed block, and put it in wWildMixSkins.
; Return carry if there are too many.
	ld a, BANK(wWildNumMixes)
	ldh [rWBK], a
	ld a, [wWildNumMixes]
	and a
	jr z, .done
	ld b, a
	ld de, wWildMixSkins
.loop
	push bc
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	call WildFindFreeSkin
	jr c, .full
; It isn't new, because WildAssignSlots doesn't have to draw it.
	ld h, HIGH(wWildSkinMarks)
	ld l, c
	ld [hl], 1 << WILD_SKIN_USED_F | 1 << WILD_SKIN_MIXED_F
	ld a, BANK(wWildSkinList)
	ldh [rWBK], a
	ld h, HIGH(wWildSkinList)
	xor a
	ld [hl], a
	inc h
	ld [hl], a
	ld a, BANK(wWildMixSkins)
	ldh [rWBK], a
	ld a, c
	ld [de], a
	inc e
	pop bc
	dec b
	jr nz, .loop
.done
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	and a
	ret

.full
	pop bc
	ret

WildHasBuilds:
; Return nz if there are any pieces on the block at hl in wOverworldMapBlocks. Preserves bc, de and hl.
	ld a, [wWildBuildFlags]
	bit WILD_BUILD_SHOWN_F, a
	ret z
	push hl
	push bc
	push de
	ld bc, -wOverworldMapBlocks
	add hl, bc
	ld de, wWildBuildGrid + 2 * WILD_BUILD_GRID_WIDTH + 2 ; see WildShowBuilds
	ld bc, -WILDS_BUFFER_SIZE
.row_loop
	add hl, bc
	jr nc, .got_row
	ld a, e
	add 2 * WILD_BUILD_GRID_WIDTH
	ld e, a
	jr nc, .row_loop
	inc d
	jr .row_loop
.got_row
	ld a, l
	add WILDS_BUFFER_SIZE
	ld l, a
	ld h, 0
	add hl, hl
	add hl, de
	ldh a, [rWBK]
	ld b, a
	ld a, BANK(wWildBuildGrid)
	ldh [rWBK], a
	ld a, [hli]
	or [hl]
	set 6, l
	assert WILD_BUILD_GRID_WIDTH == 1 << 6
	or [hl]
	dec l
	or [hl]
	ld c, a
	ld a, b
	ldh [rWBK], a
	ld a, c
	and a
	pop de
	pop bc
	pop hl
	ret

WildGetSkinAddress:
; Return the address of the skin at index c in hl. This leaves the list's WRAM bank on.
	ld a, BANK(wWildSkinList)
	ldh [rWBK], a
	ld b, HIGH(wWildSkinList)
	ld a, [bc]
	ld l, a
	inc b
	ld a, [bc]
	ld h, a
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	assert WILDS_SKIN_SIZE == 1 << 5
	ld de, WildSkins
	add hl, de
	ret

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

MACRO wild_slot_tile
; Return the tile ID of slot a in e and its attributes in d. b = second byte of the tile
	ld e, a
	ld a, b
	and ~(WILDS_TILE_HIGH_MASK)
	ld d, a
	ld a, e
	cp WILDS_BANK_1_SLOTS
	jr c, .got_tile\@
	set B_BG_BANK1, d
	sub WILDS_BANK_1_SLOTS
	cp WILDS_EXTRA_SLOTS - WILDS_BANK_1_SLOTS
	jr c, .got_tile\@
	add WILDS_EXTRA_TILES - (WILDS_EXTRA_SLOTS - WILDS_BANK_1_SLOTS)
.got_tile\@
	ld e, a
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
	bit WILD_SKIN_MIXED_F, a
	jr nz, .next_skin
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
	push bc
	wild_tile_slot
	ld a, [de]
	and a
	call z, WildAssignSlot
	jr c, .full
	wild_slot_tile
	pop bc
	ld a, d
	ld [bc], a
; Keep the tile IDs in WRAM0 for now.
	ld a, c
	and WILDS_SKIN_SIZE / 2 - 1
	add LOW(wWildTileBuffer)
	push hl
	ld l, a
	ld h, HIGH(wWildTileBuffer)
	ld [hl], e
	pop hl
	inc c
	ld a, c
	and WILDS_SKIN_SIZE / 2 - 1
	jr nz, .tile_loop

	ld a, BANK(wWildSkinTiles)
	ldh [rWBK], a
	ld a, c
	sub WILDS_SKIN_SIZE / 2
	ld e, a
	ld a, b
	sub HIGH(wWildSkinAttributes) - HIGH(wWildSkinTiles)
	ld d, a
	ld hl, wWildTileBuffer
	ld b, WILDS_SKIN_SIZE / 2
.copy_loop
	ld a, [hli]
	ld [de], a
	inc e
	dec b
	jr nz, .copy_loop

	pop bc
; WRAM bank 4 is on already.
	assert BANK(wWildSkinMarks) == BANK(wWildSkinTiles)
.next_skin
	dec c
	jr nz, .skin_loop
	and a
	ret

.full
	pop bc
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

WildAssignSlotFar::
	jp WildAssignSlot

WildSetMixedSlot::
; Put the mixed tile de in slot c (see engine/tilesets/wilds_mixes.asm).
	ld a, c
	; fallthrough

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
	bit WILDS_MIXED_TILE_F, b
	jr nz, .no_old_tile
	ld hl, wWildTileSlots
	add hl, bc
	cp [hl]
	jr nz, .no_old_tile
	ld [hl], 0
.no_old_tile
	bit WILDS_MIXED_TILE_F, d
	jr nz, .mixed_tile
	ld hl, wWildTileSlots
	add hl, de
	pop af
	ld [hl], a
	ret
.mixed_tile
	pop af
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
	call WildIsLateSlot
	jp c, .next
	call WildFindSlotTile
	jp z, .next ; nothing there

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
	bit 7, h
	jr nz, .in_buffer
	ld de, wWildTileBuffer
rept TILE_SIZE
	ld a, [hli]
	ld [de], a
	inc e
endr
.in_buffer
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

WildFindSlotTile:
; Point hl to the graphics of the tile in slot e. Return z if there is none. Preserves e, and turns on
; BANK(wWildSlotTiles).
	ld a, BANK(wWildSlotTiles)
	ldh [rWBK], a
	ld d, HIGH(wWildSlotTiles)
	assert LOW(wWildSlotTiles) == 0
	ld a, [de]
	ld l, a
	inc d
	ld a, [de]
	ld h, a
	or l
	ret z
	bit WILDS_MIXED_TILE_F, h
	jr nz, .mixed_tile
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld bc, WildsTiles
	add hl, bc
	or 1 ; nz
	ret

.mixed_tile
	ld a, l
	ld [wWildMixTile], a
	ld a, h
	ld [wWildMixTile + 1], a
	push de
	farcall WildDrawMixedTile
	pop de
	ld hl, wWildTileBuffer
	or 1 ; nz
	ret

WildGetSlotTile::
; Get the tile in slot b into wWildTileBuffer.
	ld e, b
	call WildFindSlotTile
	ret z
	ld a, h
	cp HIGH(wWildTileBuffer)
	ret z
	ld de, wWildTileBuffer
	ld bc, TILE_SIZE
	jp CopyBytes

WildIsLateSlot:
; Return carry if slot e can wait for WildShowChanges. Preserves de.
	ld a, [wWildNumLateSlots]
	and a
	ret z
	ld c, a
	ldh a, [hMapEntryMethod]
	cp MAPSETUP_CONNECTION
	jr nz, .no
	ld hl, wWildLateSlots
.loop
	ld a, [hli]
	cp e
	scf
	ret z
	dec c
	jr nz, .loop
.no
	and a
	ret
