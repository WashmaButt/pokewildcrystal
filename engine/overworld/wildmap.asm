; The world map in the start menu.
;
; It is 16x16 tiles and has two views:
; - near: a pixel is one block. The player is in the middle.
; - world: a pixel is two blocks, so each 16x16-block area is one tile. The camp's area
;   is in the middle; as the world wraps around, that only takes flipping the top bit
;   of both coordinates.
; Areas are drawn from wWildSeed once the player has been there.

DEF WILDS_MAP_COLUMN EQU 2
DEF WILDS_MAP_ROW    EQU 2
DEF WILDS_MAP_FLIP   EQU $88 ; from area numbers (%yyyyxxxx) to tiles

DEF WILDS_MAP_FOG  EQU 5 ; palette of unexplored areas
DEF WILDS_MAP_TEXT EQU 7 ; palette of everything else

WildMarkExplored:
; Remember that the player has been in the current area.
	call WildGetAreaNumber
	call WildGetExploredFlag
	or [hl]
	ld [hl], a
	ret

WildGetAreaNumber:
	ld a, [wWildOriginX]
	swap a
	and $f
	ld b, a
	ld a, [wWildOriginY]
	and $f0
	or b
	ret

WildGetExploredFlag:
; Point hl to the byte with area a's flag, and return its bit in a.
	ld c, a
	and 7
	ld b, a
	ld a, c
	rrca
	rrca
	rrca
	and $1f
	ld hl, wWildExplored
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, 1
	inc b
.loop
	dec b
	ret z
	add a
	jr .loop

WildShowMap::
	call CheckWilds
	call c, WildUpdateBiome
	ld hl, wWildSeed
	ld de, wWildGenSeed
	ld bc, 4
	call CopyBytes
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
	ld a, LCDC_DEFAULT
	ldh [rLCDC], a

	call .PlaceText
	call .PlaceTiles
	call WaitBGMap2
	xor a
	ldh [hBGMapMode], a

	ld hl, WildMapPals
	ld de, wBGPals1
	ld bc, 8 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	ld hl, WildMapObjectPal
	ld de, wOBPals1
	ld bc, 1 palettes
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
	ld bc, 2 tiles
	jp CopyBytes

.PlaceText:
	ld a, [wWildBiome]
	add WILDS_LANDMARK
	ld e, a
	farcall GetLandmarkName
	ld de, wStringBuffer1
	hlcoord 1, 0
	call PlaceString

; At least one area is always explored, so a count of 0 is 256.
	ld hl, wWildExplored
	ld b, wWildExploredEnd - wWildExplored
	call CountSetBits
	ld hl, wStringBuffer2
	ld [hl], 0
	and a
	jr nz, .got_count
	inc [hl]
.got_count
	inc hl
	ld [hld], a
	ld d, h
	ld e, l
	hlcoord 12, 0
	lb bc, 2, 3
	call PrintNum
	ld de, .Total
	hlcoord 15, 0
	call PlaceString

	ld de, .WorldHint
	ld a, [wWildMapWorldView]
	and a
	jr z, .got_hint
	ld de, .NearHint
.got_hint
	hlcoord 1, 1
	jp PlaceString

.Total:
	db "/256@"
.WorldHint:
	db "A: WORLD@"
.NearHint:
	db "A: NEARBY@"

.PlaceTiles:
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_AREA
	ld a, WILDS_MAP_TEXT
	call ByteFill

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
; Set wWildMapPlayerX and Y to the player's block. Indoors is always at the camp.
	lb de, WILDS_CAMP_X, WILDS_CAMP_Y
	call CheckWilds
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
.got_player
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
	push de
	xor a ; tile
	call .PlaceSprite
	ld a, [wShadowOAMSprite00YCoord]
	ld [wWildMapPlayerSpriteY], a
	pop de
	lb de, WILDS_CAMP_Y, WILDS_CAMP_X
	ld a, 1 ; tile

