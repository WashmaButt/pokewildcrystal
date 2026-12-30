; What blocks look like together. This is included twice: for the area where the player is, and for the next
; one, whose blocks are in wWildLoadBlocks and their hashes in wWildLoadHashes (see
; engine/overworld/wildnextload.asm). The latter needs their WRAM bank, and Next is a part of all names.

INCLUDE "data/tilesets/wilds_colors.asm"

{WILDS_PREFIX}CheckColors::
; Set WILDS_COLORS. If there's a volcano, PAL_BG_RED has the colors of lava, and PAL_BG_GRAY has
; those of its rock, unless something else in the area needs the usual ones. If there's a swamp, two colors
; of PAL_BG_TEXT that text boxes don't use are those of its water and plants (see WildLoadSwampColors).
	ld hl, WILDS_BLOCKS
	ld d, HIGH({WILDS_PREFIX}BlockColors)
	assert LOW({WILDS_PREFIX}BlockColors) == 0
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
	call .CheckGradients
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
	ld hl, WILDS_COLORS
	ld a, [hl]
	and 1 << WILD_SWAMP_TEXT_F
	or b
	ld [hl], a
	ret

.CheckGradients:
; The grounds in gradients count, too.
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildNumMixPairs)
	ldh [rWBK], a
	ld a, [wWildNumMixPairs]
	and a
	jr z, .no_gradients
	ld c, a
	ld hl, wWildMixPairs
.pair_loop
	ld a, [hl]
	swap a
	call .CheckGround
	ld a, [hli]
	call .CheckGround
	dec c
	jr nz, .pair_loop
.no_gradients
	pop af
	ldh [rWBK], a
	ret

.CheckGround:
	and %1111
	cp BIOME_VOLCANO
	jr z, .volcano_ground
	cp BIOME_SNOWFIELD
	jr z, .gray_ground
	cp BIOME_GRAVEYARD
	ret nz
.gray_ground
	set WILD_COLORS_GRAY_F, b
	ret
.volcano_ground
	set WILD_COLORS_VOLCANO_F, b
	ret

{WILDS_PREFIX}PlaceSwampTrees::
; Cypresses are taller than a block, and the large trees of swamps are three cells wide, too. Where there's
; only water or a small plant in their way, their hash is $80 for cypresses or $c0 for a large tree, and the hashes of the water say which part
; of the tree goes there: $80 + $10 for the top of cypresses, and then the top, the left side and the corner of a
; large tree. Elsewhere, something smaller grows (see WildChooseSkins).
; This depends only on the closest blocks, so that it's the same in each area that shows them.
	ld a, [WILDS_COLORS] ; from {WILDS_PREFIX}CheckColors
	bit WILD_SWAMP_PLANTS_F, a
	jr z, .keep_hashes
	ld hl, WILDS_BLOCKS + WILDS_BUFFER_SIZE + 1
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
.keep_hashes
IF !WILDS_IS_NEXT
; WildChooseSkins replaces the hashes. Keep them for another try.
	ld hl, WILDS_HASHES
	ld de, wWildNextHashes
	call WildCopyHashes
ENDC
	jp {WILDS_PREFIX}PlaceForestLight

.trees
; They can become a large one, too.
	push hl
	ld bc, WILDS_HASHES - WILDS_BLOCKS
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
	ld bc, WILDS_HASHES - WILDS_BLOCKS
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
	ld de, WILDS_HASHES - WILDS_BLOCKS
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
; Not if there's mud, or a gradient.
	ld a, [de]
	cp WILDS_FIRST_MIX
	ret

.Take:
; The block with its hash at de gets part a of a tree. Preserves hl.
	push hl
	ld h, d
	ld l, e
	ld [hl], a
	ld bc, WILDS_BLOCKS - WILDS_HASHES
	add hl, bc
	ld [hl], WILDS_SWAMP_GROUND
	pop hl
	ret

IF !WILDS_IS_NEXT
WildRestoreHashes::
	ld hl, wWildNextHashes
	ld de, wWildBlockSkins
	call WildCopyHashes
	; fallthrough
ENDC

