; The generated world (see engine/overworld/wildgen.asm)

; The world is shown one 16x16-block area at a time; every area is the same map.
DEF WILDS_AREA_SIZE   EQU 16 ; blocks
; The world is 512x512 blocks, and wraps around. Coordinates only have the lowest byte. In a second byte,
; the page tells which quarter of the world that's in: bit 0 is the highest bit of x, and bit 1 that of y.
DEF WILDS_WORLD_AREAS EQU 32 * 32
DEF WILDS_PAGE_X_F    EQU 0
DEF WILDS_PAGE_Y_F    EQU 1
DEF WILDS_PAGE_MASK   EQU %11
DEF WILDS_BUFFER_SIZE EQU WILDS_AREA_SIZE + 2 * MAP_CONNECTION_PADDING_WIDTH ; blocks
; In the sky, the shape of a lake depends on corners up to this far away.
DEF SKY_MARGIN        EQU 4
DEF SKY_CORNER_COUNT  EQU WILDS_BUFFER_SIZE + 1 + 2 * SKY_MARGIN ; in a row or column

; The underground works out one more row of blocks on each side of that, because pools depend on what's
; next to them (see engine/overworld/wildunderground.asm).
DEF UNDERGROUND_MARGIN  EQU MAP_CONNECTION_PADDING_WIDTH + 1
DEF UNDERGROUND_CORNERS EQU WILDS_AREA_SIZE + 2 * UNDERGROUND_MARGIN + 1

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
	const BIOME_SAVANNA   ; 5
	const BIOME_DEEP_FOREST ; 6
	const BIOME_SWAMP     ; 7
	const BIOME_GRAVEYARD ; 8
DEF NUM_GRASS_BIOMES EQU const_value ; these have tall grass
	const BIOME_VOLCANO   ; 9
DEF NUM_BLOCK_BIOMES EQU const_value ; these have their own blocks
	const BIOME_BEACH     ; 10
DEF NUM_BIOMES EQU const_value
	const BIOME_WATER     ; 11 (for wild Pokemon only)
	const BIOME_SEA       ; 12 (likewise)
	const BIOME_CAVE      ; 13 (likewise, and so are the next three; in DUNGEON_* order)
	const BIOME_ICE_CAVE  ; 14
	const BIOME_LAVA_CAVE ; 15
	const BIOME_RUINS     ; 16
	const BIOME_UNDERGROUND ; 17 (likewise: the first of NUM_UNDERGROUND_BIOMES, in UNDERGROUND_* order)
	const_skip 9
	const BIOME_PRIMAL_WATER ; 27 (likewise: the lakes of UNDERGROUND_PRIMAL)
DEF NUM_WILDS_HABITATS EQU const_value

; block IDs in data/tilesets/wilds_metatiles.bin
DEF WILDS_BLOCK_WATER         EQU $01
DEF WILDS_BLOCK_QUICKSAND_HALF EQU $02 ; to $05: with quicksand at the top, bottom, left and right
DEF WILDS_BLOCK_BERRY_TREE    EQU $06 ; to $08; $09 to $0b look the same but were picked
DEF NUM_WILDS_BERRY_TREES     EQU 3
DEF WILDS_BLOCK_SHRINE        EQU $0c
DEF WILDS_BLOCK_LAVA_SHORE    EQU $0d ; its skin is one of 14, by the mask of the corners in lava
DEF WILDS_BLOCK_SNOWY_TREE    EQU $0e
DEF WILDS_BLOCK_SUMMIT        EQU $0f ; a crystal (see engine/overworld/wildaltitude.asm)
DEF WILDS_BLOCK_SHORE         EQU $10 - 1 ; + mask of the corners in shallow water (1 to 14)
DEF WILDS_BLOCK_SHALLOWS      EQU $1e ; + mask of the corners in deep water (0 to 14)
DEF WILDS_BLOCK_BEACH         EQU $2d
DEF WILDS_BLOCK_BEACH_DETAIL  EQU $2e
DEF WILDS_BLOCK_BEACH_ROCK    EQU $2f
; every biome of NUM_BLOCK_BIOMES has these four
DEF WILDS_BIOME_BLOCKS        EQU $30
	const_def
	const WILDS_GROUND      ; 0
	const WILDS_DETAIL      ; 1
	const WILDS_TREES       ; 2
	const WILDS_SINGLE_TREE ; 3
DEF NUM_WILDS_BIOME_BLOCKS EQU const_value

; Deserts have no pairs of trees: there, that block is one full of quicksand.
DEF WILDS_BLOCK_QUICKSAND EQU WILDS_BIOME_BLOCKS + BIOME_DESERT * NUM_WILDS_BIOME_BLOCKS + WILDS_TREES

; In swamps, the ground is shallow water. Its skin depends on the mask of the corners with mud (see WildPlaceBlocks).
DEF WILDS_SWAMP_GROUND EQU WILDS_BIOME_BLOCKS + BIOME_SWAMP * NUM_WILDS_BIOME_BLOCKS + WILDS_GROUND
DEF WILDS_SWAMP_TREES  EQU WILDS_BIOME_BLOCKS + BIOME_SWAMP * NUM_WILDS_BIOME_BLOCKS + WILDS_TREES

; In deep forests, light falls on some corners of the ground (see WildPlaceForestLight). It looks like the
; ground of forests there. WildPlaceBlocks puts this plus the mask of these corners in the block's hash.
DEF WILDS_FOREST_GROUND      EQU WILDS_BIOME_BLOCKS + BIOME_FOREST * NUM_WILDS_BIOME_BLOCKS + WILDS_GROUND
DEF WILDS_DEEP_FOREST_GROUND EQU WILDS_BIOME_BLOCKS + BIOME_DEEP_FOREST * NUM_WILDS_BIOME_BLOCKS + WILDS_GROUND
DEF WILDS_LIGHT_HASH EQU $70
; values of wWildPlainSkins, for areas with too many tiles
	const_def
	const WILDS_ALL_VARIANTS   ; 0
	const WILDS_NO_VARIANTS    ; 1
	const WILDS_SIMILAR_BLOCKS ; 2: and less of what grows there (see WildGetSimilarBlock)
	const WILDS_NO_LIGHT       ; 3: nor light in deep forests
; what the blocks around a corner say about its light
	const_def
	const WILDS_SHADE_CORNER_F  ; 0
	const WILDS_LIGHT_CORNER_F  ; 1
	const WILDS_FOREST_CORNER_F ; 2
	const WILDS_DEEP_CORNER_F   ; 3: something there can have light
; what a block is for that light (see WildForestKinds)
	const_def
	const WILDS_KIND_FOREST_F ; 0: one of a forest, but not of a deep one
	const WILDS_KIND_LIT_F    ; 1: ground or trees of a deep forest, which can have light
	const WILDS_KIND_SHADY_F  ; 2: anything else that grows in a deep forest
	const WILDS_KIND_OTHER_F  ; 3: everything else
; Trees with light around them have this instead, plus their look in bits 4 and 5, and the mask.
DEF WILDS_LIT_TREE_HASH_F EQU 7
	const_def
	const WILDS_LIT_TREES       ; 0: skin $04a
	const WILDS_LIT_BUSHES      ; 1: $12b
	const WILDS_LIT_TREE_BUSHES ; 2: $12c
	const WILDS_LIT_LARGE_TREE  ; 3: $0fc
DEF NUM_WILDS_LIT_LOOKS EQU const_value

