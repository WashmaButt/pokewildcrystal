MACRO tilecoll
; used in data/tilesets/*_collision.asm
	db COLL_\1, COLL_\2, COLL_\3, COLL_\4
ENDM


SECTION "Tileset Data 2", ROMX

TilesetPokecenterGFX::
INCBIN "gfx/tilesets/pokecenter.2bpp.lz"

; The blocks of this one are made while the game runs (see engine/overworld/wildhouse.asm). The last
; tiles are the link machine.
TilesetPlayersHouseGFX::
INCBIN "gfx/tilesets/players_house.2bpp.lz"

TilesetPokecenterMeta::
INCBIN "data/tilesets/pokecenter_metatiles.bin"

TilesetPokecenterColl::
INCLUDE "data/tilesets/pokecenter_collision.asm"


SECTION "Tileset Data 5", ROMX

TilesetGateGFX::
INCBIN "gfx/tilesets/gate.2bpp.lz"

TilesetGateMeta::
INCBIN "data/tilesets/gate_metatiles.bin"

TilesetGateColl::
INCLUDE "data/tilesets/gate_collision.asm"


SECTION "Tileset Data 9", ROMX

; TilesetWildsGFX and TilesetWildsMeta are in engine/tilesets/wilds_tiles.asm.

TilesetWildsColl::
INCLUDE "data/tilesets/wilds_collision.asm"

TilesetWildsSeaGFX::
INCBIN "gfx/tilesets/wilds_sea.2bpp.lz"

TilesetWildsSeaMeta::
INCBIN "data/tilesets/wilds_sea_metatiles.bin"

TilesetWildsSeaColl::
INCLUDE "data/tilesets/wilds_sea_collision.asm"

TilesetWildsCaveGFX::
INCBIN "gfx/tilesets/wilds_cave.2bpp.lz"

TilesetWildsCaveMeta::
INCBIN "data/tilesets/wilds_cave_metatiles.bin"

TilesetWildsCaveColl::
INCLUDE "data/tilesets/wilds_cave_collision.asm"

TilesetWildsIceCaveGFX::
INCBIN "gfx/tilesets/wilds_ice_cave.2bpp.lz"

TilesetWildsIceCaveMeta::
INCBIN "data/tilesets/wilds_ice_cave_metatiles.bin"

TilesetWildsIceCaveColl::
INCLUDE "data/tilesets/wilds_ice_cave_collision.asm"

TilesetWildsLavaCaveGFX::
INCBIN "gfx/tilesets/wilds_lava_cave.2bpp.lz"

TilesetWildsLavaCaveMeta::
INCBIN "data/tilesets/wilds_lava_cave_metatiles.bin"

TilesetWildsLavaCaveColl::
INCLUDE "data/tilesets/wilds_lava_cave_collision.asm"

TilesetWildsSkyGFX::
INCBIN "gfx/tilesets/wilds_sky.2bpp.lz"

TilesetWildsPavilionColl::
INCLUDE "data/tilesets/wilds_pavilion_collision.asm"

TilesetWildsGrottoColl::
INCLUDE "data/tilesets/wilds_grotto_collision.asm"

TilesetNavelRockGFX::
INCBIN "gfx/tilesets/navel_rock.2bpp.lz"

TilesetNavelRockMeta::
INCBIN "data/tilesets/navel_rock_metatiles.bin"

TilesetNavelRockColl::
INCLUDE "data/tilesets/navel_rock_collision.asm"

TilesetWildsRuinsGFX::
INCBIN "gfx/tilesets/wilds_ruins.2bpp.lz"

TilesetWildsRuinsMeta::
INCBIN "data/tilesets/wilds_ruins_metatiles.bin"

TilesetWildsRuinsColl::
INCLUDE "data/tilesets/wilds_ruins_collision.asm"


SECTION "Tileset Data 10", ROMX

TilesetWildsPavilionGFX::
INCBIN "gfx/tilesets/wilds_pavilion.2bpp.lz"

TilesetWildsPavilionMeta::
INCBIN "data/tilesets/wilds_pavilion_metatiles.bin"

TilesetWildsGrottoGFX::
INCBIN "gfx/tilesets/wilds_grotto.2bpp.lz"

TilesetWildsGrottoMeta::
INCBIN "data/tilesets/wilds_grotto_metatiles.bin"

SkyPavilionBlocks::
	table_width SKY_PAVILION_WIDTH
INCLUDE "data/wild/sky_pavilion.asm"
	assert_table_length SKY_PAVILION_HEIGHT


SECTION "Tileset Data 11", ROMX

; the underground, made from the tiles of the other wilds tilesets
; Trees and other props are from Polished Coral, https://github.com/pkmncoraldev/polishedcoral, and
; from Black and White 3: Genesis, https://github.com/AzureKeys/PolishedBW3G

TilesetWildsUgRockGFX::
INCBIN "gfx/tilesets/wilds_ug_rock.2bpp.lz"

TilesetWildsUgRockMeta::
INCBIN "data/tilesets/wilds_ug_rock_metatiles.bin"

TilesetWildsUgRockColl::
INCLUDE "data/tilesets/wilds_ug_rock_collision.asm"

TilesetWildsUgIceGFX::
INCBIN "gfx/tilesets/wilds_ug_ice.2bpp.lz"

TilesetWildsUgIceMeta::
INCBIN "data/tilesets/wilds_ug_ice_metatiles.bin"

TilesetWildsUgIceColl::
INCLUDE "data/tilesets/wilds_ug_ice_collision.asm"

TilesetWildsUgLavaGFX::
INCBIN "gfx/tilesets/wilds_ug_lava.2bpp.lz"

TilesetWildsUgLavaMeta::
INCBIN "data/tilesets/wilds_ug_lava_metatiles.bin"

TilesetWildsUgLavaColl::
INCLUDE "data/tilesets/wilds_ug_lava_collision.asm"


SECTION "Tileset Data 12", ROMX

TilesetWildsUgSpringGFX::
INCBIN "gfx/tilesets/wilds_ug_spring.2bpp.lz"

TilesetWildsUgSpringMeta::
INCBIN "data/tilesets/wilds_ug_spring_metatiles.bin"

TilesetWildsUgSpringColl::
INCLUDE "data/tilesets/wilds_ug_spring_collision.asm"

TilesetWildsUgDesertGFX::
INCBIN "gfx/tilesets/wilds_ug_desert.2bpp.lz"

TilesetWildsUgDesertMeta::
INCBIN "data/tilesets/wilds_ug_desert_metatiles.bin"

TilesetWildsUgDesertColl::
INCLUDE "data/tilesets/wilds_ug_desert_collision.asm"

TilesetWildsUgCrystalGFX::
INCBIN "gfx/tilesets/wilds_ug_crystal.2bpp.lz"

TilesetWildsUgCrystalMeta::
INCBIN "data/tilesets/wilds_ug_crystal_metatiles.bin"

TilesetWildsUgCrystalColl::
INCLUDE "data/tilesets/wilds_ug_crystal_collision.asm"


SECTION "Tileset Data 13", ROMX

TilesetWildsUgJungleGFX::
INCBIN "gfx/tilesets/wilds_ug_jungle.2bpp.lz"

TilesetWildsUgJungleMeta::
INCBIN "data/tilesets/wilds_ug_jungle_metatiles.bin"

TilesetWildsUgJungleColl::
INCLUDE "data/tilesets/wilds_ug_jungle_collision.asm"

TilesetWildsUgSwampGFX::
INCBIN "gfx/tilesets/wilds_ug_swamp.2bpp.lz"

TilesetWildsUgSwampMeta::
INCBIN "data/tilesets/wilds_ug_swamp_metatiles.bin"

TilesetWildsUgSwampColl::
INCLUDE "data/tilesets/wilds_ug_swamp_collision.asm"

TilesetWildsUgPrimalGFX::
INCBIN "gfx/tilesets/wilds_ug_primal.2bpp.lz"

TilesetWildsUgPrimalMeta::
INCBIN "data/tilesets/wilds_ug_primal_metatiles.bin"

TilesetWildsUgPrimalColl::
INCLUDE "data/tilesets/wilds_ug_primal_collision.asm"


SECTION "Tileset Data Underground Acid", ROMX

TilesetWildsUgAcidGFX::
INCBIN "gfx/tilesets/wilds_ug_acid.2bpp.lz"

TilesetWildsUgAcidMeta::
INCBIN "data/tilesets/wilds_ug_acid_metatiles.bin"

TilesetWildsUgAcidColl::
INCLUDE "data/tilesets/wilds_ug_acid_collision.asm"


SECTION "Tileset Data Sky Kinds", ROMX
; the jungle islands and magnetic islands of PokeWilds

TilesetWildsSkyJungleGFX::
INCBIN "gfx/tilesets/wilds_sky_jungle.2bpp.lz"

TilesetWildsSkyJungleMeta::
INCBIN "data/tilesets/wilds_sky_jungle_metatiles.bin"

TilesetWildsSkyJungleColl::
INCLUDE "data/tilesets/wilds_sky_jungle_collision.asm"

TilesetWildsSkyMagnetGFX::
INCBIN "gfx/tilesets/wilds_sky_magnet.2bpp.lz"

TilesetWildsSkyMagnetMeta::
INCBIN "data/tilesets/wilds_sky_magnet_metatiles.bin"

TilesetWildsSkyMagnetColl::
INCLUDE "data/tilesets/wilds_sky_magnet_collision.asm"


SECTION "Tileset Data Sky Ice and Storm", ROMX

TilesetWildsSkyIceGFX::
INCBIN "gfx/tilesets/wilds_sky_ice.2bpp.lz"

TilesetWildsSkyIceMeta::
INCBIN "data/tilesets/wilds_sky_ice_metatiles.bin"

TilesetWildsSkyIceColl::
INCLUDE "data/tilesets/wilds_sky_ice_collision.asm"

TilesetWildsSkyStormGFX::
INCBIN "gfx/tilesets/wilds_sky_storm.2bpp.lz"

TilesetWildsSkyStormMeta::
INCBIN "data/tilesets/wilds_sky_storm_metatiles.bin"

TilesetWildsSkyStormColl::
INCLUDE "data/tilesets/wilds_sky_storm_collision.asm"


SECTION "Tileset Data Sky Fire", ROMX

TilesetWildsSkyFireGFX::
INCBIN "gfx/tilesets/wilds_sky_fire.2bpp.lz"

TilesetWildsSkyFireMeta::
INCBIN "data/tilesets/wilds_sky_fire_metatiles.bin"

TilesetWildsSkyFireColl::
INCLUDE "data/tilesets/wilds_sky_fire_collision.asm"


SECTION "Tileset Data Sky Shrine Ice", ROMX

TilesetWildsSkyShrineIceGFX::
INCBIN "gfx/tilesets/wilds_sky_shrine_ice.2bpp.lz"

TilesetWildsSkyShrineIceMeta::
INCBIN "data/tilesets/wilds_sky_shrine_ice_metatiles.bin"

TilesetWildsSkyShrineIceColl::
INCLUDE "data/tilesets/wilds_sky_shrine_ice_collision.asm"


SECTION "Tileset Data Sky Shrine Storm", ROMX

TilesetWildsSkyShrineStormGFX::
INCBIN "gfx/tilesets/wilds_sky_shrine_storm.2bpp.lz"

TilesetWildsSkyShrineStormMeta::
INCBIN "data/tilesets/wilds_sky_shrine_storm_metatiles.bin"

TilesetWildsSkyShrineStormColl::
INCLUDE "data/tilesets/wilds_sky_shrine_storm_collision.asm"


SECTION "Tileset Data Sky Shrine Fire", ROMX

TilesetWildsSkyShrineFireGFX::
INCBIN "gfx/tilesets/wilds_sky_shrine_fire.2bpp.lz"

TilesetWildsSkyShrineFireMeta::
INCBIN "data/tilesets/wilds_sky_shrine_fire_metatiles.bin"

TilesetWildsSkyShrineFireColl::
INCLUDE "data/tilesets/wilds_sky_shrine_fire_collision.asm"


SECTION "Tileset Data Sky", ROMX
; the thick clouds around the pavilion of Mew
TilesetWildsSkyFogGFX::
INCBIN "gfx/tilesets/wilds_sky_fog.2bpp.lz"

TilesetWildsSkyFogMeta::
INCBIN "data/tilesets/wilds_sky_fog_metatiles.bin"

TilesetWildsSkyFogColl::
INCLUDE "data/tilesets/wilds_sky_fog_collision.asm"

TilesetWildsSkyMeta::
INCBIN "data/tilesets/wilds_sky_metatiles.bin"

TilesetWildsSkyColl::
INCLUDE "data/tilesets/wilds_sky_collision.asm"
