; Palettes that have other colors in some areas of the generated world

INCLUDE "data/tilesets/wilds_colors.asm"

	assert LOW(@) == 0
WildForestKinds:
; What each block is for the light in deep forests: a WILDS_KIND_* bit
	table_width 1
for n, $100
	IF n == WILDS_DEEP_FOREST_GROUND || n == WILDS_DEEP_FOREST_TREES || n == WILDS_DEEP_FOREST_LARGE_TREE
		db 1 << WILDS_KIND_LIT_F
	ELIF n == WILDS_DEEP_FOREST_GROUND + WILDS_DETAIL || n == WILDS_DEEP_FOREST_GROUND + WILDS_SINGLE_TREE
		db 1 << WILDS_KIND_SHADY_F
	ELIF n >= WILDS_GRASS_BLOCKS + BIOME_DEEP_FOREST * NUM_WILDS_GRASS_BLOCKS && n < WILDS_GRASS_BLOCKS + BIOME_DEEP_FOREST * NUM_WILDS_GRASS_BLOCKS + NUM_WILDS_GRASS_BLOCKS
		db 1 << WILDS_KIND_SHADY_F
	ELIF n == WILDS_BLOCK_BERRY_TREE + 1 || n == WILDS_BLOCK_BERRY_TREE + NUM_WILDS_BERRY_TREES + 1 ; picked
		db 1 << WILDS_KIND_FOREST_F
	ELIF n == WILDS_LARGE_TREE_BLOCKS + 1
		db 1 << WILDS_KIND_FOREST_F
	ELIF n >= WILDS_FOREST_GROUND && n < WILDS_FOREST_GROUND + NUM_WILDS_BIOME_BLOCKS
		db 1 << WILDS_KIND_FOREST_F
	ELIF n >= WILDS_GRASS_BLOCKS + BIOME_FOREST * NUM_WILDS_GRASS_BLOCKS && n < WILDS_GRASS_BLOCKS + BIOME_FOREST * NUM_WILDS_GRASS_BLOCKS + NUM_WILDS_GRASS_BLOCKS
		db 1 << WILDS_KIND_FOREST_F
	ELSE
		db 1 << WILDS_KIND_OTHER_F
	ENDC
endr
	assert_table_length $100

WildGetForestKinds:
; Return the kinds of all blocks in wOverworldMapBlocks in a. Most areas have none of them.
	ld hl, wOverworldMapBlocks
	ld d, HIGH(WildForestKinds)
	lb bc, 0, WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE / 4
	assert WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE % 4 == 0 && WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE / 4 < $100
.loop
rept 4
	ld a, [hli]
	ld e, a
	ld a, [de]
	or b
	ld b, a
endr
	dec c
	jr nz, .loop
	ld a, b
	ret

WildCheckColors::
; Set wWildVolcanoColors. If there's a volcano, PAL_BG_RED has the colors of lava, and PAL_BG_GRAY has
; those of its rock, unless something else in the area needs the usual ones. If there's a swamp, two colors
; of PAL_BG_TEXT that text boxes don't use are those of its water and plants (see WildLoadSwampColors).
	ld hl, wOverworldMapBlocks
	ld d, HIGH(WildBlockColors)
	assert LOW(WildBlockColors) == 0
	ld b, 0
	ld c, WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE / 4
	assert WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE % 4 == 0 && WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE / 4 < $100
.loop
rept 4
	ld e, [hl]
	inc hl
	ld a, [de]
	or b
	ld b, a
endr
	dec c
	jr nz, .loop
	ld a, b
	ld b, 0
	bit WILD_COLORS_SWAMP_F, a
	jr z, .no_swamp
	set WILD_SWAMP_PLANTS_F, b
.no_swamp
	bit WILD_COLORS_VOLCANO_F, a
	jr z, .done
	bit WILD_COLORS_RED_F, a
	jr nz, .done
	set WILD_VOLCANO_LAVA_F, b
	bit WILD_COLORS_GRAY_F, a
	jr nz, .done
	set WILD_VOLCANO_GROUND_F, b
