; The world map in the start menu.
;
; It is 16x16 tiles, glued on a page of the notebook, and has two views:
; - near: a pixel is one block. The player is in the middle.
; - world: a pixel is four blocks, so each tile is 2x2 areas of 16x16 blocks. The camp's area
;   is in the middle; as the world wraps around, that only takes flipping the top bit
;   of both coordinates.
; Areas are drawn from wWildSeed once the player has been there. In the world view, one of the four
; is enough.
;
; Above the clouds it shows the islands instead (see engine/overworld/wildskymap.asm), and in the
; underground its rooms and tunnels (see engine/overworld/wildundergroundmap.asm).

DEF WILDS_MAP_COLUMN EQU 2
DEF WILDS_MAP_ROW    EQU 1
DEF WILDS_MAP_FLIP   EQU $88 ; from pairs of areas (%yyyyxxxx) to tiles

DEF WILDS_MAP_FOG  EQU 5 ; palette of unexplored areas
DEF WILDS_MAP_EDGE EQU 2 ; palette of the edge of the page, shared with deserts
DEF WILDS_MAP_RING EQU 4 ; palette of the spine, shared with highlands
DEF WILDS_MAP_TEXT EQU 7 ; palette of the rest of the page

; Tiles of the page, in VRAM bank 0
	const_def
	const WILDS_MAP_SPINE_TILE        ; 0
	const WILDS_MAP_RING_TILE         ; 1
	const WILDS_MAP_EDGE_TILE         ; 2
	const WILDS_MAP_LEFT_TILE         ; 3
	const WILDS_MAP_RIGHT_TILE        ; 4
	const WILDS_MAP_TOP_LEFT_TILE     ; 5
	const WILDS_MAP_TOP_RIGHT_TILE    ; 6
	const WILDS_MAP_BOTTOM_LEFT_TILE  ; 7
	const WILDS_MAP_BOTTOM_RIGHT_TILE ; 8
DEF NUM_WILDS_MAP_PAGE_TILES EQU const_value
; Text with a line on the side of the map
DEF WILDS_MAP_TITLE_TILE  EQU $10 ; 16 tiles
DEF WILDS_MAP_FOOTER_TILE EQU $20 ; 16 tiles

WildShowMap::
	call CheckWilds
	jr nc, .got_biome
	farcall WildUpdateBiome
.got_biome
	ld hl, wWildSeed
	ld de, wWildGenSeed
	ld bc, 4
	call CopyBytes
	farcall WildSkySeed
	farcall WildFindSkyShrines
	call WildMapGetPlayer
	xor a ; near
	ld [wWildMapWorldView], a

.redraw
	call ClearBGPalettes
	call ClearTilemap
	call ClearSprites
	call DisableLCD
	xor a
	ldh [hSCX], a
	ldh [hSCY], a
	ld a, SCREEN_HEIGHT_PX
	ldh [hWY], a
	call .LoadGFX
	call .PlaceText
	call .MakeTextTiles
	call .PlaceTiles
	ld a, LCDC_DEFAULT
	ldh [rLCDC], a
	call WaitBGMap2
	xor a
	ldh [hBGMapMode], a

	ld hl, WildMapPals
	ld a, [wWildSky]
	and a
	jr nz, .sky_pals
	ld a, [wMapTileset]
	cp TILESET_WILDS_UG_ROCK
	jr c, .got_pals
	ld hl, WildUndergroundMapPals
	jr .got_pals
.sky_pals
	ld hl, WildSkyMapPals
.got_pals
	ld de, wBGPals1
	ld bc, 8 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	ld hl, WildMapObjectPal
	ld de, wOBPals1
	ld bc, 3 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
	farcall ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a

	call WildMapPlaceSprites
	call WildDrawMap
	jr c, .pressed

	ld c, 0
.loop
	push bc
	call DelayFrame
	call WildMapGetButtons
	pop bc
	jr c, .pressed
; blink the player's marker
	inc c
	ld a, [wWildMapPlayerSpriteY]
	bit 4, c
	jr z, .got_y
	xor a
.got_y
	ld [wShadowOAMSprite00YCoord], a
	jr .loop

.pressed
	ldh a, [hJoyPressed]
	and PAD_A | PAD_SELECT
	jr z, .done
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	ld a, [wWildMapWorldView]
	xor TRUE
	ld [wWildMapWorldView], a
	jp .redraw

.done
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	call ClearBGPalettes
	call ClearSprites
	ld a, [wMapTileset]
	cp TILESET_WILDS_UG_ROCK
	ret c
; That map has used wOverworldMapBlocks.
	farcall WildMakeUnderground
	ret

.LoadGFX:
; All of VRAM bank 1's 256 background tiles are for the map.
	ld a, 1
	ldh [rVBK], a
	ld hl, vTiles1
	ld c, 0 ; 256 tiles
.fog_loop
	ld de, WildMapFogGFX
	ld b, TILE_SIZE
.fog_tile_loop
	ld a, [de]
	inc de
	ld [hli], a
	dec b
	jr nz, .fog_tile_loop
	dec c
	jr nz, .fog_loop
	xor a
	ldh [rVBK], a

	ld hl, WildMapMarkersGFX
	ld de, vTiles0
	ld bc, 6 tiles
	call CopyBytes
	ld hl, WildMapPageGFX
	ld de, vTiles2
	ld bc, NUM_WILDS_MAP_PAGE_TILES tiles
	jp CopyBytes

.PlaceText:
	ld a, [wWildSky]
	and a
	jr nz, .sky_name
	ld a, [wMapTileset]
	cp TILESET_WILDS_UG_ROCK
	jr nc, .underground_name
	ld a, [wWildBiome]
	add WILDS_LANDMARK
	ld e, a
	farcall GetLandmarkName
	jr .got_name
.underground_name
	farcall WildGetUndergroundName
	jr .got_name
.sky_name
	ld hl, .SkyName
	ld de, wStringBuffer1
	ld bc, .SkyNameEnd - .SkyName
	call CopyBytes