.PlaceSprite:
; Place tile a at block e, d of the world.
	push af
	ld a, [wWildMapPlayerY]
	ld b, a
	ld a, d
	call .GetCoord
	add OAM_Y_OFS + WILDS_MAP_ROW * TILE_WIDTH - 4
	ld [hli], a
	ld a, [wWildMapPlayerX]
	ld b, a
	ld a, e
	call .GetCoord
	add OAM_X_OFS + WILDS_MAP_COLUMN * TILE_WIDTH - 4
	ld [hli], a
	pop af
	ld [hli], a
	xor a ; attributes
	ld [hli], a
	ret

.GetCoord:
; Return the pixel on the map for block a, when the player is at block b.
	ld c, a
	ld a, [wWildMapWorldView]
	and a
	ld a, c
	jr z, .near
	xor $80
	srl a
	ret

.near
; What is too far away is shown at the edge, which tells the way back to camp.
	sub b
	add $80 ; distance, from $00 (far left) to $80 (here) to $ff (far right)
	cp $80 - 60
	jr nc, .not_left
	ld a, $80 - 60
.not_left
	cp $80 + 52
	jr c, .not_right
	ld a, $80 + 52
.not_right
	sub $80 - 64
	ld c, a
	ld a, b
	and 8 - 1
	add c
	ret

WildDrawMap:
; Draw the explored tiles over the fog. This can take a few seconds when everything
; is explored, so it's done with the screen on. Stop and return carry if a button is
; pressed.
	xor a
.loop
	ld [wWildGenCount], a
	ld d, a
	ld a, [wWildMapWorldView]
	and a
	jr nz, .world

; near: every tile is a quarter of an area, 8x8 blocks
	ld a, [wWildMapPlayerX]
	call .GetNearCoord
	ld a, d
	and $f
	add e
	and 32 - 1
	ld [wWildGenX], a
	ld a, [wWildMapPlayerY]
	call .GetNearCoord
	ld a, d
	swap a
	and $f
	add e
	and 32 - 1
	ld [wWildGenY], a
	srl a
	swap a
	ld b, a
	ld a, [wWildGenX]
	srl a
	or b
	call WildGetExploredFlag
	and [hl]
	jr z, .next
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildMapElevation)
	ldh [rWBK], a
	call WildMapGetNearElevation
	call WildMapGetNearBiome
	push af
	call WildMapDrawNearTile
	jr .show

.world
	ld a, d
	xor WILDS_MAP_FLIP
	ld d, a
	call WildGetExploredFlag
	and [hl]
	jr z, .next
	ld a, d
	and $f
	ld [wWildGenX], a
	ld a, d
	swap a
	and $f
	ld [wWildGenY], a
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildMapElevation)
	ldh [rWBK], a
	call WildMapGetElevation
	call WildMapGetBiome
	push af
	call WildMapDrawTile

.show
	pop af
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
; Return the leftmost (or topmost) quarter of an area for a player at block a in e.
	rrca
	rrca
	rrca
	and 32 - 1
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
	call WildStartNoiseCells.GetNoise
	ld [hli], a
	inc d
	ld a, d
	and b
	ld d, a
	call WildStartNoiseCells.GetNoise
	ld [hli], a
	pop de
	ret

WildMapGetNearElevation:
; Get the elevation at the corners of an 8x8-block quarter, multiplied by 128.
	ld a, [wWildGenX]
	srl a
	ld d, a
	ld a, [wWildGenY]
	srl a
	ld e, a
	call WildMapGetElevation.GetLargeLayer

	ld a, [wWildGenX]
	ld d, a
	and 1
	ld c, a
	ld a, [wWildGenY]
	ld e, a
	and 1
	ld b, a
	add a
	add b
	add c
	add a
	add a
	ld c, a
	ld b, 0
	ld hl, WildMapGetElevation.Corners
	add hl, bc
	ld bc, wWildMapElevation
	push de
	call .GetRow
	pop de
	ld a, 4 ; skip the third point
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	inc e
	ld a, e
	and 32 - 1
	ld e, a
.GetRow:
	call WildMapGetElevation.GetPoint
	inc d
	ld a, d
	and 32 - 1
	ld d, a
	jp WildMapGetElevation.GetPoint

WildMapGetElevation:
; Get the area's elevation at a grid of 3x3 points, 8 blocks apart, multiplied by 128.
; Both elevation layers are linear in between.
	ld a, [wWildGenX]
	ld d, a
	ld a, [wWildGenY]
	ld e, a
	call .GetLargeLayer

	ld a, [wWildGenX]
	add a
	ld d, a
	ld a, [wWildGenY]
	add a
	ld e, a

	ld hl, .Corners
	ld bc, wWildMapElevation
	ld a, 3
