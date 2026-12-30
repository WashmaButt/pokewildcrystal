; Palettes that have other colors in some areas of the generated world

INCLUDE "data/tilesets/wilds_colors.asm"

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
; WildChooseSkins replaces the hashes. Keep them for another try.
	ld hl, wWildBlockSkins
	ld de, wWildNextHashes
	call WildCopyHashes
	jp WildPlaceForestLight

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
	ld hl, wWildNextHashes
	ld de, wWildBlockSkins
	call WildCopyHashes
	; fallthrough

WildPlaceForestLight:
; In deep forests, light falls between the trees. Set the hashes of the ground to WILDS_LIGHT_HASH plus the
; mask of the corners that have it: those where all four blocks are ground or full of trees, and the
; ground's hash in wWildNextHashes says so. Ground that wasn't there from the start, because the player has
; cut a tree, doesn't know. The outermost blocks are never on the screen.
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildNextHashes)
	ldh [rWBK], a
	ld hl, wOverworldMapBlocks
	ld b, WILDS_BUFFER_SIZE
.row
	ld c, WILDS_BUFFER_SIZE
.column
	ld a, [hl]
	cp WILDS_DEEP_FOREST_GROUND
	call z, .LightBlock
	inc hl
	dec c
	jr nz, .column
	dec b
	jr nz, .row
	pop af
	ldh [rWBK], a
	ret

.LightBlock:
	push bc
	push hl
	ld d, 0
	ld a, b
	call .CheckEdge
	jr z, .got_mask
	ld a, c
	call .CheckEdge
	jr z, .got_mask
	call .GetMask
	jr c, .known
	ld a, %1111
.known
	ld e, a
	and a
	jr z, .got_mask
FOR n, 4
	srl e
	jr nc, .got_corner{d:n}
	push hl
IF n < 3
	ld bc, (n / 2 - 1) * WILDS_BUFFER_SIZE + n % 2 - 1
	add hl, bc
ENDC
	call .CheckCorner
	pop hl
.got_corner{d:n}
	rr d
ENDR
	swap d
.got_mask
	ld bc, wWildBlockSkins - wOverworldMapBlocks
	add hl, bc
	ld a, d
	or WILDS_LIGHT_HASH
	ld [hl], a
	pop hl
	pop bc
	ret

.CheckEdge:
; Return z if a is 1 or WILDS_BUFFER_SIZE.
	cp 1
	ret z
	cp WILDS_BUFFER_SIZE
	ret

.CheckCorner:
; Return carry if there's light at the corner between block hl and the ones to its right and below.
; Preserves de.
	ld b, FALSE
	ld c, %1000
	call .CheckBlock
	ret nc
	inc hl
	ld c, %0100
	call .CheckBlock
	ret nc
	push de
	ld de, WILDS_BUFFER_SIZE - 1
	add hl, de
	pop de
	ld c, %0010
	call .CheckBlock
	ret nc
	inc hl
	ld c, %0001
	call .CheckBlock
	ret nc
	ld a, b
	cp TRUE
	ccf
	ret

.CheckBlock:
; Return no carry if block hl keeps its corner c in the shade. Set b to TRUE if it has light.
	ld a, [hl]
	cp WILDS_DEEP_FOREST_GROUND
	jr z, .ground
	cp WILDS_DEEP_FOREST_TREES
	jr z, .maybe
	cp WILDS_DEEP_FOREST_LARGE_TREE
	jr z, .maybe
	and a
	ret

.ground
	call .GetMask
	jr nc, .maybe
	and c
	ret z
	ld b, TRUE
.maybe
	scf
	ret

.GetMask:
; Return the mask of ground hl in a, and carry if it has one. Preserves everything else.
	push hl
	push de
	ld de, wWildNextHashes - wOverworldMapBlocks
	add hl, de
	ld a, [hl]
	pop de
	pop hl
	sub WILDS_LIGHT_HASH
	cp %1111 + 1
	ret

WildCopyHashes:
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildNextHashes)
	ldh [rWBK], a
	ld bc, WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE
	call CopyBytes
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