{WILDS_PREFIX}PlaceForestLight:
; In deep forests, light falls between the trees. Set the hashes of the ground to WILDS_LIGHT_HASH plus the
; mask of the corners that have it, and give the trees with such corners a hash for them, too.
; A corner has light if all four blocks are ground or full of trees, and the ground's hash in wWildNextHashes
; says so. Ground that wasn't there from the start, because the player has cut a tree, doesn't know.
; Corners at the edge of a forest always have light (see also {WILDS_PREFIX}ClearForestEdge). The outermost blocks are
; never on the screen.
	ldh a, [rWBK]
	push af
IF !WILDS_IS_NEXT
	ld a, BANK(wWildNextHashes)
	ldh [rWBK], a
ENDC

	ld hl, WILDS_BLOCKS
	ld b, FALSE ; any blocks of deep forests?
.clear_loop
	ld a, [hl]
	cp WILDS_DEEP_FOREST_GROUND
	jr z, .clear_ground
	cp WILDS_DEEP_FOREST_TREES
	jr z, .clear_tree
	cp WILDS_DEEP_FOREST_LARGE_TREE
	jr z, .clear_tree
.cleared
	inc hl
	ld a, l
	cp LOW(WILDS_BLOCKS + WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE)
	jr nz, .clear_loop
	ld a, h
	cp HIGH(WILDS_BLOCKS + WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE)
	jr nz, .clear_loop
	inc b
	dec b
	jr nz, .has_forest
	pop af
	ldh [rWBK], a
	ret

.clear_tree
	push hl
	ld de, WILDS_HASHES - WILDS_BLOCKS
	add hl, de
	res WILDS_LIT_TREE_HASH_F, [hl]
	jr .clear_next
.clear_ground
	push hl
	ld de, WILDS_HASHES - WILDS_BLOCKS
	add hl, de
	ld a, [hl]
	sub WILDS_FIRST_MIX
	cp WILDS_MIX_HASHES_END - WILDS_FIRST_MIX
	jr c, .clear_next ; a gradient
	ld [hl], WILDS_LIGHT_HASH
.clear_next
	pop hl
	ld b, TRUE
	jr .cleared

.has_forest
; for each corner between four blocks
	ld hl, WILDS_BLOCKS
	ld b, WILDS_BUFFER_SIZE - 1
.row
	ld c, WILDS_BUFFER_SIZE - 1
.column
	push bc
	push hl
	call .CheckCorner
	pop hl
	call c, .LightCorner
	pop bc
	inc hl
	dec c
	jr nz, .column
	inc hl
	dec b
	jr nz, .row
	pop af
	ldh [rWBK], a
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
	ld bc, WILDS_HASHES - WILDS_BLOCKS
	add hl, bc
	cp WILDS_DEEP_FOREST_GROUND
	ld a, [hl]
	jr nz, .tree
	bit 7, a
	jr nz, .got_hash
	pop hl ; a gradient
	ret
.tree
; Trees need it to choose their look, too.
	bit WILDS_LIT_TREE_HASH_F, a
	call z, .GetTreeLook
.got_hash
	or e
	ld [hl], a
	pop hl
	ret

.GetTreeLook:
; Return the hash without the mask, for the block at hl in WILDS_HASHES with hash a. Preserves e and hl.
	push hl
	ld bc, WILDS_BLOCKS - WILDS_HASHES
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

.CheckCorner:
; Return carry if there's light at the corner between block hl and the ones to its right and below.
	ld b, 0
	ld c, %1000
	call .CheckBlock
	jr c, .dark
	inc hl
	ld c, %0100
	call .CheckBlock
	jr c, .dark
	ld de, WILDS_BUFFER_SIZE - 1
	add hl, de
	ld c, %0010
	call .CheckBlock
	jr c, .dark
	inc hl
	ld c, %0001
	call .CheckBlock
	jr c, .dark
	xor a
	bit WILDS_FOREST_CORNER_F, b
	jr nz, .light
	bit WILDS_SHADE_CORNER_F, b
	ret nz ; no carry
.light
	cp b ; carry if there's something in b
	ret

.dark
	and a
	ret

