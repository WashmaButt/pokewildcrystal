; The generated world.
;
; Apart from sWildExplored for the world map, nothing but wWildSeed is saved. Every area is built from the seed when the player
; enters it, and a block only depends on the seed and its own coordinates, so areas
; always line up and always come back the same.
;
; Six layers of value noise (random values on a grid, blended in between) give each
; block corner an elevation (two layers), vegetation, temperature, moisture and a river
; field.
; - Elevation makes seas, lakes and plateaus. Working with corners means every block edge
;   matches its neighbor, so coasts and cliffs always close up.
; - Rivers follow a contour line of the river field through low ground.
; - Temperature, moisture and elevation choose the biome.
; - Vegetation makes patches of tall grass, and bends the borders between biomes.
; - A hash of the block's coordinates scatters trees and details.

; layout of a row in wWildGenRows; there is one row per line of block corners
rsreset
DEF WILDS_ELEVATION   rb WILDS_BUFFER_SIZE + 1
DEF WILDS_VEGETATION  rb WILDS_BUFFER_SIZE + 1
DEF WILDS_TEMPERATURE rb WILDS_BUFFER_SIZE + 1
DEF WILDS_MOISTURE    rb WILDS_BUFFER_SIZE + 1
; the river field at first; then bit 0: water, bit 4: cliff; bits 2 and 6: the same for
; the corner below
DEF WILDS_FEATURES    rb WILDS_BUFFER_SIZE + 1
DEF WILDS_ROW_STRIDE EQU $80
	assert _RS <= WILDS_ROW_STRIDE

; the same for the sky (see engine/overworld/wildsky.asm). The first two have SKY_MARGIN more corners on
; each side, and as many more rows above and below, in wWildNextBlocks and wWildNextHashes.
	rsset SKY_MARGIN
DEF SKY_CORNERS    rb SKY_CORNER_COUNT ; the elevation, then flags: land, water, grass
DEF SKY_LAKE_NOISE rb SKY_CORNER_COUNT
	rsset SKY_LAKE_NOISE - SKY_MARGIN + SKY_CORNER_COUNT
; Then there's a bit for each corner. The last bit is for what's outside, and always set.
DEF SKY_ROW_SIZE EQU 4
	assert SKY_CORNER_COUNT == SKY_ROW_SIZE * 8 - 1
DEF SKY_LAND       rb SKY_ROW_SIZE
DEF SKY_INNER      rb SKY_ROW_SIZE
DEF SKY_LAKE       rb SKY_ROW_SIZE
DEF SKY_ERODED     rb SKY_ROW_SIZE
DEF SKY_GROTTO     rb SKY_ROW_SIZE
; The rows in the margin end here.
	assert _RS <= wWildNextBlocks + WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE - (wWildGenRows - WILDS_ROW_STRIDE)
	assert _RS <= wWildGenCellState - (wWildGenRows + (WILDS_BUFFER_SIZE + SKY_MARGIN) * WILDS_ROW_STRIDE)
DEF SKY_THEME      rb WILDS_BUFFER_SIZE + 1
DEF SKY_IS_GROTTO  rb 1 ; only in the first row: nonzero if the player dived
; likewise
DEF SKY_KIND       rb 1 ; SKY_KIND_* of the area
DEF SKY_KINDS      rb 4 ; of the regions around the point where they meet
DEF SKY_BORDER_X   rb 1 ; the corners between them, plus SKY_BORDER_BIAS
DEF SKY_BORDER_Y   rb 1
	assert _RS <= WILDS_ROW_STRIDE

; the same for the underground
	rsreset
DEF UNDERGROUND_SHAPE    rb UNDERGROUND_CORNERS
DEF UNDERGROUND_PLANTS   rb UNDERGROUND_CORNERS ; and pillars
DEF UNDERGROUND_TUNNELS  rb UNDERGROUND_CORNERS
DEF UNDERGROUND_WETNESS  rb UNDERGROUND_CORNERS
DEF UNDERGROUND_FEATURES rb UNDERGROUND_CORNERS
DEF UNDERGROUND_ROW_END  rb 1 ; right of the last corner
DEF UNDERGROUND_HAS_POOL rb 1 ; anywhere in the row?
	assert _RS <= WILDS_ROW_STRIDE

; Blending rounds down, which can take it a bit below the lowest noise value.
; This is added to all noise values so they stay positive.
DEF WILDS_NOISE_MARGIN EQU 4

WildPermutation:
; 0-255 in random order
	assert LOW(WildPermutation) == 0
	db $e9, $fe, $42, $b7, $0f, $d3, $ea, $de, $77, $bb, $b0, $9f, $13, $86, $11, $24
	db $c1, $12, $e1, $65, $b4, $98, $28, $c5, $5c, $f5, $50, $49, $76, $54, $cb, $ba
	db $36, $bc, $99, $ca, $a5, $9e, $b1, $47, $8b, $e3, $1c, $59, $88, $cf, $79, $31
	db $f9, $5b, $9d, $26, $0d, $eb, $ee, $57, $d9, $fa, $0c, $32, $dd, $7b, $ef, $27
	db $a2, $52, $3c, $3f, $9c, $69, $6b, $53, $74, $43, $a3, $14, $15, $a9, $25, $71
	db $60, $90, $c6, $22, $1f, $23, $84, $39, $d6, $0a, $09, $56, $04, $20, $89, $95
	db $17, $e6, $a8, $a0, $dc, $1d, $66, $bf, $4c, $8f, $2a, $94, $93, $4f, $45, $e8
	db $e5, $be, $f0, $2d, $68, $a7, $ac, $40, $aa, $bd, $46, $d4, $2e, $6f, $3d, $0e
	db $6d, $34, $21, $62, $01, $e2, $e0, $5a, $c8, $83, $fd, $c7, $d7, $33, $03, $df
	db $b5, $92, $2b, $9a, $4e, $0b, $f4, $d0, $7d, $5e, $ec, $85, $29, $1b, $82, $cc
	db $16, $5f, $8c, $5d, $2c, $c0, $67, $3e, $7a, $08, $ae, $64, $b3, $7f, $96, $48
	db $4d, $30, $ab, $81, $d2, $80, $b6, $55, $f8, $4b, $d1, $a1, $2f, $19, $a4, $8e
	db $6a, $da, $4a, $75, $f6, $ce, $ad, $f1, $58, $3b, $8d, $f7, $70, $e7, $38, $87
	db $db, $b9, $6c, $37, $af, $f2, $02, $8a, $f3, $06, $05, $ed, $51, $1a, $97, $3a
	db $fc, $b8, $ff, $72, $b2, $00, $c4, $fb, $9b, $6e, $63, $d5, $e4, $07, $7c, $18
	db $35, $c9, $61, $a6, $78, $73, $c2, $7e, $1e, $41, $10, $c3, $cd, $d8, $91, $44

; Biomes should be large, and seas and mountains as well, but with a detailed outline. So the noise that
; they depend on has cells of 64 blocks, and then points are added between those, which are moved up or
; down a bit from the average: up to 16 for the climate, or 19 for the elevation. That makes cells of
; 32 blocks, which are the largest ones that the generator can draw.
DEF NOISE_LARGE_F  EQU 7
DEF NOISE_ROUGH_F  EQU 6 ; for the elevation
DEF NOISE_RAISED_F EQU 4 ; plus 16
DEF CLIMATE_NOISE   EQU 1 << NOISE_LARGE_F | 1
DEF ELEVATION_NOISE EQU 1 << NOISE_LARGE_F | 1 << NOISE_ROUGH_F | 1
DEF HILLS_NOISE     EQU 1 << NOISE_RAISED_F | 3 ; these are small, so there are few tiny ponds and peaks
DEF RIVER_NOISE     EQU 1