.done
	ld hl, wWildVolcanoColors
	ld a, [hl]
	and 1 << WILD_SWAMP_TEXT_F
	or b
	ld [hl], a
	ret

WildPlaceSwampTrees::
; Cypresses are taller than a block, and the large trees of swamps are three cells wide, too. Where there's
; only water or a small plant in their way, their hash is $80 for cypresses or $c0 for a large tree, and the hashes of the water say which part
; of the tree goes there: $80 + $10 for the top of cypresses, and then the top, the left side and the corner of a
; large tree. Elsewhere, something smaller grows (see WildChooseSkins).
; This depends only on the closest blocks, so that it's the same in each area that shows them.
	ld a, [wWildVolcanoColors]
	bit WILD_SWAMP_PLANTS_F, a
	jr z, .done ; no swamp
	ld hl, wOverworldMapBlocks + WILDS_BUFFER_SIZE + 1
	ld b, WILDS_BUFFER_SIZE - 1
.row
	ld c, WILDS_BUFFER_SIZE - 1
.column
	push bc
	ld a, [hl]
	cp WILDS_SWAMP_TREES
	jr z, .trees
	cp WILDS_SWAMP_LARGE_TREE
	jr z, .large_tree
.next
	pop bc
	inc hl
	dec c
	jr nz, .column
	inc hl
	dec b
	jr nz, .row
.done
; WildChooseSkins replaces the hashes. Keep them for another try, and for WildPlaceForestLight.
	call .KeepHashes
	call WildPlaceForestLight
	ret nc
; Keep those with the light, too.
.KeepHashes:
	ld hl, wWildBlockSkins
	ld de, wWildNextHashes
	jp WildCopyHashes

.trees
; They can become a large one, too.
	push hl
	ld bc, wWildBlockSkins - wOverworldMapBlocks
	add hl, bc
	bit 2, [hl]
	pop hl
	jr nz, .large_tree
.cypresses
	ld bc, -WILDS_BUFFER_SIZE
	call .CheckWater
	jr nc, .next
	ld a, $90
	call .Take
	ld a, $80
.got_tree
	push hl
	ld bc, wWildBlockSkins - wOverworldMapBlocks
	add hl, bc
	ld [hl], a
	pop hl
	jr .next

.large_tree
; The block below its left side can't have a tree, which might need the same place.
	push hl
	ld bc, WILDS_BUFFER_SIZE - 1
	add hl, bc
	ld a, [hl]
	pop hl
	cp WILDS_SWAMP_TREES
	jr z, .cypresses
	cp WILDS_SWAMP_LARGE_TREE
	jr z, .cypresses
	ld bc, -WILDS_BUFFER_SIZE - 1
	call .CheckWater
	jr nc, .cypresses
	ld bc, -1
	call .CheckWater
	jr nc, .cypresses
	ld bc, -WILDS_BUFFER_SIZE
	call .CheckWater
	jr nc, .cypresses
	ld a, $a0
	call .Take
	ld bc, -1
	call .CheckWater
	ld a, $b0
	call .Take
	ld bc, -WILDS_BUFFER_SIZE - 1
	call .CheckWater
	ld a, $c0
	call .Take
	ld a, $c0
	jr .got_tree

.CheckWater:
; Return carry if the block bc from hl is water, with nothing else or with something small, and its hash in
; de. Preserves hl.
	push hl
	add hl, bc
	ld a, [hl]
	ld de, wWildBlockSkins - wOverworldMapBlocks
	add hl, de
	ld d, h
	ld e, l
	pop hl
	cp WILDS_SWAMP_GROUND
	jr z, .water
	cp WILDS_SWAMP_GROUND + WILDS_SINGLE_TREE
	jr z, .water
	sub WILDS_GRASS_BLOCKS + BIOME_SWAMP * NUM_WILDS_GRASS_BLOCKS
	cp NUM_WILDS_GRASS_BLOCKS
	ret nc
.water
	ld a, [de]
	add a
	ccf
	ret

.Take:
; The block with its hash at de gets part a of a tree. Preserves hl.
	push hl
	ld h, d
	ld l, e
	ld [hl], a
	ld bc, wOverworldMapBlocks - wWildBlockSkins
	add hl, bc
	ld [hl], WILDS_SWAMP_GROUND
	pop hl
	ret