; There are three sets of cliffs: for highlands, snowfield and volcano.
; "mask" has a bit set for each corner of the block that has the feature:
; bit 0: top left, bit 1: top right, bit 2: bottom left, bit 3: bottom right
DEF WILDS_CLIFF_BLOCKS        EQU WILDS_BIOME_BLOCKS + NUM_BLOCK_BIOMES * NUM_WILDS_BIOME_BLOCKS
DEF NUM_WILDS_CLIFF_BLOCKS    EQU 15 ; mask - 1, and the last one is WILDS_FRONT_CLIFF with an entrance
DEF WILDS_FRONT_CLIFF         EQU %0011 - 1
DEF WILDS_CLIFF_ENTRANCE      EQU NUM_WILDS_CLIFF_BLOCKS - 1
DEF NUM_WILDS_CLIFF_SETS      EQU 3

; Tall grass for each biome of NUM_GRASS_BIOMES. There's nothing for two opposite
; corners; see WildGrassMasks.
DEF WILDS_GRASS_BLOCKS        EQU WILDS_CLIFF_BLOCKS + NUM_WILDS_CLIFF_SETS * NUM_WILDS_CLIFF_BLOCKS
DEF NUM_WILDS_GRASS_BLOCKS    EQU 13

; large trees (see WildBiomeLargeTrees)
DEF WILDS_LARGE_TREE_BLOCKS   EQU WILDS_GRASS_BLOCKS + NUM_GRASS_BIOMES * NUM_WILDS_GRASS_BLOCKS
DEF NUM_WILDS_LARGE_TREES     EQU 6
DEF WILDS_SWAMP_LARGE_TREE    EQU WILDS_LARGE_TREE_BLOCKS + 4
	assert WILDS_LARGE_TREE_BLOCKS + NUM_WILDS_LARGE_TREES <= $100
DEF WILDS_DEEP_FOREST_TREES      EQU WILDS_BIOME_BLOCKS + BIOME_DEEP_FOREST * NUM_WILDS_BIOME_BLOCKS + WILDS_TREES
DEF WILDS_DEEP_FOREST_LARGE_TREE EQU WILDS_LARGE_TREE_BLOCKS + 2

; tiles of the wilds (see engine/tilesets/wilds_tiles.asm)
DEF WILDS_SKIN_SIZE           EQU 2 * METATILE_WIDTH * METATILE_WIDTH
DEF WILDS_TILE_HIGH_MASK      EQU %11 << 3 ; in the second byte of a skin's tile
DEF NUM_WILDS_SKINS           EQU $200 ; at most
DEF NUM_WILDS_TILES           EQU $370 ; likewise, up to $400 (see wWildTileSlots)
DEF NUM_WILDS_LOADED_SKINS    EQU 160  ; at once; the first isn't used
DEF NUM_WILDS_VARIANTS        EQU 8    ; choices for a block
DEF WILDS_SPECIAL_BLOCK       EQU 1 << 7 ; in WildBlockVariants
; wWildSkinMarks
	const_def
	const WILD_SKIN_USED_F ; 0
	const WILD_SKIN_NEW_F  ; 1
; slots for tiles in VRAM: $00-$5f are the tiles with that ID in bank 0, then there are $00-$7f
; in bank 1, and some more after the walking sprites
DEF WILDS_BANK_1_SLOTS        EQU $60
DEF WILDS_BLOCKED_SLOTS       EQU WILDS_BANK_1_SLOTS + $60 ; sprites are hidden on these
DEF WILDS_EXTRA_SLOTS         EQU WILDS_BANK_1_SLOTS + $80
DEF WILDS_EXTRA_TILES         EQU $c8 ; to $e7
; tile IDs of the animated tiles in gfx/tilesets/wilds.png
DEF WILDS_FLOWER_TILE         EQU $04
DEF WILDS_WATER_TILE          EQU $15
DEF WILDS_SHORE_TILES         EQU $74
DEF WILDS_PAD_TILE            EQU $32d ; a quarter of BUILD_TELEPORT_PAD
DEF WILDS_LAVA_TILES          EQU 438 ; four of lava, then the shores
DEF NUM_WILDS_LAVA_SHORE_TILES EQU 53
; wWildVolcanoColors: the palettes that have other colors now
	const_def
	const WILD_VOLCANO_LAVA_F   ; 0: PAL_BG_RED
	const WILD_VOLCANO_GROUND_F ; 1: PAL_BG_GRAY
DEF WILD_VOLCANO_MASK EQU (1 << WILD_VOLCANO_LAVA_F) | (1 << WILD_VOLCANO_GROUND_F)
	const WILD_FENCE_GROUND_F   ; 2 and 3: WILD_FENCE_*, the ground that PAL_BG_RED has as its lightest color
	const_skip
	const WILD_SWAMP_PLANTS_F   ; 4: PAL_BG_TEXT, for green plants in brown water
	const WILD_SWAMP_TEXT_F     ; 5: not now, because there's text; see wWildSwampPalette
DEF WILD_FENCE_GROUND_MASK EQU %11 << WILD_FENCE_GROUND_F
	const_def
	const WILD_FENCE_OTHER       ; 0: fences have the palette of the ground
	const WILD_FENCE_GRASSLAND   ; 1
	const WILD_FENCE_FOREST      ; 2
	const WILD_FENCE_DEEP_FOREST ; 3
DEF NUM_WILD_FENCE_GROUNDS EQU const_value
; where they are in VRAM
DEF WILDS_SHORE_TILE          EQU $13 ; in vTiles5
DEF NUM_WILDS_SHORE_TILES     EQU 16

; elevation (8-197)
DEF WILDS_DEEP_LEVEL     EQU 64  ; below this is deep water
DEF WILDS_WATER_LEVEL    EQU 74  ; below this is water
DEF WILDS_BEACH_LEVEL    EQU 79  ; below this is sand
DEF WILDS_LAVA_LEVEL     EQU 138 ; from here up there can be lava: this is always inside of a crater (see WILDS_CRATER_LEVEL)
DEF WILDS_LAVA_VEGETATION EQU 78  ; it takes the place of tall grass
DEF WILDS_COLD_LEVEL     EQU 86  ; cold ground is raised up to here, so it has few lakes
DEF WILDS_VOLCANO_LEVEL  EQU 122 ; from here up, deserts are volcanoes
DEF WILDS_HIGHLAND_LEVEL EQU 132 ; from here up is highlands, unless cold or hot
DEF WILDS_CLIFF_LEVEL    EQU 136 ; from here up is on top of a cliff, after WildFindHeights has raised it

; heights (see engine/overworld/wildheights.asm)
DEF WILDS_TERRACE_HEIGHT EQU 6 ; from one level to the next
DEF WILDS_HEIGHT_COLD          EQU 38 ; ground colder than this is raised by the difference
DEF WILDS_HEIGHT_HOT           EQU 92 ; ground hotter than this is raised by twice the difference...
DEF WILDS_HEIGHT_MAX_HOT_RAISE EQU 14 ; ...but no more than this
DEF WILDS_HEIGHT_MIN_LEVEL EQU WILDS_CLIFF_LEVEL - (WILDS_HEIGHT_COLD - 4) ; lower than this is always flat, as 4 is the lowest temperature
DEF WILDS_CRATER_LEVEL EQU 157 ; raised ground isn't higher than this...
DEF WILDS_CRATER_HOT   EQU 95 ; ...if it's this hot
DEF WILDS_SUMMIT_LEVEL EQU WILDS_CLIFF_LEVEL + 4 * WILDS_TERRACE_HEIGHT ; from the fifth terrace up, there's snow...
DEF WILDS_SNOWCAP_HOT  EQU 84 ; ...where it's not hotter than this
DEF WILDS_SUMMIT_ALTITUDE EQU 5 ; the terrace that starts there
DEF WILDS_FOOT_CLIFF   EQU %1111 ; instead of a mask: %0011 at the foot of a mountain, where a cave can be

