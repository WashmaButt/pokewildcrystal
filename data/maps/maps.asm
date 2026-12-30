MACRO map
;\1: map name: for the MapAttributes pointer (see data/maps/attributes.asm)
;\2: tileset: a TILESET_* constant
;\3: environment: TOWN, ROUTE, INDOOR, CAVE, ENVIRONMENT_5, GATE, or DUNGEON
;\4: location: a LANDMARK_* constant
;\5: music: a MUSIC_* constant
;\6: phone service flag: TRUE to prevent phone calls
;\7: time of day: a PALETTE_* constant
;\8: fishing group: a FISHGROUP_* constant
	db BANK(\1_MapAttributes), \2, \3
	dw \1_MapAttributes
	db \4, \5
	dn \6, \7
	db \8
ENDM

MapGroupPointers::
; pointers to the first map of each map group
; The maps of Johto and Kanto are gone. Their groups keep their numbers, because
; map numbers are in the save.
	table_width 2
	dw MapGroup_Wilds       ;  1
	dw MapGroup_Wilds       ;  2
	dw MapGroup_Wilds       ;  3
	dw MapGroup_Wilds       ;  4
	dw MapGroup_Wilds       ;  5
	dw MapGroup_Wilds       ;  6
	dw MapGroup_Wilds       ;  7
	dw MapGroup_Wilds       ;  8
	dw MapGroup_Wilds       ;  9
	dw MapGroup_Wilds       ; 10
	dw MapGroup_Wilds       ; 11
	dw MapGroup_Wilds       ; 12
	dw MapGroup_Wilds       ; 13
	dw MapGroup_Wilds       ; 14
	dw MapGroup_Wilds       ; 15
	dw MapGroup_Wilds       ; 16
	dw MapGroup_Wilds       ; 17
	dw MapGroup_Wilds       ; 18
	dw MapGroup_Wilds       ; 19
	dw MapGroup_CableClub   ; 20
	dw MapGroup_Wilds       ; 21
	dw MapGroup_Wilds       ; 22
	dw MapGroup_Wilds       ; 23
	dw MapGroup_Wilds       ; 24
	dw MapGroup_Wilds       ; 25
	dw MapGroup_Wilds       ; 26
	dw MapGroup_Wilds       ; 27
	assert_table_length NUM_MAP_GROUPS

MapGroup_CableClub:
	table_width MAP_LENGTH
	map Pokecenter2F, TILESET_POKECENTER, INDOOR, LANDMARK_SPECIAL, MUSIC_POKEMON_CENTER, TRUE, PALETTE_DAY, FISHGROUP_SHORE
	map TradeCenter, TILESET_GATE, INDOOR, LANDMARK_SPECIAL, MUSIC_CHERRYGROVE_CITY, TRUE, PALETTE_DAY, FISHGROUP_SHORE
	map Colosseum, TILESET_GATE, INDOOR, LANDMARK_SPECIAL, MUSIC_CHERRYGROVE_CITY, TRUE, PALETTE_DAY, FISHGROUP_SHORE
	map TimeCapsule, TILESET_GATE, INDOOR, LANDMARK_SPECIAL, MUSIC_CHERRYGROVE_CITY, TRUE, PALETTE_DAY, FISHGROUP_SHORE
	map WildsPokecenter1F, TILESET_POKECENTER, INDOOR, LANDMARK_SPECIAL, MUSIC_POKEMON_CENTER, TRUE, PALETTE_DAY, FISHGROUP_SHORE ; removed
	map WildsPokecenter1F, TILESET_POKECENTER, INDOOR, LANDMARK_SPECIAL, MUSIC_POKEMON_CENTER, TRUE, PALETTE_DAY, FISHGROUP_SHORE ; removed
	assert_table_length NUM_CABLE_CLUB_MAPS

MapGroup_Wilds:
	table_width MAP_LENGTH
	map WildsCamp, TILESET_WILDS, ROUTE, LANDMARK_GRASSLAND, MUSIC_ROUTE_29, TRUE, PALETTE_AUTO, FISHGROUP_POND
	map Wilds, TILESET_WILDS, ROUTE, LANDMARK_GRASSLAND, MUSIC_ROUTE_29, TRUE, PALETTE_AUTO, FISHGROUP_POND
	map WildsPokecenter1F, TILESET_POKECENTER, INDOOR, LANDMARK_GRASSLAND, MUSIC_POKEMON_CENTER, TRUE, PALETTE_DAY, FISHGROUP_SHORE
	map NavelRockInside, TILESET_NAVEL_ROCK, CAVE, LANDMARK_GRASSLAND, MUSIC_MT_MOON, TRUE, PALETTE_DAY, FISHGROUP_SHORE
	map NavelRockRoof, TILESET_NAVEL_ROCK, CAVE, LANDMARK_GRASSLAND, MUSIC_MT_MOON, TRUE, PALETTE_AUTO, FISHGROUP_SHORE
	map WildsHouse, TILESET_PLAYERS_HOUSE, INDOOR, LANDMARK_GRASSLAND, MUSIC_CHERRYGROVE_CITY, TRUE, PALETTE_DAY, FISHGROUP_SHORE
	assert_table_length NUM_WILDS_MAPS
