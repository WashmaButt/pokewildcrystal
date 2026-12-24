MACRO tilecoll
; used in data/tilesets/*_collision.asm
	db COLL_\1, COLL_\2, COLL_\3, COLL_\4
ENDM


SECTION "Tileset Data 2", ROMX

TilesetPokecenterGFX::
INCBIN "gfx/tilesets/pokecenter.2bpp.lz"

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

TilesetWildsSkyMeta::
INCBIN "data/tilesets/wilds_sky_metatiles.bin"

TilesetWildsSkyColl::
INCLUDE "data/tilesets/wilds_sky_collision.asm"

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