MACRO noise_layer
;\1: log2 of the cell size
;\2: right shift of the noise value (0-255), and NOISE_*_F
;\3, \4: salt 1: index into wWildSeed, value to xor
;\5, \6: salt 2: likewise
;\7: FALSE to replace the field, TRUE to add to it
;\8: field
	db \1, \2, \3, \4, \5, \6, \7, \8
ENDM

WildNoiseLayers:
	noise_layer 5, ELEVATION_NOISE, 0, $00, 1, $00, FALSE, WILDS_ELEVATION
	noise_layer 3, HILLS_NOISE, 1, $5a, 2, $00, TRUE,  WILDS_ELEVATION
.Vegetation
	noise_layer 2, 1, 2, $a5, 3, $00, FALSE, WILDS_VEGETATION
.Temperature
	noise_layer 5, CLIMATE_NOISE, 3, $3c, 0, $c3, FALSE, WILDS_TEMPERATURE
.Moisture
	noise_layer 5, CLIMATE_NOISE, 0, $96, 3, $69, FALSE, WILDS_MOISTURE
.Rivers
	noise_layer 5, RIVER_NOISE, 2, $2d, 1, $d2, FALSE, WILDS_FEATURES
.End
DEF NUM_WILDS_LAYERS EQU (WildNoiseLayers.End - WildNoiseLayers) / 8

WildSkyNoiseLayers:
; the land, the lakes, and what grows there
	noise_layer 4, 1, 0, $00, 1, $00, FALSE, SKY_CORNERS - SKY_MARGIN
	noise_layer 3, 2, 1, $5a, 2, $00, TRUE,  SKY_CORNERS - SKY_MARGIN
	noise_layer 4, 1, 2, $3c, 3, $00, FALSE, SKY_LAKE_NOISE - SKY_MARGIN
	noise_layer 3, 2, 3, $a5, 0, $00, TRUE,  SKY_LAKE_NOISE - SKY_MARGIN
.Theme
	noise_layer 4, 1, 3, $69, 1, $96, FALSE, SKY_THEME

WildUndergroundNoiseLayers:
; the edges of rooms, pillars and grass, tunnels, pools
	noise_layer 3, 1, 0, $00, 1, $00, FALSE, UNDERGROUND_SHAPE
	noise_layer 2, 1, 2, $a5, 3, $00, FALSE, UNDERGROUND_PLANTS
	noise_layer 4, 1, 3, $3c, 0, $c3, FALSE, UNDERGROUND_TUNNELS
	noise_layer 3, 1, 1, $5a, 2, $69, FALSE, UNDERGROUND_WETNESS
.End
DEF NUM_WILDS_UNDERGROUND_LAYERS EQU (WildUndergroundNoiseLayers.End - WildUndergroundNoiseLayers) / 8

WildBiomeScatter:
; For a block hash below the first value: trees. Below the second: a single tree.
; From the third up: a detail such as flowers.
; Corners with vegetation from the fourth value up have tall grass.
	table_width 4
	db  10,  26, 214,  78 ; BIOME_GRASSLAND
	db  72, 127, 236,  74 ; BIOME_FOREST (with many more, parts of it would be closed off)
	db   0,  22, 226,  90 ; BIOME_DESERT
	db  30,  62, 246,  80 ; BIOME_SNOWFIELD
	db   0,  34, 214,  84 ; BIOME_HIGHLANDS
	db  14,  30, 236,  70 ; BIOME_SAVANNA
	db  72, 100, 236,  78 ; BIOME_DEEP_FOREST
	db  20,  40, 255,  84 ; BIOME_SWAMP (its hashes are half as high; see .swamp)
	db  26,  54, 238,  80 ; BIOME_GRAVEYARD
	db   8,  30,   0,   0 ; BIOME_VOLCANO (it has lava instead)
	assert_table_length NUM_BLOCK_BIOMES

WildBiomeBerryTrees:
; block of the biome's berry tree, or 0
	table_width 1
	db WILDS_BLOCK_BERRY_TREE + 0 ; BIOME_GRASSLAND
	db WILDS_BLOCK_BERRY_TREE + 1 ; BIOME_FOREST
	db 0                          ; BIOME_DESERT
	db WILDS_BLOCK_BERRY_TREE + 2 ; BIOME_SNOWFIELD
	db 0                          ; BIOME_HIGHLANDS
	db 0                          ; BIOME_SAVANNA
	db 0                          ; BIOME_DEEP_FOREST
	db 0                          ; BIOME_SWAMP
	db 0                          ; BIOME_GRAVEYARD
	db 0                          ; BIOME_VOLCANO
	assert_table_length NUM_BLOCK_BIOMES

WildBiomeLargeTrees:
; block of the biome's large tree, which takes the place of every other pair of trees, or 0
	table_width 1
	db WILDS_LARGE_TREE_BLOCKS + 0 ; BIOME_GRASSLAND
	db WILDS_LARGE_TREE_BLOCKS + 1 ; BIOME_FOREST
	db 0                           ; BIOME_DESERT
	db WILDS_BLOCK_SNOWY_TREE      ; BIOME_SNOWFIELD
	db 0                           ; BIOME_HIGHLANDS
	db WILDS_LARGE_TREE_BLOCKS + 3 ; BIOME_SAVANNA
	db WILDS_LARGE_TREE_BLOCKS + 2 ; BIOME_DEEP_FOREST
	db WILDS_LARGE_TREE_BLOCKS + 4 ; BIOME_SWAMP
	db WILDS_LARGE_TREE_BLOCKS + 5 ; BIOME_GRAVEYARD
	db 0                           ; BIOME_VOLCANO
	assert_table_length NUM_BLOCK_BIOMES

WildQuicksandBlocks:
; which block to use for each mask of corners that are dry, or 0
	db WILDS_BLOCK_QUICKSAND          ; %0000
	db WILDS_BLOCK_QUICKSAND          ; %0001
	db WILDS_BLOCK_QUICKSAND          ; %0010
	db WILDS_BLOCK_QUICKSAND_HALF + 1 ; %0011
	db WILDS_BLOCK_QUICKSAND          ; %0100
	db WILDS_BLOCK_QUICKSAND_HALF + 3 ; %0101
	db WILDS_BLOCK_QUICKSAND          ; %0110
	db 0                              ; %0111
	db WILDS_BLOCK_QUICKSAND          ; %1000
	db WILDS_BLOCK_QUICKSAND          ; %1001
	db WILDS_BLOCK_QUICKSAND_HALF + 2 ; %1010
	db 0                              ; %1011
	db WILDS_BLOCK_QUICKSAND_HALF + 0 ; %1100
	db 0, 0, 0

WildGrassMasks:
; which block of tall grass to use for each mask of corners
	db -1, 0, 1, 2, 3, 4, 5, 5, 6, 8, 7, 8, 9, 10, 11, 12

WildMoveToNextArea::
; Move the origin to the area the player is walking into, and make all connections
; lead to the right map: WILDS_CAMP for the area at 0, 0, or else WILDS.
	call WildMoveMonsToNextArea
	ld hl, wWildOriginX
	ld a, [wPlayerStepDirection]
	cp LEFT
	ld b, -WILDS_AREA_SIZE
	jr z, .move
	cp RIGHT
	ld b, WILDS_AREA_SIZE
	jr z, .move
	ld hl, wWildOriginY
	cp UP
	ld b, -WILDS_AREA_SIZE
	jr z, .move
	ld b, WILDS_AREA_SIZE
.move
	ld a, [hl]
	add b
	ld [hl], a