; Rivers follow a line where the river field and a quarter of the elevation add up to this.
DEF WILDS_RIVER_COURSE     EQU 92
DEF WILDS_RIVER_WIDTH      EQU 3  ; closer to that line is a river
DEF WILDS_RIVER_BANK_WIDTH EQU 7  ; closer than this is wet ground
DEF WILDS_RIVER_LEVEL      EQU 70 ; elevation of rivers; they can be crossed on foot
DEF WILDS_RIVER_BANK_LEVEL EQU 84
DEF WILDS_RIVER_MAX_LEVEL  EQU 122 ; from this elevation up there are none
	assert WILDS_RIVER_LEVEL >= WILDS_DEEP_LEVEL && WILDS_RIVER_LEVEL < WILDS_WATER_LEVEL

; on beaches, for a block hash
DEF WILDS_BEACH_ROCK_HASH   EQU 14  ; below this: a rock
DEF WILDS_BEACH_DETAIL_HASH EQU 226 ; from here up: ripples in the sand

; temperature and moisture (4-131)
DEF WILDS_COLD EQU 34 ; below this is snowfield, without rivers
DEF WILDS_HOT  EQU 94 ; from here up is desert
DEF WILDS_QUICKSAND_VEGETATION EQU 34 ; in deserts, corners with less than this are quicksand
DEF WILDS_MUD_VEGETATION EQU 44 ; in swamps, corners with less than this are mud...
DEF WILDS_LIGHT_VEGETATION EQU 60 ; in deep forests, light can fall on corners with less than this
DEF WILDS_MUD_DETAIL_HASH EQU 205 ; ...where a Pokemon can dig if the block hash is this or more
DEF WILDS_LAVA_HOT EQU WILDS_HOT + 5 ; from here up there can be lava
DEF WILDS_COOL EQU 44 ; below this is a graveyard, if it's moist enough
DEF WILDS_CHILLY EQU 44 ; below this, low ground is raised by twice the difference...
DEF WILDS_MAX_RAISE EQU 40 ; ...but no more than this
DEF WILDS_DRY  EQU 44 ; below this is savanna
DEF WILDS_WET  EQU 69 ; from here up is forest
DEF WILDS_MOIST EQU 74 ; from here up graveyards are possible
DEF WILDS_SOAKED EQU 76 ; from here up is swamp instead...
DEF WILDS_WARM EQU 64 ; ...if it's at least this warm
DEF WILDS_VERY_WET EQU 82 ; from here up is deep forest, elsewhere

; a new world is rejected if fewer blocks than this can be walked to around the camp
DEF WILDS_MIN_OPEN_BLOCKS EQU 200 ; out of 400
DEF WILDS_MIN_CAMP_ROCKS  EQU 3
DEF WILDS_MIN_CAMP_TREES  EQU 3
DEF NUM_CAMP_BIOMES       EQU BIOME_BEACH + 1

; wild Pokemon in the mountains (see engine/overworld/wildencounters.asm)
DEF WILDS_ALTITUDE_LEVELS EQU 2 ; for each terrace...
DEF WILDS_MAX_ALTITUDE_LEVELS EQU 12 ; ...but no more than this
DEF UNDERGROUND_PIT_ALTITUDE EQU 2 ; what the pits of the giant caverns count as
DEF WILDS_MIDDLE_ALTITUDE EQU 2 ; from this terrace up, there are other Pokemon...
DEF WILDS_HIGH_ALTITUDE   EQU 4 ; ...and others from this one

; wild Pokemon
DEF NUM_WILDS_SLOTS       EQU 7
DEF NUM_WILDS_FRIENDLY_SLOTS EQU 3
DEF NUM_WILDS_RINGS       EQU 3  ; near, mid, far
DEF WILDS_MID_DISTANCE    EQU 24 ; pairs of blocks from the camp
DEF WILDS_FAR_DISTANCE    EQU 72 ; likewise
DEF WILDS_CLOSER_CHANCE   EQU 33 percent ; to get a Pokemon of the next closer ring
DEF WILDS_MIN_LEVEL       EQU 3
DEF WILDS_ENCOUNTER_RATE  EQU 5 percent ; half as often as on most routes

; visible wild Pokemon (see engine/overworld/wildmons_visible.asm)
DEF NUM_WILD_MONS            EQU 4
DEF FIRST_WILD_MON_OBJECT    EQU 16 - NUM_WILD_MONS ; the last map objects
DEF WILD_MON_COORD_LIMIT     EQU (WILDS_BUFFER_SIZE - 1) * 2 ; in object coordinates
DEF WILD_MON_SPAWN_DELAY     EQU 16 ; overworld updates between attempts, plus 0 to 15
DEF WILD_MON_CAVERN_DELAY    EQU 4  ; likewise, in the giant caverns of the underground
DEF WILD_MON_BATTLE_COOLDOWN EQU 120 ; overworld updates before one attacks again
DEF WILD_MON_CHASE_DISTANCE  EQU 4 ; steps
DEF WILD_MON_SHY_DISTANCE    EQU 3 ; steps

	const_def
	const MOOD_CALM       ; walks around
	const MOOD_SHY        ; runs from the player
	const MOOD_AGGRESSIVE ; chases the player
DEF MOOD_MASK EQU %11

DEF ALWAYS_FRIENDLY EQU 1 << 5
DEF GLOWS_AT_NIGHT_F EQU 7
DEF GLOWS_AT_NIGHT  EQU 1 << GLOWS_AT_NIGHT_F

; light at night (see engine/overworld/wildlight.asm)
DEF NUM_WILD_LIGHTS       EQU NUM_WILD_MONS + 3 ; the last ones are the player's mount, the campfire or a lamp, and a lamp
DEF NUM_WILD_LIGHT_LEVELS EQU 3
DEF WILD_LIGHT_WIDTH      EQU 8 ; tiles
DEF WILD_LIGHT_HEIGHT     EQU 7
; wWildLightObjects: flags, column and row on the background map
DEF MAX_WILD_LAMPS EQU 8 ; in wWildLamps
; which one of the nearest two lamps to use: they don't swap lights when the player comes closer to the other
	const_def
	const WILD_LAMP_FIRST   ; 0: in the list
	const WILD_LAMP_LAST    ; 1
	const WILD_LAMP_NEAREST ; 2: there's only one light left for them
DEF WILD_LIGHT_OBJECT_LENGTH EQU 3
DEF WILD_LIGHT_OBJECT_F      EQU 0 ; there's someone
DEF WILD_LIGHT_GLOWS_F       EQU 7
; wWildNaturalAttributes
DEF WILD_TILE_UNKNOWN_F EQU 4
; wWildLightFlags
	const_def
	const WILD_LIGHT_ON_F       ; 0
	const WILD_LIGHT_RELOAD_F   ; 1: the screen has been loaded again
	const WILD_LIGHT_REDO_F     ; 2: the palettes for the tiles have changed
	const WILD_LIGHT_FAILED_F   ; 3: there weren't enough palettes
	const WILD_LIGHT_NEW_PALS_F ; 4
	const WILD_LIGHT_EDGE_F     ; 5: the screen is still moving away from some tiles
	const WILD_LIGHT_RETRY_F    ; 6: there may be enough palettes now