.got_name
; center it
	ld hl, wStringBuffer1
	ld c, 16 + 1
.length_loop
	dec c
	ld a, [hli]
	cp '@'
	jr nz, .length_loop
	srl c
	ld b, 0
	hlcoord WILDS_MAP_COLUMN, 0
	add hl, bc
	ld de, wStringBuffer1
	call PlaceString

	farcall WildCountExplored
	ld hl, wStringBuffer2
	ld a, b
	ld [hli], a
	ld a, c
	ld [hld], a
	ld d, h
	ld e, l
	hlcoord 9, SCREEN_HEIGHT - 1
	lb bc, 2, 4
	call PrintNum
	ld de, .Total
	hlcoord 13, SCREEN_HEIGHT - 1
	call PlaceString

	ld de, .WorldHint
	ld a, [wWildMapWorldView]
	and a
	jr z, .got_hint
	ld de, .NearHint
.got_hint
	hlcoord WILDS_MAP_COLUMN, SCREEN_HEIGHT - 1
	jp PlaceString

.SkyName:
	db "SKY ISLANDS@"
.SkyNameEnd:
.Total:
	db "/1024@"
	assert WILDS_WORLD_AREAS == 1024
.WorldHint:
	db "A:WORLD@"
.NearHint:
	db "A:NEAR@"

.MakeTextTiles:
; Copy the letters above and below the map, and draw its border next to them.
	hlcoord WILDS_MAP_COLUMN, 0
	ld de, vTiles2 tile WILDS_MAP_TITLE_TILE
	ld a, WILDS_MAP_TITLE_TILE
.title_loop
	push af
	call .GetLetter
	call .CopyLetter
	call .DrawLine
	pop hl
	pop af
	ld [hli], a
	inc a
	cp WILDS_MAP_TITLE_TILE + 16
	jr nz, .title_loop

	hlcoord WILDS_MAP_COLUMN, SCREEN_HEIGHT - 1
	ld de, vTiles2 tile WILDS_MAP_FOOTER_TILE
	ld a, WILDS_MAP_FOOTER_TILE
.footer_loop
	push af
	call .GetLetter
	call .DrawLine
	call .CopyLetter
	pop hl
	pop af
	ld [hli], a
	inc a
	cp WILDS_MAP_FOOTER_TILE + 16
	jr nz, .footer_loop
	ret

.GetLetter:
; Push hl, and point it to the graphics of the tile that was there.
	pop bc
	push hl
	push bc
	ld a, [hl]
	swap a
	ld l, a
	and $f
	ld h, a
	ld a, l
	and $f0
	ld l, a
	ld bc, vTiles2
	bit 3, h
	jr z, .got_tiles
	ld bc, vTiles0
.got_tiles
	add hl, bc
	ret

.CopyLetter:
; The last row of letters is empty.
	ld bc, TILE_SIZE - 2
	jp CopyBytes

.DrawLine:
; It's color 1, as the letters touch it.
	ld a, $ff
	ld [de], a
	inc de
	xor a
	ld [de], a
	inc de
	ret

.PlaceTiles:
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_AREA
	ld a, WILDS_MAP_TEXT
	call ByteFill

; the sides of the page
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH - 3
	ld e, SCREEN_HEIGHT
.side_loop
	ld a, e
	and 1 ; a ring every other row
	assert WILDS_MAP_RING_TILE == WILDS_MAP_SPINE_TILE + 1
	add WILDS_MAP_SPINE_TILE
	ld [hli], a
	ld a, WILDS_MAP_LEFT_TILE
	ld [hli], a
	dec bc
	add hl, bc
	inc bc
	ld a, WILDS_MAP_RIGHT_TILE
	ld [hli], a
	ld a, WILDS_MAP_EDGE_TILE
	ld [hli], a
	dec e
	jr nz, .side_loop
	ld a, WILDS_MAP_TOP_LEFT_TILE
	ldcoord_a 1, 0
	ld a, WILDS_MAP_TOP_RIGHT_TILE
	ldcoord_a 18, 0
	ld a, WILDS_MAP_BOTTOM_LEFT_TILE
	ldcoord_a 1, SCREEN_HEIGHT - 1
	ld a, WILDS_MAP_BOTTOM_RIGHT_TILE
	ldcoord_a 18, SCREEN_HEIGHT - 1
	hlcoord 0, 0, wAttrmap
	lb bc, SCREEN_HEIGHT, 1
	ld a, WILDS_MAP_RING
	call FillBoxWithByte
	hlcoord SCREEN_WIDTH - 1, 0, wAttrmap
	lb bc, SCREEN_HEIGHT, 1
	ld a, WILDS_MAP_EDGE
	call FillBoxWithByte

	hlcoord WILDS_MAP_COLUMN, WILDS_MAP_ROW, wAttrmap
	ld a, OAM_BANK1 | WILDS_MAP_FOG
	lb bc, 16, 16
	call FillBoxWithByte

	hlcoord WILDS_MAP_COLUMN, WILDS_MAP_ROW
	xor a
.row_loop
	ld b, 16
.column_loop
	ld [hli], a
	inc a
	dec b
	jr nz, .column_loop
	ld de, SCREEN_WIDTH - 16
	add hl, de
	and a
	jr nz, .row_loop
	ret

WildMapGetButtons:
; Return carry if a button was pressed.
	call GetJoypad
	ldh a, [hJoyPressed]
	and PAD_BUTTONS
	ret z
	scf
	ret

WildMapGetPlayer:
; Set wWildMapPlayerX, Y and Page to the player's block. Indoors is always at the camp.
	ld a, [wWildDungeonFloor]
	and a
	jr z, .no_dungeon
	ld a, [wMapTileset]
	cp TILESET_WILDS_UG_ROCK
	jr nc, .no_dungeon
	ld a, [wWildDungeonX]
	ld d, a
	ld a, [wWildDungeonY]
	ld e, a
	ld a, [wWildDungeonPage]
	jr .got_player

