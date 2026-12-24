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
	tileframe WaitTileAnimation
	tileframe DoneTileAnimation

TilesetPokecenterAnim:
TilesetGateAnim:
	tileframe WaitTileAnimation
	tileframe WaitTileAnimation
	tileframe WaitTileAnimation
	tileframe WaitTileAnimation
	tileframe DoneTileAnimation