DEF WILD_MON_GREET_DISTANCE     EQU 2 ; steps
DEF WILD_STARTER_LEVEL          EQU 5
DEF WILD_STARTER_LEFT_DISTANCE  EQU 5 ; steps; any farther and it would be deleted
DEF WILD_STARTER_RIGHT_DISTANCE EQU 6

; the player's Pokemon outside of their balls (see engine/overworld/wildfollower.asm)
; wWildFollowerFlags
	const_def
	const WILD_FOLLOWER_F       ; 0: a Pokemon in the party follows the player
	const WILD_HOME_SHOWN_F     ; 1: the slot has a Pokemon that lives in the world
	const_skip 2                ; for the other slots
	const WILD_FOLLOWER_SHOWN_F ; 4
; where they live, in sWildHomes (see engine/overworld/wildhomes.asm)
DEF NUM_WILD_HOMES EQU 20 ; in each part of the world:
	const_def
	const WILD_HOMES_SURFACE     ; 0
	const WILD_HOMES_SKY         ; 1
	const WILD_HOMES_UNDERGROUND ; 2
DEF NUM_WILD_HOME_LAYERS EQU const_value
DEF NUM_ALL_WILD_HOMES   EQU NUM_WILD_HOME_LAYERS * NUM_WILD_HOMES
rsreset
DEF WILD_HOME_NICKNAME rb MON_NAME_LENGTH
DEF WILD_HOME_OT       rb NAME_LENGTH
DEF WILD_HOME_MON      rb BOXMON_STRUCT_LENGTH
DEF WILD_HOME_X        rb ; block coordinates in the world
DEF WILD_HOME_Y        rb
DEF WILD_HOME_FLAGS    rb
DEF WILD_HOME_DAY      rb ; of the last gift
DEF WILD_HOME_LENGTH EQU _RS
DEF WILD_HOMES_CHECK_VALUE EQU $4657
; WILD_HOME_FLAGS
	const_def
	const WILD_HOME_RIGHT_F ; 0: half of the block
	const WILD_HOME_LOWER_F ; 1
DEF WILD_HOME_PAGE_F EQU 2 ; to 3: of its coordinates
	const_skip 4
	const WILD_HOME_EGG_F   ; 6
	const WILD_HOME_USED_F  ; 7
DEF WILD_HOME_KEEP_DISTANCE EQU 6 ; blocks; no wild Pokemon take their slots
DEF WILD_PAIR_DISTANCE   EQU 4 ; blocks between two Pokemon that have an egg
DEF WILD_HOME_RANGE      EQU 3 ; steps they walk away from home
DEF WILD_GIFT_STEPS      EQU 512
DEF WILD_RARE_GIFT_CHANCE EQU 20 percent

; field moves (see engine/overworld/wildfieldmoves.asm)
	const_def
	const WILD_RIDE_F  ; 0
	const WILD_FLY_F   ; 1
	const WILD_REPEL_F ; 2
	const WILD_DIVE_F  ; 3
	const WILD_CAMPFIRE_F ; 4
; the ones from WildGetMoreFieldMoves
	const_def
	const WILD_HEADBUTT_F ; 0
	const WILD_FLASH_F    ; 1
	const WILD_CHARM_F    ; 2
; wWildRepel (see engine/overworld/wildauras.asm)
	const_def 1
	const WILD_USING_REPEL  ; 1
	const WILD_USING_CHARM  ; 2
	const WILD_USING_FLASH  ; 3
DEF NUM_WILD_USING EQU const_value - 1

DEF WILD_RIDER_TILE     EQU (1 + NUM_WILD_MONS) * 12 ; after the player and the Pokemon
	assert $80 + WILD_RIDER_TILE + 12 <= WILDS_EXTRA_TILES
DEF WILD_FLY_MAX_HEIGHT EQU 8 ; pixels
DEF NUM_WILD_PARTICLES  EQU 14 ; see engine/overworld/wildskyanims.asm
DEF WILD_PARTICLE_SIZE  EQU 8
DEF WILD_REPEL_DISTANCE EQU 4 ; steps
DEF WILD_REPEL_MIDDLE_LEVELS EQU 10

; HEADBUTT
DEF WILD_TREE_MON         EQU -1 ; in wScriptVar, instead of an item
DEF WILD_TREE_MON_CHANCE  EQU 50 percent
DEF WILD_TREE_ITEM_CHANCE EQU 30 percent

; visible Pokemon: the lower bits of wWildMonAlert and wWildMonFriendly are for the slots, and the
; upper bits of wWildMonAlert are set if they're shiny
DEF WILD_MON_BITS EQU (1 << NUM_WILD_MONS) - 1
	assert NUM_WILD_MONS == 4
; upper bits of wWildMonFriendly: about the one that's being battled
	const_def 4
	const WILD_BATTLE_FIXED_F  ; 4: it was visible, so it's already known if it's shiny
	const WILD_BATTLE_SHINY_F  ; 5
	const WILD_BATTLE_ASLEEP_F ; 6: it was surprised (see engine/overworld/wildtricks.asm)
; Attack and Defense DVs of shiny Pokemon (see CheckShininess)
DEF WILD_SHINY_MASK EQU %00101111
DEF WILD_SHINY_DVS  EQU %00101010
DEF SHINY_CHARM_REROLLS EQU 2 ; more chances with the SHINY_CHARM, as in the official games

; campfire (see engine/overworld/wildcampfire.asm)
DEF WILD_CAMPFIRE_LIT_F EQU 7 ; in wWildCampfireFlags
; where it is, in the same byte; for caves, bits 4 and 5 are the floor
DEF WILD_CAMPFIRE_SURFACE     EQU 0 << 2
DEF WILD_CAMPFIRE_UNDERGROUND EQU 1 << 2
DEF WILD_CAMPFIRE_SKY         EQU 2 << 2
DEF WILD_CAMPFIRE_CAVE        EQU 3 << 2
DEF WILD_CAMPFIRE_LAYER_MASK  EQU %00111100
DEF WILD_CAMPFIRE_TILE  EQU $64 ; in VRAM bank 0
DEF WILD_WAKE_UP_HOUR   EQU 6
DEF WILD_SHADOW_TILE    EQU $6e ; after the campfire: shadows of clouds

; small animations (see engine/overworld/wildeffects.asm)
DEF NUM_WILD_EFFECT_PARTICLES EQU 14
DEF WILD_EFFECT_PARTICLE_SIZE EQU 8
DEF WILD_RIPE_BERRY_TILE EQU $60 ; in VRAM bank 0, before WILD_CAMPFIRE_TILE: berries in each of the three colors
DEF WILD_SMOKE_TILE           EQU $77 ; in VRAM bank 0, before WILD_WEATHER_TILE

; pages of the crafting menu (see engine/overworld/wildcraft.asm)
DEF NUM_CRAFT_PAGES EQU 5
DEF SKY_MAP EQU ITEM_32 ; it's never in the bag: making it sets WILD_SKY_MAP_F

; harvesting (see engine/overworld/wildharvest.asm)
	const_def
	const HARVEST_CUT   ; 0
	const HARVEST_SMASH ; 1
	const HARVEST_DIG   ; 2
DEF NUM_HARVEST_TOOLS EQU const_value
DEF HARVEST_TOOL_MASK EQU %1111
; what kind of Pokemon a field move is as good as, and how large something is that it can harvest
; (see engine/overworld/wildstages.asm)
	const_def 1
	const STAGE_FIRST  ; 1
	const STAGE_MIDDLE ; 2
	const STAGE_LAST   ; 3