.no_dungeon
	lb de, WILDS_CAMP_X, WILDS_CAMP_Y
	call CheckWilds
	ld a, 0
	jr nc, .got_player
	ld a, [wXCoord]
	srl a
	ld d, a
	ld a, [wWildOriginX]
	add d
	ld d, a
	ld a, [wYCoord]
	srl a
	ld e, a
	ld a, [wWildOriginY]
	add e
	ld e, a
	call WildGetBlockPage
.got_player
	ld [wWildMapPlayerPage], a
	ld a, d
	ld [wWildMapPlayerX], a
	ld a, e
	ld [wWildMapPlayerY], a
	ret

WildMapPlaceSprites:
	ld hl, wShadowOAMSprite00
	ld a, [wWildMapPlayerY]
	ld d, a
	ld a, [wWildMapPlayerX]
	ld e, a
	ld a, [wWildMapPlayerPage]
	ld c, a
	push de
	xor a ; tile
	call .PlaceSprite
	ld a, [wShadowOAMSprite00YCoord]
	ld [wWildMapPlayerSpriteY], a
	pop de
	push hl
	farcall WildGetPavilionOnMap
	pop hl
	jr nc, .camp
	ld a, 2 ; tile
	call .PlaceSprite
	dec hl
	ld a, 1 ; palette
	ld [hli], a
.camp
	lb de, WILDS_CAMP_Y, WILDS_CAMP_X
	ld c, 0
	ld a, 1 ; tile
	call .PlaceSprite

; the player's houses, as many as there are sprites for
	ld bc, 0
.house_loop
	ld a, l
	cp LOW(wShadowOAMEnd)
	ret z
	push hl
	farcall WildNextDoorOnMap
	pop hl
	ret nc
; its page is in the upper bits
	push bc
	ld a, b
	rlca
	rlca
	and WILDS_PAGE_MASK
	ld c, a
	ld a, 5 ; tile
	call .PlaceSprite
	pop bc
	ld a, b
	and HIGH($3fff)
	ld b, a
	dec hl
	ld a, 2 ; palette
	ld [hli], a
	jr .house_loop

.PlaceSprite:
; Place tile a at block e, d of page c.
	push af
	ld a, [wWildMapPlayerPage]
	xor c
	ld b, a
	push bc
	assert WILDS_PAGE_X_F == 0 && WILDS_PAGE_Y_F == 1
	srl b
	srl c
	ld a, [wWildMapPlayerY]
	ldh [hMathBuffer], a
	ld a, d
	call .GetCoord
	ld b, a
	call .GetSkyOffset
	add b
	add OAM_Y_OFS + WILDS_MAP_ROW * TILE_WIDTH - 4
	ld [hli], a
	pop bc
	ld a, [wWildMapPlayerX]
	ldh [hMathBuffer], a
	ld a, e
	call .GetCoord
	add OAM_X_OFS + WILDS_MAP_COLUMN * TILE_WIDTH - 4
	ld [hli], a
	pop af
	ld [hli], a
	xor a ; attributes
	ld [hli], a
	ret

.GetSkyOffset:
; Above the clouds, the noise starts SKY_OFFSET_Y blocks further down than the areas. The map
; doesn't, so the markers have to move up by as much.
	ld a, [wWildSky]
	and a
	ret z
	ld a, [wWildMapWorldView]
	and a
	ld a, -SKY_OFFSET_Y
	ret z
	xor a ; that's less than a pixel
	ret

.GetCoord:
; Return the pixel on the map for block a. Bit 0 of c is the highest bit of its coordinate, and bit 0
; of b is set if that's another one than the player's. The player is at block [hMathBuffer].
; Preserves de and hl.
	push de
	ld e, a
	ld a, [wWildMapWorldView]
	and a
	ld a, e
	jr z, .near
	srl c
	rra
	srl a
	xor $40
	pop de
	ret

.near
; What is too far away is shown at the edge, which tells the way back to camp.
	ld e, a
	ldh a, [hMathBuffer]
	ld d, a
	ld a, e
	sub d
	ld e, a
	ld a, b
	adc 0
	rra ; Is it to the left?
	ld a, e
	jr c, .left
	cp 52
	jr c, .got_distance
	ld a, 52
	jr .got_distance
.left
	cp -60
	jr nc, .got_distance
	ld a, -60
.got_distance
	add 64
	ld e, a
	ld a, d
	and 8 - 1
	add e
	pop de
	ret

WildDrawMap:
; Draw the explored tiles over the fog. This can take a few seconds when everything
; is explored, so it's done with the screen on. Stop and return carry if a button is
; pressed.
	ld a, [wMapTileset]
	cp TILESET_WILDS_UG_ROCK
	jr c, .not_underground
	farcall WildDrawUndergroundMap
	ret

.not_underground
	xor a
.loop
	ld [wWildGenCount], a
	ld d, a
	ld a, [wWildMapWorldView]
	and a
	jr nz, .world

; near: every tile is a quarter of an area, 8x8 blocks
	ld a, [wWildMapPlayerPage]
	rrca
	ld a, [wWildMapPlayerX]
	call .GetNearCoord
	ld a, d
	and $f
	add e
	and 64 - 1
	ld [wWildGenX], a
	ld a, [wWildMapPlayerPage]
	rrca
	rrca
	ld a, [wWildMapPlayerY]
	call .GetNearCoord
	ld a, d
	swap a
	and $f
	add e
	and 64 - 1
	ld [wWildGenY], a
	srl a
	ld e, a
	ld a, [wWildGenX]
	srl a
	ld d, a
	farcall WildIsAreaExplored
	jr z, .next
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildMapElevation)
	ldh [rWBK], a
	call WildMapDrawSkyTile
	jr c, .show_sky
	call WildMapGetNearFields
	call WildMapGetNearBiome
	push af
	call WildMapDrawTile
	jr .show