; Is that on another page of the world?
	and a
	jr z, .maybe_right
	cp -WILDS_AREA_SIZE
	jr nz, .same_page
	bit 7, b ; to the left or up
	jr z, .same_page
	jr .other_page
.maybe_right
	bit 7, b
	jr nz, .same_page
.other_page
	ld a, l
	sub LOW(wWildOriginX)
	inc a ; 1 for x, 2 for y
	assert WILDS_PAGE_X_F == 0 && WILDS_PAGE_Y_F == 1 && wWildOriginY == wWildOriginX + 1
	ld hl, wWildPage
	xor [hl]
	ld [hl], a
.same_page

	ld a, [wWildOriginX]
	ld b, a
	ld a, [wWildOriginY]
	or b
	ld b, a
	ld a, [wWildPage]
	or b
	ld a, MAP_WILDS
	jr nz, .got_map
	ld a, MAP_WILDS_CAMP
.got_map
	ld [wNorthConnectedMapNumber], a
	ld [wSouthConnectedMapNumber], a
	ld [wWestConnectedMapNumber], a
	ld [wEastConnectedMapNumber], a
	ret

WildGenerateMap::
; Fill wOverworldMapBlocks with the current area and the blocks around it.
	ld a, [wWildNextState]
	cp WILD_NEXT_TAKEN
	jr z, .taken
	ld hl, wOverworldMapBlocks
	ld bc, wOverworldMapBlocksEnd - wOverworldMapBlocks
	xor a
	call ByteFill
	call WildCancelNextArea
.taken
	call WildSetTileset
	ld a, [wWildDungeonFloor]
	and a
	jp nz, WildMakeDungeon
	ld a, [wMapNumber]
	cp MAP_WILDS_CAMP
	jr nz, .got_origin
	xor a
	ld [wWildOriginX], a
	ld [wWildOriginY], a
	ld [wWildPage], a
.got_origin
	farcall WildMarkExplored
	call WildSetWeatherFront
	call WildGenerateSurface
	ld a, [wWildSky]
	and a
	ret nz
	call WildCheckSeaFloor
	ret z
	farcall WildPrepareBuilds
	farcall WildLoadSkins
	ret

WildGenerateSurface:
	ld hl, wWildNextState
	ld a, [hl]
	ld [hl], WILD_NEXT_NONE
	cp WILD_NEXT_TAKEN
	call nz, WildPrepareSurface
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildNextBlocks)
	ldh [rWBK], a
	ld hl, wWildNextBlocks
	ld de, wOverworldMapBlocks
	ld bc, WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE
	call CopyBytes
	ld hl, wWildNextHashes
	ld de, wWildBlockSkins
	ld bc, WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE
	call CopyBytes
	pop af
	ldh [rWBK], a

	ld a, [wWildSky]
	and a
	jp nz, WildRemovePickedBerries
	call WildCheckSeaFloor
	jp z, WildMakeSeaFloor
	farcall WildPlaceShrine
	farcall WildClearForestEdge
	call WildRemovePickedBerries

	ld a, [wMapNumber]
	cp MAP_WILDS_CAMP
	jp z, WildPlaceCamp
	ret

WildPrepareSurface::
; Fill wWildNextBlocks and wWildNextHashes with everything that depends only on the seed.
	ld hl, wWildSeed
	ld de, wWildGenSeed
	ld bc, 4
	call CopyBytes
	ld a, [wWildOriginX]
	sub MAP_CONNECTION_PADDING_WIDTH
	ld [wWildGenX], a
	ld a, [wWildOriginY]
	sub MAP_CONNECTION_PADDING_WIDTH
	ld [wWildGenY], a
	farcall WildSkySeed
	ldh a, [rWBK]
	push af
	ld hl, WildNoiseLayers
	ld b, NUM_WILDS_LAYERS
	ld a, [wWildSky]
	and a
	jr z, .got_layers
	ld hl, WildSkyNoiseLayers
	lb bc, (WildSkyNoiseLayers.Theme - WildSkyNoiseLayers) / 8, -SKY_MARGIN
	ld a, SKY_CORNER_COUNT
	call .AddLayers
	ld hl, WildSkyNoiseLayers.Theme
	ld b, 1
	ld c, SKY_MARGIN
	jr .move
.got_layers
	ld c, 0
.move
	ld a, WILDS_BUFFER_SIZE + 1
	call .AddLayers
	farcall WildMakeSky
	jr c, .done
	call WildFindFeatures
	call WildPlaceBlocks
.done
	pop af
	ldh [rWBK], a
	ret

.AddLayers:
; Move wWildGenX and wWildGenY by c, then work out the b layers at hl for a rows of as many corners.
	push af
	ld a, BANK(wWildPage)
	ldh [rWBK], a
	ld a, [wWildGenX]
	add c
	ld [wWildGenX], a
	ld d, a
	ld a, [wWildGenY]
	add c
	ld [wWildGenY], a
	ld e, a
	call WildGetBlockPage
	ld c, a
	ld a, BANK(wWildGenRows)
	ldh [rWBK], a
	ld a, c
	ld [wWildGenPage], a
	pop af
	ld [wWildGenSize], a
	jp WildAddNoiseLayers

DEF BORDER EQU 2 ; how far the vegetation moves the borders of biomes to either side

WildFindSurfaceCaves::
; Like WildGenerateSurface, but only put the entrances of caves in the current area where they are
; in wWildNextBlocks. There may be a few other blocks, but the rest is 0. That's all that the
; underground has to know, and it takes much less time. Celebi's shrine and the camp may be in the way
; (see UndergroundFindEntrances).
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildNextBlocks)
	ldh [rWBK], a
	ld hl, wWildNextBlocks
	ld bc, WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE
	xor a
	call ByteFill
	pop af
	ldh [rWBK], a
	call WildCheckSeaFloor
	ret z
	ld hl, wWildSeed
	ld de, wWildGenSeed
	ld bc, 4
	call CopyBytes
	ld a, [wWildOriginX]
	ld [wWildGenX], a
	ld a, [wWildOriginY]
	ld [wWildGenY], a
	ld a, [wWildPage]
	ld c, a

	ldh a, [rWBK]
	push af
	ld a, BANK(wWildGenRows)
	ldh [rWBK], a
	ld a, c
	ld [wWildGenPage], a
	ld a, [wWildGenX]
	ld [wWildGenAreaX], a
	ld a, [wWildGenY]
	ld [wWildGenAreaY], a
	ld a, WILDS_AREA_SIZE + 1
	ld [wWildGenSize], a
	xor a
	ld [wWildGenHasBiomes], a
	ld hl, WildNoiseLayers
	ld b, (WildNoiseLayers.Vegetation - WildNoiseLayers) / 8 ; the elevation
	call WildAddNoiseLayers
	ld hl, WildNoiseLayers.Temperature
	call WildAddNoiseLayer
	ld hl, WildNoiseLayers.Rivers
	call WildAddNoiseLayer
	call WildFindFeatures

; Find the two columns that can have entrances in cliffs, as in WildPlaceBlocks.
	ld hl, wWildGenY
	inc [hl]
	ld a, [wWildGenX]
	rrca
	rrca
	rrca
	and $1f
	ld b, a
	call .GetCaveColumn
	ld [wWildGenCaveColumns], a
	inc b
	call .GetCaveColumn
	add WILDS_AREA_SIZE / 2
	ld [wWildGenCaveColumns + 1], a

	ld hl, wWildGenRows
	ld d, 0
.row
	push hl
	ld e, 0