DEF NUM_STAGES EQU const_value - 1
DEF HARVEST_SMALL  EQU STAGE_FIRST
DEF HARVEST_MEDIUM EQU STAGE_MIDDLE
DEF HARVEST_LARGE  EQU STAGE_LAST
DEF NUM_WILD_HARVESTS EQU 20 ; how many harvested places the game remembers
DEF HARVEST_PICKED    EQU $3f ; as the place of a harvest: the tree is still there, without its apricorn
DEF HARVEST_SHAKEN    EQU $3e ; likewise, after HEADBUTT
DEF HARVEST_FOSSIL    EQU -1 ; instead of an item: a Pokemon
DEF HARVEST_SUMMIT    EQU -2 ; likewise

; berry trees (see engine/overworld/wildberries.asm)
DEF NUM_WILD_BERRY_PICKS   EQU 8 ; how many picked trees the game remembers
DEF NUM_WILD_BERRIES       EQU 8 ; per biome
DEF WILD_BERRY_MIN_HARVEST EQU 2
DEF WILD_BERRY_MAX_HARVEST EQU 5
; The world is divided in cells of 8x8 blocks, with at most one tree each, in a corner. So
; there's never more than one on the screen, which has a single palette for its berries.
DEF WILD_BERRY_CELL_SIZE   EQU 8
DEF WILD_BERRY_SPOTS_WIDTH EQU 3 ; size of that corner

; what the player can build (see engine/overworld/wildbuild.asm)
	const_def 1
	const BUILD_FENCE        ; 1
	const BUILD_GATE         ; 2 (a stone wall in the first version. See WildReturnOldBuilds)
	const BUILD_HEDGE        ; 3
	const BUILD_DIRT_PATH    ; 4
	const BUILD_STONE_PATH   ; 5
	const BUILD_WOOD_FLOOR   ; 6
; In the first version, 7 to 10 were furniture (see WildReturnOldBuilds).
DEF OLD_NUM_BUILDS EQU const_value - 1
	const BUILD_GARDEN       ; 7
	const BUILD_SPROUTS      ; 8: what a garden with a berry looks like (see engine/overworld/wildgarden.asm).
	const BUILD_BERRY_BUSH   ; 9: These two are only in wWildBuildGrid.
	const BUILD_LAMP         ; 10
DEF NUM_BUILDS EQU const_value - 1 ; those that sWildBuilds can have
	assert NUM_BUILDS < 1 << 6
; Parts of houses (see engine/overworld/wildhouse.asm). In sWildBuilds, there are these four for each
; HOUSE_* style; elsewhere, the first four stand for all styles.
DEF FIRST_BUILD_PART EQU const_value
	const BUILD_ROOF         ; 11
	const BUILD_WALL         ; 12
	const BUILD_WINDOW       ; 13
	const BUILD_DOOR         ; 14
DEF NUM_HOUSE_PARTS EQU const_value - FIRST_BUILD_PART
; how houses are built (see gfx/tilesets/wilds.png). Each biome has one of these.
	const_def
	const HOUSE_CLAY_TILES ; 0
	const HOUSE_SANDSTONE  ; 1
	const HOUSE_SNOWY_LOGS ; 2
DEF NUM_HOUSE_STYLES EQU const_value
DEF BUILD_PARTS_END EQU FIRST_BUILD_PART + NUM_HOUSE_STYLES * NUM_HOUSE_PARTS
	assert BUILD_PARTS_END <= 1 << 6
; After the parts, as sWildBuilds of older versions has all numbers up to here.
	const_def BUILD_PARTS_END
	const BUILD_TELEPORT_PAD ; 23 (see engine/overworld/wildpads.asm)
	assert BUILD_TELEPORT_PAD < 1 << 6
DEF FIRST_BUILD_FURNITURE EQU const_value
; furniture, only for inside of houses
	const BUILD_TABLE
	const BUILD_STOOL
	const BUILD_BED
	const BUILD_PC
	const BUILD_LINK_MACHINE
	const BUILD_BOOKSHELF
	const BUILD_TV
	const BUILD_FRIDGE
	const BUILD_RED_RUG
	const BUILD_BLUE_RUG
	const BUILD_GREEN_RUG
	const BUILD_PLANT
	const BUILD_CACTUS
	const BUILD_FLOWERS
DEF NUM_FURNITURE   EQU const_value - FIRST_BUILD_FURNITURE
	assert NUM_FURNITURE < 1 << 4
; only for wWildBuildPiece: these take things back
DEF FIRST_BUILD_REMOVAL EQU const_value
	const BUILD_REMOVE
	const BUILD_REMOVE_HOUSE
DEF NUM_BUILD_ITEMS EQU const_value - 1
DEF NUM_WILD_BUILDS EQU 1000 ; pieces in the world
DEF WILD_PAGES_SIZE EQU NUM_WILD_BUILDS / 4 ; the pages of all their coordinates (see WildGetEntryPage)
DEF WILD_WORLD_CHECK_VALUE EQU $5857
rsreset
DEF WILD_BUILD_KIND rb ; BUILD_* << 2, with bit 0: right half of the block, bit 1: lower half; or 0
DEF WILD_BUILD_X    rb ; block coordinates in the world
DEF WILD_BUILD_Y    rb
DEF WILD_BUILD_LENGTH EQU _RS
DEF WILD_BUILDS_CHECK_VALUE EQU $5742
; berries in the player's gardens
DEF NUM_WILD_CROPS EQU 64
rsreset
DEF WILD_CROP_CELL rb ; bits 0-1: like WILD_BUILD_KIND, 2-3: page, 7: there's one here
DEF WILD_CROP_X    rb ; block coordinates in the world
DEF WILD_CROP_Y    rb
DEF WILD_CROP_ITEM rb
DEF WILD_CROP_DAY  rb ; wCurDay when it was planted, or WILD_CROP_RIPE
DEF WILD_CROP_LENGTH EQU _RS
DEF WILD_CROP_RIPE EQU $ff
DEF NUM_WILD_CROP_KINDS EQU 10 ; berries
DEF NUM_WILD_RIPE_CROPS EQU 28 ; at most, that have colored berries in an area
DEF WILD_CROP_DAYS EQU 2 ; until it's ripe
DEF WILD_CROP_MIN_HARVEST EQU 3 ; up to 3 more
DEF WILD_CROPS_CHECK_VALUE EQU $4743
; teleport pads
DEF NUM_WILD_PADS EQU 16
rsreset
DEF WILD_PAD_CELL rb ; bits 0-1: like WILD_BUILD_KIND, 2-3: page, 7: there's one here
DEF WILD_PAD_X    rb ; block coordinates in the world
DEF WILD_PAD_Y    rb
DEF WILD_PAD_NAME rb NAME_LENGTH
DEF WILD_PAD_LENGTH EQU _RS
DEF WILD_PADS_CHECK_VALUE EQU $4450
DEF MAX_BUILD_MATERIAL EQU 999
DEF MAX_YARD_SIZE EQU 20 ; wild Pokemon don't appear between fences that are at most this far away
DEF MAX_WILD_PEN_DAYS EQU 3 ; what Pokemon in a yard gather waits this long
DEF WILD_WOOD_PER_TREE  EQU 3
DEF WILD_STONE_PER_ROCK EQU 3
; wWildBuildFlags
	const_def
	const WILD_BUILD_BUSY_F   ; 0: the script that runs belongs to the building mode
	const WILD_BUILD_FAILED_F ; 1: there weren't enough tiles or skins for all pieces
	const WILD_BUILD_SHOWN_F  ; 2: there are pieces in the current area