WildRestoreHashes::
; Bring back the hashes from before WildChooseSkins, for another try.
	ld hl, wWildNextHashes
	ld de, wWildBlockSkins
	jp WildCopyHashes

WildPlaceForestLight:
; In deep forests, light falls between the trees. Set the hashes of the ground to WILDS_LIGHT_HASH plus the
; mask of the corners that have it, and give the trees with such corners a hash for them, too.
; A corner has light if all four blocks are ground or full of trees, and the ground's hash in wWildNextHashes
; says so. Ground that wasn't there from the start, because the player has cut a tree, doesn't know.
; Corners at the edge of a forest always have light (see also WildClearForestEdge). The outermost blocks are
; never on the screen.
; Return carry if the hashes may have changed.
	call WildGetForestKinds
	and 1 << WILDS_KIND_LIT_F
	ret z ; no carry
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildNextHashes)
	ldh [rWBK], a

; Put what the blocks say about each corner in wWildNextBlocks, which has been copied already: 1 << WILDS_*_CORNER_F.
; This is at the place of the block below and to the right of the corner, so there are also some in the next row.
	assert BANK(wWildNextBlocks) == BANK(wWildNextHashes)
	assert wWildNextBlocks + WILDS_BUFFER_SIZE * (WILDS_BUFFER_SIZE + 1) + 1 <= wWildNextHashes
	ld hl, wWildNextBlocks
	ld bc, WILDS_BUFFER_SIZE * (WILDS_BUFFER_SIZE + 1) + 1
	xor a
	call ByteFill
	ld hl, wOverworldMapBlocks
	ld bc, WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE
	ld d, HIGH(WildForestKinds)
.clear_loop
	ld e, [hl]
	ld a, [de]
	and 1 << WILDS_KIND_LIT_F | 1 << WILDS_KIND_FOREST_F
	call nz, .MarkBlock
	inc hl
	dec bc
	ld a, b
	or c
	jr nz, .clear_loop

; for each corner between four blocks
	ld hl, wWildNextBlocks + WILDS_BUFFER_SIZE + 1
	ld b, WILDS_BUFFER_SIZE - 1
.row
	ld c, WILDS_BUFFER_SIZE - 1
.column
	ld a, [hli]
	and 1 << WILDS_LIGHT_CORNER_F | 1 << WILDS_FOREST_CORNER_F
	call nz, .Corner
	dec c
	jr nz, .column
	inc hl
	dec b
	jr nz, .row
	pop af
	ldh [rWBK], a
	scf
	ret

.MarkBlock:
; Mark the corners of block e at hl. If it's of a deep forest, remove the light from its hash. a = its kind.
; Preserves bc, d and hl.
	push hl
	push bc
	rra
	assert WILDS_KIND_FOREST_F == 0
	ld c, 1 << WILDS_FOREST_CORNER_F
	jr c, .mark
	ld a, e
	cp WILDS_DEEP_FOREST_GROUND
	ld bc, wWildBlockSkins - wOverworldMapBlocks
	jr z, .mark_ground
	push hl
	add hl, bc
	res WILDS_LIT_TREE_HASH_F, [hl]
	pop hl
.mark_deep
	ld c, 1 << WILDS_DEEP_CORNER_F
.mark
	ld a, c
	ld bc, wWildNextBlocks - wOverworldMapBlocks
	add hl, bc
	ld b, a
	or [hl]
	ld [hli], a
	ld a, b
	or [hl]
	ld [hl], a
	ld a, b
	ld bc, WILDS_BUFFER_SIZE - 1
	add hl, bc
	ld b, a
	or [hl]
	ld [hli], a
	ld a, b
	or [hl]
	ld [hl], a
	pop bc
	pop hl
	ret