.column
; a = corners with water (bits 0-3) and cliffs (bits 4-7)
	push hl
	ld a, l
	add WILDS_FEATURES
	ld l, a
	ld a, [hli]
	ld b, a
	ld a, [hl]
	add a
	or b
	pop hl
	cp (WILDS_FRONT_CLIFF + 1) << 4
	jr nz, .next
	ld a, [wWildGenCaveColumns]
	cp e
	jr z, .place
	ld a, [wWildGenCaveColumns + 1]
	cp e
	jr nz, .next
.place
	call .PlaceBlock
	jr .next

.next
	inc l
	inc e
	bit 4, e
	assert WILDS_AREA_SIZE == 1 << 4
	jr z, .column
	pop hl
	ld bc, WILDS_ROW_STRIDE
	add hl, bc
	inc d
	bit 4, d
	jr z, .row

	pop af
	ldh [rWBK], a
	ret

.GetCaveColumn:
; Return the column of half b, relative to the half. Preserves b.
	ld a, b
	and $1f
	ld h, HIGH(WildPermutation)
	call WildPlaceBlocks.GetEntranceHash
	and %11
	add 2
	ret

.PlaceBlock:
; Have WildPlaceBlocks work out the block at e, d of the area, with its corner at hl.
; Preserves de and hl.
	push hl
	push de
	ld a, [wWildGenHasBiomes]
	and a
	jr nz, .has_biomes
	inc a
	ld [wWildGenHasBiomes], a
	push hl
	push de
	ld a, [wWildGenAreaY]
	ld [wWildGenY], a
	ld hl, WildNoiseLayers.Vegetation
	call WildAddNoiseLayer
	ld hl, WildNoiseLayers.Moisture
	call WildAddNoiseLayer
	pop de
	pop hl
.has_biomes
	push hl
	ld a, [wWildGenAreaY]
	add d
	ld [wWildGenY], a
	ld a, [wWildGenAreaX]
	add e
	ld [wWildGenX], a
	ld a, e
	inc a
	ld [wWildGenEndColumn], a
	ld a, [wWildGenRowHash]
	push af
	ld a, d
	ld bc, WILDS_BUFFER_SIZE
	ld hl, wWildNextBlocks + MAP_CONNECTION_PADDING_WIDTH * (WILDS_BUFFER_SIZE + 1)
	ld d, 0
	add hl, de
	call AddNTimes
	ld d, h
	ld e, l
	pop bc
	pop hl
	push bc
	ld a, 1
	call WildPlaceBlocks.place_rows
	pop af
	ld [wWildGenRowHash], a
	ld a, [wWildGenAreaX]
	ld [wWildGenX], a
	pop de
	pop hl
	ret

DEF WILDS_CENTER_BLOCK EQU (WILDS_CAMP_Y + MAP_CONNECTION_PADDING_WIDTH) * WILDS_BUFFER_SIZE + WILDS_CAMP_X + MAP_CONNECTION_PADDING_WIDTH

WildPlaceCamp:
; Clear some ground in the biome's style. The Pokemon Center that older versions had here is gone: the
; player can build what it was for (see engine/overworld/wildbuild.asm).
	ld a, [wOverworldMapBlocks + WILDS_CENTER_BLOCK]
	call WildGetBlockBiome
	jr nc, .got_biome
	xor a ; BIOME_GRASSLAND
.got_biome
	ld hl, WildCampGround
	ld e, a
	ld d, 0
	add hl, de
	ld d, [hl]
	ld hl, wOverworldMapBlocks + WILDS_CENTER_BLOCK - 2 * WILDS_BUFFER_SIZE - 3
	ld b, 5
.row
	ld c, 6
.column
	ld a, d
	cp WILDS_SWAMP_GROUND
	jr nz, .got_ground
; Where there wasn't a swamp, the hash doesn't say if there's mud.
	xor [hl]
	and ~1
	jr z, .got_ground
	push hl
	ld a, l
	add LOW(wWildBlockSkins - wOverworldMapBlocks)
	ld l, a
	ld a, h
	adc HIGH(wWildBlockSkins - wOverworldMapBlocks)
	ld h, a
	res 7, [hl]
	pop hl
.got_ground
	ld a, d
	ld [hli], a
	dec c
	jr nz, .column
	push bc
	ld bc, WILDS_BUFFER_SIZE - 6
	add hl, bc
	pop bc
	dec b
	jr nz, .row
	ret

WildCampGround:
	table_width 1
for n, NUM_BLOCK_BIOMES
	db WILDS_BIOME_BLOCKS + n * NUM_WILDS_BIOME_BLOCKS + WILDS_GROUND
endr
	db WILDS_BLOCK_BEACH
	assert_table_length NUM_BIOMES

WildUndergroundNoise::
; Work out the layers for wWildGenSize corners of the underground. This is called from WRAM bank 2.
	ld hl, WildUndergroundNoiseLayers
	ld b, NUM_WILDS_UNDERGROUND_LAYERS
	; fallthrough

WildAddNoiseLayers:
; Work out the b layers at hl, for wWildGenSize rows of as many corners.
.loop
	push bc
	push hl
	call WildAddNoiseLayer
	pop hl
	ld bc, 8
	add hl, bc
	pop bc
	dec b
	jr nz, .loop
	ret

WildAddNoiseLayer:
; Work out the noise_layer at hl for all rows.
	ld a, [hli]
	ld [wWildGenShift], a
	ld a, [hli]
	ld [wWildGenAmplitude], a
	call .GetSalt
	ld [wWildGenSalt1], a
	call .GetSalt
	ld [wWildGenSalt2], a
	ld a, [hli]
	ld [wWildGenAdd], a
	ld a, [hl]
	ld [wWildGenField], a

	ld a, [wWildGenShift]
	ld b, a
	ld a, 1
.size_loop
	add a
	dec b
	jr nz, .size_loop
	ld [wWildGenCellSize], a
	dec a
	ld c, a

; Find the first cell, and where in it the area starts.
	ld a, [wWildGenX]
	and c
	ld [wWildGenFractionX], a
	ld hl, wWildGenSize
	add [hl]
	dec a
	call .DivideByCellSize
	inc a
	ld [wWildGenCells], a
	ld a, [wWildGenY]
	and c
	ld [wWildGenFractionY], a
	ld a, [wWildGenPage]
	assert WILDS_PAGE_X_F == 0 && WILDS_PAGE_Y_F == 1
	rrca
	ld a, [wWildGenX]
	call .DivideWithPage
	ld [wWildGenCellX], a
	ld a, [wWildGenPage]
	rrca
	rrca
	ld a, [wWildGenY]
	call .DivideWithPage
	ld [wWildGenCellY], a
	ld a, $ff
	scf
	call .DivideWithPage
	ld [wWildGenCellMask], a

	call WildSetDrawPointers
	call WildStartNoiseCells
	ld a, [wWildGenFractionY]
	and a
	jr z, .got_first_row
.skip_loop
	push af
	call WildStepNoiseCells
	pop af
	dec a
	jr nz, .skip_loop
.got_first_row

	ld a, [wWildGenField]
	ld c, a
	ld b, HIGH(wWildGenRows)
	ld a, [wWildGenSize]
	ld [wWildGenRow], a
	cp SKY_CORNER_COUNT
	jr nz, .row_loop
	assert HIGH(wWildNextBlocks) == HIGH(wWildGenRows) - SKY_MARGIN / 2
	ld b, HIGH(wWildNextBlocks)
.row_loop
	push bc
; WildMakeSky needs only every other row of these.
	ld a, [wWildGenSize]
	cp SKY_CORNER_COUNT
	jr nz, .draw
	ld a, [wWildGenRow]
	rra
	jr c, .draw
	call WildStepNoiseCells
	jr .drawn
.draw
	call WildDrawNoiseRow