; wWildDungeonType while the player is in a house: wWildDungeonX and Y are the coordinates in front of it
DEF WILD_IN_HOUSE   EQU $ff
DEF WILD_LEFT_HOUSE EQU $fe

; houses (see engine/overworld/wildhouse.asm). Inside, a part of the building is a block.
DEF HOUSE_ROOM_WIDTH  EQU WILDS_HOUSE_WIDTH * 2 ; cells
DEF HOUSE_ROOM_HEIGHT EQU WILDS_HOUSE_HEIGHT * 2
DEF NUM_HOUSE_BLOCKS  EQU 41 ; different ones in a room, with the empty one
DEF MAX_HOUSE_DOORS   EQU 8  ; in a room
DEF MAX_WILD_DOORS    EQU 10 ; in wWildDoors
DEF NUM_WILD_FURNITURE EQU NUM_WILD_BUILDS ; the same, for WildGetEntryPage
rsreset
DEF WILD_FURNITURE_X    rb ; block coordinates in the world. Each cell of these is four cells in the room.
DEF WILD_FURNITURE_Y    rb
DEF WILD_FURNITURE_KIND rb ; bits 0-1: cell in this block from the left, 2-3: from above, 4-7: which one, from 1 up; or 0
DEF WILD_FURNITURE_LENGTH EQU _RS
DEF WILD_HOUSES_SIZE EQU NUM_WILD_FURNITURE * WILD_FURNITURE_LENGTH + 2 * 2 + WILD_BUILD_LENGTH + 2 * WILD_FURNITURE_LENGTH ; see sWildFurniture
DEF WILD_HOUSES_CHECK_VALUE EQU $4854
; In the first version with houses, there was a list of them instead, with the furniture in fixed rooms.
DEF OLD_WILD_HOUSES_CHECK_VALUE EQU $4853
DEF NUM_OLD_HOUSE_SIZES   EQU 3
DEF NUM_OLD_WILD_HOUSES   EQU 16
DEF OLD_HOUSE_ROOM_SIZE   EQU 12 * 8
DEF OLD_WILD_HOUSE_LENGTH EQU 4 + OLD_HOUSE_ROOM_SIZE
DEF OLD_WILD_HOUSES_SIZE  EQU NUM_OLD_WILD_HOUSES * OLD_WILD_HOUSE_LENGTH + 3

; Fences and gates have the palette of the ground, except for PAL_BG_ROOF and PAL_BG_GREEN (see
; WildSetFenceGround). They're drawn for each color that is the ground's background.
	const_def
	const FENCE_ART_GROUND_0 ; 0
	const FENCE_ART_GROUND_1 ; 1
	const FENCE_ART_GROUND_2 ; 2
DEF NUM_FENCE_ARTS EQU const_value
	const PLANT_ART_GRASS       ; 3: these are only for gardens
	const PLANT_ART_DEEP_FOREST ; 4
DEF NUM_PLANT_ARTS EQU const_value
DEF HOUSE_STYLE_SKINS EQU 3 ; roof, wall, and one for window and door
; looks of cells in the keys of WildFindBuildCopy, other than BUILD_*
; Pieces without a look of their own have their BUILD_* instead.
DEF BUILD_LOOK_GARDEN EQU $20 ; + (FENCE_ART_* - 1) * 3 + BUILD_* - BUILD_GARDEN; it's BUILD_* for FENCE_ART_GROUND_0
	assert BUILD_LOOK_GARDEN > NUM_BUILDS && BUILD_LOOK_GARDEN > BUILD_TELEPORT_PAD
	assert BUILD_LOOK_GARDEN + (NUM_PLANT_ARTS - 1) * 3 <= BUILD_LOOK_GREEN_GATE
; on the ground of grassland, forest or deep forest, whose colors aren't in the palette of the fence
DEF BUILD_LOOK_GREEN_GATE  EQU $2c ; + 1 if the fence goes up and down
DEF BUILD_LOOK_GREEN_LAMP  EQU $2e
DEF BUILD_LOOK_GREEN_FENCE EQU $30 ; + mask of the neighbors
DEF BUILD_LOOK_FENCE EQU $40 ; + FENCE_ART_* << 4 + mask of the neighbors
DEF BUILD_LOOK_GATE  EQU BUILD_LOOK_FENCE + NUM_FENCE_ARTS << 4 ; + FENCE_ART_* << 1, + 1 if the fence goes up and down
DEF BUILD_LOOK_LAMP  EQU $78 ; + FENCE_ART_* << 1
	assert BUILD_LOOK_LAMP >= BUILD_LOOK_GATE + NUM_FENCE_ARTS * 2 && BUILD_LOOK_LAMP + NUM_FENCE_ARTS * 2 <= $80
DEF BUILD_LOOK_HOUSE EQU $80 ; + style * NUM_HOUSE_LOOKS + one of these:
DEF HOUSE_LOOK_ROOF   EQU 0  ; + mask
DEF HOUSE_LOOK_WALL   EQU 16 ; + mask
DEF HOUSE_LOOK_WINDOW EQU 32 ; + the upper two bits of the mask
DEF HOUSE_LOOK_DOOR   EQU 36
DEF NUM_HOUSE_LOOKS   EQU 37
	assert BUILD_LOOK_HOUSE + NUM_HOUSE_STYLES * NUM_HOUSE_LOOKS <= $100
; in wWildSkinAttributes: the piece only stops others than the player. The GBC doesn't use that bit.
DEF BUILD_GATE_F EQU B_OAM_PAL1

; inside: cells of the furniture, in the order of WildFurniture
	const_def 1
	const ROOM_TABLE_1     ; 1
	const ROOM_TABLE_2     ; 2
	const ROOM_TABLE_3     ; 3
	const ROOM_TABLE_4     ; 4
	const ROOM_STOOL       ; 5
	const ROOM_BED_1       ; 6
	const ROOM_BED_2       ; 7
	const ROOM_PC_1        ; 8
	const ROOM_PC_2        ; 9
	const ROOM_LINK        ; 10
	const ROOM_BOOKSHELF_1 ; 11
	const ROOM_BOOKSHELF_2 ; 12
	const ROOM_BOOKSHELF_3 ; 13
	const ROOM_BOOKSHELF_4 ; 14
	const ROOM_TV_1        ; 15
	const ROOM_TV_2        ; 16
	const ROOM_FRIDGE_1    ; 17
	const ROOM_FRIDGE_2    ; 18
DEF FIRST_ROOM_RUG EQU const_value
	const ROOM_RED_RUG     ; 19
	const ROOM_BLUE_RUG    ; 20
	const ROOM_GREEN_RUG   ; 21
DEF NUM_ROOM_RUGS EQU const_value - FIRST_ROOM_RUG
	const ROOM_PLANT_1     ; 22
	const ROOM_PLANT_2     ; 23
	const ROOM_CACTUS_1    ; 24
	const ROOM_CACTUS_2    ; 25
	const ROOM_FLOWERS     ; 26
; the room itself
	const ROOM_NOTHING     ; 27
	const ROOM_WALL        ; 28
	const ROOM_WINDOW      ; 29
	const ROOM_FLOOR       ; 30
	const ROOM_MAT         ; 31
DEF NUM_ROOM_CELLS EQU const_value - 1

; flags in WildFurniture
	const_def
	shift_const FURNITURE_AT_WALL

