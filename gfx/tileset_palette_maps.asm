MACRO tilepal
; used in gfx/tilesets/*_palette_map.asm
; vram bank, pals
	DEF x = OAM_BANK\1
	rept _NARG - 1
		db (x | PAL_BG_\2)
		shift
	endr
ENDM

MACRO tilealias
; For the tiles $60-$7f of some tilesets: another tile with its own palette and flips.
; tile, palette, flips
	db OAM_PAL1 | ((\1) >= $80) * OAM_BANK1 | PAL_BG_\2 | (\3)
ENDM

TilesetKantoPalMap:
INCLUDE "gfx/tilesets/kanto_palette_map.asm"

Tileset0PalMap:
TilesetJohtoPalMap:
INCLUDE "gfx/tilesets/johto_palette_map.asm"

TilesetJohtoModernPalMap:
INCLUDE "gfx/tilesets/johto_modern_palette_map.asm"

TilesetHousePalMap:
INCLUDE "gfx/tilesets/house_palette_map.asm"

TilesetPlayersHousePalMap:
INCLUDE "gfx/tilesets/players_house_palette_map.asm"

TilesetPokecenterPalMap:
INCLUDE "gfx/tilesets/pokecenter_palette_map.asm"

TilesetGatePalMap:
INCLUDE "gfx/tilesets/gate_palette_map.asm"

TilesetPortPalMap:
INCLUDE "gfx/tilesets/port_palette_map.asm"

TilesetLabPalMap:
INCLUDE "gfx/tilesets/lab_palette_map.asm"

TilesetFacilityPalMap:
INCLUDE "gfx/tilesets/facility_palette_map.asm"

TilesetMartPalMap:
INCLUDE "gfx/tilesets/mart_palette_map.asm"

TilesetMansionPalMap:
INCLUDE "gfx/tilesets/mansion_palette_map.asm"

TilesetGameCornerPalMap:
INCLUDE "gfx/tilesets/game_corner_palette_map.asm"

TilesetEliteFourRoomPalMap:
INCLUDE "gfx/tilesets/elite_four_room_palette_map.asm"

TilesetTraditionalHousePalMap:
INCLUDE "gfx/tilesets/traditional_house_palette_map.asm"

TilesetTowerPalMap:
INCLUDE "gfx/tilesets/tower_palette_map.asm"

TilesetCavePalMap:
TilesetDarkCavePalMap:
INCLUDE "gfx/tilesets/cave_palette_map.asm"

TilesetParkPalMap:
INCLUDE "gfx/tilesets/park_palette_map.asm"

TilesetRuinsOfAlphPalMap:
TilesetBetaWordRoomPalMap:
TilesetHoOhWordRoomPalMap:
TilesetKabutoWordRoomPalMap:
TilesetOmanyteWordRoomPalMap:
TilesetAerodactylWordRoomPalMap:
INCLUDE "gfx/tilesets/ruins_of_alph_palette_map.asm"

TilesetRadioTowerPalMap:
INCLUDE "gfx/tilesets/radio_tower_palette_map.asm"

TilesetTrainStationPalMap:
INCLUDE "gfx/tilesets/train_station_palette_map.asm"

TilesetUndergroundPalMap:
INCLUDE "gfx/tilesets/underground_palette_map.asm"

TilesetChampionsRoomPalMap:
INCLUDE "gfx/tilesets/champions_room_palette_map.asm"

TilesetLighthousePalMap:
INCLUDE "gfx/tilesets/lighthouse_palette_map.asm"

TilesetPlayersRoomPalMap:
INCLUDE "gfx/tilesets/players_room_palette_map.asm"

UnusedMuseumPalMap: ; unreferenced
INCLUDE "gfx/tilesets/unused_museum_palette_map.asm"

TilesetIcePathPalMap:
INCLUDE "gfx/tilesets/ice_path_palette_map.asm"

TilesetForestPalMap:
INCLUDE "gfx/tilesets/forest_palette_map.asm"

TilesetPokeComCenterPalMap:
INCLUDE "gfx/tilesets/pokecom_center_palette_map.asm"

TilesetBattleTowerInsidePalMap:
INCLUDE "gfx/tilesets/battle_tower_inside_palette_map.asm"

TilesetBattleTowerOutsidePalMap:
INCLUDE "gfx/tilesets/battle_tower_outside_palette_map.asm"

TilesetWildsPalMap: ; unused (see engine/tilesets/wilds_tiles.asm)

TilesetWildsSeaPalMap:
INCLUDE "gfx/tilesets/wilds_sea_palette_map.asm"

TilesetWildsCavePalMap:
INCLUDE "gfx/tilesets/wilds_cave_palette_map.asm"

TilesetWildsIceCavePalMap:
INCLUDE "gfx/tilesets/wilds_ice_cave_palette_map.asm"

TilesetWildsLavaCavePalMap:
INCLUDE "gfx/tilesets/wilds_lava_cave_palette_map.asm"

TilesetWildsSkyPalMap:
INCLUDE "gfx/tilesets/wilds_sky_palette_map.asm"
	assert @ - TilesetWildsSkyPalMap == $100
INCLUDE "gfx/tilesets/wilds_sky_aliases.asm"

TilesetWildsGrottoPalMap:
INCLUDE "gfx/tilesets/wilds_grotto_palette_map.asm"

TilesetWildsPavilionPalMap:
INCLUDE "gfx/tilesets/wilds_pavilion_palette_map.asm"

TilesetNavelRockPalMap:
INCLUDE "gfx/tilesets/navel_rock_palette_map.asm"

TilesetWildsRuinsPalMap:
INCLUDE "gfx/tilesets/wilds_ruins_palette_map.asm"

MapGroupPalettes: ; unreferenced
; entries correspond to MAPGROUP_* constants
rept NUM_MAP_GROUPS
	db PAL_BG_ROOF
endr