.drawn

	ld hl, wWildGenFractionY
	inc [hl]
	ld a, [wWildGenCellSize]
	cp [hl]
	jr nz, .same_cell
	ld [hl], 0
	ld hl, wWildGenCellY
	inc [hl]
	ld a, [wWildGenCellMask]
	and [hl]
	ld [hl], a
	call WildStartNoiseCells
.same_cell
	pop bc
	ld a, c
	add WILDS_ROW_STRIDE
	ld c, a
	jr nc, .no_carry
	inc b
.no_carry
	ld hl, wWildGenRow
	dec [hl]
	jr nz, .row_loop
	ret

.GetSalt:
	ld a, [hli]
	ld e, a
	ld d, 0
	push hl
	ld hl, wWildGenSeed
	add hl, de
	ld a, [hl]
	pop hl
	xor [hl]
	inc hl
	ret

.DivideByCellSize:
	and a
.DivideWithPage:
; Carry is the ninth bit.
	ld d, a
	ld a, [wWildGenShift]
	ld e, a
	ld a, d
.divide_loop
	rra
	and a
	dec e
	jr nz, .divide_loop
	ret

WildSetDrawPointers:
; For each cell, find where to jump into the unrolled loop of WildDrawNoiseRow
; to draw as many blocks as the area has of it.
	ld hl, wWildGenCellState
	ld a, [wWildGenSize]
	ld [wWildGenCount], a
	ld a, [wWildGenFractionX]
	ld c, a
.loop
; b = blocks to draw: the rest of the cell or the rest of the row
	ld a, [wWildGenCellSize]
	sub c
	ld c, 0
	ld b, a
	ld a, [wWildGenCount]
	cp b
	jr nc, .got_count
	ld b, a
.got_count
	sub b
	ld [wWildGenCount], a

	push hl
	ld a, [wWildGenAdd]
	and a
	ld a, b
	ld hl, WildDrawNoiseRow.replace_end
	ld de, -4 ; bytes per block
	jr z, .find_loop
	ld hl, WildDrawNoiseRow.add_end
	ld de, -5
.find_loop
	add hl, de
	dec a
	jr nz, .find_loop
	ld d, h
	ld e, l
	pop hl

	ld a, e
	ld [hli], a
	ld a, d
	ld [hli], a
	ld de, WILDS_CELL_STATE_SIZE - 2
	add hl, de
	ld a, [wWildGenCount]
	and a
	jr nz, .loop
	inc l
	ld [hl], a ; 0: end
	ret

WildStartNoiseCells:
; Set up wWildGenCellState for the line of cells at wWildGenCellY.
	ld hl, wWildGenCellState + 2
	ld a, [wWildGenCells]
	ld [wWildGenCount], a
	ld a, [wWildGenCellX]
	ld d, a
	call .GetCorners
.loop
	push bc
	inc d
	ld a, [wWildGenCellMask]
	and d
	ld d, a
	call .GetCorners
	pop de
	push bc
; d, e = top left, bottom left; b, c = top right, bottom right

; value at the left edge, and its change per row
	xor a
	ld [hli], a
	ld a, d
	ld [hli], a
	ld a, e
	sub d
	push de
	call .DivideByCellSize
	ld a, e
	ld [hli], a
	ld a, d
	ld [hli], a
	pop de

; change per block along the top edge, and its change per row
	ld a, c
	sub e
	ld c, a
	ld a, b
	sub d
	call .DivideByCellSize
	ld a, e
	ld [hli], a
	ld a, d
	ld [hli], a
	push de
	ld a, c
	call .DivideByCellSize
	pop bc
	ld a, e
	sub c
	ld e, a
	ld a, d
	sbc b
	ld d, a
	call .DivideAgain
	ld a, e
	ld [hli], a
	ld a, d
	ld [hli], a
	inc l
	inc l

	pop bc
	ld a, [wWildGenLastColumn]
	ld d, a
	ld a, [wWildGenCount]
	dec a
	ld [wWildGenCount], a
	jr nz, .loop

; Move the start of the first cell to where the area starts.
	ld a, [wWildGenFractionX]
	and a
	ret z
.skip_loop
	push af
	ld de, wWildGenCellState + 2
	ld hl, wWildGenCellState + 6
	ld b, 2
.add_loop
	ld a, [de]
	add [hl]
	ld [de], a
	inc e
	inc l
	ld a, [de]
	adc [hl]
	ld [de], a
	inc e
	inc l
	dec b
	jr nz, .add_loop
	pop af
	dec a
	jr nz, .skip_loop
	ret

.DivideByCellSize:
; de = signed a * 256 / cell size
	ld d, a
	ld e, 0
.DivideAgain:
	ld a, [wWildGenShift]
.divide_loop
	sra d
	rr e
	dec a
	jr nz, .divide_loop
	ret

.GetCorners:
; Return the noise at the top and bottom of grid column d in b and c.
	ld a, d
	ld [wWildGenLastColumn], a
	ld a, [wWildGenCellY]
	ld e, a
	call .GetNoise
	ld b, a
	inc e
	ld a, [wWildGenCellMask]
	and e
	ld e, a
	call .GetNoise
	ld c, a
	ret

.GetNoise:
; Return the noise at grid point d, e in a. Preserves all other registers.
	ld a, [wWildGenAmplitude]
	bit NOISE_LARGE_F, a
	jr nz, .large
.GetPoint:
	push hl
	ld a, [wWildGenSalt1]
	call .Hash
	ld a, [wWildGenAmplitude]
	and %111
.amplitude_loop
	srl l
	dec a
	jr nz, .amplitude_loop
	ld a, [wWildGenAmplitude]
	and 1 << NOISE_RAISED_F
	assert 1 << NOISE_RAISED_F == 16
	add l
	add WILDS_NOISE_MARGIN
	pop hl
	ret

.Hash:
; Return a hash of point d, e in l, for salt a.
	ld h, HIGH(WildPermutation)
	xor d
	ld l, a
	ld a, [hl]
	xor e
	ld l, a
	ld a, [wWildGenSalt2]
	xor [hl]
	ld l, a
	ld l, [hl]
	ret

.large
; Every other point of every other row is a real one.
	push hl
	push bc
	push de
	ld b, d
	ld c, e
	srl d
	srl e
	call .GetRow
	bit 0, c
	jr z, .got_average
	ld l, a
	inc e
	res 3, e
	call .GetRow
	add l
	rra
.got_average
	ld h, a
	ld a, b
	or c
	rra
	ld a, h
	jr nc, .done
	ld d, b
	ld e, c
	ld b, a
	ld a, [wWildGenSalt1]
	xor $55
	call .Hash
; 0 to 31, or up to 38
	ld a, l
	rrca
	rrca
	rrca
	and %11111
	ld c, a
	ld h, 16
	ld a, [wWildGenAmplitude]
	bit NOISE_ROUGH_F, a
	jr z, .got_offset
	ld a, c
	srl a
	srl a
	add c
	ld c, a
	ld h, 19
.got_offset
	ld a, b
	add c
	sub h
	jr c, .too_low
	cp WILDS_NOISE_MARGIN
	jr nc, .not_too_low
.too_low
	ld a, WILDS_NOISE_MARGIN
.not_too_low
	cp WILDS_NOISE_MARGIN + 128
	jr c, .done
	ld a, WILDS_NOISE_MARGIN + 127
.done
	pop de
	pop bc
	pop hl
	ret

.GetRow:
; Return the average of the points that are the closest to column b in row e.
	call .GetPoint
	bit 0, b
	ret z
	push de
	ld h, a
	inc d
	res 3, d ; there are eight
	call .GetPoint
	add h
	rra
	pop de
	ret

