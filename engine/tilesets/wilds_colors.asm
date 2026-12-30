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
	ld hl, wWildVolcanoColors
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

WildPlaceSwampTrees::
; Cypresses are taller than a block, and the large trees of swamps are three cells wide, too. Where there's
; only water or a small plant in their way, their hash is $80 for cypresses or $c0 for a large tree, and the hashes of the water say which part
; of the tree goes there: $80 + $10 for the top of cypresses, and then the top, the left side and the corner of a
; large tree. Elsewhere, something smaller grows (see WildChooseSkins).
; This depends only on the closest blocks, so that it's the same in each area that shows them.
	ld a, [wWildVolcanoColors] ; from WildCheckColors
	bit WILD_SWAMP_PLANTS_F, a
	jr z, .keep_hashes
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
.keep_hashes
; WildChooseSkins replaces the hashes. Keep them for another try.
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
	ld bc, wOverworldMapBlocks - wWildBlockSkins
	add hl, bc
	ld [hl], WILDS_SWAMP_GROUND
	pop hl
	ret

WildRestoreHashes::
	ld hl, wWildNextHashes
	ld de, wWildBlockSkins
	; fallthrough
WildCopyHashes:
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildNextHashes)
	ldh [rWBK], a
	ld c, WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE / 4
.copy_loop
rept 4
	ld a, [hli]
	ld [de], a
	inc de
endr
	dec c
	jr nz, .copy_loop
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
; Gradients are on land.
	ld a, b
	and a
	ld c, COLL_FLOOR
	ret z
; Parts of trees are solid.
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
; The other palettes in wBGPals1 have just been loaded. Make those for gradients, and that for the plants of
; swamps. Preserves b.
	push bc
	ldh a, [rWBK]
	push af
	ld c, 0
.loop
	call WildGetExtraPaletteNumber
	jr z, .next
	ld b, 0
	ld a, c
	cp PAL_BG_TEXT
	jr z, .text
.load
	call WildGetBGPalette
	call WildMakeExtraPalette
.next
	inc c
	ld a, c
	cp 8
	jr nz, .loop
.done
	pop af
	ldh [rWBK], a
	pop bc
	ret

.text
	assert BANK(wWildVolcanoColors) == 0 && BANK(wWildSwampPalette) == 0
	ld a, [wWildVolcanoColors]
	bit WILD_SWAMP_TEXT_F, a
	ld a, PAL_BG_TEXT
	jr z, .load
	ld a, [wWildSwampPalette]
	and a
	jr nz, .load
; There was none left, so they share it with the text, which only needs its first and last color.
	ld a, BANK(wBGPals1)
	ldh [rWBK], a
	ld hl, wBGPals1 palette PAL_BG_TEXT color 0
	call .Push
	push de
	ld hl, wBGPals1 palette PAL_BG_TEXT color 3
	call .Push
	push de
	ld a, PAL_BG_TEXT
	call WildGetBGPalette
	call WildMakeExtraPalette
	ld a, BANK(wBGPals1)
	ldh [rWBK], a
	pop de
	ld hl, wBGPals1 palette PAL_BG_TEXT color 3
	call .Pop
	pop de
	ld hl, wBGPals1 palette PAL_BG_TEXT color 0
	call .Pop
	jr .done

.Push:
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ret

.Pop:
	ld a, e
	ld [hli], a
	ld [hl], d
	ret

WildGetBGPalette:
; Point de to palette a in wBGPals1.
	add a
	add a
	add a
	assert 1 palettes == 8
	add LOW(wBGPals1)
	ld e, a
	adc HIGH(wBGPals1)
	sub e
	ld d, a
	ret

WildGetExtraPaletteNumber:
; Return what palette c has in wWildExtraPalettes in a, and z if it has its usual colors. This turns on another
; WRAM bank.
	ld a, BANK(wWildExtraPalettes)
	ldh [rWBK], a
	ld a, c
	add LOW(wWildExtraPalettes)
	ld l, a
	adc HIGH(wWildExtraPalettes)
	sub l
	ld h, a
	ld a, [hl]
	and a
	ret

WildMakeLitExtraPalette::
; If palette c has other colors for the area, write its version for the current light to palette b in wBGPals1.
; Return z if not. Preserves bc.
	ldh a, [rWBK]
	push af
	call WildGetExtraPaletteNumber
	jr z, .usual
	push bc
	ld a, b
	call WildGetBGPalette
	ld a, BANK(wWildLightBrightness)
	ldh [rWBK], a
	ld a, [wWildLightBrightness]
	inc a
	ld b, a
	call WildMakeExtraPalette
	pop bc
	pop af
	ldh [rWBK], a
	or 1 ; nz
	ret
.usual
	pop af
	ldh [rWBK], a
	xor a
	ret

WildMakeExtraPalette:
; Write the colors for palette c of wWildExtraPalettes to de.
; b = 0 for those of the time of day, or 1 + wWildLightBrightness. Preserves bc.
	push bc
	call WildGetExtraPaletteNumber
	dec a
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	assert PAL_COLORS == 4
	ld a, l
	add LOW(WildExtraPalettes)
	ld l, a
	ld a, h
	adc HIGH(WildExtraPalettes)
	ld h, a
	ld c, PAL_COLORS
.color_loop
	push bc
	ld a, [hli]
	push hl
	push de
	call .GetSource
	ld de, wWildTileBuffer
	ld bc, COLOR_SIZE
	call FarCopyBytes
	pop de
	ld a, BANK(wBGPals1)
	ldh [rWBK], a
	ld hl, wWildTileBuffer
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	inc de
	pop hl
	pop bc
	dec c
	jr nz, .color_loop
	pop bc
	ret

.GetSource:
; Return the address of color a in a, hl.
	ld e, a
	ld a, BANK(wTimeOfDayPal)
	assert BANK(wWildVolcanoColors) == 0
	ldh [rWBK], a
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	ld c, a
; Is it a color of rock near a volcano?
	ld a, e
	cp 1 palettes
	assert PAL_BG_GRAY == 0
	jr nc, .usual
	ld a, [wWildVolcanoColors]
	bit WILD_VOLCANO_GROUND_F, a
	jr z, .usual
	ld a, b
	and a
	ld hl, WildsVolcanoPalettes
	ld b, BANK(WildsVolcanoPalettes)
	jr z, .volcano
	dec a
	ld c, a
	ld hl, WildVolcanoLightPalettes
	ld b, BANK(WildVolcanoLightPalettes)
.volcano
	ld a, c
	swap a
	assert 2 palettes == 1 << 4
	jr .got_table

.usual
	ld a, b
	and a
	ld hl, WildsPalette
	ld b, BANK(WildsPalette)
	jr z, .usual_table
	dec a
	ld c, a
	ld hl, WildLightPalettes
	ld b, BANK(WildLightPalettes)
.usual_table
	ld a, c
	swap a
	add a
	add a
	assert 8 palettes == 1 << 6
.got_table
	add e
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, b
	ret

WildExtraPalettes:
INCLUDE "data/tilesets/wilds_mix_palettes.asm"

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
