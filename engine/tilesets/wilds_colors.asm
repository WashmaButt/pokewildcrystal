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
	ld [hl], b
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