.world
	ld a, d
	xor WILDS_MAP_FLIP
	ld e, a
	and $f
	ld [wWildGenX], a
	ld d, a
	ld a, e
	swap a
	and $f
	ld [wWildGenY], a
	ld e, a
	farcall WildIsMapTileExplored
	jr z, .next
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildMapElevation)
	ldh [rWBK], a
	call WildMapDrawSkyTile
	jr c, .show_sky
	call WildMapGetWorldFields
	call WildMapGetBiome
	push af
	call WildMapDrawTile

.show
	pop af
	add LOW(WildMapBiomePals)
	ld l, a
	adc HIGH(WildMapBiomePals)
	sub l
	ld h, a
	ld a, [hl]
.show_sky
	call WildMapShowTile
	pop af
	ldh [rWBK], a
	call WildMapGetButtons
	ret c
.next
	ld a, [wWildGenCount]
	inc a
	jp nz, .loop
	ret

.GetNearCoord:
; Return the leftmost (or topmost) quarter of an area for a player at block a in e. Carry is the
; highest bit of that.
	rra
	srl a
	srl a
	sub 8
	ld e, a
	ret

MACRO map_salts
;\1, \2: index into wWildSeed and value to xor for the first salt
;\3, \4: likewise for the second (see noise_layer)
	ld a, [wWildGenSeed + \1]
	xor \2
	ld [wWildGenSalt1], a
	ld a, [wWildGenSeed + \3]
	xor \4
	ld [wWildGenSalt2], a
	IF _NARG == 5
;\5: *_NOISE
		ld a, \5
		ld [wWildGenAmplitude], a
	ENDC
ENDM

WildMapGetCorners:
; Get the noise at grid points d, e to d + 1, e + 1. The grid is b + 1 points wide.
	ld hl, wWildMapCorners
	call .GetRow
	inc e
	ld a, e
	and b
	ld e, a
.GetRow:
	push de
	call WildMapNoise.GetNoise
	ld [hli], a
	inc d
	ld a, d
	and b
	ld d, a
	call WildMapNoise.GetNoise
	ld [hli], a
	pop de
	ret

WildMapGetNearFields:
; Get the elevation and river field at the corners of an 8x8-block quarter.
	ld a, [wWildGenX]
	ld d, a
	ld a, [wWildGenY]
	ld e, a
	ld a, 1
	ld [wWildMapStep], a
	inc a
	jr WildMapGetFields

WildMapGetWorldFields:
; Get the elevation and river field at a grid of 3x3 points in the 2x2 areas, 16 blocks apart.
	ld a, [wWildGenX]
	add a
	add a
	ld d, a
	ld a, [wWildGenY]
	add a
	add a
	ld e, a
	ld a, 2
	ld [wWildMapStep], a
	inc a
	; fallthrough

WildMapGetFields:
; Get the fields at a x a points from d, e, which count 8 blocks, in 8.8 fixed point.
; All layers are linear in between if wWildMapStep is 1.
	ld bc, wWildMapElevation
	ld [wWildMapPoints], a
	ld h, a
.row_loop
	push hl
	push de
	ld a, [wWildMapPoints]
.column_loop
	push af
	push bc
	call .GetPoint
	pop bc
	inc c
	inc c
	ld a, [wWildMapStep]
	add d
	and 64 - 1
	ld d, a
	pop af
	dec a
	jr nz, .column_loop
	pop de
	ld a, [wWildMapStep]
	add e
	and 64 - 1
	ld e, a
	pop hl
	dec h
	jr nz, .row_loop
	ret

.GetPoint:
; Save the fields at d, e to bc and wWildMapRivers. Preserves de.
	push de
	push bc
	map_salts 1, $5a, 2, $00, HILLS_NOISE
	call WildMapNoise.GetNoise ; the small layer, which has a value for each point
	push af

; The other layers have cells of 4x4 points.
	ld a, d
	and 4 - 1
	add a
	ld [wWildMapWeightX], a
	ld a, e
	and 4 - 1
	add a
	ld [wWildMapWeightY], a
	srl d
	srl d
	srl e
	srl e
	push de
	map_salts 0, $00, 1, $00, ELEVATION_NOISE
	call WildMapGetBlend
	pop de
	pop af
	add h
	ld h, a
	pop bc
	ld a, l
	ld [bc], a
	inc c
	ld a, h
	ld [bc], a
	dec c

	push bc
	srl h
	rr l
	srl h
	rr l
	push hl
	map_salts 2, $2d, 1, $d2, RIVER_NOISE
	call WildMapGetBlend
	pop de
	add hl, de
	pop bc
	ld a, c
	add LOW(wWildMapRivers) - LOW(wWildMapElevation)
	ld c, a
	ld a, l
	ld [bc], a
	inc c
	ld a, h
	ld [bc], a
	pop de
	ret

WildMapGetNearBiome:
; Return the biome at the center of an 8x8-block quarter in a.
	ld a, [wWildMapElevation + 1]
	ld b, a
	ld a, [wWildMapElevation + 3 * 2 + 1]
	add b
	rra
	ld [wWildMapCenterElevation], a
	ld a, [wWildGenX]
	call .GetCell
	ld d, a
	ld a, c
	ld [wWildMapWeightX], a
	ld a, [wWildGenY]
	call .GetCell
	ld e, a
	ld a, c
	ld [wWildMapWeightY], a
	jr WildMapGetBiomeAtPoint

.GetCell:
; Climate cells are 4 quarters wide, so the centers are at 1/8, 3/8, 5/8 and 7/8.
	ld b, a
	and 4 - 1
	add a
	inc a
	ld c, a
	ld a, b
	srl a
	srl a
	ret

WildMapGetBiome:
; Return the biome at the center of the 2x2 areas in a.
	ld a, [wWildMapElevation + (3 + 1) * 2 + 1]
	ld [wWildMapCenterElevation], a
; That's a climate cell.
	ld a, [wWildGenX]
	ld d, a
	ld a, [wWildGenY]
	ld e, a
	ld a, 8 / 2
	ld [wWildMapWeightX], a
	ld [wWildMapWeightY], a
	; fallthrough

