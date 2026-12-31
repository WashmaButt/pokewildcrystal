WildLegends:
; species and level, for each LEGEND_*
	table_width 2
	db ARTICUNO, 50
	db ZAPDOS,   50
	db MOLTRES,  50
	db MEWTWO,   70
	db LUGIA,    60
	db RAIKOU,   50
	db ENTEI,    50
	db SUICUNE,  50
	db MEW,      40 ; it still knows TRANSFORM
	assert_table_length NUM_WILD_LEGENDS

WildLairLegends:
; LEGEND_* for each LAIR_*
	table_width 1
	db LEGEND_SUICUNE ; LAIR_ICE
	db LEGEND_RAIKOU  ; LAIR_CAVE
	db LEGEND_ENTEI   ; LAIR_LAVA
	db LEGEND_MEWTWO  ; LAIR_FAR
	db LEGEND_LUGIA   ; LAIR_RUINS
	assert_table_length NUM_WILD_LAIRS