.mark_ground
	push hl
	add hl, bc
	ld [hl], WILDS_LIGHT_HASH
	ld bc, wWildNextHashes - wWildBlockSkins
	add hl, bc
	ld a, [hl]
	pop hl
	sub WILDS_LIGHT_HASH
	ld c, 1 << WILDS_DEEP_CORNER_F | 1 << WILDS_SHADE_CORNER_F
	jr z, .mark
	cp %1111 + 1
	jr nc, .mark_deep
	ld e, a ; mask of its corners
	ld bc, wWildNextBlocks - wOverworldMapBlocks
	add hl, bc
	call .MarkCorner
	inc hl
	call .MarkCorner
	ld bc, WILDS_BUFFER_SIZE - 1
	add hl, bc
	call .MarkCorner
	inc hl
	call .MarkCorner
	pop bc
	pop hl
	ret

.MarkCorner:
	srl e
	ld a, 1 << WILDS_DEEP_CORNER_F | 1 << WILDS_SHADE_CORNER_F
	jr nc, .got_mark
	ld a, 1 << WILDS_DEEP_CORNER_F | 1 << WILDS_LIGHT_CORNER_F
.got_mark
	or [hl]
	ld [hl], a
	ret

.Corner:
; Light the corner whose mark is at hl - 1, if nothing keeps the light away. Preserves bc, d and hl.
	dec hl
	ld a, [hli]
	bit WILDS_DEEP_CORNER_F, a
	ret z
	push bc
	push hl
	ld c, a
	ld de, wOverworldMapBlocks - wWildNextBlocks - WILDS_BUFFER_SIZE - 2
	add hl, de
	push hl
; b = kinds of the four blocks
	ld d, HIGH(WildForestKinds)
	ld e, [hl]
	inc hl
	ld a, [de]
	ld b, a
	ld e, [hl]
	ld a, [de]
	or b
	ld b, a
	ld de, WILDS_BUFFER_SIZE - 1
	add hl, de
	ld d, HIGH(WildForestKinds)
	ld e, [hl]
	inc hl
	ld a, [de]
	or b
	ld b, a
	ld e, [hl]
	ld a, [de]
	or b
	pop hl
	bit WILDS_KIND_SHADY_F, a
	jr nz, .dark ; these don't touch a forest (see WildClearForestEdge)
	bit WILDS_FOREST_CORNER_F, c
	jr nz, .light
	bit WILDS_SHADE_CORNER_F, c
	jr nz, .dark
	bit WILDS_KIND_OTHER_F, a
	call z, .LightCorner
.dark
	pop hl
	pop bc
	ret
.light
	call .LightCorner
	pop hl
	pop bc
	ret

.LightCorner:
; Set this corner's bit in the hashes of block hl and the ones to its right and below. Preserves hl.
	push hl
	ld e, %1000
	call .LightBlock
	inc hl
	ld e, %0100
	call .LightBlock
	ld bc, WILDS_BUFFER_SIZE - 1
	add hl, bc
	ld e, %0010
	call .LightBlock
	inc hl
	ld e, %0001
	call .LightBlock
	pop hl
	ret

.LightBlock:
; Set bit e in the hash of block hl, unless it's one of a forest. Preserves hl.
	ld a, [hl]
	cp WILDS_DEEP_FOREST_GROUND
	jr z, .has_light
	cp WILDS_DEEP_FOREST_TREES
	jr z, .has_light
	cp WILDS_DEEP_FOREST_LARGE_TREE
	ret nz
.has_light
	push hl
	ld bc, wWildBlockSkins - wOverworldMapBlocks
	add hl, bc
	cp WILDS_DEEP_FOREST_GROUND
	ld a, [hl]
	jr z, .got_hash
; Trees need it to choose their look, too.
	bit WILDS_LIT_TREE_HASH_F, a
	call z, .GetTreeLook
.got_hash
	or e
	ld [hl], a
	pop hl
	ret

.GetTreeLook:
; Return the hash without the mask, for the block at hl in wWildBlockSkins with hash a. Preserves e and hl.
	push hl
	ld bc, wOverworldMapBlocks - wWildBlockSkins
	add hl, bc
	ld b, a
	ld a, [hl]
	cp WILDS_DEEP_FOREST_LARGE_TREE
	ld a, 1 << WILDS_LIT_TREE_HASH_F | WILDS_LIT_LARGE_TREE << 4
	jr z, .got_look
	ld a, b
	rra
	and NUM_WILDS_VARIANTS - 1
	ld c, a
	ld b, 0
	ld hl, .TreeLooks
	add hl, bc
	ld a, [hl]