.row_loop
	push af
	push de
	ld a, 3
.column_loop
	push af
	call .GetPoint
	inc d
	ld a, d
	and 32 - 1
	ld d, a
	pop af
	dec a
	jr nz, .column_loop
	pop de
	inc e
	ld a, e
	and 32 - 1
	ld e, a
	pop af
	dec a
	jr nz, .row_loop
	ret

.GetLargeLayer:
; Get the corners of the large layer at d, e and prepare for the small one.
	map_salts 0, $00, 1, $00
	ld a, 1
	ld [wWildGenAmplitude], a
	ld b, 16 - 1
	call WildMapGetCorners
	map_salts 1, $5a, 2, $00
	ld a, 2
	ld [wWildGenAmplitude], a
	ret

.GetPoint:
; the large layer: the average of four corners
	push de
	push bc
	ld de, 0
	ld b, 4
.corner_loop
	ld a, [hli]
	push hl
	ld hl, wWildMapCorners
	add l
	ld l, a
	ld a, [hl]
	pop hl
	add e
	ld e, a
	jr nc, .no_carry
	inc d
.no_carry
	dec b
	jr nz, .corner_loop
	pop bc
	push hl
	ld h, d
	ld l, e
rept 5
	add hl, hl ; four times the average, times 32
endr
	ld a, l
	ld [bc], a
	inc c
	ld a, h
	ld [bc], a
	dec c
	pop hl
	pop de

; the small layer
	call WildStartNoiseCells.GetNoise
	push de
	ld d, a
	ld e, 0
	srl d
	rr e
	ld a, [bc]
	add e
	ld [bc], a
	inc c
	ld a, [bc]
	adc d
	ld [bc], a
	inc c
	pop de
	ret

.Corners:
; which corners make up each point
	db 0, 0, 0, 0,  0, 1, 0, 1,  1, 1, 1, 1
	db 0, 2, 0, 2,  0, 1, 2, 3,  1, 3, 1, 3
	db 2, 2, 2, 2,  2, 3, 2, 3,  3, 3, 3, 3

WildMapGetNearBiome:
; Return the biome at the center of an 8x8-block quarter in a.
	ld a, [wWildMapElevation + 1]
	ld b, a
	ld a, [wWildMapElevation + 3 * 2 + 1]
	add b
	srl a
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
; Return the biome at the area's center in a.
	ld a, [wWildMapElevation + (3 + 1) * 2 + 1]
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
; Climate cells are 2 areas wide, so the centers are at 2/8 and 6/8.
	srl a
	ld c, 2
	ret nc
	ld c, 6
	ret

WildMapGetBiomeAtPoint:
; Return the biome in climate cell d, e in a, by the same rules as WildPlaceBlocks.
	map_salts 3, $3c, 0, $c3
	call .GetClimate
	cp WILDS_COLD
	ld b, BIOME_SNOWFIELD
	jr c, .done
	ld c, a
	ld a, [wWildMapCenterElevation]
	add a
	jr nc, .got_elevation
	ld a, $ff
.got_elevation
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
	map_salts 0, $96, 3, $69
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
	ld l, a
	ld a, h
	cp WILDS_SWAMP_LEVEL
	ld b, BIOME_SWAMP
	jr c, .done
	ld a, l
	cp WILDS_VERY_WET
	ld b, BIOME_FOREST
	jr c, .done
	ld b, BIOME_DEEP_FOREST
.done
	ld a, b
	ret

.GetClimate:
	push de
	ld a, 1
	ld [wWildGenAmplitude], a
	ld b, 8 - 1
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
	ld a, h
	pop de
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

MACRO divide_change
; Divide the signed change \1 by \2.
	rept \2
		sra HIGH(\1)
		rr LOW(\1)
	endr
ENDM