MACRO add_change
; Add the word at hl + 2 to the one at hl, and add 4 to hl.
; Return the old value in de.
	ld e, [hl]
	inc l
	ld d, [hl]
	inc l
	push de
	ld a, [hli]
	add e
	ld e, a
	ld a, [hld]
	adc d
	dec l
	ld [hld], a
	ld a, e
	ld [hli], a
	inc l
	inc l
	inc l
	pop de
ENDM

WildStepNoiseCells:
; Move wWildGenCellState down one row without drawing.
	ld hl, wWildGenCellState + 2
	ld a, [wWildGenCells]
	ld b, a
.loop
	add_change
	add_change
	inc l
	inc l
	dec b
	jr nz, .loop
	ret

WildDrawNoiseRow:
; Draw one row of the field at bc and move wWildGenCellState down one row.
	ld hl, wWildGenCellState
.cell_loop
	ld e, [hl]
	inc l
	ld a, [hli]
	and a
	ret z
	ld d, a
	push de ; where to jump
	add_change ; value at the left edge
	push de
	add_change ; change per block
	ld a, l
	ld [wWildGenStatePointer], a
	pop hl
	ret

rept WILDS_BUFFER_SIZE + 1
	ld a, h
	ld [bc], a
	inc c
	add hl, de
endr
.replace_end
	jr .cell_done

rept 8 ; largest cell size of a layer that adds
	ld a, [bc]
	add h
	ld [bc], a
	inc c
	add hl, de
endr
.add_end

.cell_done
	ld a, [wWildGenStatePointer]
	ld l, a
	ld h, HIGH(wWildGenCellState)
	jp .cell_loop

WildFindFeatures:
; Finish WILDS_ELEVATION and fill in WILDS_FEATURES from it.
	ld hl, wWildGenRows + WILDS_ELEVATION
	ld de, wWildGenCellState ; there is no row above the first one; any free space will do
	assert WILDS_BUFFER_SIZE + 1 <= WILDS_CELL_STATE_SIZE * 7
	ld a, [wWildGenSize]
.row
	push af
	push hl
	ld a, [wWildGenSize]
	ld c, a
.column
	push de
	ld a, [hl]
	ld e, a
	cp WILDS_RIVER_MAX_LEVEL
	ld a, l
	jr nc, .high
	add WILDS_TEMPERATURE - WILDS_ELEVATION
	ld l, a
	ld d, [hl]

; Raise low ground where it's cold.
	assert WILDS_COLD_LEVEL <= WILDS_RIVER_MAX_LEVEL
	ld a, e
	cp WILDS_COLD_LEVEL
	jr nc, .raised
	ld a, WILDS_CHILLY
	sub d
	jr c, .raised
	add a
	cp WILDS_MAX_RAISE
	jr c, .got_raise
	ld a, WILDS_MAX_RAISE
.got_raise
	add e
	cp WILDS_COLD_LEVEL
	jr c, .raise
	ld a, WILDS_COLD_LEVEL
.raise
	ld e, a
.raised

; Lower the ground at rivers.
	ld a, l
	add WILDS_FEATURES - WILDS_TEMPERATURE
	ld l, a
	ld a, d
	cp WILDS_COLD
	jr c, .got_elevation
	ld a, e
	rrca
	rrca
	and %00111111
	add [hl]
	sub WILDS_RIVER_COURSE
	jr nc, .got_distance
	cpl
	inc a
.got_distance
	cp WILDS_RIVER_WIDTH
	ld d, WILDS_RIVER_LEVEL
	jr c, .lower
	cp WILDS_RIVER_BANK_WIDTH
	jr nc, .got_elevation
	ld d, WILDS_RIVER_BANK_LEVEL
.lower
	ld a, d
	cp e
	jr nc, .got_elevation
	ld e, a
	jr .got_elevation

.high
	add WILDS_FEATURES - WILDS_ELEVATION
	ld l, a
.got_elevation

	ld a, e
	ld b, 0
	cp WILDS_WATER_LEVEL
	jr nc, .not_water
	inc b
.not_water
	cp WILDS_SNOW_CLIFF_LEVEL
	jr c, .not_cliff
	cp WILDS_CLIFF_LEVEL
	jr nc, .cliff
	push hl
	ld a, l
	sub WILDS_FEATURES - WILDS_TEMPERATURE
	ld l, a
	ld a, [hl]
	pop hl
	cp WILDS_SNOW_CLIFF_COLD
	jr nc, .not_cliff
.cliff
	set 4, b
.not_cliff
	ld [hl], b
	ld a, l
	sub WILDS_FEATURES - WILDS_ELEVATION
	ld l, a
	ld a, e
	ld [hli], a
	pop de
	; add it to the row above
	sla b
	sla b
	ld a, [de]
	or b
	ld [de], a
	inc e
	dec c
	jr nz, .column
	pop hl
	ld d, h
	ld a, l
	add WILDS_FEATURES - WILDS_ELEVATION
	ld e, a
	ld bc, WILDS_ROW_STRIDE
	add hl, bc
	pop af
	dec a
	jp nz, .row
	ret

WildPlaceBlocks:
	ld hl, wWildGenRows
	ld de, wWildNextBlocks
	ld a, WILDS_BUFFER_SIZE
	ld [wWildGenEndColumn], a
.place_rows
	ld [wWildGenRow], a
.row
	push hl
	; Hash the y coordinate once per row.
	ld h, HIGH(WildPermutation)
	ld a, [wWildGenY]
	ld l, a
	inc a
	ld [wWildGenY], a
	ld a, [wWildGenSeed + 1]
	xor l
	ld l, a
	ld a, [wWildGenSeed + 2]
	xor [hl]
	ld l, a
	ld a, [hl]
	ld [wWildGenRowHash], a
	pop hl

; the x coordinate is l plus this
	ld a, [wWildGenX]
	sub l
	ld [wWildGenColumn], a
	push hl
.column
	push de
	jr .GetBlock
.got_block
	pop de
	ld [de], a
	push hl
	ld hl, wWildNextHashes - wWildNextBlocks
	add hl, de
	ld a, [wWildGenHash]
	ld [hl], a
	pop hl
	inc de
	inc l
	ld a, l
	and WILDS_ROW_STRIDE - 1
	ld c, a
	ld a, [wWildGenEndColumn]
	cp c
	jr nz, .column
	pop hl
	ld bc, WILDS_ROW_STRIDE
	add hl, bc
	ld a, [wWildGenRow]
	dec a
	ld [wWildGenRow], a
	jr nz, .row
	ret

.GetBlock:
; Return the block for the corners at hl in a. Preserves hl.
; b = corners with water (bits 0-3) and cliffs (bits 4-7)
	ld a, l
	add WILDS_FEATURES
	ld l, a
	ld a, [hli]
	ld b, a
	ld a, [hl]
	add a
	or b
	ld b, a
	ld a, l
	sub WILDS_FEATURES + 1
	ld l, a
	ld a, b
	and %1111
	jr z, .land
	cp %1111
	jr z, .open_water
	add WILDS_BLOCK_SHORE
	jr .got_block

.open_water
	push hl
	ld d, WILDS_DEEP_LEVEL
	call .GetCornerMask
	pop hl
	ld a, c
	xor %1111
	add WILDS_BLOCK_SHALLOWS
	cp WILDS_BLOCK_SHALLOWS + %1111
	jr nz, .got_block
	ld a, WILDS_BLOCK_WATER
	jr .got_block

.land
	ld a, [wWildGenColumn]
	add l
	ld e, a
	ld a, [wWildGenRowHash]
	xor e
	ld e, a
	ld d, HIGH(WildPermutation)
	ld a, [de]
	ld [wWildGenHash], a

