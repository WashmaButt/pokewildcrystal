WildLegends:
; species and level, for each LEGEND_*
	table_width 2
	db ARTICUNO, 50
	db ZAPDOS,   50
	db MOLTRES,  50
	db MEWTWO,   70
	db LUGIA,    60
	assert_table_length NUM_WILD_LAIRS
	db RAIKOU,   40
	db ENTEI,    40
	db SUICUNE,  40
	db MEW,      40 ; it still knows TRANSFORM
	assert_table_length NUM_WILD_LEGENDS