WildMapGetBiomeAtPoint:
; Return the biome in climate cell d, e in a, by the same rules as WildPlaceBlocks.
	map_salts 3, $3c, 0, $c3, CLIMATE_NOISE
	call .GetClimate
	cp WILDS_COLD
	ld b, BIOME_SNOWFIELD
	jr c, .done
	ld c, a
	ld a, [wWildMapCenterElevation]
	ld h, a
	ld a, c
	cp WILDS_HOT
	jr c, .not_hot
	ld b, BIOME_DESERT
	ld a, h
	cp WILDS_VOLCANO_LEVEL
	jr c, .done
	ld b, BIOME_VOLCANO
	jr .done

.not_hot
	ld a, h
	cp WILDS_HIGHLAND_LEVEL
	ld b, BIOME_HIGHLANDS
	jr nc, .done
	push hl
	push bc
	map_salts 0, $96, 3, $69, CLIMATE_NOISE
	call .GetClimate
	pop bc
	pop hl
	cp WILDS_MOIST
	jr c, .no_graveyard
	ld l, a
	ld a, c
	cp WILDS_COOL
	ld a, l
	ld b, BIOME_GRAVEYARD
	jr c, .done
.no_graveyard
	cp WILDS_DRY
	ld b, BIOME_SAVANNA
	jr c, .done
	cp WILDS_WET
	ld b, BIOME_GRASSLAND
	jr c, .done
	cp WILDS_SOAKED
	jr c, .no_swamp
	ld l, a
	ld a, c
	cp WILDS_WARM
	ld a, l
	ld b, BIOME_SWAMP
	jr nc, .done
.no_swamp
	cp WILDS_VERY_WET
	ld b, BIOME_FOREST
	jr c, .done
	ld b, BIOME_DEEP_FOREST
.done
	ld a, b
	ret

.GetClimate:
	push de
	call WildMapGetBlend
	ld a, h
	pop de
	ret

WildMapGetBlend:
; Return the value of a layer with 32x32-block cells in cell d, e at wWildMapWeightX and
; wWildMapWeightY in hl, in 8.8 fixed point.
	ld b, 16 - 1
	call WildMapGetCorners
	ld hl, wWildMapCorners
	call .BlendRow
	push de
	call .BlendRow
	pop hl
	ld a, [wWildMapWeightY]
	call .Blend
	add hl, hl
	add hl, hl ; divide by 64
	ret

.BlendRow:
; Blend the corners at hl and hl + 1. Return the result in de.
	ld a, [hli]
	ld c, a
	ld a, [hli]
	push hl
	ld e, a
	ld d, 0
	ld l, c
	ld h, d
	ld a, [wWildMapWeightX]
	call .Blend
	ld d, h
	ld e, l
	pop hl
	ret

.Blend:
; Return hl * (8 - a) + de * a.
	and a
	jr z, .only_hl
	push af
	push hl
	ld b, a
	ld hl, 0
.de_loop
	add hl, de
	dec b
	jr nz, .de_loop
	pop de
	pop af
	ld b, a
	ld a, 8
	sub b
.hl_loop
	add hl, de
	dec a
	jr nz, .hl_loop
	ret

.only_hl
	add hl, hl
	add hl, hl
	add hl, hl
	ret

MACRO divide_change
; Divide the signed change \1 by \2.
	rept \2
		sra HIGH(\1)
		rr LOW(\1)
	endr
ENDM

MACRO draw_pixel
; Shift a pixel into hMathBuffer: whether field value hl is from b up to b + c - 1.
; Then add de to hl.
	ld a, h
	sub b
	cp c
	ldh a, [hMathBuffer]
	rla
	ldh [hMathBuffer], a
	add hl, de
ENDM

MACRO get_edge
; Copy the field value at hl to de, followed by how much it changes per row until the
; point \1 bytes further, \2 rows (as a power of 2) below. Move to the next point.
	push bc
	ld a, [hli]
	ld c, a
	ld [de], a
	inc e
	ld a, [hli]
	ld b, a
	ld [de], a
	inc e
	push hl
	rept \1 - 2
		inc l
	endr
	ld a, [hli]
	sub c
	ld c, a
	ld a, [hl]
	sbc b
	ld b, a
	divide_change bc, \2
	ld a, c
	ld [de], a
	inc e
	ld a, b
	ld [de], a
	inc e
	pop hl
	pop bc
ENDM

MACRO get_pixels
; Set hl to the field value at edge hl and de to its change per pixel until the next
; edge, \1 pixels (as a power of 2) away.
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	inc l
	inc l
	ld a, [hli]
	sub e
	ld h, [hl]
	ld l, a
	ld a, h
	sbc d
	ld h, a
	divide_change hl, \1
	push hl
	ld h, d
	ld l, e
	pop de
ENDM

MACRO draw_field
;\1: field, \2: where to draw, \3: lowest value, \4: first value that's too high
	ld hl, \1
	ld de, \2
	lb bc, \3, (\4) - (\3)
	call WildMapDrawField
ENDM

WildMapDrawTile:
; Draw a tile of biome a to wWildMapTile.
	push af
	cp BIOME_SNOWFIELD
	jr z, .snow
	draw_field wWildMapElevation, wWildMapWater, 0, WILDS_WATER_LEVEL
	draw_field wWildMapElevation, wWildMapLow,   0, WILDS_RIVER_MAX_LEVEL
	draw_field wWildMapRivers,    wWildMapRiver, WILDS_RIVER_COURSE - WILDS_RIVER_WIDTH + 1, WILDS_RIVER_COURSE + WILDS_RIVER_WIDTH
	jr .got_fields

.snow
; There are no rivers, and less water.
	draw_field wWildMapElevation, wWildMapWater, 0, WILDS_WATER_LEVEL - 2 * (WILDS_CHILLY - WILDS_COLD) - 10
	ld hl, wWildMapLow
	ld bc, 8
	xor a
	call ByteFill
