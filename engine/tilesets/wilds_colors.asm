; Palettes that have other colors in some areas of the generated world

INCLUDE "data/tilesets/wilds_colors.asm"

WildCheckColors::
; Set wWildVolcanoColors. If there's a volcano, PAL_BG_RED has the colors of lava, and PAL_BG_GRAY has
; those of its rock, unless something else in the area needs the usual ones. Likewise, swamps have purple water with PAL_BG_GRAY,
; or else muddy water with PAL_BG_BROWN.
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
	bit WILD_COLORS_VOLCANO_F, a
	jr z, .no_volcano
	bit WILD_COLORS_RED_F, a
	jr nz, .done
	set WILD_VOLCANO_LAVA_F, b
	bit WILD_COLORS_GRAY_F, a
	jr nz, .done
	set WILD_VOLCANO_GROUND_F, b
.done
	ld hl, wWildVolcanoColors
	ld a, [hl]
	xor b
	and 1 << WILD_SWAMP_WATER_F
	jr z, .same_water
	set WILD_SWAMP_CHANGED_F, b
.same_water
	ld [hl], b
	ret

.no_volcano
	and 1 << WILD_COLORS_SWAMP_F | 1 << WILD_COLORS_GRAY_F
	cp 1 << WILD_COLORS_SWAMP_F
	jr nz, .done
	set WILD_SWAMP_WATER_F, b
	jr .done

WildColorSwamp::
; Give the loaded skins of swamps the palette that their water has in this area.
	ldh a, [rWBK]
	push af
	ld a, [wWildVolcanoColors]
	bit WILD_SWAMP_WATER_F, a
	ld d, PAL_BG_GRAY
	jr nz, .got_palette
	ld d, PAL_BG_BROWN
.got_palette
	ld c, NUM_WILDS_LOADED_SKINS - 1
.loop
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	ld b, HIGH(wWildSkinMarks)
	assert LOW(wWildSkinMarks) == 0
	ld a, [bc]
	and a
	jr z, .next
	call .IsSwamp
	jr nc, .next
	ld a, BANK(wWildSkinAttributes)
	ldh [rWBK], a
	ld a, c
	swap a
	ld h, a
	and $f0
	ld l, a
	ld a, h
	and $f
	add HIGH(wWildSkinAttributes)
	ld h, a
	assert LOW(wWildSkinAttributes) == 0
	ld b, WILDS_SKIN_SIZE / 2
.tile_loop
	ld a, [hl]
	and BG_PALETTE
; Lily pads and mud have others.
	assert PAL_BG_GRAY == 0
	jr z, .water
	cp PAL_BG_BROWN
	jr nz, .next_tile
.water
	ld a, [hl]
	and ~BG_PALETTE
	or d
	ld [hl], a
.next_tile
	inc l
	dec b
	jr nz, .tile_loop
.next
	dec c
	jr nz, .loop
	pop af
	ldh [rWBK], a
	ret

.IsSwamp:
; Return carry if the skin at index c belongs to a swamp. Preserves c and d.
	ld a, BANK(wWildSkinList)
	ldh [rWBK], a
	ld b, HIGH(wWildSkinList)
	assert LOW(wWildSkinList) == 0
	ld a, [bc]
	ld e, a
	inc b
	ld a, [bc]
	and a
	ld a, e
	jr nz, .variants
	cp WILDS_LARGE_TREE_BLOCKS + 4
	scf
	ret z
	sub WILDS_SWAMP_GROUND
	cp NUM_WILDS_BIOME_BLOCKS
	ret c
	sub WILDS_GRASS_BLOCKS + BIOME_SWAMP * NUM_WILDS_GRASS_BLOCKS - WILDS_SWAMP_GROUND
	cp NUM_WILDS_GRASS_BLOCKS
	ret
.variants
	sub LOW(WILDS_SWAMP_SKINS)
	cp NUM_WILDS_SWAMP_SKINS
	ret c
	sub LOW(WILDS_MUD_SHORE_SKINS) - LOW(WILDS_SWAMP_SKINS)
	cp 14
	ret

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