.got_look
	pop hl
	ret

.TreeLooks:
; in the order of the blocks' row in WildVariantSkins
	table_width 1
	db 1 << WILDS_LIT_TREE_HASH_F | WILDS_LIT_TREES << 4
	db 1 << WILDS_LIT_TREE_HASH_F | WILDS_LIT_BUSHES << 4
	db 1 << WILDS_LIT_TREE_HASH_F | WILDS_LIT_TREE_BUSHES << 4
	db 1 << WILDS_LIT_TREE_HASH_F | WILDS_LIT_TREES << 4
	db 1 << WILDS_LIT_TREE_HASH_F | WILDS_LIT_BUSHES << 4
	db 1 << WILDS_LIT_TREE_HASH_F | WILDS_LIT_TREES << 4
	db 1 << WILDS_LIT_TREE_HASH_F | WILDS_LIT_TREE_BUSHES << 4
	db 1 << WILDS_LIT_TREE_HASH_F | WILDS_LIT_TREES << 4
	assert_table_length NUM_WILDS_VARIANTS

WildIsForestBlock:
; Return carry if block a is one of a forest, but not of a deep one. Only changes a.
	push hl
	ld h, HIGH(WildForestKinds)
	ld l, a
	ld a, [hl]
	pop hl
	assert WILDS_KIND_FOREST_F == 0
	rra
	ret

WildClearForestEdge::
; Only the ground and the trees of deep forests can be partly in the shade, so nothing else may touch a
; forest: put ground there in wOverworldMapBlocks.
; This depends only on the biomes, so that it's the same in each area, whatever the player has cut.
	call WildGetForestKinds
	and 1 << WILDS_KIND_SHADY_F | 1 << WILDS_KIND_FOREST_F
	cp 1 << WILDS_KIND_SHADY_F | 1 << WILDS_KIND_FOREST_F
	ret nz
	ld hl, wOverworldMapBlocks
	ld b, WILDS_BUFFER_SIZE
.row
	ld c, WILDS_BUFFER_SIZE
.column
	ld d, HIGH(WildForestKinds)
	ld e, [hl]
	ld a, [de]
	bit WILDS_KIND_SHADY_F, a
	jr z, .next
	call .TouchesForest
	jr nc, .next
	ld [hl], WILDS_DEEP_FOREST_GROUND
	push hl
	ld de, wWildBlockSkins - wOverworldMapBlocks
	add hl, de
	ld [hl], WILDS_LIGHT_HASH ; nowhere else
	pop hl
.next
	inc hl
	dec c
	jr nz, .column
	dec b
	jr nz, .row
	ret

.TouchesForest:
; Return carry if one of the blocks around hl is one of a forest. Preserves bc and hl.
; Outside of the buffer, it doesn't matter: corners that are on the screen aren't next to these.
	call .CheckColumns
	ret c
	ld a, b
	cp WILDS_BUFFER_SIZE
	ld de, -WILDS_BUFFER_SIZE
	call nz, .CheckRow
	ret c
	ld a, b
	cp 1
	ret z ; no carry
	ld de, WILDS_BUFFER_SIZE
.CheckRow:
	push hl
	add hl, de
	call .CheckColumns
	pop hl
	ret

.CheckColumns:
; the same for block hl and the ones to its left and right
	ld a, [hl]
	call WildIsForestBlock
	ret c
	ld a, c
	cp WILDS_BUFFER_SIZE
	jr z, .no_left
	dec hl
	ld a, [hli]
	call WildIsForestBlock
	ret c
.no_left
	ld a, c
	cp 1
	ret z ; no carry
	inc hl
	ld a, [hld]
	jr WildIsForestBlock

WildCopyHashes:
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildNextHashes)
	ldh [rWBK], a
	call WildCopyBlocks
	pop af
	ldh [rWBK], a
	ret