.got_fields
	call WildMapDrawHeights

; Combine them with the biome's pattern.
; color 0: ground, 1: pattern and mountains, 2: water, 3: high mountains
	pop af
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, WildMapPatterns
	add hl, de
	ld de, wWildMapRock
.row_loop
	ld a, [de]
	ld b, a ; high
	ld a, e
	add wWildMapLow - wWildMapRock
	ld e, a
	ld a, [de]
	ld c, a
	ld a, e
	add wWildMapRiver - wWildMapLow
	ld e, a
	ld a, [de]
	and c
	ld c, a
	ld a, e
	sub wWildMapRiver - wWildMapWater
	ld e, a
	ld a, [de]
	or c
	or b
	ld c, a ; high or water

; the pattern is only on low ground
	push de
	ld a, e
	add wWildMapMountain - wWildMapWater
	ld e, a
	ld a, [de]
	cpl
	and [hl]
	push hl
	ld l, a
	ld a, e
	add wWildMapShade - wWildMapMountain
	ld e, a
	ld a, [de]
	or l
	ld l, a
	ld a, c
	cpl
	and l
	or b
	ld b, a
	pop hl
	pop de
	inc hl

	push hl
	ld a, e
	sub LOW(wWildMapWater)
	add a
	add LOW(wWildMapTile)
	ld l, a
	ld h, HIGH(wWildMapTile)
	ld a, b
	ld [hli], a
	ld [hl], c
	pop hl
	ld a, e
	sub wWildMapWater - wWildMapRock - 1
	ld e, a
	cp LOW(wWildMapRock) + 8
	jr nz, .row_loop
	ret

WildMapDrawHeights:
; Draw the terraces: the higher, the darker. wWildMapShade gets the pixels with color 1, wWildMapRock those with
; color 3, and wWildMapMountain all pixels above the first cliff.
	ld hl, wWildMapRock
	ld bc, 8
	xor a
	call ByteFill
	ld hl, wWildMapMountain
	ld bc, 2 * 8
	assert wWildMapShade == wWildMapMountain + 8
	xor a
	call ByteFill

; Fields are linear between their points, so if none of these is high enough, nothing is.
	ld a, [wWildMapPoints]
	ld b, a
	ld hl, wWildMapElevation + 1
.row_loop
	ld a, [wWildMapPoints]
	ld c, a
.point_loop
	ld a, [hli]
	inc l
	cp WILDS_HEIGHT_MIN_LEVEL
	jr nc, .high
	dec c
	jr nz, .point_loop
	dec b
	jr nz, .row_loop
	ret

.high
	call WildMapRaiseFields
	ld hl, .Shades
	ld b, WILDS_CLIFF_LEVEL
.shade_loop
	push hl
	push bc
	ld a, b
	cpl
	inc a
	ld c, a ; up to 255
	ld hl, wWildMapElevation
	ld de, wWildMapBand
	call WildMapDrawField
	pop bc
	pop hl

; Is there anything?
	push bc
	push hl
	ld hl, wWildMapBand
	ld c, 8
	xor a
.check_loop
	or [hl]
	inc l
	dec c
	jr nz, .check_loop
	pop hl
	and a
	jr z, .done

	ld a, [hli]
	ld e, a ; which rows to add it to
	ld a, [hli]
	ld b, a ; pattern of even rows
	ld a, [hli]
	ld c, a ; and of odd rows
	push hl
	ld d, HIGH(wWildMapRock)
	ld hl, wWildMapBand
.merge_loop
	ld a, [hli]
	and b
	push hl
	ld h, d
	ld l, e
	or [hl]
	ld [hl], a
	pop hl
	inc e
	ld a, b ; swap them
	ld b, c
	ld c, a
	ld a, l
	cp LOW(wWildMapBand) + 8
	jr nz, .merge_loop
	pop hl
	pop bc
	ld a, b
	add WILDS_TERRACE_HEIGHT
	ld b, a

; The first one is also for wWildMapMountain.
	cp WILDS_CLIFF_LEVEL + WILDS_TERRACE_HEIGHT
	jr nz, .not_first
	push hl
	push bc
	ld hl, wWildMapBand
	ld de, wWildMapMountain
	ld bc, 8
	call CopyBytes
	pop bc
	pop hl
.not_first
	ld a, [hl]
	and a
	jr nz, .shade_loop
	ret

.done
	pop bc
	ret

.Shades:
	db LOW(wWildMapShade), %10001000, %00100010
	db LOW(wWildMapShade), %10101010, %01010101
	db LOW(wWildMapShade), %11111111, %11111111
	db LOW(wWildMapRock),  %10001000, %00100010
	db LOW(wWildMapRock),  %10101010, %01010101
	db LOW(wWildMapRock),  %11111111, %11111111
	db 0 ; end
	assert LOW(wWildMapShade) != 0 && LOW(wWildMapRock) != 0

WildMapRaiseFields:
; Raise the elevation at all points for their temperature, like WildFindHeights does.
	map_salts 3, $3c, 0, $c3, CLIMATE_NOISE
	ld a, [wWildMapWorldView]
	and a
	ld a, [wWildGenX]
	ld d, a
	ld a, [wWildGenY]
	ld e, a
	jr z, .got_start
	sla d
	sla d
	sla e
	sla e
.got_start
	ld bc, wWildMapElevation + 1
	ld a, [wWildMapPoints]
	ld h, a
.row_loop
	push hl
	push de
	ld a, [wWildMapPoints]
.point_loop
	push af
	push de
	push bc
	ld a, d
	and 4 - 1
	add a
	ld [wWildMapWeightX], a
	ld a, e
	and 4 - 1
	add a
	ld [wWildMapWeightY], a
	srl d
	srl d
	srl e
	srl e
	call WildMapGetBlend
	ld d, h
	pop bc
	ld a, [bc]
	ld e, a
	push bc
	farcall WildRaiseHeight
	pop bc
	ld a, e
	ld [bc], a
	pop de
	inc c
	inc c
	ld a, [wWildMapStep]
	add d
	and 64 - 1
	ld d, a
	pop af
	dec a
	jr nz, .point_loop
	pop de
	ld a, [wWildMapStep]
	add e
	and 64 - 1
	ld e, a
	pop hl
	dec h
	jr nz, .row_loop
	ret