; more fences and gates, then more lamps, then more gardens, and then the fence, gate and lamp for green ground
DEF GREEN_BUILD_SKIN EQU NUM_BUILDS + NUM_HOUSE_STYLES * HOUSE_STYLE_SKINS + (NUM_FENCE_ARTS - 1) * 3 + (NUM_PLANT_ARTS - 1) * 3 + 1
DEF PAD_BUILD_SKIN EQU GREEN_BUILD_SKIN + 3 ; it's WILDS_PAD_SKIN, which isn't after the others
DEF NUM_BUILD_SKINS EQU PAD_BUILD_SKIN
; pieces of the area in wWildBuildGrid: a byte for each cell, 64 per row
DEF WILD_BUILD_GRID_WIDTH EQU 64
DEF WILD_BUILD_GRID_HEIGHT EQU (WILDS_BUFFER_SIZE + 2) * 2 - 1 ; there's no room for the last row, which nothing needs
DEF WILD_BUILD_GRID_SIZE  EQU WILD_BUILD_GRID_HEIGHT * WILD_BUILD_GRID_WIDTH

; weather (see engine/overworld/wildweather.asm)
	const_def
	const WILD_WEATHER_CLEAR     ; 0
	const WILD_WEATHER_RAIN      ; 1
	const WILD_WEATHER_SNOW      ; 2
	const WILD_WEATHER_SANDSTORM ; 3
	const WILD_WEATHER_SUN       ; 4
	const WILD_WEATHER_SEA       ; 5; bubbles on the sea floor
DEF NUM_WILD_WEATHERS EQU const_value

; wWildWetWeather
	const_def
	const WILD_FRONT_NONE  ; 0
	const WILD_FRONT_STORM ; 1: rain, snow or a sandstorm
	const WILD_FRONT_HEAT  ; 2: the same, but strong sunlight in the desert by day
DEF WILD_WEATHER_CHANCE    EQU 40 ; out of 256, for every 8 minutes and region
DEF WILD_WEATHER_DELAY     EQU 5 ; half seconds
DEF WILD_MUSIC_DELAY       EQU 8 ; likewise: how long the player has to stay in a biome to hear its music
DEF WILD_WEATHER_PARTICLES EQU 36
DEF WILD_BUBBLES           EQU 20
DEF WILD_WEATHER_TILE      EQU $78 ; in VRAM bank 0

; The player can't dive where the sea floor would be smaller than this.
DEF WILDS_MIN_SEA_BLOCKS   EQU 25

; block IDs in data/tilesets/wilds_sea_metatiles.bin (see engine/overworld/wildsea.asm)
; 1 to 14 are a mask of the open corners, like WILDS_SHORE.
DEF WILDS_SEA_ROCK         EQU $17 ; not $00, which stands for the border block
DEF WILDS_SEA_FLOOR        EQU $0f
DEF WILDS_SEA_RIPPLES      EQU $10
DEF WILDS_SEA_WEED         EQU $11
DEF WILDS_SEA_SPARSE_WEED  EQU $12
DEF WILDS_SEA_CORAL        EQU $13
DEF WILDS_SEA_BOULDER      EQU $14
DEF WILDS_SEA_CLAM         EQU $15 ; the empty one is next
DEF WILDS_SEA_ENTRANCE     EQU $18

; other block IDs in data/tilesets/wilds_grotto_metatiles.bin (see WildMakeSky)
DEF GROTTO_PILLAR          EQU $18 ; on the rock
DEF GROTTO_BOULDER         EQU $19
DEF GROTTO_CRYSTALS        EQU $1a ; three kinds
DEF GROTTO_LIGHT           EQU $20 ; + mask of the corners below the lagoon
DEF GROTTO_BRIGHT          EQU $30 ; from here on, everything is below the lagoon
DEF GROTTO_LAGOON_ROCKS    EQU $31
DEF GROTTO_LIT_WEED        EQU $32
DEF GROTTO_LIT_SPARSE_WEED EQU $33
DEF GROTTO_LIT_CRYSTALS    EQU $34
DEF GROTTO_BIG_ROCK        EQU $35 ; below the same one in the lagoon

; dungeons (see engine/overworld/wilddungeons.asm)
	const_def
	const DUNGEON_CAVE      ; 0
	const DUNGEON_ICE_CAVE  ; 1
	const DUNGEON_LAVA_CAVE ; 2
	const DUNGEON_RUINS     ; 3: on the sea floor
DEF NUM_DUNGEON_TYPES EQU const_value

DEF DUNGEON_MIN_FLOORS EQU 2 ; or one more
DEF DUNGEON_FLOOR_LEVELS EQU 3 ; how much stronger the wild Pokemon get per floor

; chance of an entrance, out of 256
DEF WILDS_SEA_ENTRANCE_CHANCE   EQU 2   ; for the sea floor, without seaweed

; block IDs of all dungeon tilesets
; 1 to 15 are a mask of the corners in the rock, like WILDS_CLIFF_BLOCKS.
DEF DUNGEON_ROCK        EQU $0f
DEF DUNGEON_FLOOR       EQU $10
DEF DUNGEON_ROUGH_FLOOR EQU $11
DEF DUNGEON_BOULDER     EQU $12
DEF DUNGEON_STAIRS_UP   EQU $13
DEF DUNGEON_STAIRS_DOWN EQU $14
DEF DUNGEON_SPECIAL     EQU $15 ; pebbles, ice, lava or seaweed
DEF DUNGEON_VEIN        EQU $16 ; at the bottom of dungeons without a lair
DEF DUNGEON_LAIR_BLOCKS EQU $17 ; only in data/wild/lairs.asm; each tileset has others

; the underground, in place of a second floor (see engine/overworld/wildunderground.asm)
	const_def
	const UNDERGROUND_ROCK    ; 0
	const UNDERGROUND_ICE     ; 1
	const UNDERGROUND_LAVA    ; 2
	const UNDERGROUND_JUNGLE  ; 3
	const UNDERGROUND_SPRING  ; 4
	const UNDERGROUND_DESERT  ; 5
	const UNDERGROUND_CRYSTAL ; 6
	const UNDERGROUND_SWAMP   ; 7
DEF NUM_UNDERGROUND_COMMON_BIOMES EQU const_value
	const UNDERGROUND_PRIMAL  ; 8 (only one room)
	const UNDERGROUND_ACID    ; 9 (in place of some of the common ones)
DEF NUM_UNDERGROUND_BIOMES EQU const_value
	assert BIOME_UNDERGROUND + NUM_UNDERGROUND_BIOMES == BIOME_PRIMAL_WATER

DEF UNDERGROUND_FLOOR         EQU 2 ; wWildDungeonFloor; the lairs are below it
DEF MAX_UNDERGROUND_ENTRANCES EQU 8 ; per area

; wWildNextState (see home/wild_next_area.asm)
	const_def
	const WILD_NEXT_NONE      ; 0
	const WILD_NEXT_PAUSED    ; 1
	const WILD_NEXT_WORKING   ; 2
	const WILD_NEXT_FINISHING ; 3: like that, but without pauses
	const WILD_NEXT_READY     ; 4
	const WILD_NEXT_TAKEN     ; 5: the player has just entered it
DEF UNDERGROUND_CAVERN_LEVELS EQU 3 ; how much stronger Pokemon are in giant caverns

