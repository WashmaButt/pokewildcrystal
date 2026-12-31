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

TilesetPokecenterPalMap:
INCLUDE "gfx/tilesets/pokecenter_palette_map.asm"

TilesetPlayersHousePalMap: ; inside of the player's houses (see engine/overworld/wildhouse.asm)
INCLUDE "gfx/tilesets/players_house_palette_map.asm"

TilesetGatePalMap:
INCLUDE "gfx/tilesets/gate_palette_map.asm"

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

TilesetWildsSkyJunglePalMap:
INCLUDE "gfx/tilesets/wilds_sky_jungle_palette_map.asm"
	assert @ - TilesetWildsSkyJunglePalMap == $100
INCLUDE "gfx/tilesets/wilds_sky_jungle_aliases.asm"

TilesetWildsSkyMagnetPalMap:
INCLUDE "gfx/tilesets/wilds_sky_magnet_palette_map.asm"
	assert @ - TilesetWildsSkyMagnetPalMap == $100
INCLUDE "gfx/tilesets/wilds_sky_magnet_aliases.asm"

TilesetWildsSkyIcePalMap:
INCLUDE "gfx/tilesets/wilds_sky_ice_palette_map.asm"
	assert @ - TilesetWildsSkyIcePalMap == $100
INCLUDE "gfx/tilesets/wilds_sky_ice_aliases.asm"

TilesetWildsSkyStormPalMap:
INCLUDE "gfx/tilesets/wilds_sky_storm_palette_map.asm"
	assert @ - TilesetWildsSkyStormPalMap == $100
INCLUDE "gfx/tilesets/wilds_sky_storm_aliases.asm"

TilesetWildsSkyFirePalMap:
INCLUDE "gfx/tilesets/wilds_sky_fire_palette_map.asm"
	assert @ - TilesetWildsSkyFirePalMap == $100
INCLUDE "gfx/tilesets/wilds_sky_fire_aliases.asm"

TilesetWildsSkyShrineIcePalMap:
INCLUDE "gfx/tilesets/wilds_sky_shrine_ice_palette_map.asm"
	assert @ - TilesetWildsSkyShrineIcePalMap == $100
INCLUDE "gfx/tilesets/wilds_sky_shrine_ice_aliases.asm"

TilesetWildsSkyShrineStormPalMap:
INCLUDE "gfx/tilesets/wilds_sky_shrine_storm_palette_map.asm"
	assert @ - TilesetWildsSkyShrineStormPalMap == $100
INCLUDE "gfx/tilesets/wilds_sky_shrine_storm_aliases.asm"

TilesetWildsSkyShrineFirePalMap:
INCLUDE "gfx/tilesets/wilds_sky_shrine_fire_palette_map.asm"
	assert @ - TilesetWildsSkyShrineFirePalMap == $100
INCLUDE "gfx/tilesets/wilds_sky_shrine_fire_aliases.asm"

TilesetWildsSkyFogPalMap:
INCLUDE "gfx/tilesets/wilds_sky_fog_palette_map.asm"
	assert @ - TilesetWildsSkyFogPalMap == $100
INCLUDE "gfx/tilesets/wilds_sky_fog_aliases.asm"

TilesetWildsGrottoPalMap:
INCLUDE "gfx/tilesets/wilds_grotto_palette_map.asm"

TilesetWildsUgRockPalMap:
INCLUDE "gfx/tilesets/wilds_ug_rock_palette_map.asm"

TilesetWildsUgIcePalMap:
INCLUDE "gfx/tilesets/wilds_ug_ice_palette_map.asm"

TilesetWildsUgLavaPalMap:
INCLUDE "gfx/tilesets/wilds_ug_lava_palette_map.asm"

TilesetWildsUgJunglePalMap:
INCLUDE "gfx/tilesets/wilds_ug_jungle_palette_map.asm"

TilesetWildsUgSpringPalMap:
INCLUDE "gfx/tilesets/wilds_ug_spring_palette_map.asm"

TilesetWildsUgDesertPalMap:
INCLUDE "gfx/tilesets/wilds_ug_desert_palette_map.asm"

TilesetWildsUgCrystalPalMap:
INCLUDE "gfx/tilesets/wilds_ug_crystal_palette_map.asm"

TilesetWildsUgSwampPalMap:
INCLUDE "gfx/tilesets/wilds_ug_swamp_palette_map.asm"

TilesetWildsUgPrimalPalMap:
INCLUDE "gfx/tilesets/wilds_ug_primal_palette_map.asm"

TilesetWildsUgAcidPalMap:
INCLUDE "gfx/tilesets/wilds_ug_acid_palette_map.asm"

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