WildGetShoreCollision::
; Return the collision of the tile at d, e, which is at a shore of lava, or on the ground of a swamp, in c.
	call GetBlockLocation
	ld a, [hl]
	ld bc, wWildBlockSkins - wOverworldMapBlocks
	add hl, bc
	ld c, [hl]
	cp WILDS_BLOCK_LAVA_SHORE
	jr nz, .swamp
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildSkinList)
	ldh [rWBK], a
	ld b, HIGH(wWildSkinList)
	assert LOW(wWildSkinList) == 0
	ld a, [bc]
	sub LOW(WILDS_LAVA_SHORE_SKINS) - 1
	ld c, a ; mask of the corners in lava
	pop af
	ldh [rWBK], a
	call .CheckCorner
	ld c, COLL_WALL
	ret nz
	ld c, COLL_FLOOR
	ret

.swamp
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildSkinList)
	ldh [rWBK], a
	ld b, HIGH(wWildSkinList)
	assert LOW(wWildSkinList) == 0
	ld a, [bc]
	ld b, a ; low byte of the skin
	pop af
	ldh [rWBK], a
; Parts of trees are solid.
	ld a, b
	sub LOW(WILDS_TREE_PART_SKINS)
	cp 4
	jr nc, .no_tree
	add LOW(.TreeCorners)
	ld l, a
	adc HIGH(.TreeCorners)
	sub l
	ld h, a
	ld c, [hl]
	call .CheckCorner
	ld c, COLL_WALL
	ret nz
.no_tree
	ld a, b
	sub LOW(WILDS_MUD_SHORE_SKINS) - 1
	cp %1111
	jr c, .got_mud
	xor a
.got_mud
	ld c, a ; mask of the corners with mud
	call .CheckCorner
	ld c, COLL_FLOOR
	ret nz
	ld a, b
	cp LOW(WILDS_MUD_SKIN)
	ret z
; Paths and floors go over the water. Then the block has a copy of the skin, with other tiles there.
	ld a, [wWildBuildFlags]
	bit WILD_BUILD_SHOWN_F, a
	ld c, COLL_SHALLOW_WATER
	ret z
	call GetBlockLocation
	ld bc, wWildBlockSkins - wOverworldMapBlocks
	add hl, bc
	ld c, [hl]
; b = place of the cell's first tile
	ld a, e
	and 1
	add a
	add a
	ld b, a
	ld a, d
	and 1
	or b
	add a
	ld b, a
	ldh a, [rWBK]
	push af
	push de
	ld a, BANK(wWildSkinList)
	ldh [rWBK], a
	ld h, HIGH(wWildSkinList)
	assert LOW(wWildSkinList) == 0
	ld l, c
	ld e, [hl]
	inc h
	ld a, [hl]
	add HIGH(wWildSkinIndexes)
	assert LOW(wWildSkinIndexes) == 0
	ld d, a
	ld a, BANK(wWildSkinTiles)
	ldh [rWBK], a
	assert BANK(wWildSkinTiles) == BANK(wWildSkinIndexes)
	ld a, [de]
	call .GetTile
	ld d, a
	ld a, c
	call .GetTile
	cp d
	pop de
	ld c, COLL_SHALLOW_WATER
	jr z, .got_collision
	ld c, COLL_FLOOR
.got_collision
	pop af
	ldh [rWBK], a
	ret

.GetTile:
; Return tile b of the loaded skin at index a in a.
	ld l, a
	ld h, 0
rept 4
	add hl, hl
endr
	ld a, h
	add HIGH(wWildSkinTiles)
	ld h, a
	assert LOW(wWildSkinTiles) == 0
	ld a, l
	add b
	ld l, a
	ld a, [hl]
	ret

.TreeCorners:
	db %1100, %1100, %1010, %1000

.CheckCorner:
; Return nz if the corner of tile d, e is in mask c.
	bit 0, e
	jr z, .upper
	srl c
	srl c
.upper
	bit 0, d
	jr z, .left
	srl c
.left
	bit 0, c
	ret

