MACRO tileframe
	if _NARG == 2
		dw \2 ; argument
	else
		dw 0
	endc
	dw \1 ; function
ENDM

DEF NUM_WILDS_SHALLOWS_TILES EQU 11
DEF WILDS_SHALLOWS_LENGTH EQU 2 + 4 * 2 ; of an entry in WildsShallows
DEF NUM_WILDS_SWAMP_TILES EQU 4 ; and as many for the shores of its mud
DEF NUM_WILDS_SKY_SHORE_TILES EQU 8
DEF NUM_WILDS_SKY_FLAME_TILES EQU 8
DEF WILDS_SKY_FIRE_LENGTH EQU 3 + 4 * 2 ; of an entry in WildsSkyFireLavaFrames
DEF WILDS_SKY_SHORE_LENGTH EQU 2 + 4 * 2 ; of an entry in WildsSkyShores

DEF NUM_WILDS_ANIM_FRAMES EQU 20

TilesetWildsAnim:
	tileframe AnimateWildsStart
for n, 0, 16, 4
	tileframe AnimateWildsShoreTiles, n
endr
	tileframe AnimateWildsWaterTile
	tileframe AnimateFlowerTile
for n, 0, NUM_WILDS_SHALLOWS_TILES - 1, 2
	tileframe AnimateTwoWildsShallowsTiles, WildsShallows + n * WILDS_SHALLOWS_LENGTH
endr
	tileframe AnimateWildsShallowsTile, WildsShallows + (NUM_WILDS_SHALLOWS_TILES - 1) * WILDS_SHALLOWS_LENGTH
for n, NUM_WILDS_SWAMP_TILES
	tileframe AnimateTwoWildsSwampTiles, WildsSwampFrames + n * 8
endr
	tileframe WaitTileAnimation
	tileframe StandingTileFrame8
	tileframe DoneTileAnimation
	assert @ - TilesetWildsAnim == NUM_WILDS_ANIM_FRAMES * 4
; near volcanoes, after AnimateWildsStart
for n, 0, 16, 4
	tileframe AnimateWildsShoreTiles, n
endr
	tileframe AnimateWildsWaterTile
for n, 0, NUM_WILDS_SHALLOWS_TILES - 1, 2
	tileframe AnimateTwoWildsShallowsTiles, WildsShallows + n * WILDS_SHALLOWS_LENGTH
endr
	tileframe AnimateWildsShallowsTile, WildsShallows + (NUM_WILDS_SHALLOWS_TILES - 1) * WILDS_SHALLOWS_LENGTH
	assert NUM_WILDS_SHALLOWS_TILES % 2 == 1
for n, 0, NUM_WILDS_LAVA_SHORE_TILES + 3, 4
	tileframe AnimateFourWildsLavaTiles, n
endr
	tileframe AnimateWildsLavaTile, NUM_WILDS_LAVA_SHORE_TILES + 3
	assert (NUM_WILDS_LAVA_SHORE_TILES + 4) % 4 == 1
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
DEF NUM_UNDERGROUND_WATER_TILES EQU 4 + NUM_UNDERGROUND_WATER_SHORE_TILES
DEF NUM_UNDERGROUND_WATER_FRAMES EQU 10
DEF NUM_UNDERGROUND_LAVA_SHORE_TILES EQU 56
DEF NUM_UNDERGROUND_LAVA_SHORE_LOW_TILES EQU 12
DEF NUM_UNDERGROUND_ACID_SHORE_LOW_TILES EQU 4
DEF NUM_UNDERGROUND_ACID_SHORE_HIGH_TILES EQU 52
DEF NUM_UNDERGROUND_GEYSER_TILES EQU 12
DEF NUM_UNDERGROUND_ACID_TILES EQU 4 + NUM_UNDERGROUND_ACID_SHORE_LOW_TILES + NUM_UNDERGROUND_ACID_SHORE_HIGH_TILES + NUM_UNDERGROUND_GEYSER_TILES
DEF UNDERGROUND_SHORE_LENGTH EQU 3 + 8 * 2 ; of an entry in UndergroundLavaShores

TilesetWildsUgRockAnim:
TilesetWildsUgJungleAnim:
TilesetWildsUgSpringAnim:
TilesetWildsUgDesertAnim:
TilesetWildsUgCrystalAnim:
TilesetWildsUgSwampAnim:
TilesetWildsUgPrimalAnim:
; the pools, then their shores
for n, NUM_UNDERGROUND_WATER_TILES / 4
	tileframe AnimateUndergroundWaterTiles, n
endr
	tileframe StandingTileFrameUndergroundWater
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

TilesetWildsUgAcidAnim:
; the bubbles, the shores, then the geysers
for n, NUM_UNDERGROUND_ACID_TILES / 4
	tileframe AnimateUndergroundAcidTiles, n
endr
	tileframe StandingTileFrame8
	tileframe DoneTileAnimation

TilesetWildsSkyAnim:
TilesetWildsSkyFogAnim:
; the waterfall and the water, at the pace of Pokemon Orange, and the shores of the lagoons
	tileframe ReadTileToAnimBuffer,    vTiles2 tile $18
	tileframe AnimateWildsSkyWaterTile, WildsSkyWaterFrames1
	tileframe AnimateWildsSkyWaterTile, WildsSkyWaterFrames2
	tileframe AnimateWildsSkyWaterTile, WildsSkyWaterFrames3
	tileframe AnimateWildsSkyWaterTile, WildsSkyWaterFrames4
