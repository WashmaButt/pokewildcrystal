; Valid sprite IDs for each map group.
; Maps with environment ROUTE or TOWN can only use these sprites.

OutdoorSprites:
; entries correspond to MAPGROUP_* constants
	table_width 2
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites ; removed group
	dw WildsGroupSprites
	assert_table_length NUM_MAP_GROUPS

WildsGroupSprites:
	db SPRITE_WILD_MON_1
	db SPRITE_WILD_MON_2
	db SPRITE_WILD_MON_3
	db SPRITE_WILD_MON_4
	db SPRITE_RIDER ; at WILD_RIDER_TILE
	ds MAX_OUTDOOR_SPRITES - 5 ; none