; block IDs of all underground tilesets
; The first ones are the same as in dungeons, for the rock between the rooms. They are the same in all
; tilesets.
DEF UNDERGROUND_BIOME_BLOCKS EQU $20 ; plus DUNGEON_*: likewise, for the rooms
DEF UNDERGROUND_FIRST_PROP   EQU $37
DEF UNDERGROUND_NUM_PROPS    EQU 5   ; four and the boulder
DEF UNDERGROUND_DETAIL       EQU $3b
DEF UNDERGROUND_POOL_BLOCKS  EQU $40 ; plus a mask of the corners
DEF UNDERGROUND_GRASS_BLOCKS EQU $50 ; likewise
DEF UNDERGROUND_LIGHT_BLOCKS EQU $60 ; likewise, for bare ground in the light from above
DEF UNDERGROUND_LIT_SPECIAL  EQU $70 ; UNDERGROUND_BIOME_BLOCKS + DUNGEON_SPECIAL and
DEF UNDERGROUND_LIT_DETAIL   EQU $71 ; UNDERGROUND_DETAIL, all in the light
; not in the primeval cave:
DEF UNDERGROUND_PIT_BLOCKS   EQU $72 ; plus a mask of the corners that aren't in the pit, minus 1
DEF UNDERGROUND_PIT_TREASURE EQU $80 ; at the bottom

; legendary Pokemon (see engine/overworld/wildlegends.asm)
	const_def
	const LEGEND_ARTICUNO ; 0
	const LEGEND_ZAPDOS   ; 1
	const LEGEND_MOLTRES  ; 2
	const LEGEND_MEWTWO   ; 3
	const LEGEND_LUGIA    ; 4
	const LEGEND_RAIKOU   ; 5
	const LEGEND_ENTEI    ; 6
	const LEGEND_SUICUNE  ; 7
	const LEGEND_MEW      ; 8
DEF NUM_WILD_LEGENDS EQU const_value

; the lairs below dungeons, and who lives there (see WildLairLegends)
	const_def
	const LAIR_ICE     ; 0 Suicune
	const LAIR_CAVE    ; 1 Raikou
	const LAIR_LAVA    ; 2 Entei
	const LAIR_FAR     ; 3 Mewtwo
DEF NUM_UNDERGROUND_LAIRS EQU const_value ; the other one is in the ruins
	const LAIR_RUINS   ; 4 Lugia
DEF NUM_WILD_LAIRS EQU const_value

; WildCheckHoOh return values
	const_def
	const HO_OH_AWAY  ; 0
	const HO_OH_HERE  ; 1
	const HO_OH_WAITS ; 2: until the player has the three beasts

DEF WILD_LEGEND_CAUGHT EQU -1 ; in wWildLegends
DEF WILD_LEGEND_DAYS   EQU 3
DEF WILD_LAIR_DISTANCE     EQU 80 ; blocks from the camp
DEF WILD_FAR_LAIR_DISTANCE EQU 144 ; for Mewtwo
DEF WILD_LAIR_TRIES        EQU 1  ; dungeons of a type in vain before one has a lair for sure
DEF WILD_OTHER_LAIR_TRIES  EQU 4  ; caves before one has the lair of another type
DEF WILD_LAIR_MON_X     EQU 16 ; map coordinates
DEF WILD_LAIR_MON_Y     EQU 14
DEF WILD_LAIR_MON_RANGE EQU 5  ; steps from the player
DEF WILD_LAIR_STAIRS_X  EQU 8  ; block above the stairs, where the player arrives
DEF WILD_LAIR_STAIRS_Y  EQU 10

; the pavilion of Mew above the clouds (see engine/overworld/wildsky.asm). Its place depends on
; the seed: WildGetPavilionOffset has to be added to these.
DEF SKY_PAVILION_X      EQU 249 ; block coordinates in the world
DEF SKY_PAVILION_Y      EQU 211
DEF SKY_PAVILION_WIDTH  EQU 20
DEF SKY_PAVILION_HEIGHT EQU 25
DEF SKY_PAVILION_AREA_X EQU 240 ; first of 2x2 areas
DEF SKY_PAVILION_AREA_Y EQU 208
DEF SKY_MEW_AREA_X      EQU 0
DEF SKY_MEW_AREA_Y      EQU 208
DEF SKY_MEW_X           EQU 6 ; map coordinates
DEF SKY_MEW_Y           EQU 14

; the shrines above the clouds (see engine/overworld/wildskyshrine.asm)
DEF NUM_WILD_SKY_SHRINES EQU 3 ; of LEGEND_ARTICUNO, ZAPDOS and MOLTRES
DEF SKY_SHRINE_BLOCKS    EQU $e0 ; 4x4 blocks
DEF SKY_SHRINE_MON_X     EQU 15 ; map coordinates
DEF SKY_SHRINE_MON_Y     EQU 13

DEF SKY_FEATHER         EQU $62 ; block IDs in data/tilesets/wilds_sky_metatiles.bin

; for a block hash, up to these
DEF DUNGEON_BOULDER_HASH EQU 26
DEF DUNGEON_ROUGH_HASH   EQU 70
DEF DUNGEON_SPECIAL_HASH EQU 110
DEF DUNGEON_WEED_HASH    EQU 130 ; in the ruins

; Celebi's shrine (see engine/overworld/wildshrine.asm)
DEF WILDS_SHRINE_TREES  EQU WILDS_BIOME_BLOCKS + BIOME_FOREST * NUM_WILDS_BIOME_BLOCKS + WILDS_TREES
DEF WILDS_SHRINE_GROUND EQU WILDS_BIOME_BLOCKS + BIOME_FOREST * NUM_WILDS_BIOME_BLOCKS + WILDS_GROUND
DEF WILD_SHRINE_DISTANCE  EQU 6 * WILDS_AREA_SIZE ; from the camp's area
DEF WILD_SHRINE_HASH_MASK EQU %11 ; one in four areas with room for it...
DEF WILD_SHRINE_TRIES     EQU 4   ; ...or the one after this many
; wWildShrineFlags
	const_def
	const WILD_SHRINE_FOUND_F  ; 0
	const WILD_CELEBI_CAUGHT_F ; 1
	const WILD_SKY_MAP_F       ; 2: the map shows the pavilion of Mew
	const WILD_SKY_OPEN_F      ; 3: it isn't hidden in clouds anymore

; for the hash of a corner
DEF DUNGEON_GAP_HASH  EQU 56 ; a gap in the wall between two cells of the maze
DEF DUNGEON_ROOM_HASH EQU 50 ; no walls around a cell

; shortcuts of the SELECT menu (see engine/overworld/select_menu.asm)
	const_def
	const READY_UP    ; 0
	const READY_LEFT  ; 1
	const READY_RIGHT ; 2
	const READY_DOWN  ; 3
DEF NUM_READY_SLOTS EQU const_value
DEF READY_ITEM EQU $ff ; instead of a MONMENUITEM_*
; wReadyMode
	const_def
	const READY_MODE_USE      ; 0
	const READY_MODE_CHANGE   ; 1
	const READY_MODE_REGISTER ; 2: from the bag
; wReadyList
	const_def
	const READY_LIST_NOTHING ; 0
	const READY_LIST_ITEM    ; 1
	const READY_LIST_MON     ; 2

; popups for fast field moves (see engine/overworld/wildpopup.asm)
DEF NUM_WILD_POPUPS  EQU 3 ; in the list
DEF WILD_POPUP_CROP_F EQU 7 ; instead of a quantity: days until the plant is ripe
DEF WILD_POPUP_CROP  EQU 1 << WILD_POPUP_CROP_F
DEF WILD_POPUP_LINES EQU 28 ; height in pixels
DEF LCD_HIDE_POPUP   EQU 1 ; for hLCDCPointer, instead of a register