WildMapDrawField:
; Draw 8 rows to de: where the field at hl is from b up to b + c - 1.
	ld a, [wWildMapWorldView]
	and a
	jp nz, .world

	push de
	ld de, wWildMapEdges
	get_edge 2 * 2, 3
	get_edge 2 * 2, 3
	pop de
	ld a, 8
.near_loop
	push af
	push de
	ld hl, wWildMapEdges
	get_pixels 3
rept 8
	draw_pixel
endr
	call .FinishRow
	pop af
	dec a
	jr nz, .near_loop
	ret

.world
	push hl
	call .DrawHalf
	pop hl
	ld a, l
	add 3 * 2
	ld l, a
.DrawHalf:
	push de
	ld de, wWildMapEdges
rept 3
	get_edge 3 * 2, 2
endr
	pop de
	ld a, 4
.world_loop
	push af
	push de
	ld hl, wWildMapEdges
	call .DrawFourPixels
	ld hl, wWildMapEdges + 4
	call .DrawFourPixels
	call .FinishRow
	pop af
	dec a
	jr nz, .world_loop
	ret

.DrawFourPixels:
	get_pixels 2
rept 4
	draw_pixel
endr
	ret

.FinishRow:
; Save the row and move the edges down.
	pop hl ; return address
	pop de
	push hl
	ldh a, [hMathBuffer]
	ld [de], a
	inc e
	push de
	push bc
	ld hl, wWildMapEdges
	ld b, 3
.edge_loop
	add_change
	dec b
	jr nz, .edge_loop
	pop bc
	pop de
	ret

WildMapShowTileWithPalette::
	ld a, c
WildMapShowTile:
; Copy wWildMapTile to tile [wWildGenCount] on the screen, and give it palette a.
	or OAM_BANK1
	ld c, a

; Tiles $00 to $7f are at vTiles2, and $80 to $ff at vTiles1.
	ld a, [wWildGenCount]
	ld l, a
	xor $80
	ld h, a
	swap h
	ld a, h
	and $f
	or HIGH(vTiles1) & $f0
	ld h, a
	swap l
	ld a, l
	and $f0
	ld l, a
	ld a, h
	add HIGH(vTiles1) & $f
	ld h, a

	ld a, 1
	ldh [rVBK], a
	ld de, wWildMapTile
	ld b, TILE_SIZE / 2
.loop
	di
.wait
	ldh a, [rSTAT]
	and STAT_BUSY
	jr nz, .wait
	ld a, [de]
	ld [hli], a
	inc e
	ld a, [de]
	ld [hli], a
	ei
	inc e
	dec b
	jr nz, .loop

	ld a, [wWildGenCount]
	ld l, a
	and $f0
	ld e, a
	ld a, l
	and $f
	ld l, a
	ld h, 0
	ld d, h
	sla e
	rl d
	add hl, de
	ld de, vTilemap0 + WILDS_MAP_ROW * TILEMAP_WIDTH + WILDS_MAP_COLUMN
	add hl, de
	di
.wait2
	ldh a, [rSTAT]
	and STAT_BUSY
	jr nz, .wait2
	ld [hl], c
	ei
	xor a
	ldh [rVBK], a
	ret

WildMapDrawSkyTile:
; If the player is above the clouds, draw the tile to wWildMapTile, and return carry and its
; palette in a.
	ld a, BANK(wWildSky)
	ldh [rWBK], a
	ld hl, wWildShrineFlags
	ld b, [hl]
	ld a, [wWildSky]
	and a
	ld a, BANK(wWildMapTile)
	ldh [rWBK], a
	ret z
	farcall WildDrawSkyMapTile
	ld a, c
	scf
	ret

WildMapBiomePals:
; Some biomes share one, but use color 1 for the ground.
	table_width 1
	db 0 ; BIOME_GRASSLAND
	db 1 ; BIOME_FOREST
	db 2 ; BIOME_DESERT
	db 3 ; BIOME_SNOWFIELD
	db 4 ; BIOME_HIGHLANDS
	db 6 ; BIOME_SAVANNA
	db 1 ; BIOME_DEEP_FOREST
	db 4 ; BIOME_SWAMP
	db 3 ; BIOME_GRAVEYARD
	db WILDS_MAP_TEXT ; BIOME_VOLCANO
	assert_table_length NUM_BLOCK_BIOMES

WildMapPatterns:
; grassland
	db %00000000
	db %01000000
	db %00000000
	db %00000100
	db %00000000
	db %00100000
	db %00000000
	db %00000010
; forest
	db %01000100
	db %11101110
	db %01000100
	db %00000000
	db %00010001
	db %10111011
	db %00010001
	db %00000000
; desert
	db %00000000
	db %00110000
	db %01000000
	db %00000000
	db %00000000
	db %00000110
	db %00001000
	db %00000000
; snowfield
	db %00000000
	db %00100000
	db %00000000
	db %00000000
	db %00000001
	db %00000000
	db %00001000
	db %00000000
; highlands
	db %00100000
	db %01010000
	db %10001000
	db %00000000
	db %00000010
	db %00000101
	db %10001000
	db %00000000

; savanna
	db %00000000
	db %01010000
	db %00100000
	db %00000000
	db %00000000
	db %00000101
	db %00000010
	db %00000000
; deep forest
	db %11111111
	db %10111111
	db %11111111
	db %11111011
	db %11111111
	db %11011111
	db %11111111
	db %11111101
; swamp
	db %11111111
	db %10011111
	db %11111111
	db %11111001
	db %11111111
	db %11001111
	db %11111111
	db %11111100