MACRO draw_pixel
; Shift a pixel with elevation hl into b (rock) and c (rock or water), and add de to hl.
	assert WILDS_WATER_LEVEL % 2 == 0 && WILDS_CLIFF_LEVEL % 2 == 0
	ld a, h
	cp WILDS_CLIFF_LEVEL / 2
	ccf
	rl b
	ld a, h
	sub WILDS_WATER_LEVEL / 2
	cp (WILDS_CLIFF_LEVEL - WILDS_WATER_LEVEL) / 2
	ccf
	rl c
	add hl, de
ENDM

MACRO get_edge
; Copy the elevation at hl to de, followed by how much it changes per row until the
; point \1 bytes further, \2 rows (as a power of 2) below. Move to the next point.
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
ENDM

MACRO get_pixels
; Point hl to the elevation at edge hl and de to its change per pixel until the next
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

WildMapStartTile:
; Use biome a's pattern for the ground.
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, WildMapPatterns
	add hl, de
	ld a, l
	ld [wWildMapPattern], a
	ld a, h
	ld [wWildMapPattern + 1], a
	ld a, LOW(wWildMapTile)
	ld [wWildMapTilePointer], a
	ret

WildMapFinishRow:
; Add a row to the tile and move the edges down.
; b: rock, c: rock or water
; color 0: ground, 1: pattern, 2: water, 3: rock
	ld hl, wWildMapPattern
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, c
	cpl
	and [hl]
	or b
	ld d, a
	inc hl
	ld a, l
	ld [wWildMapPattern], a
	ld a, h
	ld [wWildMapPattern + 1], a
	ld h, HIGH(wWildMapTile)
	ld a, [wWildMapTilePointer]
	ld l, a
	ld a, d
	ld [hli], a
	ld a, c
	ld [hli], a
	ld a, l
	ld [wWildMapTilePointer], a

	ld hl, wWildMapEdges
	ld b, 3
.loop
	add_change
	dec b
	jr nz, .loop
	ret

WildMapDrawNearTile:
; Draw 8x8 blocks of biome a to wWildMapTile.
	call WildMapStartTile
	ld hl, wWildMapElevation
	ld de, wWildMapEdges
	get_edge 2 * 2, 3
	get_edge 2 * 2, 3
	ld b, 8
.row_loop
	push bc
	ld hl, wWildMapEdges
	get_pixels 3
rept 8
	draw_pixel
endr
	call WildMapFinishRow
	pop bc
	dec b
	jp nz, .row_loop
	ret

WildMapDrawTile:
; Draw a whole area of biome a to wWildMapTile.
	call WildMapStartTile
	ld hl, wWildMapElevation
	call .DrawHalf
	ld hl, wWildMapElevation + 3 * 2
.DrawHalf:
	ld de, wWildMapEdges
rept 3
	get_edge 3 * 2, 2
endr
	ld b, 4
.row_loop
	push bc
	ld hl, wWildMapEdges
	call .DrawFourPixels
	ld hl, wWildMapEdges + 4
	call .DrawFourPixels
	call WildMapFinishRow
	pop bc
	dec b
	jr nz, .row_loop
	ret

.DrawFourPixels:
	get_pixels 2
rept 4
	draw_pixel
endr
	ret

WildMapShowTile:
; Copy wWildMapTile to tile [wWildGenCount] on the screen, and give it biome a's palette.
	add LOW(.Palettes)
	ld l, a
	adc HIGH(.Palettes)
	sub l
	ld h, a
	ld a, [hl]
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

.Palettes:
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

WildMapPals:
	RGB 19,29,11, 12,23,05, 09,15,29, 13,09,05 ; grassland
	RGB 10,20,08, 04,11,04, 09,15,29, 13,09,05 ; forest
	RGB 31,28,16, 25,20,08, 09,15,29, 13,09,05 ; desert
	RGB 31,31,31, 18,23,31, 09,15,29, 10,12,18 ; snowfield
	RGB 25,19,12, 17,12,06, 09,15,29, 13,09,05 ; highlands
	RGB 12,12,14, 16,16,18, 12,12,14, 12,12,14 ; fog
	RGB 28,24,09, 20,15,04, 09,15,29, 13,09,05 ; savanna
	RGB 31,31,31, 15,07,06, 09,15,29, 00,00,00 ; text, volcano

WildMapObjectPal:
	RGB 31,31,31, 31,31,31, 31,05,03, 00,00,00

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
