; The generated world (see engine/overworld/wildgen.asm)

; The world is 256x256 blocks and wraps around. Block coordinates are one byte each.
; It is shown one 16x16-block area at a time; every area is the same map.
DEF WILDS_AREA_SIZE   EQU 16 ; blocks
DEF WILDS_BUFFER_SIZE EQU WILDS_AREA_SIZE + 2 * MAP_CONNECTION_PADDING_WIDTH ; blocks

; the camp's center, in blocks (the camp is always in the area at 0, 0)
DEF WILDS_CAMP_X EQU 8
DEF WILDS_CAMP_Y EQU 8

DEF WILDS_CELL_STATE_SIZE EQU 5 * 2

; biomes
	const_def
	const BIOME_GRASSLAND ; 0
	const BIOME_FOREST    ; 1
	const BIOME_DESERT    ; 2
	const BIOME_SNOWFIELD ; 3
	const BIOME_HIGHLANDS ; 4
DEF NUM_BIOMES EQU const_value
	const BIOME_WATER     ; 5 (for wild Pokemon only)

; block IDs in data/tilesets/wilds_metatiles.bin
DEF WILDS_BLOCK_WATER         EQU $01
DEF WILDS_BLOCK_POKECENTER    EQU $02 ; to $05
DEF WILDS_BIOME_BLOCKS        EQU $10 ; first block of the first biome
DEF NUM_WILDS_BIOME_BLOCKS    EQU 48  ; blocks per biome

; blocks within a biome
; "mask" has a bit set for each corner of the block that has the feature:
; bit 0: top left, bit 1: top right, bit 2: bottom left, bit 3: bottom right
DEF WILDS_SHORE       EQU 0 - 1  ; + mask (1 to 14)
DEF WILDS_CLIFF       EQU 14 - 1 ; + mask (1 to 15)
DEF WILDS_GROUND      EQU 29
DEF WILDS_TALL_GRASS  EQU 30 - 1 ; + mask (1 to 15)
DEF WILDS_DETAIL      EQU 45
DEF WILDS_TREES       EQU 46
DEF WILDS_SINGLE_TREE EQU 47
	assert WILDS_BIOME_BLOCKS + NUM_BIOMES * NUM_WILDS_BIOME_BLOCKS == $100

; elevation (8-197)
DEF WILDS_WATER_LEVEL    EQU 74  ; below this is water
DEF WILDS_HIGHLAND_LEVEL EQU 120 ; from here up is highlands, unless cold or hot
DEF WILDS_CLIFF_LEVEL    EQU 136 ; from here up is solid rock

; temperature and moisture (4-131)
DEF WILDS_COLD EQU 47 ; below this is snowfield
DEF WILDS_HOT  EQU 89 ; from here up is desert
DEF WILDS_WET  EQU 67 ; from here up is forest

; a new world is rejected if fewer blocks than this can be walked to around the camp
DEF WILDS_MIN_OPEN_BLOCKS EQU 200 ; out of 400

; wild Pokemon
DEF NUM_WILDS_SLOTS       EQU 7
DEF NUM_WILDS_RINGS       EQU 3  ; near, mid, far
DEF WILDS_MID_DISTANCE    EQU 24 ; blocks from the camp
DEF WILDS_FAR_DISTANCE    EQU 72 ; blocks from the camp
DEF WILDS_MIN_LEVEL       EQU 3
DEF WILDS_ENCOUNTER_RATE  EQU 10 percent