; Choose the biome: d = BIOME_*.
; The vegetation moves the borders around by up to BORDER, so they aren't too smooth.
	push hl
	ld a, l
	add WILDS_VEGETATION
	ld l, a
	ld a, [hl] ; 4-131
	swap a
	srl a
	and %111
	ld c, a
	ld a, l
	sub WILDS_VEGETATION
	ld l, a
	ld e, [hl] ; WILDS_ELEVATION
	ld a, l
	add WILDS_TEMPERATURE
	ld l, a
	ld a, [hl]
	add c
	ld d, BIOME_SNOWFIELD
	cp WILDS_COLD + BORDER
	jr c, .got_biome
	cp WILDS_HOT + BORDER
	jr c, .not_hot
	ld d, BIOME_DESERT
	ld a, e
	cp WILDS_VOLCANO_LEVEL
	jr c, .got_biome
	ld d, BIOME_VOLCANO
	jr .got_biome

.not_hot
	ld [wWildGenBlockBiome], a ; the temperature, for now
	ld a, l
	add WILDS_MOISTURE - WILDS_TEMPERATURE
	ld l, a
	ld a, [hl]
	add c
	ld c, a
	ld d, BIOME_HIGHLANDS
	ld a, e
	cp WILDS_HIGHLAND_LEVEL
	jr nc, .got_biome
	ld a, c
	cp WILDS_MOIST + BORDER
	jr c, .no_graveyard
	ld a, [wWildGenBlockBiome]
	cp WILDS_COOL + BORDER
	ld d, BIOME_GRAVEYARD
	jr c, .got_biome
.no_graveyard
	ld a, c
	ld d, BIOME_SAVANNA
	cp WILDS_DRY + BORDER
	jr c, .got_biome
	ld d, BIOME_GRASSLAND
	cp WILDS_WET + BORDER
	jr c, .got_biome
	cp WILDS_SOAKED + BORDER
	jr c, .no_swamp
	ld a, [wWildGenBlockBiome]
	cp WILDS_WARM + BORDER
	ld d, BIOME_SWAMP
	jr nc, .got_biome
.no_swamp
	ld d, BIOME_FOREST
	ld a, c
	cp WILDS_VERY_WET + BORDER
	jr c, .got_biome
	ld d, BIOME_DEEP_FOREST
.got_biome
	pop hl

	ld a, b
	swap a
	and %1111
	jr z, .no_cliff
	cp %1111
	jp z, .plateau
	add WILDS_CLIFF_BLOCKS - 1
	ld b, a
	ld a, d
	cp BIOME_SNOWFIELD
	ld a, NUM_WILDS_CLIFF_BLOCKS
	jr z, .got_cliffs
	ld a, d
	cp BIOME_VOLCANO
	ld a, NUM_WILDS_CLIFF_BLOCKS * 2
	jr z, .got_cliffs
	ld a, d
	cp BIOME_DESERT
	ld a, NUM_WILDS_CLIFF_BLOCKS * 2
	jr z, .got_cliffs
	xor a
.got_cliffs
	add b
	ld e, a
; Some of the cliffs that face the player have the entrance of a cave.
	ld a, b
	cp WILDS_CLIFF_BLOCKS + WILDS_FRONT_CLIFF
	ld a, e
	jp nz, .got_block

; To keep them apart, only one column of blocks can have them in each half of an area, away
; from its sides.
	push hl
	ld a, [wWildGenColumn]
	add l
	ld c, a
	ld h, HIGH(WildPermutation)
	ld a, c
	rrca
	rrca
	rrca
	and $1f
	call .GetEntranceHash
	and %11
	add 2
	ld b, a
	ld a, c
	and WILDS_AREA_SIZE / 2 - 1
	pop hl
	cp b
	ld a, e
	jp nz, .got_block
	add WILDS_CLIFF_ENTRANCE - WILDS_FRONT_CLIFF
	jp .got_block

.GetEntranceHash:
; Return the hash of a, the column of the half, and the row of the area in a.
	ld l, a
	ld a, [wWildGenSeed + 1]
	xor l
	xor $6b
	ld l, a
	ld a, [wWildGenY]
	dec a
	swap a
	and $f
	xor [hl]
	ld l, a
	ld a, [wWildGenSeed + 2]
	xor l
	ld l, a
	ld a, [hl]
	ret

.no_cliff
; Low ground is a beach where it's warm and dry enough.
	ld a, d
	assert BIOME_GRASSLAND == 0
	and a
	jr z, .check_beach
	cp BIOME_DESERT
	jr z, .check_beach
	cp BIOME_SAVANNA
	jr nz, .plateau
.check_beach
	push de
	push hl
	ld d, WILDS_BEACH_LEVEL
	call .GetCornerMask
	pop hl
	pop de
	ld a, c
	cp %1111
	jr z, .plateau
	ld a, [wWildGenHash]
	cp WILDS_BEACH_ROCK_HASH
	ld c, WILDS_BLOCK_BEACH_ROCK
	jr c, .got_beach
	cp WILDS_BEACH_DETAIL_HASH
	ld c, WILDS_BLOCK_BEACH_DETAIL
	jr nc, .got_beach
	ld c, WILDS_BLOCK_BEACH
.got_beach
	ld a, c
	jp .got_block

.plateau
	ld a, d
	cp BIOME_VOLCANO
	jp z, .volcano
	cp BIOME_DESERT
	jp z, .desert
	cp BIOME_SWAMP
	jp z, .swamp
.no_lava
	push hl
	ld a, d
	add a
	add a
	add LOW(WildBiomeScatter)
	ld l, a
	adc HIGH(WildBiomeScatter)
	sub l
	ld h, a
	pop bc
	push bc
	push hl
	push de
	ld a, [wWildGenColumn]
	add c
	ld d, a
	ld a, [wWildGenY]
	dec a
	ld e, a
	ld hl, wWildGenSeed
	call WildCheckBerrySpot
	pop de
	jr nz, .no_berries
	ld hl, WildBiomeBerryTrees
	call .GetBiomeBlock
	jr z, .no_berries
	pop hl
	pop hl
	jp .got_block

.GetBiomeBlock:
; Return entry d of the table at hl in a, and z if it's 0.
	ld a, d
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	and a
	ret

.no_berries
	pop hl
	ld a, [wWildGenHash]
	ld b, WILDS_TREES
	cp [hl]
	jr c, .trees
	inc hl
	ld b, WILDS_SINGLE_TREE
	cp [hl]
	jr c, .got_scatter
; Volcanoes have neither details nor grass; .volcano has put the lava there.
	ld a, d
	cp BIOME_VOLCANO
	ld b, WILDS_GROUND
	jr z, .got_scatter
	inc hl
	ld a, [wWildGenHash]
	ld b, WILDS_DETAIL
	cp [hl]
	jr nc, .check_grass
	ld b, WILDS_GROUND
.check_grass
	inc hl
	ld e, d
	ld d, [hl]
	pop hl
	push hl

	ld a, l
	add WILDS_VEGETATION
	ld l, a
	call .GetCornerMask
	ld d, e
	ld a, c
	and a
	jr z, .got_scatter
	ld hl, WildGrassMasks
	ld b, 0
	add hl, bc
	ld b, [hl]
	ld a, WILDS_GRASS_BLOCKS
	inc d
.grass_loop
	dec d
	jr z, .got_grass
	add NUM_WILDS_GRASS_BLOCKS
	jr .grass_loop
.got_grass
	add b
	pop hl
	jp .got_block

.trees
	rra
	jr nc, .got_scatter
	ld hl, WildBiomeLargeTrees
	call .GetBiomeBlock
	jr z, .got_scatter
	pop hl
	jp .got_block