for n, 4
	tileframe AnimateWildsSkyShoreTile, WildsSkyShores + n * WILDS_SKY_SHORE_LENGTH
endr
	tileframe ScrollTileDown,          wTileAnimBuffer
for n, 4, NUM_WILDS_SKY_SHORE_TILES
	tileframe AnimateWildsSkyShoreTile, WildsSkyShores + n * WILDS_SKY_SHORE_LENGTH
endr
	tileframe WaitTileAnimation
	tileframe ScrollTileDown,          wTileAnimBuffer
	tileframe WaitTileAnimation
	tileframe WriteTileFromAnimBuffer, vTiles2 tile $18
	tileframe StandingTileFrame8
	tileframe DoneTileAnimation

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

TilesetWildsSkyJungleAnim:
; likewise
	tileframe ReadTileToAnimBuffer,    vTiles2 tile $18
	tileframe AnimateWildsSkyShoreTile, WildsSkyJungleWaterFrames1
	tileframe AnimateWildsSkyShoreTile, WildsSkyJungleWaterFrames2
	tileframe AnimateWildsSkyShoreTile, WildsSkyJungleWaterFrames3
	tileframe AnimateWildsSkyShoreTile, WildsSkyJungleWaterFrames4
for n, 4
	tileframe AnimateWildsSkyShoreTile, WildsSkyJungleShores + n * WILDS_SKY_SHORE_LENGTH
endr
	tileframe ScrollTileDown,          wTileAnimBuffer
for n, 4, NUM_WILDS_SKY_SHORE_TILES
	tileframe AnimateWildsSkyShoreTile, WildsSkyJungleShores + n * WILDS_SKY_SHORE_LENGTH
endr
	tileframe WaitTileAnimation
	tileframe ScrollTileDown,          wTileAnimBuffer
	tileframe WaitTileAnimation
	tileframe WriteTileFromAnimBuffer, vTiles2 tile $18
	tileframe StandingTileFrame8
	tileframe DoneTileAnimation

TilesetWildsSkyMagnetAnim:
TilesetWildsSkyStormAnim:
; likewise
	tileframe ReadTileToAnimBuffer,    vTiles2 tile $18
	tileframe AnimateWildsSkyShoreTile, WildsSkyMagnetWaterFrames1
	tileframe AnimateWildsSkyShoreTile, WildsSkyMagnetWaterFrames2
	tileframe AnimateWildsSkyShoreTile, WildsSkyMagnetWaterFrames3
	tileframe AnimateWildsSkyShoreTile, WildsSkyMagnetWaterFrames4
for n, 4
	tileframe AnimateWildsSkyShoreTile, WildsSkyMagnetShores + n * WILDS_SKY_SHORE_LENGTH
endr
	tileframe ScrollTileDown,          wTileAnimBuffer
for n, 4, NUM_WILDS_SKY_SHORE_TILES
	tileframe AnimateWildsSkyShoreTile, WildsSkyMagnetShores + n * WILDS_SKY_SHORE_LENGTH
endr
	tileframe WaitTileAnimation
	tileframe ScrollTileDown,          wTileAnimBuffer
	tileframe WaitTileAnimation
	tileframe WriteTileFromAnimBuffer, vTiles2 tile $18
	tileframe StandingTileFrame8
	tileframe DoneTileAnimation

TilesetWildsSkyShrineFireAnim:
; only flames
for n, NUM_WILDS_SKY_FLAME_TILES
	tileframe AnimateWildsSkyFireTile,  WildsSkyFireFlameFrames + n * WILDS_SKY_FIRE_LENGTH
endr
	tileframe WaitTileAnimation
	tileframe StandingTileFrame8
	tileframe DoneTileAnimation

TilesetWildsSkyFireAnim:
; lava, its shores, lavafalls and flames
	tileframe ReadTileToAnimBuffer,    vTiles2 tile $18
for n, 4
	tileframe AnimateWildsSkyFireTile,  WildsSkyFireLavaFrames + n * WILDS_SKY_FIRE_LENGTH
endr
for n, 4
	tileframe AnimateWildsSkyShoreTile, WildsSkyMagnetShores + n * WILDS_SKY_SHORE_LENGTH
endr
	tileframe ScrollTileDown,          wTileAnimBuffer
for n, 4, NUM_WILDS_SKY_SHORE_TILES
	tileframe AnimateWildsSkyShoreTile, WildsSkyMagnetShores + n * WILDS_SKY_SHORE_LENGTH
endr
for n, NUM_WILDS_SKY_FLAME_TILES
	tileframe AnimateWildsSkyFireTile,  WildsSkyFireFlameFrames + n * WILDS_SKY_FIRE_LENGTH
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
TilesetWildsSkyIceAnim:
TilesetWildsSkyShrineIceAnim:
TilesetWildsSkyShrineStormAnim:
	tileframe WaitTileAnimation
	tileframe DoneTileAnimation

TilesetPokecenterAnim:
TilesetGateAnim:
	tileframe WaitTileAnimation
	tileframe WaitTileAnimation
	tileframe WaitTileAnimation
	tileframe WaitTileAnimation
	tileframe DoneTileAnimation