.CheckBlock:
; Set the bit in b for what block hl says about its corner c, if it says something. Return carry if there's
; no light in any case: these blocks don't touch a forest (see {WILDS_PREFIX}ClearForestEdge).
	ld a, [hl]
	cp WILDS_DEEP_FOREST_GROUND
	jr z, .ground
	cp WILDS_DEEP_FOREST_TREES
	ret z
	cp WILDS_DEEP_FOREST_LARGE_TREE
	ret z
	cp WILDS_DEEP_FOREST_GROUND + WILDS_DETAIL
	jr z, .never
	cp WILDS_DEEP_FOREST_GROUND + WILDS_SINGLE_TREE
	jr z, .never
	sub WILDS_GRASS_BLOCKS + BIOME_DEEP_FOREST * NUM_WILDS_GRASS_BLOCKS
	cp NUM_WILDS_GRASS_BLOCKS
	ret c
	add WILDS_GRASS_BLOCKS + BIOME_DEEP_FOREST * NUM_WILDS_GRASS_BLOCKS
	call {WILDS_PREFIX}IsForestBlock
	jr nc, .shade
	set WILDS_FOREST_CORNER_F, b
	and a
	ret

.never
	scf
	ret

.ground
	ld de, wWildNextHashes - WILDS_BLOCKS
	push hl
	add hl, de
IF WILDS_IS_NEXT
	ld a, BANK(wWildNextHashes)
	ldh [rWBK], a
	ld e, [hl]
	ld a, BANK(WILDS_BLOCKS)
	ldh [rWBK], a
	ld a, e
ELSE
	ld a, [hl]
ENDC
	pop hl
	cp WILDS_FIRST_MIX
	ccf
	ret nc
	bit 7, a
	jr z, .shade ; a gradient
	sub WILDS_LIGHT_HASH
	cp %1111 + 1
	ccf
	ret nc
	and c
	jr z, .shade
	set WILDS_LIGHT_CORNER_F, b
	ret

.shade
	set WILDS_SHADE_CORNER_F, b
	ret

{WILDS_PREFIX}IsForestBlock:
; Return carry if block a is one of a forest, but not of a deep one. Only changes a.
	cp WILDS_BLOCK_BERRY_TREE + 1
	jr z, .yes
	cp WILDS_BLOCK_BERRY_TREE + NUM_WILDS_BERRY_TREES + 1 ; picked
	jr z, .yes
	cp WILDS_LARGE_TREE_BLOCKS + 1
	jr z, .yes
	sub WILDS_FOREST_GROUND
	cp NUM_WILDS_BIOME_BLOCKS
	ret c
	sub WILDS_GRASS_BLOCKS + BIOME_FOREST * NUM_WILDS_GRASS_BLOCKS - WILDS_FOREST_GROUND
	cp NUM_WILDS_GRASS_BLOCKS
	ret
.yes
	scf
	ret

{WILDS_PREFIX}ClearForestEdge::
; Only the ground and the trees of deep forests can be partly in the shade, so nothing else may touch a
; forest: put ground there in WILDS_BLOCKS.
; This depends only on the biomes, so that it's the same in each area, whatever the player has cut.
	ld hl, WILDS_BLOCKS
	ld b, WILDS_BUFFER_SIZE
.row
	ld c, WILDS_BUFFER_SIZE
.column
	ld a, [hl]
	cp WILDS_DEEP_FOREST_GROUND + WILDS_DETAIL
	jr z, .check
	cp WILDS_DEEP_FOREST_GROUND + WILDS_SINGLE_TREE
	jr z, .check
	sub WILDS_GRASS_BLOCKS + BIOME_DEEP_FOREST * NUM_WILDS_GRASS_BLOCKS
	cp NUM_WILDS_GRASS_BLOCKS
	jr nc, .next
.check
	call .TouchesForest
	jr nc, .next
	ld [hl], WILDS_DEEP_FOREST_GROUND
	push hl
	ld de, WILDS_HASHES - WILDS_BLOCKS
	add hl, de
	ld [hl], WILDS_LIGHT_HASH ; nowhere else
IF WILDS_IS_NEXT
	ld de, wWildNextHashes - WILDS_HASHES
	add hl, de
	ld a, BANK(wWildNextHashes)
	ldh [rWBK], a
	ld [hl], WILDS_LIGHT_HASH
	ld a, BANK(WILDS_BLOCKS)
	ldh [rWBK], a
ENDC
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
	call {WILDS_PREFIX}IsForestBlock
	ret c
	ld a, c
	cp WILDS_BUFFER_SIZE
	jr z, .no_left
	dec hl
	ld a, [hli]
	call {WILDS_PREFIX}IsForestBlock
	ret c
.no_left
	ld a, c
	cp 1
	ret z ; no carry
	inc hl
	ld a, [hld]
	jp {WILDS_PREFIX}IsForestBlock