.got_scatter
	pop hl
	ld a, d
	cp BIOME_DEEP_FOREST
	call z, .CheckLight
	ld a, d
	add a
	add a
	assert NUM_WILDS_BIOME_BLOCKS == 4
	add WILDS_BIOME_BLOCKS
	add b
	jp .got_block

.CheckLight:
; If this is ground, set the hash to the mask of the corners that light can fall on.
	assert WILDS_GROUND == 0
	inc b
	dec b
	ret nz
	push hl
	push de
	ld a, l
	add WILDS_VEGETATION
	ld l, a
	ld d, WILDS_LIGHT_VEGETATION
	call .GetCornerMask
	pop de
	pop hl
	ld a, c
	xor WILDS_LIGHT_HASH | %1111
	ld [wWildGenHash], a
	ret

.GetCornerMask:
; Return in c which corners of the field at hl are d or more, as a mask (see WILDS_CLIFF).
	ld c, 0
	ld a, [hli]
	cp d
	jr c, .not_top_left
	set 0, c
.not_top_left
	ld a, [hl]
	cp d
	jr c, .not_top_right
	set 1, c
.not_top_right
	ld a, l
	add WILDS_ROW_STRIDE
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	ld a, [hld]
	cp d
	jr c, .not_bottom_right
	set 3, c
.not_bottom_right
	ld a, [hl]
	cp d
	ret c
	set 2, c
	ret

.desert
; Quicksand is where the vegetation is lowest. It comes before what else may be there.
	push hl
	push de
	ld a, l
	add WILDS_VEGETATION
	ld l, a
	ld d, WILDS_QUICKSAND_VEGETATION
	call .GetCornerMask
	pop de
	ld hl, WildQuicksandBlocks
	ld b, 0
	add hl, bc
	ld a, [hl]
	pop hl
	and a
	jp z, .no_lava
	jp .got_block

.swamp
; Mud is where the vegetation is lowest, and it comes before what else may be there. The highest bit of the
; hash is set if there's any, and then the lowest ones are the mask of the corners that have it.
	push hl
	push de
	ld a, l
	add WILDS_VEGETATION
	ld l, a
	ld d, WILDS_MUD_VEGETATION
	call .GetCornerMask
	pop de
	pop hl
	ld a, [wWildGenHash]
	ld b, a
	ld a, c
	xor %1111
	jr nz, .mud
	srl b
	ld a, b
	ld [wWildGenHash], a
	jp .no_lava
.mud
	set 7, a
	ld [wWildGenHash], a
	inc a
	and %1111
	ld a, WILDS_SWAMP_GROUND
	jp nz, .got_block
	ld a, b
	cp WILDS_MUD_DETAIL_HASH
	ld a, WILDS_SWAMP_GROUND
	jp c, .got_block
	assert WILDS_DETAIL == WILDS_GROUND + 1
	inc a
	jp .got_block

.volcano
; Lava goes around rocks, so it comes first. Whether a corner has any depends on nothing else, so
; it always closes up.
	push hl
	call .CheckLava
	rl b ; top left
	inc l
	call .CheckLava
	rl b ; top right
	ld a, l
	add WILDS_ROW_STRIDE - 1
	ld l, a
	jr nc, .no_lava_carry
	inc h
.no_lava_carry
	call .CheckLava
	rl b ; bottom left
	inc l
	call .CheckLava
	rl b ; bottom right
	pop hl
	ld a, b
	and %1111
	jp z, .no_lava
	cp %1111
	ld a, WILDS_BIOME_BLOCKS + BIOME_VOLCANO * NUM_WILDS_BIOME_BLOCKS + WILDS_DETAIL
	jp z, .got_block
; The first corner is in the lowest bit of a mask.
	xor a
rept 4
	rr b
	rla
endr
	ld [wWildGenHash], a ; for WildChooseSkins
	ld a, WILDS_BLOCK_LAVA_SHORE
	jp .got_block

.CheckLava:
; Return carry if the corner at hl has lava. Preserves b, d and hl.
	ld e, l
	ld a, [hl] ; WILDS_ELEVATION
	cp WILDS_LAVA_HIGH_LEVEL
	jr nc, .flat
	cp WILDS_LAVA_MAX_LEVEL
	jr nc, .lava_done
	cp WILDS_LAVA_MIN_LEVEL
	ccf
	jr nc, .lava_done
.flat
	ld a, l
	add WILDS_TEMPERATURE
	ld l, a
	ld a, [hl]
	cp WILDS_LAVA_HOT
	ccf
	jr nc, .lava_done
	ld a, l
	add WILDS_VEGETATION - WILDS_TEMPERATURE
	ld l, a
	ld a, [hl]
	cp WILDS_LAVA_VEGETATION
	ccf
.lava_done
	ld l, e
	ret

WildGetBlockBiome:
; Return the BIOME_* of block a, or carry if it doesn't belong to one.
	cp WILDS_BLOCK_LAVA_SHORE
	jr z, .volcano
	cp WILDS_BLOCK_BEACH
	ret c
	cp WILDS_LARGE_TREE_BLOCKS
	ccf
	ret c
	sub WILDS_BIOME_BLOCKS
	jr c, .beach
	cp WILDS_CLIFF_BLOCKS - WILDS_BIOME_BLOCKS
	jr nc, .not_ground
	srl a
	srl a
	assert NUM_WILDS_BIOME_BLOCKS == 4
	and a
	ret

.beach
	ld a, BIOME_BEACH
	and a
	ret

.volcano
	ld a, BIOME_VOLCANO
	and a
	ret

.not_ground
	sub WILDS_CLIFF_BLOCKS - WILDS_BIOME_BLOCKS
	ld b, BIOME_HIGHLANDS
	sub NUM_WILDS_CLIFF_BLOCKS
	jr c, .got_biome
	ld b, BIOME_SNOWFIELD
	sub NUM_WILDS_CLIFF_BLOCKS
	jr c, .got_biome
	ld b, BIOME_VOLCANO
	sub NUM_WILDS_CLIFF_BLOCKS
	jr c, .got_biome
	ld b, -1
.loop
	inc b
	sub NUM_WILDS_GRASS_BLOCKS
	jr nc, .loop
.got_biome
	ld a, b
	and a
	ret

WildUpdateBiome::
; Set wWildBiome from the block the player is on.
; It stays the same on blocks without a biome, such as water, and on the sea floor and in dungeons.
	ld a, [wPlayerState]
	cp PLAYER_DIVE
	ret z
	ld a, [wWildDungeonFloor]
	and a
	ret nz
	ld a, [wYCoord]
	srl a
	add MAP_CONNECTION_PADDING_WIDTH
	ld bc, WILDS_BUFFER_SIZE
	ld hl, wOverworldMapBlocks + MAP_CONNECTION_PADDING_WIDTH
	call AddNTimes
	ld a, [wXCoord]
	srl a
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]
	call WildGetBlockBiome
	ret c
	ld [wWildBiome], a
	ret

ChooseWildsEncounter::
; Choose a wild Pokemon by the player's biome, time of day and distance from the camp.
	call WildUpdateBiome
	call CheckOnWater
	ld a, BIOME_WATER
	jr z, WildChooseMon
	call WildGetDungeonHabitat
	jr c, WildChooseMon
	ld a, [wPlayerState]
	cp PLAYER_DIVE
	ld a, BIOME_SEA
	jr z, WildChooseMon
	ld a, [wWildBiome]
	; fallthrough

WildChooseMon:
; Likewise, but for biome a (or another of NUM_WILDS_HABITATS).
	ld c, a
	farcall WildChooseHabitatMon
	ret