; graveyard
	db %11111111
	db %11011111
	db %10001111
	db %11011111
	db %11111111
	db %11111101
	db %11111000
	db %11111101
; volcano
	db %11111111
	db %11111111
	db %11111111
	db %11111111
	db %11111111
	db %11111111
	db %11111111
	db %11111111

WildMapFogGFX:
	dw `00000000
	dw `00000000
	dw `00010000
	dw `00000000
	dw `00000000
	dw `00000000
	dw `00000001
	dw `00000000

WildMapPageGFX:
MACRO map_page_rows
	rept 4
		dw \1
		dw \2
	endr
ENDM
; spine
	map_page_rows `00013100, `00013100
; ring
	dw `11111111
	dw `11111111
	dw `33333333
	dw `00013100
	dw `00013100
	dw `00013100
	dw `00013100
	dw `00013100
; edge
	map_page_rows `11110101, `11111010
; left
	map_page_rows `00000001, `00000001
; right
	map_page_rows `10000000, `10000000
; top left
	rept 7
		dw `00000000
	endr
	dw `00000001
; top right
	rept 7
		dw `00000000
	endr
	dw `10000000
; bottom left
	dw `00000001
	rept 7
		dw `00000000
	endr
; bottom right
	dw `10000000
	rept 7
		dw `00000000
	endr

WildMapMarkersGFX:
; player
	dw `00333300
	dw `03222230
	dw `32211223
	dw `32111123
	dw `32111123
	dw `32211223
	dw `03222230
	dw `00333300
; camp
	dw `00033000
	dw `00322300
	dw `03222230
	dw `32222223
	dw `33333333
	dw `03113130
	dw `03113130
	dw `03333330
; island in the sky
	dw `00033000
	dw `00322300
	dw `03122130
	dw `32222223
	dw `31111113
	dw `03111130
	dw `00311300
	dw `00033000
; ladder
	dw `33333330
	dw `31333130
	dw `31111130
	dw `31333130
	dw `31111130
	dw `31333130
	dw `33333330
	dw `00000000
; stairs to the lair of a legendary Pokemon
	dw `00030000
	dw `00323000
	dw `03212300
	dw `32111230
	dw `03212300
	dw `00323000
	dw `00030000
	dw `00000000
; house of the player
	dw `00033000
	dw `00322300
	dw `03222230
	dw `32222223
	dw `33333333
	dw `03133130
	dw `03133130
	dw `03333330

WildMapPals:
	RGB 19,29,11, 12,23,05, 09,15,29, 13,09,05 ; grassland
	RGB 10,20,08, 04,11,04, 09,15,29, 13,09,05 ; forest
	RGB 31,28,16, 25,20,08, 09,15,29, 13,09,05 ; desert
	RGB 31,31,31, 18,23,31, 09,15,29, 10,12,18 ; snowfield
	RGB 25,19,12, 17,12,06, 09,15,29, 13,09,05 ; highlands
	RGB 12,12,14, 16,16,18, 12,12,14, 12,12,14 ; fog
	RGB 28,24,09, 20,15,04, 09,15,29, 13,09,05 ; savanna
	RGB 25,20,08, 15,07,06, 09,15,29, 00,00,00 ; page, volcano

WildSkyMapPals:
; Land: grass, sand, lake, sky
	RGB 16,26,12, 30,27,17, 08,14,28, 20,27,31 ; plain
	RGB 09,15,03, 15,08,03, 08,14,28, 20,27,31 ; jungle islands
	RGB 31,28,16, 25,20,08, 09,15,29, 13,09,05 ; edge of the page
	RGB 28,17,20, 30,27,17, 08,14,28, 20,27,31 ; flowers
	RGB 25,19,12, 17,12,06, 09,15,29, 13,09,05 ; spine
	RGB 12,12,14, 16,16,18, 31,31,31, 20,27,31 ; fog, and tiles with only clouds
	RGB 07,11,13, 10,15,18, 14,17,31, 20,27,31 ; magnetic islands
	RGB 25,20,08, 15,07,06, 09,15,29, 00,00,00 ; page

WildUndergroundMapPals:
; Rooms: rock, tunnels, floor of two biomes
	RGB 07,05,07, 20,16,12, 15,17,22, 21,29,31 ; rock, ice
	RGB 07,05,07, 20,16,12, 30,11,04, 05,19,07 ; lava, jungle and primal
	RGB 31,28,16, 25,20,08, 09,15,29, 13,09,05 ; edge of the page
	RGB 07,05,07, 20,16,12, 12,26,22, 07,12,30 ; spring, water
	RGB 25,19,12, 17,12,06, 09,15,29, 13,09,05 ; spine
	RGB 07,05,07, 20,16,12, 31,27,11, 24,12,30 ; desert, crystal, and fog
	RGB 07,05,07, 20,16,12, 14,15,04, 20,31,03 ; swamp, acid
	RGB 25,20,08, 15,07,06, 09,15,29, 00,00,00 ; page

WildMapObjectPal:
	RGB 31,31,31, 31,31,31, 31,05,03, 00,00,00
	RGB 31,31,31, 31,31,31, 31,13,24, 09,04,18 ; the island in the sky
	RGB 31,31,31, 31,31,31, 31,20,02, 00,00,00 ; houses of the player

WildSetCPUSpeed::
; The generated world needs a faster CPU: the Pokemon walking around leave no time to
; spare when the player moves fast, and entering an area takes a while.
; Everywhere else, such as in the link rooms, the normal speed is used.
	call CheckWilds
	jr nc, WildSetNormalSpeed
	; fallthrough

WildSetDoubleSpeed::
	ld de, DoubleSpeed
	jr WildSwitchSpeed

WildSetNormalSpeed::
	ld de, NormalSpeed
	; fallthrough

WildSwitchSpeed:
; Switching speeds turns all interrupts off.
	di
	ldh a, [rIE]
	push af
	ld h, d
	ld l, e
	call _hl_
	pop af
	ldh [rIE], a
	xor a
	ldh [rIF], a
	ei
	ret
