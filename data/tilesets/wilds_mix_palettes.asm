; Palettes for the gradients between biomes: which colors of the usual ones they have. With them, two grounds
; can be in the same tile.
	table_width PAL_COLORS
	db PAL_BG_GRAY * 8 + 0, PAL_BG_GREEN * 8 + 0, PAL_BG_YELLOW * 8 + 0, PAL_BG_ROOF * 8 + 2
	db PAL_BG_GRAY * 8 + 4, PAL_BG_YELLOW * 8 + 0, PAL_BG_BROWN * 8 + 0, PAL_BG_ROOF * 8 + 2
	db PAL_BG_GREEN * 8 + 0, PAL_BG_GREEN * 8 + 2, PAL_BG_YELLOW * 8 + 0, PAL_BG_ROOF * 8 + 2
	db PAL_BG_GREEN * 8 + 0, PAL_BG_BROWN * 8 + 0, PAL_BG_ROOF * 8 + 0, PAL_BG_ROOF * 8 + 2
	db PAL_BG_GRAY * 8 + 4, PAL_BG_YELLOW * 8 + 0, PAL_BG_ROOF * 8 + 2, PAL_BG_ROOF * 8 + 4
	db PAL_BG_GRAY * 8 + 0, PAL_BG_GRAY * 8 + 4, PAL_BG_YELLOW * 8 + 0, PAL_BG_BROWN * 8 + 0
	db PAL_BG_GRAY * 8 + 4, PAL_BG_YELLOW * 8 + 0, PAL_BG_ROOF * 8 + 0, PAL_BG_ROOF * 8 + 2
	db PAL_BG_GREEN * 8 + 0, PAL_BG_GREEN * 8 + 2, PAL_BG_YELLOW * 8 + 0, PAL_BG_YELLOW * 8 + 2
	db PAL_BG_GRAY * 8 + 0, PAL_BG_GREEN * 8 + 0, PAL_BG_GREEN * 8 + 2, PAL_BG_YELLOW * 8 + 0
	db PAL_BG_GRAY * 8 + 0, PAL_BG_BROWN * 8 + 0, PAL_BG_ROOF * 8 + 2, PAL_BG_ROOF * 8 + 4
	db PAL_BG_YELLOW * 8 + 0, PAL_BG_BROWN * 8 + 0, PAL_BG_ROOF * 8 + 0, PAL_BG_ROOF * 8 + 2
	db PAL_BG_GRAY * 8 + 0, PAL_BG_GRAY * 8 + 4, PAL_BG_GREEN * 8 + 2, PAL_BG_YELLOW * 8 + 0
	db PAL_BG_GRAY * 8 + 0, PAL_BG_GREEN * 8 + 0, PAL_BG_GREEN * 8 + 2, PAL_BG_BROWN * 8 + 0
	db PAL_BG_GREEN * 8 + 0, PAL_BG_GREEN * 8 + 2, PAL_BG_ROOF * 8 + 0, PAL_BG_ROOF * 8 + 2
	db PAL_BG_GRAY * 8 + 0, PAL_BG_GREEN * 8 + 0, PAL_BG_ROOF * 8 + 0, PAL_BG_ROOF * 8 + 2
	db PAL_BG_GRAY * 8 + 0, PAL_BG_YELLOW * 8 + 0, PAL_BG_ROOF * 8 + 0, PAL_BG_ROOF * 8 + 2
	db PAL_BG_GREEN * 8 + 0, PAL_BG_YELLOW * 8 + 0, PAL_BG_ROOF * 8 + 0, PAL_BG_ROOF * 8 + 2
	db PAL_BG_GRAY * 8 + 4, PAL_BG_GREEN * 8 + 0, PAL_BG_GREEN * 8 + 2, PAL_BG_YELLOW * 8 + 0
	db PAL_BG_GRAY * 8 + 4, PAL_BG_BROWN * 8 + 0, PAL_BG_ROOF * 8 + 0, PAL_BG_ROOF * 8 + 2
	db PAL_BG_GRAY * 8 + 0, PAL_BG_YELLOW * 8 + 0, PAL_BG_BROWN * 8 + 0, PAL_BG_ROOF * 8 + 2
	db PAL_BG_GRAY * 8 + 0, PAL_BG_GREEN * 8 + 0, PAL_BG_GREEN * 8 + 2, PAL_BG_ROOF * 8 + 2
	db PAL_BG_GRAY * 8 + 4, PAL_BG_GREEN * 8 + 0, PAL_BG_ROOF * 8 + 0, PAL_BG_ROOF * 8 + 2
	db PAL_BG_GRAY * 8 + 0, PAL_BG_GREEN * 8 + 0, PAL_BG_YELLOW * 8 + 0, PAL_BG_ROOF * 8 + 0
	db PAL_BG_GREEN * 8 + 0, PAL_BG_GREEN * 8 + 2, PAL_BG_YELLOW * 8 + 0, PAL_BG_BROWN * 8 + 0
	db PAL_BG_GREEN * 8 + 2, PAL_BG_BROWN * 8 + 2, PAL_BG_GREEN * 8 + 4, PAL_BG_GREEN * 8 + 6 ; for the plants of swamps, with their water
	assert_table_length NUM_WILD_EXTRA_PALETTES
