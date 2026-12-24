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
rept 12
	tileframe WaitTileAnimation
endr
	tileframe StandingTileFrame8
	tileframe DoneTileAnimation

TilesetWildsUgLavaAnim:
	tileframe AnimateWildsSkyWaterTile, WildsUndergroundLavaFrames1
	tileframe AnimateWildsSkyWaterTile, WildsUndergroundLavaFrames2
	tileframe AnimateWildsSkyWaterTile, WildsUndergroundLavaFrames3
	tileframe AnimateWildsSkyWaterTile, WildsUndergroundLavaFrames4
rept 16
	tileframe WaitTileAnimation
endr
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