WildStartSwampText::
; There will be a text box, or a menu. The plants of swamps need another palette then.
	ld a, [wMapTileset]
	cp TILESET_WILDS
	ret nz
	ld hl, wWildVolcanoColors
	bit WILD_SWAMP_PLANTS_F, [hl]
	ret z
	set WILD_SWAMP_TEXT_F, [hl]
	ret

WildMoveSwampPalette::
; wAttrmap has just been loaded. If there will be text, give the plants of swamps a palette that nothing else
; on the screen has.
	ld a, [wWildVolcanoColors]
	bit WILD_SWAMP_TEXT_F, a
	ret z
	ld de, .Palettes
.palette_loop
	ld a, [de]
	inc de
	ld [wWildSwampPalette], a
	and a
	ret z
	ld b, a
	call .IsUsed
	jr z, .palette_loop
	hlcoord 0, 0, wAttrmap
	ld de, SCREEN_AREA
.loop
	ld a, [hl]
	and BG_PALETTE
	cp PAL_BG_TEXT
	jr nz, .next
	xor [hl]
	or b
	ld [hl], a
.next
	inc hl
	dec de
	ld a, d
	or e
	jr nz, .loop
	call WildLoadSwampPalette
	ldh a, [rWBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rWBK], a
	call .GetPalette
	ld de, wBGPals2 - wBGPals1
	push hl
	add hl, de
	ld d, h
	ld e, l
	pop hl
	ld bc, 1 palettes
	call CopyBytes
	pop af
	ldh [rWBK], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.GetPalette:
; Point hl to palette b.
	ld a, b
	add a
	add a
	add a
	assert 1 palettes == 8
	ld e, a
	ld d, 0
	ld hl, wBGPals1
	add hl, de
	ret

.IsUsed:
; Return z if there's a tile with palette b. Preserves b and de.
	push de
	hlcoord 0, 0, wAttrmap
	ld de, SCREEN_AREA
.used_loop
	ld a, [hli]
	and BG_PALETTE
	cp b
	jr z, .used
	dec de
	ld a, d
	or e
	jr nz, .used_loop
	inc a
.used
	pop de
	ret

.Palettes:
	db PAL_BG_RED, PAL_BG_ROOF, PAL_BG_WATER, PAL_BG_YELLOW, 0

WildLoadSwampPalette::
; The other palettes in wBGPals1 have just been loaded. Make that for the plants of swamps. Preserves b.
	push bc
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildVolcanoColors)
	ldh [rWBK], a
	ld a, [wWildSwampPalette]
	ld b, a
	ld a, [wWildVolcanoColors]
	ld c, a
	ld a, BANK(wBGPals1)
	ldh [rWBK], a
	bit WILD_SWAMP_PLANTS_F, c
	jr z, .done
	bit WILD_SWAMP_TEXT_F, c
	jr nz, .text
	ld b, PAL_BG_TEXT
.got_palette
	call WildMoveSwampPalette.GetPalette
	ld d, h
	ld e, l
	ld hl, wBGPals1
	call WildGetSwampPalette
.done
	pop af
	ldh [rWBK], a
	pop bc
	ret

.text
	ld a, b
	and a
	jr nz, .got_palette
; There was none left, so they share it with the text, which only needs its first and last color.
	ld hl, wBGPals1
	ld de, wBGPals1 palette PAL_BG_TEXT color 1
	call WildGetSwampColors
	jr .done

WildIsSwampWater::
; Return carry if the tile with collision c at d, e is in the shallow water of a swamp. Preserves de.
	ld a, c
	cp COLL_SHALLOW_WATER
	jr nz, .no
	ld a, [wMapTileset]
	cp TILESET_WILDS
	jr nz, .no
	call GetBlockLocation
	ld a, [hl]
	sub WILDS_SWAMP_GROUND
	cp NUM_WILDS_BIOME_BLOCKS
	ret c
	sub WILDS_GRASS_BLOCKS + BIOME_SWAMP * NUM_WILDS_GRASS_BLOCKS - WILDS_SWAMP_GROUND
	cp NUM_WILDS_GRASS_BLOCKS
	ret
.no
	and a
	ret
