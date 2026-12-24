MACRO tileframe
	if _NARG == 2
		dw \2 ; argument
	else
		dw 0
	endc
	dw \1 ; function
ENDM

TilesetWildsAnim:
for n, 0, 16, 4
	tileframe AnimateWildsShoreTiles, n
endr
	tileframe WaitTileAnimation
	tileframe AnimateWildsWaterTile
	tileframe WaitTileAnimation
	tileframe AnimateFlowerTile
rept 10
	tileframe WaitTileAnimation
endr
	tileframe StandingTileFrame8
	tileframe DoneTileAnimation

TilesetWildsSeaAnim:
TilesetWildsRuinsAnim:
	tileframe AnimateSeaweedTile
	tileframe WaitTileAnimation
	tileframe WaitTileAnimation
	tileframe WaitTileAnimation
	tileframe WaitTileAnimation
	tileframe WaitTileAnimation
	tileframe WaitTileAnimation
	tileframe WaitTileAnimation
	tileframe WaitTileAnimation
	tileframe StandingTileFrame8
	tileframe DoneTileAnimation

TilesetWildsGrottoAnim:
	tileframe AnimateWildsSkyWaterTile, WildsGrottoFrames1
	tileframe AnimateWildsSkyWaterTile, WildsGrottoFrames2
	tileframe AnimateWildsSkyWaterTile, WildsGrottoFrames3
rept 6
	tileframe WaitTileAnimation
endr
	tileframe StandingTileFrame8
	tileframe DoneTileAnimation

; the tiles of the underground's shores that move: the first ones after those of the rock, in vTiles2
; and vTiles5
DEF UNDERGROUND_SHORE_TILE EQU $0e
DEF UNDERGROUND_SHORE_BANK_1_TILE EQU $0f
DEF NUM_UNDERGROUND_WATER_SHORE_TILES EQU 44
DEF NUM_UNDERGROUND_LAVA_SHORE_TILES EQU 56
DEF NUM_UNDERGROUND_LAVA_SHORE_LOW_TILES EQU 12
DEF UNDERGROUND_SHORE_LENGTH EQU 3 + 8 * 2 ; of an entry in UndergroundWaterShores

TilesetWildsUgRockAnim:
TilesetWildsUgJungleAnim:
TilesetWildsUgSpringAnim:
TilesetWildsUgDesertAnim:
TilesetWildsUgCrystalAnim:
TilesetWildsUgSwampAnim:
TilesetWildsUgPrimalAnim:
; the pools
	tileframe AnimateWildsSkyWaterTile, WildsUndergroundWaterFrames1
	tileframe AnimateWildsSkyWaterTile, WildsUndergroundWaterFrames2
	tileframe AnimateWildsSkyWaterTile, WildsUndergroundWaterFrames3
	tileframe AnimateWildsSkyWaterTile, WildsUndergroundWaterFrames4
for n, NUM_UNDERGROUND_WATER_SHORE_TILES / 4
	tileframe AnimateUndergroundShoreTiles, UndergroundWaterShores + n * UNDERGROUND_SHORE_LENGTH
endr
	tileframe WaitTileAnimation
	tileframe StandingTileFrame8
	tileframe DoneTileAnimation

TilesetWildsUgLavaAnim:
	tileframe AnimateWildsSkyWaterTile, WildsUndergroundLavaFrames1
	tileframe AnimateWildsSkyWaterTile, WildsUndergroundLavaFrames2
	tileframe AnimateWildsSkyWaterTile, WildsUndergroundLavaFrames3
	tileframe AnimateWildsSkyWaterTile, WildsUndergroundLavaFrames4
for n, NUM_UNDERGROUND_LAVA_SHORE_TILES / 4
	tileframe AnimateUndergroundShoreTiles, UndergroundLavaShores + n * UNDERGROUND_SHORE_LENGTH
endr
	tileframe WaitTileAnimation
	tileframe WaitTileAnimation
	tileframe StandingTileFrame8
	tileframe DoneTileAnimation

TilesetWildsSkyAnim:
TilesetWildsPavilionAnim:
; the waterfall and the water, at the pace of Pokemon Orange
	tileframe ReadTileToAnimBuffer,    vTiles2 tile $18
	tileframe AnimateWildsSkyWaterTile, WildsSkyWaterFrames1
	tileframe AnimateWildsSkyWaterTile, WildsSkyWaterFrames2
	tileframe AnimateWildsSkyWaterTile, WildsSkyWaterFrames3
	tileframe AnimateWildsSkyWaterTile, WildsSkyWaterFrames4
rept 4
	tileframe WaitTileAnimation
endr
	tileframe ScrollTileDown,          wTileAnimBuffer
rept 5
	tileframe WaitTileAnimation
endr
	tileframe ScrollTileDown,          wTileAnimBuffer
	tileframe WaitTileAnimation
	tileframe WriteTileFromAnimBuffer, vTiles2 tile $18
	tileframe StandingTileFrame8
	tileframe DoneTileAnimation

TilesetNavelRockAnim:
TilesetWildsCaveAnim:
TilesetWildsIceCaveAnim:
TilesetWildsLavaCaveAnim:
TilesetWildsUgIceAnim:
	tileframe WaitTileAnimation
	tileframe DoneTileAnimation

TilesetPokecenterAnim:
TilesetGateAnim:
	tileframe WaitTileAnimation
	tileframe WaitTileAnimation
	tileframe WaitTileAnimation
	tileframe WaitTileAnimation
	tileframe DoneTileAnimation
