; Islands above the clouds, a third layer of the generated world. The tiles of the islands
; are from Pokemon Orange (https://github.com/PiaCarrot/pokeorange).
;
; While wWildSky isn't 0, WildGenerateMap uses another seed and other noise, and WildMakeSky
; turns the corners with a high elevation into floating land, with lakes, beaches and grass.

DEF SKY_LAND_LEVEL  EQU 124 ; elevation of the land
DEF SKY_ISLET_LEVEL EQU 90  ; from here up there can be islets
DEF SKY_INNER_LEVEL EQU 131 ; from here up there can be grass
DEF SKY_SHORE_LEVEL EQU 133 ; from here up there can be water
DEF SKY_LAKE_LEVEL  EQU 136 ; of the noise for the lakes
DEF SKY_ICE_LAKE_LEVEL EQU 120 ; likewise for the ice islands
DEF SKY_FIRE_LAKE_LEVEL EQU 126 ; and for the fire islands

; blocks of an area that can have a giant flower
DEF SKY_FLOWER_START EQU 2 * MAP_CONNECTION_PADDING_WIDTH
DEF SKY_FLOWER_SIZE  EQU WILDS_AREA_SIZE - 2 * MAP_CONNECTION_PADDING_WIDTH

; themes of the jungle: below this, there are few trees; from here up, there are paths where the lower
; four bits are below the other one
DEF SKY_JUNGLE_FIELD EQU 32
DEF SKY_JUNGLE_PATH  EQU 3
; There are no trees in this row of an area and in the first one of the buffer, which is that of the area
; above: it's visible, but trees there would depend on what's further up.
DEF SKY_JUNGLE_THICKET EQU WILDS_AREA_SIZE

DEF SKY_VILEPLUME_LEVEL EQU 45

DEF SKY_SEED EQU $5b ; the seed of the sky is that of the surface xor this

DEF SKY_FOREST EQU 76 ; from here up there are palm forests
DEF SKY_CLOUDY EQU 64 ; from here up there are many clouds
DEF SKY_MEADOW EQU 50 ; below, there are flowers
DEF SKY_FIELD  EQU 40 ; below, there's tall grass everywhere
; on the storm islands
DEF SKY_BURNT_FOREST   EQU 18 ; of the theme, modulo 32
DEF SKY_ASHES_HASH     EQU 210
DEF SKY_FEW_ASHES_HASH EQU 100

DEF SKY_SAND    EQU $0f
DEF SKY_CLEAR   EQU $10
DEF SKY_CLOUDS  EQU $11 ; to $13
DEF SKY_BIG     EQU $15
DEF SKY_GRASS   EQU $20 ; + mask of the corners with grass
DEF SKY_GROUND  EQU SKY_GRASS + %1111
DEF SKY_WATER   EQU $30 ; + mask of the corners with water
DEF SKY_PALM    EQU $50
DEF SKY_BEACH_PALM EQU $51
DEF SKY_TREES   EQU $52
DEF SKY_FLOWERS EQU $53
DEF SKY_TALL_GRASS EQU $54
DEF SKY_ROSES   EQU $55
DEF SKY_TUFTS   EQU $56

DEF SKY_FALLS   EQU $57 ; pairs: mouth of the lake, channel, edge, fall, mist
DEF SKY_ROCK    EQU $61 ; then SKY_FEATHER
DEF SKY_FOG     EQU $62 ; + mask of the corners in the thick clouds, from 1
DEF SKY_FOG_HEIGHT EQU 26 ; corners
DEF SKY_LAGOON_ROCKS EQU $72
DEF SKY_PEBBLES      EQU $73
DEF SKY_SAND_TUFTS   EQU $74
DEF SKY_LAGOON_BIG_ROCK EQU $75
DEF SKY_BIG_ROCK     EQU $76
DEF SKY_MOSSY_ROCK   EQU $77
DEF SKY_BUSHES       EQU $78 ; two kinds
DEF SKY_PINES        EQU $7a
DEF SKY_PINK_BUSHES  EQU $7b

; Some regions have other islands, with the tiles that PokeWilds has for them. Each has a tileset with
; the same blocks for the coast, the water and the air as TILESET_WILDS_SKY, and its own ones for
; what's on the land.
	const_def
	const SKY_KIND_NORMAL
	const SKY_KIND_JUNGLE
	const SKY_KIND_MAGNET
	const SKY_KIND_ICE
	const SKY_KIND_STORM
	const SKY_KIND_FIRE

	const_def $80
	const JUNGLE_TREE        ; 80 two blocks: top, bottom
	const_skip
	const JUNGLE_PALM        ; 82 likewise
	const_skip
	const JUNGLE_BIG_BUSH    ; 84
	const JUNGLE_TALL_GRASS  ; 85
	const JUNGLE_GIANT_FLOWER ; 86 at the upper left; it's a VILEPLUME
	const_skip
	const JUNGLE_FLOWERS     ; 88 two kinds
	const_skip
	const JUNGLE_BOULDER     ; 8a on mud
	const JUNGLE_SPROUTS     ; 8b
	const JUNGLE_SMALL_PALM  ; 8c
	const JUNGLE_MUD_BUSHES  ; 8d on mud
	const JUNGLE_STONES      ; 8e on mud
	const JUNGLE_BUSHES      ; 8f
	const JUNGLE_GIANT_FERN  ; 90 2x2 blocks
	const_skip 3
	const JUNGLE_TREES       ; 94 the top of a tree in front of the bottom of another

	const_def $a0
	const MAGNET_CRYSTALS    ; a0
	const MAGNET_FEW_CRYSTALS ; a1
	const MAGNET_CRACKS      ; a2 with crystals
	const MAGNET_BOULDER     ; a3
	const MAGNET_PILLAR      ; a4
	const MAGNET_BOULDER_AND_STUMP ; a5
	const MAGNET_STAIRS      ; a6
	const MAGNET_CRYSTAL_FIELD ; a7
	const MAGNET_DRY_CRACKS  ; a8
	const MAGNET_FLOATING_ROCK ; a9

; like JUNGLE_BUSHES and JUNGLE_SPROUTS, but a VICTREEBEL hides in the round bush (see engine/overworld/wildtraps.asm)
DEF JUNGLE_TRAP EQU $d7
DEF NUM_JUNGLE_TRAPS EQU 2

; for all kinds of islands: the rock below a coast, two kinds, then at the right and left ends
DEF SKY_SPIKES EQU $aa
; the coasts with masks 4, 8 and 12, below ones with masks 1 to 3
DEF SKY_COAST_BELOW_COAST EQU $ae
DEF SKY_SIDE_BELOW_COAST EQU $b7 ; masks 5 and 10

; The lakes of the ice islands are frozen, so their blocks have ice instead of water. The player slides on
; it, and can fall through where it's thin (see engine/overworld/wildice.asm).
	const_def $b9
	const ICE_CRYSTALS       ; b9
	const ICE_PILLAR         ; ba
	const ICE_SPECKS         ; bb
	const ICE_FROST          ; bc
	const ICE_RIM_SPECKS     ; bd on the edge
	const ICE_LAKE_CRYSTAL   ; be two kinds
	const_skip
	const ICE_LAKE_PILLAR    ; c0
	const ICE_THIN           ; c1
	const ICE_CRACKED        ; c2
	const ICE_HOLE           ; c3 in each of the four cells
	const_skip 3
	const ICE_FLOATING       ; c7

; The storm islands have the blocks of the magnetic ones, and these. Lightning sets their trees on fire (see
; engine/overworld/wildstorm.asm).
	const_def $d7
	const STORM_TREE         ; d7
	const STORM_BURNING_TREE ; d8 two frames
	const_skip
	const STORM_CHARCOAL     ; da in the upper left cell, next to a stump
	const STORM_STUMP        ; db
	const STORM_ASHES        ; dc 2x2 blocks each: plain, with trees, with twigs
	const_skip 11
	const STORM_SCORCHED     ; e8 in each of the four cells
	const_skip 3

; The fire islands have the blocks of the magnetic ones, with lava instead of water, and these. The lowest ground,
; which is what's a beach elsewhere, gets flooded (see engine/overworld/wildflood.asm).
	const_def $41
	const FIRE_FLOODED_SHORES ; 41 SKY_WATER with masks 1 to 14
DEF FIRE_FLOODED_LOWER_COASTS EQU $63 ; SKY_COAST_BELOW_COAST and SKY_SIDE_BELOW_COAST
DEF FIRE_FLOODED_STAIRS       EQU $6e
DEF FIRE_FLOODED_COASTS       EQU $81 ; masks 1 to 14
DEF FIRE_FLOODED_CLIFFS       EQU $91 ; SKY_GRASS with masks 1 to 14
	const_def $d7
	const FIRE_CRACKS        ; d7 three kinds, on low ground
	const_skip 2
	const FIRE_FLOOD         ; da
	const FIRE_TREASURE      ; db in the upper left cell
	const FIRE_FLAMES        ; dc two kinds
	const_skip

; Except on the normal islands, the ground rises in terraces, like the mountains of the surface (see
; engine/overworld/wildheights.asm): the player can jump down from them, and needs a mount to climb.
DEF SKY_CLIFFS EQU $c8 ; with the masks of the corners that are higher, from 1
DEF SKY_SUMMIT EQU $d6 ; on the higher terraces
DEF NUM_SKY_TERRACES EQU 3
DEF SKY_HIGH_TERRACE EQU 2 ; from this one up, there are other Pokemon, and summits
DEF SKY_LAKE_LIMIT EQU SKY_IS_GROTTO ; in the second row, for .KeepElevation
; the elevation where they start
DEF SKY_TERRACE_LEVEL EQU 133
DEF SKY_TERRACE_HEIGHT EQU 13
; for the hash of plain ground there
DEF SKY_SUMMIT_HASH     EQU 11
DEF SKY_ICE_SUMMIT_HASH EQU 40 ; there's less of it on the ice islands

; Diving into a lagoon leads to a grotto inside of the island. It's around the lagoon, where the
; noise for the lakes is at least this.
DEF SKY_GROTTO_LEVEL EQU 121

; for the hash of deep water, below these
DEF SKY_LAGOON_BIG_ROCK_HASH EQU 14
DEF SKY_LAGOON_ROCKS_HASH    EQU 34

; for the hash of the sand of a beach, from these up
DEF SKY_FEATHER_HASH EQU 206
DEF SKY_ROCK_HASH    EQU 222
DEF SKY_BIG_ROCK_HASH EQU 239

; Where the noise is, compared to the areas. With this, many lakes and the coasts to the south of
; them are in the same area, so there can be waterfalls.
DEF SKY_OFFSET_X EQU 8
DEF SKY_OFFSET_Y EQU 2

; There's nothing else in the 2x2 areas of the pavilion, because they have another tileset, nor
; in what's visible from them or of them.
DEF SKY_EMPTY_X    EQU LOW(SKY_PAVILION_AREA_X - MAP_CONNECTION_PADDING_WIDTH)
DEF SKY_EMPTY_Y    EQU LOW(SKY_PAVILION_AREA_Y - MAP_CONNECTION_PADDING_WIDTH)
DEF SKY_EMPTY_SIZE EQU 2 * (WILDS_AREA_SIZE + MAP_CONNECTION_PADDING_WIDTH) + 1 ; corners

; Each area works out the lakes and coasts from more corners than it has, so that its neighbors get the
; same ones. For the columns of a row in wWildGenRows, see engine/overworld/wildgen.asm. The rows of the
; margin above are in wWildNextBlocks, before the blocks are.
DEF SKY_STRIDE EQU $80
	assert SKY_STRIDE == WILDS_ROW_STRIDE
DEF SKY_FIRST_ROW EQUS "(wWildGenRows - SKY_MARGIN * SKY_STRIDE)"

DEF SKY_BORDER_BIAS EQU 16 ; so that all coordinates are positive

	const_def
	const SKY_LAND_F
	const SKY_WATER_F
	const SKY_GRASS_F
	const SKY_GROTTO_F ; there's a grotto below, if the player is in one
; The high nybble is the block of a waterfall, from 1.

WildSkyPermutation:
	assert LOW(WildSkyPermutation) == 0
INCLUDE "engine/overworld/wildsky_permutation.asm"

WildSkySeed::
; Change the seed and place of the area that's about to be generated.
	ld a, [wWildSky]
	and a
	ret z
	ld hl, wWildGenSeed
	ld c, 4
.loop
	ld a, [hl]
	xor SKY_SEED
	ld [hli], a
	dec c
	jr nz, .loop
	ld a, [wWildGenX]
	sub SKY_OFFSET_X
	ld [wWildGenX], a
	ld a, [wWildGenY]
	sub SKY_OFFSET_Y
	ld [wWildGenY], a
	ret

MACRO sky_next_row
	ld a, l
	add SKY_STRIDE
	ld l, a
	jr nc, :+
	inc h
:
ENDM

MACRO sky_and
; for all corners: \1 = \1 and \2
	lb de, LOW(wWildGenRows) + \2, LOW(wWildGenRows) + \1
	call .And
ENDM

MACRO sky_erode
; SKY_ERODED = the corners where \1 is set, as well as for all 8 corners around
	ld a, LOW(wWildGenRows) + \1
	call .Erode
ENDM

WildMakeSky::
; Fill wWildNextBlocks from the noise in wWildGenRows. Return carry if the player is
; in the sky.
	ld a, BANK(wWildSky)
	ldh [rWBK], a
	ld a, [wWildSky]
	and a
	ld a, [wPlayerState]
	ld b, a
	ld a, BANK(wWildGenRows)
	ldh [rWBK], a
	ret z
	assert BANK(wPlayerState) == BANK(wWildSky)
	ld a, b
	sub PLAYER_DIVE
	cp 1
	sbc a
	ld [wWildGenRows + SKY_IS_GROTTO], a

	call .SeparateKinds
	call .MakeCoarse
	call .ClearSky
	farcall WildClearSkyShrine
	lb de, LOW(wWildGenRows) + SKY_LAKE_NOISE - SKY_MARGIN, LOW(wWildGenRows) + SKY_GROTTO
	ld b, SKY_GROTTO_LEVEL
	call .Compare
	call .FindCorners
	ld a, [wWildGenRows + SKY_IS_GROTTO]
	and a
	call nz, .FindGrotto
	call .FindTerraces
	call .FindLakeCorners
	ld a, [wWildGenRows + SKY_KIND]
	cp SKY_KIND_ICE
	call nz, .PlaceFalls ; they're frozen
	call .RoundLakes
	call .SaveTerraces
	ld hl, wWildGenRows + SKY_CORNERS
	ld de, wWildNextBlocks
	ld c, 0 ; row
.row
	ld b, 0 ; column
	push hl
.column
	push hl
	push de
	push bc
	ld a, [wWildGenRows + SKY_IS_GROTTO]
	and a
	jr nz, .grotto
	call .GetBlock
	jr .got_block
.grotto
	call .GetGrottoBlock
.got_block
	pop bc
	pop de
	pop hl
	ld [de], a
	inc de
	inc hl
	inc b
	ld a, b
	cp WILDS_BUFFER_SIZE
	jr nz, .column
	pop hl
	sky_next_row
	inc c
	ld a, c
	cp WILDS_BUFFER_SIZE
	jr nz, .row
	ld a, [wWildGenRows + SKY_IS_GROTTO]
	and a
	jr nz, .no_pavilion
	call .PlaceSummit ; before .PlacePavilion changes the place
	farcall WildPlaceSkyShrine
	call .PlacePavilion
	call .PlaceFlower
.no_pavilion
	scf
	ret

.SeparateKinds:
; There's only air where different kinds of islands meet, because the tiles change there while they
; are on the screen. Regions are 4x4 areas.
	ld a, BANK(wWildSeed)
	ldh [rWBK], a
	call WildGetSkyRegion
	call WildGetSkyRegionKind
	ld hl, wWildGenRows + SKY_KIND
	call .StoreKind
	ld a, [wWildOriginX]
	call .FindBorder
	ld b, a
	add d
	ld d, a
	ld a, [wWildOriginY]
	push bc
	call .FindBorder
	ld b, a
	add e
	ld e, a
	ld a, c
	pop bc
	ld b, a
	call WildGetSkyRegionKind
	call .StoreKind
	inc d
	call WildGetSkyRegionKind
	call .StoreKind
	dec d
	inc e
	call WildGetSkyRegionKind
	call .StoreKind
	inc d
	call WildGetSkyRegionKind
	call .StoreKind
	ld a, BANK(wWildGenRows)
	ldh [rWBK], a
	assert SKY_BORDER_X == SKY_KINDS + 4 && SKY_BORDER_Y == SKY_BORDER_X + 1
	ld a, c
	ld [hli], a
	ld [hl], b
	ld hl, wWildGenRows + SKY_KINDS
	ld a, [hli]
	cp [hl]
	jr nz, .different_kinds
	inc hl
	cp [hl]
	jr nz, .different_kinds
	inc hl
	cp [hl]
	ret z
.different_kinds
	ld hl, SKY_FIRST_ROW + SKY_CORNERS - SKY_MARGIN
	ld c, SKY_BORDER_BIAS - SKY_MARGIN ; row
.separate_row
	push hl
	ld a, [wWildGenRows + SKY_BORDER_Y]
	ld e, c
	call .GetGap
	ld b, SKY_BORDER_BIAS - SKY_MARGIN ; column
.separate_column
	push hl
	push de
	ld a, [wWildGenRows + SKY_BORDER_X]
	ld e, b
	call .GetGap
	ld a, d
	pop de
	ld e, a
; d, e = the gaps for the row and column; close to where the regions meet, there's the smaller one
	cp d
	jr c, .got_smaller
	ld a, d
.got_smaller
	push af
	ld a, [wWildGenRows + SKY_BORDER_Y]
	cp c
	ld hl, wWildGenRows + SKY_KINDS
	jr z, .second_row
	jr nc, .got_kinds_row
.second_row
	inc hl
	inc hl
.got_kinds_row
	ld a, [hli]
	cp [hl]
	jr nz, .has_column_gap
	ld e, 0
.has_column_gap
	ld a, [wWildGenRows + SKY_BORDER_X]
	cp b
	ld hl, wWildGenRows + SKY_KINDS
	jr z, .second_column
	jr nc, .got_kinds_column
.second_column
	inc hl
.got_kinds_column
	ld a, [hli]
	inc hl
	cp [hl]
	ld a, d
	jr nz, .has_row_gap
	xor a
.has_row_gap
	cp e
	jr nc, .got_larger
	ld a, e
.got_larger
	ld e, a
	pop af
	cp e
	jr nc, .got_gap
	ld a, e
.got_gap
	ld e, a
	pop hl
	ld a, [hl]
	sub e
	jr nc, .got_elevation
	xor a
.got_elevation
	ld [hli], a
	inc hl
	inc b
	inc b
	ld a, b
	cp SKY_BORDER_BIAS - SKY_MARGIN + SKY_CORNER_COUNT
	jr c, .separate_column
	pop hl
	inc h ; two rows
	assert SKY_STRIDE == $80
	inc c
	inc c
	ld a, c
	cp SKY_BORDER_BIAS - SKY_MARGIN + SKY_CORNER_COUNT
	jr c, .separate_row
	ret

.StoreKind:
; Write a to the row, and go back to the WRAM bank of the seed.
	push af
	ld a, BANK(wWildGenRows)
	ldh [rWBK], a
	pop af
	ld [hli], a
	ld a, BANK(wWildSeed)
	ldh [rWBK], a
	ret

.FindBorder:
; Return in c which corner of the buffer is at the closest border of a region, for the area with
; coordinate a, plus SKY_BORDER_BIAS. Return -1 in a if the region is the second one there, otherwise 0.
	and 3 * WILDS_AREA_SIZE
	ld c, a
	cp 2 * WILDS_AREA_SIZE
	ld a, SKY_BORDER_BIAS + MAP_CONNECTION_PADDING_WIDTH
	jr c, .got_side
	add 4 * WILDS_AREA_SIZE
.got_side
	sub c
	ld c, a
	cp SKY_BORDER_BIAS + WILDS_AREA_SIZE
	ccf
	sbc a
	cpl
	ret

.GetGap:
; Return in d by how much the elevation is less at corner e if the border is at corner a.
	ld d, 0
	sub e
	jr nc, .got_distance
	cpl
	inc a
.got_distance
	cp .GapsEnd - .Gaps
	ret nc
	push hl
	add LOW(.Gaps)
	ld l, a
	adc HIGH(.Gaps)
	sub l
	ld h, a
	ld d, [hl]
	pop hl
	ret

.Gaps:
	db 255, 255, 255, 255, 255, 255, 255, 50, 40, 30, 20, 10
.GapsEnd:

.MakeCoarse:
; Use the noise of one corner for 2x2 of them. Without this, most coasts would be stairs with small
; steps. The noise is at the same place for all areas, because their size is even.
	assert WILDS_AREA_SIZE % 2 == 0 && SKY_OFFSET_X % 2 == 0 && SKY_OFFSET_Y % 2 == 0
	assert SKY_LAKE_NOISE == SKY_CORNERS + SKY_CORNER_COUNT && SKY_MARGIN % 2 == 0
	ld hl, SKY_FIRST_ROW + SKY_CORNERS - SKY_MARGIN
	ld c, SKY_CORNER_COUNT / 2
.coarse_row
	push hl
	call .coarse_columns
	inc l ; the last column has no other
	call .coarse_columns
	pop hl
	ld d, h
	ld e, l
	sky_next_row
	push hl
	ld b, SKY_CORNER_COUNT * 2
.coarse_copy
	ld a, [de]
	inc e
	ld [hli], a
	dec b
	jr nz, .coarse_copy
	pop hl
	sky_next_row
	dec c
	jr nz, .coarse_row
; the last row has no other either
	call .coarse_columns
	inc l
.coarse_columns
	ld b, SKY_CORNER_COUNT / 2
.coarse_column
	ld a, [hli]
	ld [hli], a
	dec b
	jr nz, .coarse_column
	ret

.FindCorners:
; Set the flags in SKY_CORNERS.
	lb de, LOW(wWildGenRows) + SKY_CORNERS - SKY_MARGIN, LOW(wWildGenRows) + SKY_LAND
	ld b, SKY_LAND_LEVEL
	call .Compare
	call .AddIslets
	lb de, LOW(wWildGenRows) + SKY_CORNERS - SKY_MARGIN, LOW(wWildGenRows) + SKY_INNER
	ld b, SKY_INNER_LEVEL
	ld a, [wWildGenRows + SKY_KIND]
	cp SKY_KIND_JUNGLE
	jr nz, .got_inner_level
	ld b, 0 ; up to the coasts
.got_inner_level
	call .Compare
	lb de, LOW(wWildGenRows) + SKY_LAKE_NOISE - SKY_MARGIN, LOW(wWildGenRows) + SKY_LAKE
	ld b, SKY_LAKE_LEVEL
	ld a, [wWildGenRows + SKY_KIND]
	cp SKY_KIND_FIRE
	jr nz, .not_fire_lake
	ld b, SKY_FIRE_LAKE_LEVEL
.not_fire_lake
	cp SKY_KIND_ICE
	jr nz, .got_lake_level
	ld b, SKY_ICE_LAKE_LEVEL
.got_lake_level
	call .Compare
	lb de, LOW(wWildGenRows) + SKY_CORNERS - SKY_MARGIN, LOW(wWildGenRows) + SKY_ERODED
	ld b, SKY_SHORE_LEVEL
	call .Compare
	sky_and SKY_LAKE, SKY_ERODED

; There's a beach along the edge of an island.
	sky_erode SKY_LAND
	sky_and SKY_INNER, SKY_ERODED
	sky_and SKY_LAKE, SKY_INNER
; Shrink the lakes and grow them again, so there are no small ones. From here on SKY_LAKE is
; set where there's no water.
	sky_erode SKY_LAKE
	ld a, $ff
	call .CopyEroded
	sky_erode SKY_LAKE
	xor a
	call .CopyEroded
; The lakes have a beach too.
	sky_erode SKY_LAKE
	sky_and SKY_INNER, SKY_ERODED
	call .KeepElevation

	ld hl, SKY_FIRST_ROW + SKY_CORNERS - SKY_MARGIN
	ld c, SKY_CORNER_COUNT
.flags_row
	push bc
	push hl
	ld d, h
	ld a, l
	add SKY_LAND - (SKY_CORNERS - SKY_MARGIN)
	ld e, a
	ld a, SKY_ROW_SIZE
.flags_byte
	push af
	push de
	push hl
	ld h, d
	ld l, e
	ld de, SKY_ROW_SIZE
	assert SKY_INNER == SKY_LAND + SKY_ROW_SIZE && SKY_LAKE == SKY_INNER + SKY_ROW_SIZE
	ld b, [hl]
	add hl, de
	ld c, [hl]
	add hl, de
	ld a, [hl]
	cpl
	ld d, a
	pop hl
	ld e, 8
.flags_corner
	xor a
	rlc c
	rla
	rlc d
	rla
	rlc b
	rla
	ld [hli], a
	dec e
	jr nz, .flags_corner
	pop de
	inc e
	pop af
	dec a
	jr nz, .flags_byte
	pop hl
	sky_next_row
	pop bc
	dec c
	jr nz, .flags_row
	ret

.KeepElevation:
; The flags replace it, but .FindTerraces needs it later. Put it where the noise for the lakes was, or 0
; where there could be a lake.
	ld a, [wWildGenRows + SKY_KIND]
	assert SKY_KIND_NORMAL == 0
	and a
	ret z
	cp SKY_KIND_ICE
	ld b, SKY_ICE_LAKE_LEVEL
	jr z, .got_keep_level
	cp SKY_KIND_FIRE
	ld b, SKY_FIRE_LAKE_LEVEL
	jr z, .got_keep_level
	ld b, SKY_LAKE_LEVEL
.got_keep_level
	ld a, b
	ld [wWildGenRows + SKY_STRIDE + SKY_LAKE_LIMIT], a
	ld hl, SKY_FIRST_ROW + SKY_CORNERS - SKY_MARGIN
	ld c, SKY_CORNER_COUNT
.keep_row
	ld d, h
	ld a, l
	add SKY_LAKE_NOISE - SKY_CORNERS
	ld e, a
	push hl
	ld b, SKY_CORNER_COUNT
.keep_corner
	push bc
	ld a, [wWildGenRows + SKY_STRIDE + SKY_LAKE_LIMIT]
	ld b, a
	ld a, [de]
	cp b
	ld a, [hli]
	jr c, .no_lake_here
	xor a
.no_lake_here
	ld [de], a
	inc e
	pop bc
	dec b
	jr nz, .keep_corner
	pop hl
	sky_next_row
	dec c
	jr nz, .keep_row
	ret

.FindTerraces:
; SKY_LAND, SKY_LAKE and SKY_INNER = the corners on at least the first, second and third terrace. Each is
; inside of the one below, so corners next to each other are at most one apart. The first is inside of the
; grass. This doesn't look at that, but at where it could be if all lakes were as large as their noise,
; because the corners at the edge of the buffer are too close to those that this doesn't know.
	ld a, [wWildGenRows + SKY_KIND]
	assert SKY_KIND_NORMAL == 0
	and a
	ret z
	sky_erode SKY_LAND
	lb de, LOW(wWildGenRows) + SKY_LAKE_NOISE - SKY_MARGIN, LOW(wWildGenRows) + SKY_INNER
	ld b, SKY_INNER_LEVEL
	ld a, [wWildGenRows + SKY_KIND]
	cp SKY_KIND_JUNGLE
	jr nz, .got_terrace_inner_level
	ld b, 1
.got_terrace_inner_level
	call .Compare
	sky_and SKY_INNER, SKY_ERODED
	lb de, LOW(wWildGenRows) + SKY_LAKE_NOISE - SKY_MARGIN, LOW(wWildGenRows) + SKY_LAKE
	ld b, 1
	call .Compare
	sky_erode SKY_LAKE
	sky_and SKY_INNER, SKY_ERODED
	sky_erode SKY_INNER
	lb de, LOW(wWildGenRows) + SKY_LAKE_NOISE - SKY_MARGIN, LOW(wWildGenRows) + SKY_LAND
	ld b, SKY_TERRACE_LEVEL
	call .Compare
	sky_and SKY_LAND, SKY_ERODED
	sky_erode SKY_LAND
	lb de, LOW(wWildGenRows) + SKY_LAKE_NOISE - SKY_MARGIN, LOW(wWildGenRows) + SKY_LAKE
	ld b, SKY_TERRACE_LEVEL + SKY_TERRACE_HEIGHT
	call .Compare
	sky_and SKY_LAKE, SKY_ERODED
	sky_erode SKY_LAKE
	lb de, LOW(wWildGenRows) + SKY_LAKE_NOISE - SKY_MARGIN, LOW(wWildGenRows) + SKY_INNER
	ld b, SKY_TERRACE_LEVEL + 2 * SKY_TERRACE_HEIGHT
	call .Compare
	sky_and SKY_INNER, SKY_ERODED
	ret

.SaveTerraces:
; Put the terrace of each corner where the masks of the lakes were.
	ld a, [wWildGenRows + SKY_KIND]
	assert SKY_KIND_NORMAL == 0
	and a
	ret z
	ld hl, wWildGenRows + SKY_LAKE_NOISE - SKY_MARGIN
	ld c, WILDS_BUFFER_SIZE + 1
.terrace_row
	push bc
	push hl
	ld d, h
	ld a, l
	add SKY_LAND - (SKY_LAKE_NOISE - SKY_MARGIN)
	ld e, a
	ld a, SKY_ROW_SIZE
.terrace_byte
	push af
	push de
	ld a, [de]
	ld b, a
	assert SKY_INNER == SKY_LAND + SKY_ROW_SIZE && SKY_LAKE == SKY_INNER + SKY_ROW_SIZE
	ld a, e
	add SKY_ROW_SIZE
	ld e, a
	ld a, [de]
	ld c, a
	ld a, e
	add SKY_ROW_SIZE
	ld e, a
	ld a, [de]
	ld d, a
; The last bit of all goes to the first byte of SKY_LAND, which isn't needed anymore.
	assert SKY_LAND == SKY_LAKE_NOISE - SKY_MARGIN + SKY_CORNER_COUNT
	ld e, 8
.terrace_corner
	xor a
	rlc b
	adc 0
	rlc c
	adc 0
	rlc d
	adc 0
	ld [hli], a
	dec e
	jr nz, .terrace_corner
	pop de
	inc e
	pop af
	dec a
	jr nz, .terrace_byte
	pop hl
	sky_next_row
	pop bc
	dec c
	jr nz, .terrace_row
	ret

.FindGrotto:
; The walls are as thick as a beach is wide.
	sky_erode SKY_LAND
	sky_and SKY_GROTTO, SKY_ERODED
	ld hl, SKY_FIRST_ROW + SKY_CORNERS - SKY_MARGIN
	ld c, SKY_CORNER_COUNT
.grotto_row
	push hl
	ld d, h
	ld a, l
	add SKY_GROTTO - (SKY_CORNERS - SKY_MARGIN)
	ld e, a
	ld b, SKY_CORNER_COUNT
.grotto_byte
	ld a, [de]
	inc e
	push de
	ld d, a
	ld e, 8
.grotto_corner
	sla d
	jr nc, .no_grotto
	set SKY_GROTTO_F, [hl]
.no_grotto
	inc l
	dec b
	jr z, .grotto_row_done
	dec e
	jr nz, .grotto_corner
	pop de
	jr .grotto_byte
.grotto_row_done
	pop de
	pop hl
	sky_next_row
	dec c
	jr nz, .grotto_row
	ret

.Compare:
; Set the bits of the columns from e where the byte in the columns from d is at least b.
	ld h, HIGH(SKY_FIRST_ROW)
	assert LOW(SKY_FIRST_ROW) == 0
	ld l, d
	ld c, SKY_CORNER_COUNT
.compare_row
	push bc
	push hl
	push de
	ld a, l
	and SKY_STRIDE
	or e
	ld e, a
	ld d, h
for n, SKY_ROW_SIZE
	if n < SKY_ROW_SIZE - 1
		rept 8
			ld a, [hli]
			cp b
			rl c
		endr
	else
		rept 7
			ld a, [hli]
			cp b
			rl c
		endr
		and a
		rl c
	endc
	ld a, c
	cpl
	ld [de], a
	inc e
endr
	pop de
	pop hl
	sky_next_row
	pop bc
	dec c
	jp nz, .compare_row
	ret

.And:
	ld h, HIGH(SKY_FIRST_ROW)
	ld l, e
	ld e, d
	ld d, h
	ld c, SKY_CORNER_COUNT
.and_row
rept SKY_ROW_SIZE
	ld a, [de]
	and [hl]
	ld [hli], a
	inc e
endr
	ld a, e
	add SKY_STRIDE - SKY_ROW_SIZE
	ld e, a
	ld a, l
	add SKY_STRIDE - SKY_ROW_SIZE
	ld l, a
	jr nc, .and_no_carry
	inc h
	inc d
.and_no_carry
	dec c
	jr nz, .and_row
	ret

.CopyEroded:
; SKY_LAKE = SKY_ERODED xor a
	ld b, a
	ld hl, SKY_FIRST_ROW + SKY_ERODED
	ld de, SKY_FIRST_ROW + SKY_LAKE
	ld c, SKY_CORNER_COUNT
.copy_row
for n, SKY_ROW_SIZE
	ld a, [hli]
	xor b
	if n == SKY_ROW_SIZE - 1
		or 1
	endc
	ld [de], a
	inc e
endr
	ld a, e
	add SKY_STRIDE - SKY_ROW_SIZE
	ld e, a
	ld a, l
	add SKY_STRIDE - SKY_ROW_SIZE
	ld l, a
	jr nc, .copy_no_carry
	inc h
	inc d
.copy_no_carry
	dec c
	jr nz, .copy_row
	ret

.Erode:
; First each row by itself: keep a bit if the ones to its left and right are set as well.
	ld h, HIGH(SKY_FIRST_ROW)
	ld l, a
	ld a, SKY_CORNER_COUNT
.erode_row
	push af
	push hl
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld d, a
	ld e, [hl]
	ld a, l
	and SKY_STRIDE
	or SKY_ERODED + SKY_ROW_SIZE - 1
	ld l, a
	scf
	ld a, e
	rla
	ld [hld], a
	ld a, d
	rla
	ld [hld], a
	ld a, c
	rla
	ld [hld], a
	ld a, b
	rla
	and b
	ld [hli], a
	ld a, [hl]
	and c
	ld [hli], a
	ld a, [hl]
	and d
	ld [hli], a
	ld a, [hl]
	and e
	ld [hl], a
	scf
	rr b
	rr c
	rr d
	rr e
	ld a, [hl]
	and e
	or 1
	ld [hld], a
	ld a, [hl]
	and d
	ld [hld], a
	ld a, [hl]
	and c
	ld [hld], a
	ld a, [hl]
	and b
	ld [hl], a
	pop hl
	sky_next_row
	pop af
	dec a
	jr nz, .erode_row

; Then likewise with the rows above and below.
	ld hl, SKY_FIRST_ROW + SKY_ERODED
	ld b, SKY_ROW_SIZE
.erode_columns
	push hl
	ld c, SKY_CORNER_COUNT - 1
	ld e, $ff
.erode_down
	ld d, [hl]
	push hl
	sky_next_row
	ld a, [hl]
	pop hl
	and d
	ld d, a
	and e
	ld [hl], a
	ld e, d
	sky_next_row
	dec c
	jr nz, .erode_down
	ld a, [hl]
	and e
	ld [hl], a
	pop hl
	inc l
	dec b
	jr nz, .erode_columns
	ret

.AddIslets:
; Low land has some islets of 2x2 corners.
	ld hl, SKY_FIRST_ROW + SKY_CORNERS - SKY_MARGIN
	ld c, -SKY_MARGIN
.islet_row
	push hl
	ld b, -SKY_MARGIN
.islet_column
	ld a, [hli]
	cp SKY_ISLET_LEVEL
	jr c, .no_islet
	cp SKY_LAND_LEVEL
	jr nc, .no_islet
	push hl
	call .Hash2x2
	pop hl
	ld d, a
	ld a, [wWildGenRows + SKY_KIND]
	cp SKY_KIND_MAGNET
	ld a, d
	jr nz, .few_islets
	sub 14 - 6
	jr nc, .few_islets
	xor a
.few_islets
	cp 6
	jr nc, .no_islet
	push hl
	ld a, b
	add SKY_MARGIN
	ld d, a
	and %111
	ld e, a
	ld a, 1
	inc e
.islet_bit
	rrca
	dec e
	jr nz, .islet_bit
	ld e, a
	ld a, d
	srl a
	srl a
	srl a
	add SKY_LAND
	ld d, a
	dec l
	ld a, l
	and SKY_STRIDE
	or d
	ld l, a
	ld a, [hl]
	or e
	ld [hl], a
	pop hl
.no_islet
	inc b
	ld a, b
	cp WILDS_BUFFER_SIZE + 1 + SKY_MARGIN
	jr nz, .islet_column
	pop hl
	sky_next_row
	inc c
	ld a, c
	cp WILDS_BUFFER_SIZE + 1 + SKY_MARGIN
	jr nz, .islet_row
	ret

.NextMask:
; Return the next flag of the corners in e, d, c and b.
	xor a
	rr b
	rla
	rr c
	rla
	rr d
	rla
	rr e
	rla
	ret

.GetPlace:
; Return the column and row that .GetBlock works on in bc, and the theme in d.
	ld hl, sp + 4
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	inc hl
	inc hl
	ld a, [hli]
	ld h, [hl]
	add SKY_THEME - SKY_CORNERS ; no carry
	ld l, a
	ld d, [hl]
	ret

.GetBlock:
; Return the block whose first corner is at hl. On the stack: column and row, place in
; wWildNextBlocks, hl.
	ld a, [hl]
	and $f0
	jr z, .no_fall_block
	swap a
	add SKY_FALLS - 1
	ret
.no_fall_block
	ld a, [hli]
	ld e, a
	ld a, [hld]
	ld d, a
	sky_next_row
	ld a, [hli]
	ld c, a
	ld b, [hl]
	call .NextMask
	and a
	jp z, .air
	cp %1111
	jp nz, .coast
	call .NextMask
	and a
	jr z, .dry
	cp %1111
	jr z, .deep
	add SKY_WATER
	ret
.deep
	call .GetPlace
	ld a, [wWildGenRows + SKY_KIND]
	cp SKY_KIND_ICE
	jr z, .ice_lake
	call .Hash
	cp SKY_LAGOON_BIG_ROCK_HASH
	ld b, a
	ld a, SKY_LAGOON_BIG_ROCK
	ret c
	ld a, b
	cp SKY_LAGOON_ROCKS_HASH
	ld a, SKY_LAGOON_ROCKS
	ret c
	ld a, SKY_WATER + %1111
	ret
.ice_lake
	call .Hash2x2
	cp 64
	ld de, .ThinIce
	jp c, .Find
	ld de, .IceLake
	jp .Find
.dry
	call .NextMask
	and a
	jr z, .beach
	cp %1111
	jp z, .grass
	add SKY_GRASS
	cp SKY_GRASS + %0011
	ret nz
	ld a, [wWildGenRows + SKY_KIND]
	cp SKY_KIND_MAGNET
	jp z, .magnet_cliff
	cp SKY_KIND_FIRE
	jp z, .fire_cliff
	ld a, SKY_GRASS + %0011
	ret

.beach
	call .GetPlace
	ld a, [wWildGenRows + SKY_KIND]
	and a
	jp nz, .other_beach
	ld e, 40
	ld a, d
	cp SKY_FOREST
	jr c, .got_beach
	ld e, 110
.got_beach
	call .Hash
	cp e
	jr c, .beach_palm
	cp SKY_FEATHER_HASH
	jr c, .some_sand
	ld b, a
	cp SKY_ROCK_HASH
	ld a, SKY_FEATHER
	ret c
	ld a, b
	cp SKY_BIG_ROCK_HASH
	ld a, SKY_ROCK
	ret c
	ld a, SKY_BIG_ROCK
	ret
.beach_palm
	ld a, SKY_BEACH_PALM
	ret
.some_sand
; other bits than those for the palms
	and %1111
	cp 2
	ld a, SKY_PEBBLES
	ret c
	ld a, l
	and %1111
	cp 2
	ld a, SKY_SAND_TUFTS
	ret c
	ld a, SKY_SAND
	ret

.GetGrottoBlock:
; Likewise, but return the block of the grotto.
	ld a, [hli]
	ld e, a
	ld a, [hld]
	ld d, a
	sky_next_row
	ld a, [hli]
	ld c, a
	ld b, [hl]
	ld a, e
	and $f0
	ld h, a ; no light comes in through a waterfall
	call .NextMask
	call .NextMask
	ld l, a
	call .NextMask
	call .NextMask
	and a
	jr z, .grotto_rock
	cp %1111
	ret nz ; the block of a wall is its mask
	ld a, h
	and a
	jr nz, .dark
	ld a, l
	and a
	jr z, .dark
	cp %1111
	jr z, .below_deep
	add GROTTO_LIGHT
	ret

.below_deep
	call .GetPlace
	call .Hash
	cp SKY_LAGOON_BIG_ROCK_HASH
	ld b, a
	ld a, GROTTO_BIG_ROCK
	ret c
	ld a, b
	cp SKY_LAGOON_ROCKS_HASH
	ld a, GROTTO_LAGOON_ROCKS
	ret c
	call .GetPlace ; b was the hash
	ld de, .GrottoLitWeed
	call .Hash2x2
	cp 50
	jp c, .Find
	ld de, .GrottoLitFloor
	jp .Find

.grotto_rock
	call .GetPlace
	call .Hash
	cp 8
	ld a, GROTTO_PILLAR
	ret c
	ld a, WILDS_SEA_ROCK
	ret

.dark
	call .GetPlace
	ld de, .GrottoWeed
	call .Hash2x2
	cp 70
	jp c, .Find
	ld de, .GrottoFloor
	jp .Find

.grass
	call .GetPlace
	ld a, [wWildGenRows + SKY_KIND]
	and a
	jp nz, .other_grass
	ld a, d
	ld de, .Forest
	cp SKY_FOREST
	jr nc, .Find
	cp SKY_MEADOW
	jr nc, .plain
	ld de, .Meadow
	cp SKY_FIELD
	jr nc, .Find
	call .Hash
	cp 230
	jr nc, .Find
	ld a, SKY_TALL_GRASS
	ret
.plain
	ld de, .Plain
	call .Hash2x2
	cp 60
	jr nc, .Find
	call .Hash
	cp 200
	jr nc, .Find
	ld a, SKY_TALL_GRASS
	ret

.air
	call .GetPlace
	jp .below_coast
.plain_air
	ld a, d
	ld de, .FewClouds
	cp SKY_CLOUDY
	jr c, .Find
	ld de, .Clouds
.Find:
; Find the block in the table at de by the hash.
	call .Hash
	ld h, d
	ld l, e
	ld b, a
.find_loop
	ld a, [hli]
	cp b
	ld a, [hli]
	jr c, .find_loop
	ret

; highest hash, block
.Forest:
	db 80, SKY_PALM
	db 104, SKY_TREES
	db 124, SKY_PINES
	db 134, SKY_BUSHES
	db 144, SKY_BUSHES + 1
	db 152, SKY_MOSSY_ROCK
	db 172, SKY_TUFTS
	db 184, SKY_FLOWERS
	db 255, SKY_GROUND
.Meadow:
	db 60, SKY_FLOWERS
	db 85, SKY_ROSES
	db 106, SKY_TUFTS
	db 122, SKY_PINK_BUSHES
	db 128, SKY_PALM
	db 135, SKY_MOSSY_ROCK
	db 255, SKY_GROUND
.Plain:
	db 12, SKY_PALM
	db 22, SKY_TREES
	db 28, SKY_PINES
	db 42, SKY_MOSSY_ROCK
	db 52, SKY_BUSHES
	db 60, SKY_BUSHES + 1
	db 68, SKY_PINK_BUSHES
	db 92, SKY_FLOWERS
	db 100, SKY_ROSES
	db 130, SKY_TUFTS
	db 255, SKY_GROUND
.GrottoWeed:
	db 150, WILDS_SEA_WEED
	db 215, WILDS_SEA_SPARSE_WEED
	db 230, WILDS_SEA_CORAL
	db 255, WILDS_SEA_FLOOR
.GrottoLitWeed:
	db 150, GROTTO_LIT_WEED
	db 215, GROTTO_LIT_SPARSE_WEED
	db 255, GROTTO_LIGHT + %1111
.GrottoLitFloor:
; the first ones are for the rocks in the lagoon
	db 38, GROTTO_LIT_CRYSTALS
	db 50, GROTTO_LIT_SPARSE_WEED
	db 115, GROTTO_BRIGHT
	db 255, GROTTO_LIGHT + %1111
.GrottoFloor:
	db 9, WILDS_SEA_CLAM
	db 21, WILDS_SEA_CORAL
	db 31, WILDS_SEA_BOULDER
	db 43, GROTTO_BOULDER
	db 55, GROTTO_CRYSTALS
	db 60, GROTTO_CRYSTALS + 1
	db 72, GROTTO_CRYSTALS + 2
	db 92, WILDS_SEA_RIPPLES
	db 104, WILDS_SEA_SPARSE_WEED
	db 255, WILDS_SEA_FLOOR
.FewClouds:
	db 14, SKY_CLOUDS
	db 30, SKY_CLOUDS + 1
	db 75, SKY_CLOUDS + 2
	db 90, SKY_BIG
	db 255, SKY_CLEAR
.Clouds:
	db 70, SKY_CLOUDS
	db 120, SKY_CLOUDS + 1
	db 140, SKY_CLOUDS + 2
	db 190, SKY_BIG
	db 255, SKY_CLEAR

.fire_cliff
; There have to be more of them where everyone below has to get away.
	call .GetPlace
	call .Hash
	cp 170
	ld a, MAGNET_STAIRS
	ret c
	ld a, SKY_GRASS + %0011
	ret

.magnet_cliff
; There are stairs in some places.
	call .GetPlace
	call .Hash
	cp 100
	ld a, MAGNET_STAIRS
	ret c
	ld a, SKY_GRASS + %0011
	ret

.coast
; The block of a coast is its mask, unless there's another coast above its upper corners: then there's
; rock below that.
	ld e, a
	call .GetPlace
	ld a, c
	dec a
	call .GetCorner
	ld d, 0
	bit SKY_LAND_F, [hl]
	jr z, .not_upper_left
	inc d
.not_upper_left
	inc hl
	bit SKY_LAND_F, [hl]
	jr z, .not_upper_right
	inc d
	inc d
.not_upper_right
	ld a, e
	cp %0101
	jr z, .left_side
	cp %1010
	jr z, .right_side
	and %0011
	ld a, e
	ret nz
	ld a, d
	and a
	ld a, e
	ret z
	srl e
	srl e
	ld a, e
	add a
	add e
	add d
	add SKY_COAST_BELOW_COAST - 3 - 1
	ret
.left_side
	bit 1, d
	ret z
	ld a, SKY_SIDE_BELOW_COAST
	ret
.right_side
	bit 0, d
	ret z
	ld a, SKY_SIDE_BELOW_COAST + 1
	ret

.below_coast
; Rock hangs from the coast above.
	ld a, c
	dec a
	call .GetCorner
	ld a, [hli]
	ld h, [hl]
	ld l, a
	bit SKY_LAND_F, l
	jr z, .no_left_coast
	bit SKY_LAND_F, h
	ld a, SKY_SPIKES + 2
	ret z
	call .Hash
	cp 90
	ld a, SKY_SPIKES
	ret nc
	inc a
	ret
.no_left_coast
	bit SKY_LAND_F, h
	ld a, SKY_SPIKES + 3
	ret nz
; Next to a coast of the magnetic islands, some small rocks float. There are pieces of ice as well.
	ld a, [wWildGenRows + SKY_KIND]
	cp SKY_KIND_MAGNET
	jr c, .plain_air_kind
	dec b
	ld a, c
	call .GetCorner
	inc b
	ld e, [hl]
	sky_next_row
	ld a, [hl]
	and e
	bit SKY_LAND_F, a
	jr z, .plain_air_kind
	call .Hash
	cp 60
	jr nc, .plain_air_kind
	ld a, [wWildGenRows + SKY_KIND]
	cp SKY_KIND_ICE
	ld a, ICE_FLOATING
	ret z
	ld a, MAGNET_FLOATING_ROCK
	ret
.plain_air_kind
	jp .plain_air

.other_beach
	call .Hash
	cp SKY_FEATHER_HASH
	jr c, .no_feather
	cp SKY_ROCK_HASH
	ld a, SKY_FEATHER
	ret c
	ld a, SKY_ROCK
	ret
.no_feather
	ld a, [wWildGenRows + SKY_KIND]
	cp SKY_KIND_JUNGLE
	ld de, .JungleMud
	jp z, .Find
	ld de, .IceRim
	cp SKY_KIND_ICE
	jp z, .Find
	ld de, .FireRim
	cp SKY_KIND_FIRE
	jp z, .Find
	ld de, .MagnetGround
	jp .Find

.other_grass
; Is there a cliff between two terraces?
	ld a, l
	sub SKY_THEME - SKY_LAKE_NOISE
	ld l, a
	ld a, [hli]
	ld b, a
	ld a, [hld]
	ld c, a
	sky_next_row
	ld a, [hli]
	ld d, a
	ld e, [hl]
; the lowest of them
	ld a, b
	cp c
	jr c, .got_lower_1
	ld a, c
.got_lower_1
	cp d
	jr c, .got_lower_2
	ld a, d
.got_lower_2
	cp e
	jr c, .got_lower_3
	ld a, e
.got_lower_3
	ld l, 0
	cp e
	rl l
	cp d
	rl l
	cp c
	rl l
	cp b
	rl l
	ld a, l
	and a
	jr z, .flat_grass
	add SKY_CLIFFS - 1
	ret
.flat_grass
	call .GetPlace
	ld a, [wWildGenRows + SKY_KIND]
	cp SKY_KIND_JUNGLE
	jp z, .jungle_grass
	cp SKY_KIND_ICE
	jr z, .ice_snow
	cp SKY_KIND_STORM
	jr z, .storm_ground
	cp SKY_KIND_FIRE
	ld de, .FirePlateau
	jp z, .Find
	ld de, .MagnetCrystals
	call .Hash2x2
	cp 50
	jp c, .Find
	ld de, .MagnetPlateau
	jp .Find

.ice_snow
	call .Hash2x2
	cp 90
	ld de, .IceFrost
	jp c, .Find
	ld de, .IceSnow
	jp .Find

.storm_ground
; Ashes have 2x2 blocks. There are more of them, and of trees, in some parts of an island.
	push bc
	res 0, b
	res 0, c
	call .GetPlaceHash
	jr nc, .no_ashes
	push af
	ld a, c
	call .GetCorner
	ld a, l
	add SKY_THEME - SKY_CORNERS
	ld l, a
	ld e, SKY_FEW_ASHES_HASH
	ld a, [hl]
	call .IsBurnt
	jr nc, .got_ashes_chance
	ld e, SKY_ASHES_HASH
.got_ashes_chance
	pop af
	cp e
	jr nc, .no_ashes
	and %11
	cp 3
	jr nz, .got_ashes
	xor a
.got_ashes
	push af
	ld e, 3
	call .IsAllGrass
	jr nz, .no_room_for_ashes
	ld e, 3
	call .IsFlat
	jr nz, .no_room_for_ashes
	pop af
	pop bc
	add a
	add a
	ld d, a
	ld a, c
	and 1
	add a
	ld c, a
	ld a, b
	and 1
	or c
	add d
	add STORM_ASHES
	ret
.no_room_for_ashes
	pop af
.no_ashes
	pop bc
	call .GetPlace
	ld a, d
	call .IsBurnt
	ld de, .StormForest
	jp c, .Find
	ld de, .StormPlateau
	jp .Find

.IsBurnt:
; Return carry if there's a burnt forest where the theme is a.
	and %11111
	cp SKY_BURNT_FOREST
	ret

.jungle_grass
; The largest plants have two rows of blocks, and always the same place compared to the areas.
	push bc
	call .IsFernPlace
	jr nc, .no_giant_fern
	res 0, b
	res 0, c
	ld e, 3
	call .IsAllGrass
	jr nz, .no_giant_fern
	ld e, 3
	call .IsFlat
	jr nz, .no_giant_fern
	pop bc
	ld a, c
	and 1
	add a
	ld c, a
	ld a, b
	and 1
	or c
	add JUNGLE_GIANT_FERN
	ret
.no_giant_fern
	pop bc
; Trees have two rows as well, and can hide the lower half of those behind them. A tree without others
; above and below can be a palm.
	call .IsTree
	jr c, .has_tree
	dec c
	call .IsTree
	jr nc, .no_tree
; the lower half
	dec c
	call .IsTree
	inc c
	jr c, .lower_half
	call .IsPalm
	ld a, JUNGLE_PALM + 1
	ret c
.lower_half
	ld a, JUNGLE_TREE + 1
	ret
.has_tree
	dec c
	call .IsTree
	inc c
	ld a, JUNGLE_TREES
	ret c
	inc c
	call .IsTree
	dec c
	jr c, .upper_half
	call .IsPalm
	ld a, JUNGLE_PALM
	ret c
.upper_half
	ld a, JUNGLE_TREE
	ret
.no_tree
	call .GetPlace
	ld a, c
	add 128 ; another hash than that for the trees
	ld c, a
	and WILDS_AREA_SIZE - 1
	jr nz, .no_thicket
	ld de, .JungleThicket
	jp .Find
.no_thicket
	ld a, d
	ld de, .JungleField
	cp SKY_JUNGLE_FIELD
	jp c, .Find
	ld de, .JunglePath
	call .IsPath
	jp c, .Find
	ld de, .JungleForest
	jp .Find

.IsPath:
; Return carry if there's a path where the theme is a.
	and %1111
	cp SKY_JUNGLE_PATH
	ret

.IsUncertain:
; Return z if a giant fern can't start at row or column a, because it wouldn't fit into what two areas
; have in common. This is at the same places in all areas. Preserves all other registers.
	cp 8
	jr z, .is_certain
	cp 12
	jr z, .is_certain
	and %11
	assert WILDS_AREA_SIZE == 16 && WILDS_BUFFER_SIZE - 2 == 20
	ret
.is_certain
	and a
	ret

.IsFernPlace:
; Return carry if a giant fern can be at column b, row c. Preserves bc.
	call .GetPlaceHash
	ret nc
	cp 30
	ret

.GetPlaceHash:
; Return carry if 2x2 blocks can be at column b, row c, and the hash of that place in a. Preserves bc.
	push bc
	res 0, b
	res 0, c
	ld a, b
	call .IsUncertain
	jr z, .no_fern_place
	ld a, c
	call .IsUncertain
	jr z, .no_fern_place
	call .Hash
	pop bc
	scf
	ret
.no_fern_place
	pop bc
	and a
	ret

.IsPalm:
; Return carry if the tree with its upper half at column b, row c is a palm. Preserves bc.
	push bc
	ld a, c
	add 64
	ld c, a
	call .Hash
	pop bc
	cp 150
	ret

.IsTree:
; Return carry if there's a tree with its upper half at column b, row c. Preserves bc.
	bit 7, c
	jr nz, .is_no_tree
	ld a, c
	and WILDS_AREA_SIZE - 1
	jr z, .is_no_tree
; Trees in the last row would depend on what's below the buffer.
	cp MAP_CONNECTION_PADDING_WIDTH * 2 - 1
	jr z, .is_no_tree
	ld a, c
	cp SKY_JUNGLE_THICKET - 1
	jr z, .is_no_tree
	call .IsFernPlace
	jr c, .is_no_tree
	inc c
	call .IsFernPlace
	dec c
	jr c, .is_no_tree
	ld a, c
	call .GetCorner
	ld e, 1 << SKY_GRASS_F
	call .and_corners
	push hl
	sky_next_row
	call .and_corners
	push hl
	sky_next_row
	call .and_corners
	pop hl
	pop hl
	bit SKY_GRASS_F, e
	jr z, .is_no_tree
	push hl
	ld e, 2
	call .IsFlat
	pop hl
	jr nz, .is_no_tree
; not on a path
	ld a, l
	add SKY_THEME - SKY_CORNERS
	ld l, a
	ld a, [hl]
	ld e, 165
	cp SKY_JUNGLE_FIELD
	jr c, .got_tree_chance
	call .IsPath
	jr c, .is_no_tree
	ld e, 236
.got_tree_chance
	sky_next_row
	ld a, [hl]
	cp SKY_JUNGLE_FIELD
	jr c, .not_on_path
	call .IsPath
	jr c, .is_no_tree
.not_on_path
	call .Hash
	cp e
	ret
.is_no_tree
	and a
	ret

.and_corners:
; Preserves hl.
	ld a, [hli]
	and [hl]
	dec hl
	and e
	ld e, a
	ret

.IsAllGrass:
; Return z if there's grass at the corners from b, c on, for e columns and 3 rows. Preserves bc.
	push bc
	ld a, c
	call .GetCorner
	ld c, 3
	ld a, 1 << SKY_GRASS_F
.all_grass_row
	push hl
	ld b, e
.all_grass_column
	and [hl]
	inc l
	dec b
	jr nz, .all_grass_column
	pop hl
	ld d, a
	sky_next_row
	ld a, d
	dec c
	jr nz, .all_grass_row
	pop bc
	xor 1 << SKY_GRASS_F
	ret

.IsFlat:
; Return z if the corners from b, c on are on the same terrace, for e columns and 3 rows. Preserves bc.
	push bc
	ld a, c
	call .GetCorner
	ld a, l
	add SKY_LAKE_NOISE - SKY_CORNERS
	ld l, a
	ld d, [hl]
	ld c, 3
.flat_row
	push hl
	ld b, e
.flat_column
	ld a, [hli]
	cp d
	jr nz, .not_flat
	dec b
	jr nz, .flat_column
	pop hl
	sky_next_row
	dec c
	jr nz, .flat_row
	pop bc
	ret
.not_flat
	pop hl
	pop bc
	ret

.JungleMud:
	db 12, JUNGLE_BOULDER
	db 100, JUNGLE_MUD_BUSHES
	db 118, JUNGLE_STONES
	db 255, SKY_SAND
.JungleThicket:
	db 110, JUNGLE_BIG_BUSH
	db 165, JUNGLE_SMALL_PALM
	db 205, JUNGLE_BUSHES
	db 230, JUNGLE_TALL_GRASS
	db 255, SKY_GROUND
.JungleField:
	db 160, JUNGLE_TALL_GRASS
	db 175, JUNGLE_FLOWERS
	db 183, JUNGLE_SPROUTS
	db 190, JUNGLE_TRAP + 1
	db 255, SKY_GROUND
.JunglePath:
	db 14, JUNGLE_FLOWERS
	db 28, JUNGLE_FLOWERS + 1
	db 70, JUNGLE_TALL_GRASS
	db 255, SKY_GROUND
.JungleForest:
	db 60, JUNGLE_BIG_BUSH
	db 88, JUNGLE_BUSHES
	db 100, JUNGLE_TRAP
	db 135, JUNGLE_SMALL_PALM
	db 156, JUNGLE_SPROUTS
	db 165, JUNGLE_TRAP + 1
	db 225, JUNGLE_TALL_GRASS
	db 255, SKY_GROUND
.MagnetGround:
	db 14, MAGNET_BOULDER
	db 22, MAGNET_PILLAR
	db 34, MAGNET_FEW_CRYSTALS
	db 46, MAGNET_CRACKS
	db 66, MAGNET_DRY_CRACKS
	db 255, SKY_SAND
.MagnetPlateau:
	db 14, MAGNET_BOULDER
	db 30, MAGNET_PILLAR
	db 42, MAGNET_BOULDER_AND_STUMP
	db 72, MAGNET_FEW_CRYSTALS
	db 86, MAGNET_CRACKS
	db 104, MAGNET_DRY_CRACKS
	db 112, MAGNET_CRYSTAL_FIELD
	db 255, SKY_GROUND
.MagnetCrystals:
	db 120, MAGNET_CRYSTALS
	db 180, MAGNET_CRYSTAL_FIELD
	db 215, MAGNET_FEW_CRYSTALS
	db 255, SKY_GROUND
.IceRim:
	db 60, ICE_RIM_SPECKS
	db 255, SKY_SAND
.IceSnow:
	db 14, ICE_CRYSTALS
	db 26, ICE_PILLAR
	db 60, ICE_SPECKS
	db 255, SKY_GROUND
.IceFrost:
	db 20, ICE_CRYSTALS
	db 36, ICE_PILLAR
	db 110, ICE_SPECKS
	db 190, ICE_FROST
	db 255, SKY_GROUND
.IceLake:
	db 13, ICE_LAKE_CRYSTAL
	db 26, ICE_LAKE_CRYSTAL + 1
	db 38, ICE_LAKE_PILLAR
	db 50, ICE_THIN
	db 255, SKY_WATER + %1111
.ThinIce:
	db 14, ICE_LAKE_CRYSTAL
	db 24, ICE_HOLE
	db 34, ICE_HOLE + 1
	db 44, ICE_HOLE + 2
	db 54, ICE_HOLE + 3
	db 210, ICE_THIN
	db 255, SKY_WATER + %1111

.StormForest:
	db 80, STORM_TREE
	db 100, STORM_STUMP
	db 108, STORM_SCORCHED
	db 116, STORM_SCORCHED + 1
	db 124, STORM_SCORCHED + 2
	db 132, STORM_SCORCHED + 3
	db 142, MAGNET_DRY_CRACKS
	db 255, SKY_GROUND
.FireRim:
	db 30, FIRE_CRACKS
	db 60, FIRE_CRACKS + 1
	db 90, FIRE_CRACKS + 2
	db 255, SKY_SAND
.FirePlateau:
	db 14, FIRE_FLAMES
	db 28, FIRE_FLAMES + 1
	db 40, MAGNET_BOULDER
	db 48, MAGNET_PILLAR
	db 54, MAGNET_BOULDER_AND_STUMP
	db 62, MAGNET_FEW_CRYSTALS
	db 68, MAGNET_CRYSTAL_FIELD
	db 82, MAGNET_DRY_CRACKS
	db 255, SKY_GROUND
.StormPlateau:
	db 12, MAGNET_BOULDER
	db 28, MAGNET_PILLAR
	db 36, MAGNET_BOULDER_AND_STUMP
	db 62, STORM_TREE
	db 76, MAGNET_FEW_CRYSTALS
	db 92, MAGNET_CRACKS
	db 110, MAGNET_DRY_CRACKS
	db 122, MAGNET_CRYSTAL_FIELD
	db 134, MAGNET_CRYSTALS
	db 255, SKY_GROUND

.ClearSky:
; Remove the land around the pavilion.
	call .IsPavilionNear
	ret nz
	ld hl, SKY_FIRST_ROW + SKY_CORNERS - SKY_MARGIN
	ld c, -SKY_MARGIN
.clear_row
	ld a, [wWildGenY]
	add c
	add LOW(SKY_OFFSET_Y - SKY_EMPTY_Y)
	sub e
	cp SKY_EMPTY_SIZE
	jr nc, .next_clear_row
	push hl
	ld b, -SKY_MARGIN
.clear_column
	ld a, [wWildGenX]
	add b
	add LOW(SKY_OFFSET_X - SKY_EMPTY_X)
	sub d
	cp SKY_EMPTY_SIZE
	jr nc, .next_clear_column
	push hl
	ld [hl], 0
	ld a, l
	add SKY_LAKE_NOISE - SKY_CORNERS
	ld l, a
	ld [hl], 0
; the margin has no theme
	ld a, b
	cp WILDS_BUFFER_SIZE + 1
	jr nc, .cleared
	ld a, c
	cp WILDS_BUFFER_SIZE + 1
	jr nc, .cleared
	ld a, l
	add SKY_THEME - SKY_LAKE_NOISE
	ld l, a
	ld [hl], SKY_CLOUDY + 6
.cleared
	pop hl
.next_clear_column
	inc l
	inc b
	ld a, b
	cp WILDS_BUFFER_SIZE + 1 + SKY_MARGIN
	jr nz, .clear_column
	pop hl
.next_clear_row
	sky_next_row
	inc c
	ld a, c
	cp WILDS_BUFFER_SIZE + 1 + SKY_MARGIN
	jr nz, .clear_row
	ret

.IsPavilionNear:
; Return z if the pavilion is near this area, and its offset in d, e.
	ld a, [wWildGenX]
	ld b, a
	ld a, [wWildGenY]
	ld c, a
	ld a, [wWildGenPage]
	ld e, a
	jp WildIsPavilionHere

.PlaceFog:
; Hide the place of the pavilion in thick clouds.
	ld hl, wWildNextBlocks
	ld e, 0
.fog_row
	ld d, 0
.fog_column
	ld a, [wWildGenX]
	add d
	add LOW(SKY_OFFSET_X - SKY_PAVILION_X)
	ld b, a
	ld a, [wWildGenY]
	add e
	add LOW(SKY_OFFSET_Y - SKY_PAVILION_Y)
	ld c, a
	inc a
	cp SKY_FOG_HEIGHT + 1
	jr nc, .skip_fog_row
	call WildGetFogMask
	and a
	jr z, .no_fog
	add SKY_FOG
	ld [hl], a
.no_fog
	inc hl
	inc d
	ld a, d
	cp WILDS_BUFFER_SIZE
	jr nz, .fog_column
.next_fog_row
	inc e
	ld a, e
	cp WILDS_BUFFER_SIZE
	jr nz, .fog_row
	ret
.skip_fog_row
	ld bc, WILDS_BUFFER_SIZE
	add hl, bc
	jr .next_fog_row

.PlacePavilion:
; wWildGenX and wWildGenY aren't needed afterwards.
	call .IsPavilionNear
	ret nz
	ld hl, wWildGenX
	ld a, [hl]
	sub d
	ld [hl], a
	ld hl, wWildGenY
	ld a, [hl]
	sub e
	ld [hl], a
	ld a, BANK(wWildShrineFlags)
	ldh [rWBK], a
	ld a, [wWildShrineFlags]
	ld b, a
	ld a, BANK(wWildGenRows)
	ldh [rWBK], a
	bit WILD_SKY_OPEN_F, b
	jr z, .PlaceFog
	ld de, wWildNextBlocks
	ld c, 0
.pavilion_row
	ld a, [wWildGenY]
	add c
	add LOW(SKY_OFFSET_Y - SKY_PAVILION_Y)
	ld hl, SkyPavilionBlocks
	cp SKY_PAVILION_HEIGHT
	jr c, .got_pavilion_row
	ld a, e
	add WILDS_BUFFER_SIZE
	ld e, a
	jr nc, .next_pavilion_row
	inc d
	jr .next_pavilion_row
.got_pavilion_row
	push bc
	ld bc, SKY_PAVILION_WIDTH
	call AddNTimes
	pop bc
	ld b, 0
.pavilion_column
	ld a, [wWildGenX]
	add b
	add LOW(SKY_OFFSET_X - SKY_PAVILION_X)
	cp SKY_PAVILION_WIDTH
	jr nc, .next_pavilion_column
	push hl
	add l
	ld l, a
	jr nc, .pavilion_no_carry
	inc h
.pavilion_no_carry
	ld a, BANK(SkyPavilionBlocks)
	call GetFarByte
	pop hl
	and a
	jr z, .next_pavilion_column
	ld [de], a
.next_pavilion_column
	inc de
	inc b
	ld a, b
	cp WILDS_BUFFER_SIZE
	jr nz, .pavilion_column
.next_pavilion_row
	inc c
	ld a, c
	cp WILDS_BUFFER_SIZE
	jr nz, .pavilion_row
	ret

.PlaceFlower:
; Replace a block of plain ground or tall grass in the middle of the area, which is only visible from here.
	ld a, [wWildGenRows + SKY_KIND]
	cp SKY_KIND_JUNGLE
	ret nz
	ld a, BANK(wWildFlowers)
	ldh [rWBK], a
	call WildGetGiantFlower
	ld c, a
	ld a, BANK(wWildGenRows)
	ldh [rWBK], a
	ret nc
	ld a, c ; start from a random place
	ld b, SKY_GROUND
	call .find_ground
	jr z, .place_flower
	ld b, JUNGLE_TALL_GRASS
	ld a, c
	call .find_ground
	ret nz
.place_flower
	ld [hl], JUNGLE_GIANT_FLOWER
	ret

.find_ground
; Point hl to a block b, from the one that a stands for on. Return z if there is one. Preserves bc.
	push bc
	and %1111111
	ld d, a
	ld e, SKY_FLOWER_SIZE * SKY_FLOWER_SIZE
.next_place
	inc d
	ld a, d
	cp SKY_FLOWER_SIZE * SKY_FLOWER_SIZE
	jr c, .got_flower_place
	ld d, 0
	xor a
.got_flower_place
	ld hl, wWildNextBlocks + SKY_FLOWER_START * (WILDS_BUFFER_SIZE + 1)
	ld bc, WILDS_BUFFER_SIZE
.flower_row
	sub SKY_FLOWER_SIZE
	jr c, .got_flower_row
	add hl, bc
	jr .flower_row
.got_flower_row
	add SKY_FLOWER_SIZE
	ld c, a
	add hl, bc
	pop bc
	ld a, [hl]
	cp b
	ret z
	push bc
	dec e
	jr nz, .next_place
	pop bc
	inc e ; nz
	ret

.PlaceSummit:
; Put crystals or boulders on some plain ground from the second terrace up.
	ld a, [wWildGenRows + SKY_KIND]
	assert SKY_KIND_NORMAL == 0
	and a
	ret z
	ld hl, wWildGenRows + SKY_LAKE_NOISE
	ld de, wWildNextBlocks
	ld c, 0 ; row
.summit_row
	push hl
	ld b, 0 ; column
.summit_column
	ld a, [hli]
	cp SKY_HIGH_TERRACE
	jr c, .next_summit
	ld a, [de]
	cp SKY_GROUND
	jr nz, .next_summit
	push hl
	push bc
	ld a, c
	add 96 ; another hash than those for the other blocks
	ld c, a
	call .Hash
	pop bc
	pop hl
	cp SKY_ICE_SUMMIT_HASH
	jr nc, .next_summit
	cp SKY_SUMMIT_HASH
	jr c, .has_summit
	ld a, [wWildGenRows + SKY_KIND]
	cp SKY_KIND_ICE
	jr nz, .next_summit
.has_summit
	ld a, SKY_SUMMIT
	ld [de], a
.next_summit
	inc de
	inc b
	ld a, b
	cp WILDS_BUFFER_SIZE
	jr nz, .summit_column
	pop hl
	sky_next_row
	inc c
	ld a, c
	cp WILDS_BUFFER_SIZE
	jr nz, .summit_row
	ret

.FindLakeCorners:
; The lakes of the jungle and magnetic islands are large, so .RoundLakes cuts their corners. Find all of
; them first: put masks for the flags where the noise for the lakes was. This only looks at the corners
; next to each one. The waterfalls aren't there yet, because those of the next area aren't known.
	ld a, [wWildGenRows + SKY_KIND]
	assert SKY_KIND_NORMAL == 0
	and a
	ret z
	ld hl, wWildGenRows + SKY_CORNERS
	ld c, 0 ; row
.find_corner_row
	push hl
	ld b, 0 ; column
.find_corner
	ld d, $ff
	bit SKY_WATER_F, [hl]
	jr z, .got_corner_mask
	dec l
	ld a, [hli]
	inc l
	and [hl]
	dec l
	bit SKY_WATER_F, a
	jr nz, .got_corner_mask
	call .IsLakeCorner
	ld d, $ff
	jr nc, .got_corner_mask
	ld d, ~(1 << SKY_WATER_F)
.got_corner_mask
	ld a, l
	add SKY_LAKE_NOISE - SKY_CORNERS
	ld l, a
	ld [hl], d
	sub SKY_LAKE_NOISE - SKY_CORNERS - 1
	ld l, a
	inc b
	ld a, b
	cp WILDS_BUFFER_SIZE + 1
	jr nz, .find_corner
	pop hl
	sky_next_row
	inc c
	ld a, c
	cp WILDS_BUFFER_SIZE + 1
	jr nz, .find_corner_row
	ret

.RoundLakes:
	ld a, [wWildGenRows + SKY_KIND]
	assert SKY_KIND_NORMAL == 0
	and a
	ret z
	ld hl, wWildGenRows + SKY_CORNERS
	ld c, WILDS_BUFFER_SIZE + 1
.cut_corner_row
	push hl
	ld d, h
	ld a, l
	add SKY_LAKE_NOISE - SKY_CORNERS
	ld e, a
	ld b, WILDS_BUFFER_SIZE + 1
.cut_corner
	ld a, [de]
	inc a
	jr z, .next_cut_corner
; not where the lake flows into a waterfall
	push hl
	dec l
	dec l
	ld a, [hl]
rept 3
	inc l
	or [hl]
endr
	pop hl
	and $f0
	jr nz, .next_cut_corner
	res SKY_WATER_F, [hl]
.next_cut_corner
	inc e
	inc l
	dec b
	jr nz, .cut_corner
	pop hl
	sky_next_row
	dec c
	jr nz, .cut_corner_row
	ret

.IsLakeCorner:
; Return carry if the water at column b, row c ends here both horizontally and vertically, and goes on in
; the opposite directions.
	lb de, 1, 0
	call .IsLakeEnd
	jr c, .check_rows
	lb de, -1, 0
	call .IsLakeEnd
	ret nc
.check_rows
	lb de, 0, 1
	call .IsLakeEnd
	ret c
	lb de, 0, -1
.IsLakeEnd:
; Return carry if there's water in direction d, e, and none on the other side.
	push bc
	ld a, b
	sub d
	ld b, a
	ld a, c
	sub e
	ld c, a
	call .IsWater
	pop bc
	jr nz, .no_lake_end
	push bc
	ld a, b
	add d
	ld b, a
	ld a, c
	add e
	ld c, a
	call .IsWater
	pop bc
	jr z, .no_lake_end
	scf
	ret
.no_lake_end
	and a
	ret

.IsWater:
; Return nz if there's water at column b, row c. Preserves hl.
	ld a, c
	push hl
	call .GetCorner
	bit SKY_WATER_F, [hl]
	pop hl
	ret

.PlaceFalls:
; Lakes flow off the island in the south, where the coast isn't far. This changes the corners so
; that both the shore and the coast are straight there, and adds the blocks.
	ld c, WILDS_BUFFER_SIZE - 2 ; row
.falls_row
	ld b, WILDS_BUFFER_SIZE - 3 ; column
.falls_column
	call .FindFall
	jr nc, .next_fall
; Only one for each piece of shore: this goes from right to left.
	push de
	dec b
	call .FindFall
	inc b
	pop de
	call nc, .DrawFall
.next_fall
	dec b
	jr nz, .falls_column
	dec c
	bit 7, c
	jr z, .falls_row
	ret

.FindFall:
; Can the lake flow down from corners b to b + 2 of row c? Return carry if so, and the first row
; that isn't all land in d.
	ld a, c
	call .GetThree
	bit SKY_WATER_F, a
	jp z, .no_fall
	ld a, c
	inc a
	call .GetThree
	bit SKY_WATER_F, a
	jp nz, .no_fall
; All of it has to be in the same part of the buffer: visible from this area only, or from both
; this one and the next one.
	ld a, b
	dec a
	bit 7, a
	jp nz, .no_fall
	call .GetLimit
	sub b
	jp c, .no_fall
	cp 2
	jp c, .no_fall
	ld d, c
	inc d
.find_coast
	inc d
	ld a, c
	call .GetLimit
	sub 2
	cp d
	jp c, .no_fall
	ld a, d
	call .GetThree
	bit SKY_WATER_F, e
	jp nz, .no_fall
	bit SKY_LAND_F, a
	jr nz, .find_coast

; Not if this would remove too much land, or if there's another lake.
	ld a, d
	call .GetCorner
	ld e, 0
rept 3
	rept 3
		ld a, [hli]
		and 1 << SKY_LAND_F
		add e
		ld e, a
	endr
	ld a, l
	add SKY_STRIDE - 3
	ld l, a
	ld a, h
	adc 0
	ld h, a
endr
	ld a, e
	cp 6
	jp nc, .no_fall
	ld a, d
	dec a
	call .GetCorner
	dec l
	ld e, 0
rept 5
	rept 5
		ld a, [hli]
		or e
		ld e, a
	endr
	ld a, l
	add SKY_STRIDE - 5
	ld l, a
	ld a, h
	adc 0
	ld h, a
endr
	bit SKY_WATER_F, e
	jp nz, .no_fall
; Not next to another one either.
	ld a, c
.find_other_fall
	push af
	call .GetCorner
	dec l
	ld a, e
rept 5
	or [hl]
	inc l
endr
	ld e, a
	pop af
	inc a
	cp d
	jr nz, .find_other_fall
	ld a, e
	and $f0
	jp nz, .no_fall

; One in the middle can reach the first or last corners that the next areas have as well. There it must
; not change anything, because those areas don't know about it.
	ld a, b
	cp MAP_CONNECTION_PADDING_WIDTH * 2 + 1
	jr z, .check_side
	cp WILDS_AREA_SIZE - 3
	jr nz, .check_first_row
	add 4
.check_side
	dec a
	push bc
	ld b, a
	ld a, d
	sub c
	add 4
	ld e, a ; rows
	ld a, c
	ld c, SKY_STRIDE
	call .IsLineUsed
	pop bc
	jp nz, .no_fall
.check_first_row
	ld a, c
	cp MAP_CONNECTION_PADDING_WIDTH * 2
	jr nz, .check_last_row
	call .IsRowUsed
	jp nz, .no_fall
.check_last_row
	ld a, d
	cp WILDS_AREA_SIZE - 3
	jr nz, .can_fall
	ld a, WILDS_AREA_SIZE
	call .IsRowUsed
	jp nz, .no_fall
.can_fall
	ld a, [wWildGenRows + SKY_KIND]
	assert SKY_KIND_NORMAL == 0
	and a
	scf
	ret z
; Not next to a terrace. SKY_LAND has the first one.
	push bc
	push de
	ld a, d
	sub c
	add 4
	ld e, a ; rows
	ld a, c
	call .GetCorner
	ld a, b
	add SKY_MARGIN - 1
	ld b, a
	and %111
	inc a
	ld c, a ; the bit where the 5 corners start, from 1
	srl b
	srl b
	srl b
	ld a, l
	and SKY_STRIDE
	or SKY_LAND
	add b
	ld l, a
.terrace_near_fall
	push hl
	ld a, [hli]
	ld l, [hl]
	ld h, a
	ld b, c
	jr .shift_terraces
.shift_terraces_loop
	add hl, hl
.shift_terraces
	dec b
	jr nz, .shift_terraces_loop
	ld a, h
	pop hl
	and %11111000
	jr nz, .has_terrace
	sky_next_row
	dec e
	jr nz, .terrace_near_fall
	pop de
	pop bc
	scf
	ret
.has_terrace
	pop de
	pop bc
	and a
	ret
.no_fall
	and a
	ret

.IsRowUsed:
; Likewise for 5 corners of row a from column b - 1 on.
	push bc
	dec b
	ld e, 5
	ld c, 1
	call .IsLineUsed
	pop bc
	ret

.IsLineUsed:
; Return nz if any of e corners has grass or is where .RoundLakes cuts a lake, from column b, row a on. c
; is the distance between them. Preserves d.
	call .GetCorner
	ld b, 0
.line_loop
	ld a, [hl]
	and 1 << SKY_GRASS_F
	or b
	ld b, a
	ld a, [wWildGenRows + SKY_KIND]
	assert SKY_KIND_NORMAL == 0
	and a
	jr z, .next_in_line ; no masks
	push hl
	ld a, l
	add SKY_LAKE_NOISE - SKY_CORNERS
	ld l, a
	ld a, [hl]
	pop hl
	cpl
	or b
	ld b, a
.next_in_line
	ld a, l
	add c
	ld l, a
	jr nc, .line_no_carry
	inc h
.line_no_carry
	dec e
	jr nz, .line_loop
	ld a, b
	and a
	ret

.GetLimit:
; Return the last row or column of the part of the buffer that a is in.
	cp MAP_CONNECTION_PADDING_WIDTH * 2
	jr nc, .not_first_part
	ld a, MAP_CONNECTION_PADDING_WIDTH * 2 - 1
	ret
.not_first_part
	cp WILDS_AREA_SIZE
	ld a, WILDS_AREA_SIZE - 1
	ret c
	ld a, WILDS_BUFFER_SIZE - 1
	ret

.GetCorner:
; hl = the corner at column b, row a; both can be in the margin
	ld h, a
	xor a
	sra h
	rra
	add b
	add SKY_CORNERS
	ld l, a
	ld a, h
	add HIGH(wWildGenRows)
	ld h, a
	ret

.GetThree:
; Return the flags that all corners b to b + 2 of row a have in a, and those that any has in e.
	call .GetCorner
	ld a, [hli]
	or [hl]
	inc l
	or [hl]
	ld e, a
	ld a, [hld]
	and [hl]
	dec l
	and [hl]
	ret

.DrawFall:
	push bc
	ld a, c
	inc a
	call .GetCorner
rept 3
	res SKY_WATER_F, [hl]
	inc l
endr
; the coast
	ld a, d
	call .GetCorner
	ld e, 3
.clear_land
rept 3
	res SKY_LAND_F, [hl]
	inc l
endr
	dec l
	dec l
	dec l
	sky_next_row
	dec e
	jr nz, .clear_land
	ld a, d
	dec a
	call .GetCorner
	dec l
	ld e, 5
.clear_grass
rept 5
	res SKY_GRASS_F, [hl]
	inc l
endr
	ld a, l
	sub 5
	ld l, a
	sky_next_row
	dec e
	jr nz, .clear_grass

; the way from the lake to the coast
	ld a, d
	sub c
	ld e, a ; rows
	ld a, c
	call .GetCorner
	ld c, 1 << 4 ; mouth
.draw_channel
	call .DrawPair
	ld c, 3 << 4 ; channel
	dec e
	ld a, e
	dec a
	jr nz, .draw_channel
	ld c, 5 << 4 ; edge
	call .DrawPair
	ld c, 7 << 4 ; fall
	call .DrawPair
	ld c, 9 << 4 ; mist
	call .DrawPair
	pop bc
	ret

.DrawPair:
	ld a, [hl]
	and ~(1 << SKY_GRASS_F) & $f
	or c
	ld [hli], a
	ld a, [hl]
	and ~(1 << SKY_GRASS_F) & $f
	or c
	add 1 << 4
	ld [hli], a
	res SKY_GRASS_F, [hl]
	dec l
	dec l
	sky_next_row
	ret

.HashPlace:
; Return a hash of column b, row a.
	push bc
	jr .got_place

.Hash2x2:
; Return a hash of the 2x2 blocks around column b, row c.
	push bc
	ld a, [wWildGenX]
	add b
	srl a
	ld b, a
	ld a, [wWildGenY]
	add c
	srl a
	xor $a7
	jr .got_place

.Hash:
	push bc
	ld a, [wWildGenX]
	add b
	ld b, a
	ld a, [wWildGenY]
	add c
.got_place
	ld h, HIGH(WildSkyPermutation)
	ld l, a
	ld a, [wWildGenSeed + 1]
	xor l
	ld l, a
	ld a, [wWildGenSeed + 2]
	xor [hl]
	ld l, a
	ld a, [hl]
	xor b
	ld l, a
	ld a, [hl]
	pop bc
	ret

WildGetSkyKind::
; Return the SKY_KIND_* of the islands in the current area in c.
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildSeed)
	ldh [rWBK], a
	call WildGetSkyRegion
	call WildGetSkyRegionKind
	ld c, a
	pop af
	ldh [rWBK], a
	ret

MACRO sky_walk
; Go from the corner next to the player over b blocks from hl on, each \1 bytes after the last one. The corners
; before and after a block are bits \2 and \3 of its mask. d = how far down it goes, e = the most so far.
	ld d, SKY_WALK_BIAS
.walk\@
	ld a, [hl]
	sub SKY_CLIFFS - 1
	cp %1111
	jr nc, .next\@
	bit \2, a
	jr z, .not_down\@
	inc d
.not_down\@
	bit \3, a
	jr z, .not_up\@
	dec d
.not_up\@
	ld a, d
	cp e
	jr c, .next\@
	ld e, a
.next\@
	ld a, l
	add LOW(\1)
	ld l, a
	ld a, h
	adc HIGH(\1)
	ld h, a
	dec b
	jr nz, .walk\@
ENDM

DEF SKY_WALK_BIAS EQU 64

WildGetSkyAltitude::
; Return the terrace that the player is on in c: 0 for the lowest ground, and everywhere on the normal islands.
; The blocks don't say which one it is, so go down from there in all four directions.
	call WildGetSkyKind
	ld a, c
	assert SKY_KIND_NORMAL == 0
	and a
	ret z
	ld c, 0
	ld a, [wPlayerState]
	cp PLAYER_DIVE
	ret z
	ld a, [wXCoord]
	inc a
	srl a
	add MAP_CONNECTION_PADDING_WIDTH
	ld d, a
	ld a, [wYCoord]
	inc a
	srl a
	add MAP_CONNECTION_PADDING_WIDTH
	ld e, a
	ld hl, wOverworldMapBlocks
	ld bc, WILDS_BUFFER_SIZE
	call AddNTimes
	ld c, d
	add hl, bc
	ld c, e
	ld b, d
	ld e, SKY_WALK_BIAS
; c = row, b = column
	push hl
	push bc
	push hl
	push bc
	push hl
	push bc
	push hl
	ld a, WILDS_BUFFER_SIZE
	sub b
	ld b, a
	sky_walk 1, 0, 1
	pop hl
	pop bc
	dec hl
	sky_walk -1, 1, 0
	pop hl
	pop bc
	ld a, WILDS_BUFFER_SIZE
	sub c
	ld b, a
	sky_walk WILDS_BUFFER_SIZE, 0, 2
	pop hl
	pop bc
	ld a, l
	sub WILDS_BUFFER_SIZE
	ld l, a
	jr nc, .no_borrow
	dec h
.no_borrow
	ld b, c
	sky_walk -WILDS_BUFFER_SIZE, 2, 0
	pop hl
	ld a, e
	sub SKY_WALK_BIAS
	ld c, a
	ret

WildGetGiantFlower:
; One of each 2x2 areas can have a giant flower, if it's in a jungle. It's gone for the rest of the
; week once the player has touched it. Return carry if there's one in the current area, and a hash of
; it in a, and point hl to its byte of wWildFlowers, with its bit in b.
	assert BANK(wWildFlowers) == BANK(wWildSeed) && BANK(wCurDay) == BANK(wWildSeed)
; is this another week?
	ld a, [wCurDay]
	ld c, 0
.week
	inc c
	sub 7
	jr nc, .week
	ld hl, wWildFlowerWeek
	ld a, c
	cp [hl]
	jr z, .same_week
	ld [hli], a
	assert wWildFlowers == wWildFlowerWeek + 1
	xor a
	ld c, 32
.clear
	ld [hli], a
	dec c
	jr nz, .clear
.same_week

	assert WILDS_PAGE_X_F == 0 && WILDS_PAGE_Y_F == 1
	ld a, [wWildPage]
	ld b, a
	ld a, [wWildOriginX]
	rr b
	rra
	swap a
	and $f
	ld c, a
	ld a, [wWildOriginY]
	rr b
	rra
	and $f0
	or c
	ld c, a ; the 2x2 areas
	ld h, HIGH(WildSkyPermutation)
	ld a, [wWildSeed + 3]
	xor c
	ld l, a
	ld a, [wWildSeed]
	xor [hl]
	ld l, a
	ld e, [hl]
; is it in this one?
	ld a, [wWildOriginX]
	swap a
	and 1
	ld d, a
	ld a, [wWildOriginY]
	swap a
	and 1
	add a
	or d
	xor e
	and %11
	ret nz ; no carry
	ld a, c
	and %111
	ld b, 1
	jr z, .got_bit
.shift
	sla b
	dec a
	jr nz, .shift
.got_bit
	ld a, c
	rrca
	rrca
	rrca
	and 32 - 1
	add LOW(wWildFlowers)
	ld l, a
	adc HIGH(wWildFlowers)
	sub l
	ld h, a
	ld a, [hl]
	and b
	ret nz
	ld a, e
	rrca
	rrca
	scf
	ret

WildTryGiantFlower::
; Called when the player presses A. Return carry if there's a giant flower in front of them.
	ld a, [wMapTileset]
	cp TILESET_WILDS_SKY_JUNGLE
	jr nz, .no
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr z, .no
	call GetFacingTileCoord
	cp COLL_WALL
	jr nz, .no
	call GetBlockLocation
	ld a, [hl]
	cp JUNGLE_GIANT_FLOWER
	jr nz, .no
	ld a, BANK(.Script)
	ld hl, .Script
	call CallScript
	scf
	ret
.no
	and a
	ret

.Script:
	opentext
	writetext .Text
	yesorno
	closetext
	iffalse .End
	callasm .Touch
	playsound SFX_SWEET_SCENT
	pause 30
	cry VILEPLUME
	showemote EMOTE_SHOCK, PLAYER, 20
	loadwildmon VILEPLUME, SKY_VILEPLUME_LEVEL
	startbattle
	reloadmapafterbattle
.End:
	end

.Touch:
	call WildGetGiantFlower
	ret nc
	ld a, [hl]
	or b
	ld [hl], a
	ret

.Text:
	text "It's a giant"
	line "flower!"

	para "It has a strange"
	line "smell. Touch it?"
	done

WildGetSkyRegion:
; Return the 64x64 blocks that the current area is in in d, e.
	assert BANK(wWildPage) == BANK(wWildSeed) && BANK(wWildOriginX) == BANK(wWildSeed)
	assert WILDS_PAGE_X_F == 0 && WILDS_PAGE_Y_F == 1
	ld a, [wWildPage]
	ld b, a
	ld a, [wWildOriginX]
	call .Get
	ld d, a
	ld a, [wWildOriginY]
	call .Get
	ld e, a
	ret

.Get:
	rr b
	rra
	rlca
	rlca
	rlca
	and %111
	ret

WildGetSkyMapKind::
; For the map: return the SKY_KIND_* of region d, e in b. Return in c if there are other kinds in the
; regions b columns or c rows away: bit 0 if so for the column, 1 for the row, 2 for any of them.
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildSeed)
	ldh [rWBK], a
	push de
	push bc
	call WildGetSkyRegionKind
	ld h, a
	ld l, 0
	ld a, d
	add b
	ld d, a
	call WildGetSkyRegionKind
	cp h
	jr z, .same_column
	set 0, l
	set 2, l
.same_column
	ld a, e
	add c
	ld e, a
	call WildGetSkyRegionKind
	cp h
	jr z, .same_corner
	set 2, l
.same_corner
	ld a, d
	sub b
	ld d, a
	call WildGetSkyRegionKind
	cp h
	jr z, .same_row
	set 1, l
	set 2, l
.same_row
	pop bc
	pop de
	ld b, h
	ld c, l
	pop af
	ldh [rWBK], a
	ret

WildGetSkyKindOfRegion::
; Return the SKY_KIND_* of region d, e in c.
	call WildGetSkyRegionKind
	ld c, a
	ret

WildGetSkyRegionKind:
; Return the SKY_KIND_* of region d, e in a. Preserves all other registers.
	push hl
	push bc
; The pavilion's tileset fits only the normal islands.
	ld a, [wWildSeed + 1]
	xor SKY_SEED
	and $f0
	add SKY_PAVILION_AREA_X
	ld b, d
	call .IsNextToPavilion
	jr nz, .not_normal
	ld a, [wWildSeed + 3]
	xor SKY_SEED
	and $f0
	add SKY_PAVILION_AREA_Y
	ld b, e
	call .IsNextToPavilion
	ld a, SKY_KIND_NORMAL
	jr z, .done
.not_normal
	ld a, e
	and %111
	add a
	add a
	add a
	ld b, a
	ld a, d
	and %111
	or b
	ld hl, wWildSeed
	xor [hl]
	ld b, a
	ld a, [wWildSeed + 2]
	ld c, a
	ld h, HIGH(WildSkyPermutation)
	ld l, b
	ld a, [hl]
	xor c
	ld l, a
	ld a, [wWildSeed + 1]
	xor [hl]
	ld l, a
	ld a, [hl]
; some of the regions that had jungle and magnetic islands before
	ld b, SKY_KIND_FIRE
	sub 76 - 13
	cp 13 * 2
	jr c, .got_kind
	add 76 - 13
	cp 76
	ld b, SKY_KIND_JUNGLE
	jr c, .got_kind
	cp 76 * 2
	ld b, SKY_KIND_MAGNET
	jr c, .got_kind
	cp 76 * 2 + 52
	ld b, SKY_KIND_ICE
	jr c, .got_kind
	cp 76 * 2 + 52 + 26
	ld b, SKY_KIND_STORM
	jr c, .got_kind
	ld b, SKY_KIND_NORMAL
.got_kind
	ld a, b
.done
	pop bc
	pop hl
	ret

.IsNextToPavilion:
; Return z if region b has one of the pavilion's areas, of which the first one is at a, or is next to one.
	ld c, a
	swap a
	and $f
	bit 7, c ; the page
	jr z, .got_area
	add 16
.got_area
	ld c, a
	dec a
	call .IsArea
	ret z
	ld a, c
	add 2
.IsArea:
	and 32 - 1 ; areas in a row of the world
	srl a
	srl a
	xor b
	and %111
	ret


WildIsPavilionHere::
; Return z if the pavilion is less than 128 blocks away from block b, c on page e, and its offset in
; d, e. Otherwise, it only looks like that from the coordinates' lower bytes. This is called from any
; WRAM bank. Preserves bc.
	ld a, e
	push af
	ld a, [wWildGenSeed + 1]
	and $f0
	ld d, a
	ld a, [wWildGenSeed + 3]
	and $f0
	ld e, a
	pop af
	; fallthrough

WildComparePavilionPage:
; Likewise for page a, if the offset is d, e. Preserves all other registers.
	push hl
	ld h, a
	ld a, SKY_PAVILION_AREA_X
	add d
	ld l, a
	ld a, b
	assert WILDS_PAGE_X_F == 0 && WILDS_PAGE_Y_F == 1
	call .IsFar
	jr nz, .done
	srl h
	ld a, SKY_PAVILION_AREA_Y
	add e
	ld l, a
	ld a, c
	call .IsFar
.done
	pop hl
	ret

.IsFar:
; The pavilion is less than 128 blocks away from the camp, so its page is the highest bit of its first
; area l.
	sub l
	rla
	adc 0
	bit 7, l
	jr z, .got_page
	inc a
.got_page
	xor h
	and 1
	ret

; The thick clouds around the pavilion: first and last column of each row of corners
WildFogRows:
	table_width 2
	db  9, 12
	db  7, 14
	db  5, 14
	db  5, 16
	db  3, 16
	db  3, 18
	db  2, 18
	db  2, 19
	db  1, 19
	db  1, 20
	db  0, 20
	db  0, 19
	db  1, 19
	db  1, 20
	db  0, 20
	db  0, 20
	db  1, 20
	db  1, 19
	db  2, 19
	db  2, 17
	db  3, 17
	db  3, 16
	db  5, 16
	db  5, 14
	db  7, 14
	db  9, 11
	assert_table_length SKY_FOG_HEIGHT

WildGetFogMask:
; Return the mask of the corners of block b, c in the thick clouds. It counts from the first corner
; of the pavilion, and z if none is. Preserves de and hl.
	push de
	ld d, 0
	inc c
	call .Row
	dec c
	call .Row
	ld a, d
	and a
	pop de
	ret

.Row:
	sla d
	sla d
	ld a, c
	cp SKY_FOG_HEIGHT
	ret nc
	push hl
	add a
	add LOW(WildFogRows)
	ld l, a
	adc HIGH(WildFogRows)
	sub l
	ld h, a
	ld a, b
	cp SKY_PAVILION_WIDTH + 1
	jr nc, .not_left
	cp [hl]
	jr c, .not_left
	inc hl
	cp [hl]
	dec hl
	jr z, .left
	jr nc, .not_left
.left
	inc d
.not_left
	ld a, b
	inc a
	cp SKY_PAVILION_WIDTH + 1
	jr nc, .not_right
	cp [hl]
	jr c, .not_right
	inc hl
	cp [hl]
	jr z, .right
	jr nc, .not_right
.right
	inc d
	inc d
.not_right
	pop hl
	ret

WildIsBelowFog:
; Return nz if the thick clouds are above the player.
	ld a, [wWildShrineFlags]
	cpl
	and 1 << WILD_SKY_OPEN_F
	ret z
	call WildIsPavilionNear
	ld a, 0
	jr nz, .no_fog
	ld a, [wXCoord]
	srl a
	ld hl, wWildOriginX
	add [hl]
	sub d
	sub SKY_PAVILION_X
	ld b, a
	ld a, [wYCoord]
	srl a
	ld hl, wWildOriginY
	add [hl]
	sub e
	sub SKY_PAVILION_Y
	ld c, a
	jp WildGetFogMask
.no_fog
	and a
	ret

WildIsNearPavilion::
; Return carry if the player is in one of the areas of the pavilion above the clouds, and it isn't
; hidden.
	ld a, [wWildSky]
	and a
	ret z
	ld a, [wWildShrineFlags]
	and 1 << WILD_SKY_OPEN_F
	ret z
	; fallthrough

WildIsInPavilionAreas::
; Likewise, if the player is known to be above the clouds, but it may be hidden.
	call WildIsPavilionNear
	jr z, .near
	and a
	ret
.near
	ld a, [wWildOriginX]
	sub SKY_PAVILION_AREA_X
	sub d
	cp 2 * WILDS_AREA_SIZE
	ret nc
	ld a, [wWildOriginY]
	sub SKY_PAVILION_AREA_Y
	sub e
	cp 2 * WILDS_AREA_SIZE
	ret

WildCheckLagoon::
; Return carry if the player is on the water of a lagoon in the sky, or below it in the grotto.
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
	ld c, [hl]
	ld a, [wPlayerState]
	cp PLAYER_DIVE
	ld a, c
	jr z, .grotto
	cp SKY_LAGOON_ROCKS
	scf
	ret z
	sub SKY_WATER
	jr .got_mask
.grotto
	assert GROTTO_BRIGHT == GROTTO_LIGHT + 16
	cp GROTTO_BRIGHT
	ccf
	ret c
	sub GROTTO_LIGHT
.got_mask
	cp 16
	ret nc
	ld b, a
; the bit of the player's corner
	ld a, [wXCoord]
	and 1
	ld c, a
	ld a, [wYCoord]
	and 1
	add a
	or c
	inc a
.corner
	srl b
	dec a
	jr nz, .corner
	ret

WildIsMewArea::
; Return z if the player is in the area above the clouds where Mew is.
	call WildIsPavilionNear
	ret nz
	ld a, [wWildOriginX]
	sub d
	cp SKY_MEW_AREA_X
	ret nz
	ld a, [wWildOriginY]
	sub e
	cp SKY_MEW_AREA_Y
	ret

WildIsPavilionNear:
; Return z if the pavilion is less than 128 blocks away from the current area, and its offset in d, e.
	ld a, [wWildOriginX]
	ld b, a
	ld a, [wWildOriginY]
	ld c, a
	call WildGetPavilionOffset
	ld a, [wWildPage]
	jp WildComparePavilionPage

WildGetPavilionOffset:
; Return how far the pavilion is from SKY_PAVILION_X, SKY_PAVILION_Y in d, e.
	ld a, [wWildSeed + 1]
	xor SKY_SEED
	and $f0
	ld d, a
	ld a, [wWildSeed + 3]
	xor SKY_SEED
	and $f0
	ld e, a
	ret

WildGetPavilionOnMap::
; If the player has a map of it, return carry and the place of the pavilion's middle in e, d on page c.
	ld a, [wWildShrineFlags]
	and 1 << WILD_SKY_MAP_F
	ret z
	call WildGetPavilionOffset
	ld a, SKY_PAVILION_AREA_Y
	add e
	lb bc, 0, SKY_PAVILION_Y + SKY_PAVILION_HEIGHT / 2 - SKY_PAVILION_AREA_Y
	call .Add
	push af
	ld a, SKY_PAVILION_AREA_X
	add d
	ld c, SKY_PAVILION_X + SKY_PAVILION_WIDTH / 2 - SKY_PAVILION_AREA_X
	call .Add
	ld e, a
	pop af
	ld d, a
	ld c, b
	scf
	ret

.Add:
; Add c to coordinate a, whose highest bit is the page. That goes to bit 0 of b, whose others move up.
	bit 7, a
	jr z, .got_highest
	add c
	ccf
	rl b
	ret
.got_highest
	add c
	rl b
	ret

WildSkyInput::
; A while flying over the shadow of a cloud goes up, even where the player could land on water or
; on the ground: B is for that. A or B above the clouds goes back down, and so does surfing off
; the edge of an island. Return carry if so.
	call CheckWilds
	ret nc
	ld a, [wWildDungeonFloor]
	and a
	jp nz, .no
	farcall WildCheckFlood
	ret c
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jp nz, .not_flying
	ld a, [wWildSky]
	and a
	ldh a, [hJoyPressed]
	jr nz, .in_sky
	and PAD_A
	ret z
	farcall WildIsInCloudShadow
	ret nc ; it's for landing
	call WildIsBelowFog
	ld hl, WildSkyUpScript
	jr z, .script
	ld hl, WildFogAboveScript
	jr .script
.in_sky
	and PAD_A | PAD_B
	jp z, .check_fog
	ld a, [wPlayerTileCollision]
	cp COLL_WALL
	jp nz, .no
	ld hl, WildSkyDownScript
.script
	ld a, BANK(WildSkyUpScript)
	call CallScript
	scf
	ret
.no
	and a
	ret

.check_fog
	ld a, [wMapTileset]
	cp TILESET_WILDS_SKY_FOG
	jp nz, .no
	lb bc, 0, 0
	call .IsFog
	jr c, .no ; it was made after the player went there
	ldh a, [hJoyDown]
	ld e, DOWN
	lb bc, 0, 1
	bit B_PAD_DOWN, a
	jr nz, .got_direction
	ld e, UP
	lb bc, 0, -1
	bit B_PAD_UP, a
	jr nz, .got_direction
	ld e, LEFT
	lb bc, -1, 0
	bit B_PAD_LEFT, a
	jr nz, .got_direction
	ld e, RIGHT
	lb bc, 1, 0
	bit B_PAD_RIGHT, a
	jp z, .no
.got_direction
	ld a, e
	ld [wScriptVar], a
	call .IsFog
	jp nc, .no
	ld hl, WildFogScript
	jp .script

.IsFog:
; Return carry if there are thick clouds b, c steps from the player.
	ld a, [wYCoord]
	add c
	add MAP_CONNECTION_PADDING_WIDTH * 2
	srl a
	push bc
	ld hl, wOverworldMapBlocks
	ld bc, WILDS_BUFFER_SIZE
	call AddNTimes
	pop bc
	ld a, [wXCoord]
	add b
	add MAP_CONNECTION_PADDING_WIDTH * 2
	srl a
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]
	sub SKY_FOG + 1
	cp %1111
	ret

.not_flying
	ld a, [wWildSky]
	and a
	ret z
	farcall WildCheckIce
	ret c
	farcall WildCheckStorm
	ret c
	farcall WildCheckTraps
	ret c
	ld a, [wPlayerState]
	cp PLAYER_SURF
	jr z, .surfing
	farcall WildTryFeather
	ret
.surfing
	ldh a, [hJoyDown]
	and PAD_DOWN
	ret z
	ld a, [wYCoord]
	rrca
	jp c, .no
	and $7f
	ld hl, wOverworldMapBlocks + MAP_CONNECTION_PADDING_WIDTH * WILDS_BUFFER_SIZE + MAP_CONNECTION_PADDING_WIDTH
	ld bc, WILDS_BUFFER_SIZE
	call AddNTimes
	ld a, [wXCoord]
	srl a
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [wMapTileset]
	cp TILESET_WILDS_PAVILION
	jp z, .no
	ld a, [hl]
	sub SKY_FALLS + 4
	cp 2
	jp nc, .no
	ld hl, WildSkyFallScript
	jp .script

WildFogAboveScript:
; The way up is below the thick clouds.
	callasm .HasMap
	iftrue .Open
	opentext
	writetext WildFogText
	waitbutton
	closetext
	end
.Open:
	callasm .SetOpen
	sjump WildSkyUpScript
.HasMap:
	ld a, [wWildShrineFlags]
	and 1 << WILD_SKY_MAP_F
	ld [wScriptVar], a
	ret
.SetOpen:
	ld hl, wWildShrineFlags
	set WILD_SKY_OPEN_F, [hl]
	ret

WildFogScript:
; The player flies against thick clouds, in direction [wScriptVar].
	callasm .Start
	iffalse .Open
	opentext
	writetext WildFogText
	waitbutton
	closetext
	playsound SFX_RAZOR_WIND
	callasm .CanPush
	ifequal DOWN, .Up
	ifequal UP, .Down
	ifequal LEFT, .Right
	ifequal RIGHT, .Left
	end
.Up:
	applymovement PLAYER, .UpMovement
	end
.Down:
	applymovement PLAYER, .DownMovement
	end
.Left:
	applymovement PLAYER, .LeftMovement
	end
.Right:
	applymovement PLAYER, .RightMovement
	end

.UpMovement:
	fix_facing
	big_step UP
	big_step UP
	remove_fixed_facing
	step_end
.DownMovement:
	fix_facing
	big_step DOWN
	big_step DOWN
	remove_fixed_facing
	step_end
.LeftMovement:
	fix_facing
	big_step LEFT
	big_step LEFT
	remove_fixed_facing
	step_end
.RightMovement:
	fix_facing
	big_step RIGHT
	big_step RIGHT
	remove_fixed_facing
	step_end

.Open:
	playsound SFX_MOONLIGHT
	callasm WildSkyMapGlow
	opentext
	writetext .OpenText
	waitbutton
	closetext
	playsound SFX_WHIRLWIND
	callasm WildPartClouds
	playsound SFX_MASTER_BALL
	callasm .Clear
	newloadmap MAPSETUP_LINKRETURN
	end

.Start:
; Turn the player, and return FALSE if they have the map.
	ld a, [wScriptVar]
	ld [wWildHarvestTool], a
	add a
	add a
	ld [wPlayerDirection], a
	ld a, [wWildShrineFlags]
	cpl
	and 1 << WILD_SKY_MAP_F
	ld [wScriptVar], a
	ret

.CanPush:
; Return the direction, or -1 if there's not enough room in this area: movements of scripts can't
; lead to the next one.
	ld a, [wWildHarvestTool]
	ld [wScriptVar], a
	ld hl, wYCoord
	cp LEFT
	jr c, .got_coord
	ld hl, wXCoord
.got_coord
	and 1
	assert DOWN == 0 && UP == 1 && LEFT == 2 && RIGHT == 3
	ld a, [hl]
	jr nz, .up_or_right
; away from what's below: up; but away from what's to the left is right
	ld a, [wScriptVar]
	and a
	ld a, [hl]
	jr z, .to_lower
.to_higher
	cp WILDS_AREA_SIZE * 2 - 2
	ret c
	jr .no_push
.up_or_right
	ld a, [wScriptVar]
	cp UP
	ld a, [hl]
	jr z, .to_higher
.to_lower
	cp 2
	ret nc
.no_push
	ld a, -1
	ld [wScriptVar], a
	ret

.Clear:
	farcall WildFadeOut
	call WildFogAboveScript.SetOpen
	farcall WildLeavePlace
	ret

.OpenText:
	text "The SKY MAP is"
	line "glowing…"

	para "The clouds are"
	line "opening!"
	done

WildFogText:
	text "The clouds are too"
	line "thick here!"

	para "Something may be"
	line "hidden in there…"
	done

WildSkyFallScript:
	opentext
	writetext .Text
	pause 20
	closetext
	playsound SFX_KINESIS
	callasm .Slide
	callasm .Fall
	newloadmap MAPSETUP_LINKRETURN
	playsound SFX_WATER_GUN
	callasm WildSkySplash
	end
.Text:
	text "The current is too"
	line "strong!"
	done

.Slide:
; Down the waterfall, faster and faster
	ld c, 0
.slide_loop
	push bc
	ld hl, wPlayerStruct + OBJECT_SPRITE_Y_OFFSET
	ld a, c
	srl a
	srl a
	srl a
	inc a
	add [hl]
	ld [hl], a
	call UpdateSprites
	call DelayFrame
	pop bc
	inc c
	ld a, c
	cp 28
	jr nz, .slide_loop
	ret

.Fall:
	farcall WildFadeOut
	xor a
	ld [wPlayerStruct + OBJECT_SPRITE_Y_OFFSET], a
	ld [wWildSky], a

; Look for water, first in this area, and then in the ones around it.
	ld a, [wWildOriginX]
	ld d, a
	ld a, [wWildOriginY]
	ld e, a
	push de
	ld hl, .Areas
	ld b, (.AreasEnd - .Areas) / 2
.area
	pop de
	push de
	ld a, [hli]
	ld [wWildHarvestItem], a ; to find what's closest to the player
	add d
	ld d, a
	ld a, [hli]
	ld [wWildHarvestOtherItem], a
	add e
	ld e, a
	push hl
	push bc
	call .TryArea
	pop bc
	pop hl
	jr c, .found
	dec b
	jr nz, .area
; There's only land.
	pop de
	call WildGetBlockPage
	ld [wWildPage], a
	ld a, d
	ld [wWildOriginX], a
	ld a, e
	ld [wWildOriginY], a
	xor a
	ld [wWildHarvestItem], a
	ld [wWildHarvestOtherItem], a
	assert PLAYER_NORMAL == 0
	ld [wPlayerState], a
	farcall WildGenerateMap
	ld a, COLL_FLOOR
	call .FindNearest
	ld a, COLL_FLOOR
	jr .land

.found
	pop hl
	ld a, COLL_WATER
.land
	push af
	farcall WildMovePlayerToBlock
	pop af
	ld [wPlayerTileCollision], a
	ret

.Areas:
	db 0, 0
	db 0, WILDS_AREA_SIZE
	db WILDS_AREA_SIZE, 0
	db -WILDS_AREA_SIZE, 0
	db 0, -WILDS_AREA_SIZE
	db WILDS_AREA_SIZE, WILDS_AREA_SIZE
	db -WILDS_AREA_SIZE, WILDS_AREA_SIZE
	db WILDS_AREA_SIZE, -WILDS_AREA_SIZE
	db -WILDS_AREA_SIZE, -WILDS_AREA_SIZE
.AreasEnd

.TryArea:
; Return carry if there's water in area d, e, and where in d, e.
	ld hl, wWildOriginX
	ld a, [hli]
	cp d
	jr nz, .other_area
	ld a, [hl]
	cp e
	jr z, .got_area
.other_area
; The area of the camp is another map.
	ld a, [wMapNumber]
	cp MAP_WILDS_CAMP
	ret z
	call WildGetBlockPage
	or d
	or e
	ret z
.got_area
	call WildGetBlockPage
	ld [wWildPage], a
	ld a, e
	ld [hld], a
	ld [hl], d
	farcall WildGenerateMap
	ld a, COLL_WATER
	; fallthrough

.FindNearest:
; Return the block in d, e that has collision a in its lower left cell and is closest to the
; player. Return carry if there is one.
	ld [wWildHarvestTool], a
	ld a, [wXCoord]
	srl a
	ld hl, wWildHarvestItem
	sub [hl]
	ld [wWildGenX], a
	ld a, [wYCoord]
	srl a
	ld hl, wWildHarvestOtherItem
	sub [hl]
	ld [wWildGenY], a
	lb de, 8, 8
	ld a, $ff
	ld [wWildHarvestQuantity], a ; distance
	ld hl, wOverworldMapBlocks + MAP_CONNECTION_PADDING_WIDTH * WILDS_BUFFER_SIZE + MAP_CONNECTION_PADDING_WIDTH
	ld c, 0
.nearest_row
	ld b, 0
.nearest_column
	push hl
	ld a, [hl]
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	push de
	ld de, TilesetWildsColl + 2
	add hl, de
	pop de
	ld a, BANK(TilesetWildsColl)
	call GetFarByte
	ld hl, wWildHarvestTool
	cp [hl]
	jr nz, .next_nearest
	ld a, [wWildGenX]
	sub b
	call .Abs
	ld h, a
	ld a, [wWildGenY]
	sub c
	call .Abs
	add h
	ld hl, wWildHarvestQuantity
	cp [hl]
	jr nc, .next_nearest
	ld [hl], a
	ld d, b
	ld e, c
.next_nearest
	pop hl
	inc hl
	inc b
	ld a, b
	cp WILDS_AREA_SIZE
	jr nz, .nearest_column
	push bc
	ld bc, WILDS_BUFFER_SIZE - WILDS_AREA_SIZE
	add hl, bc
	pop bc
	inc c
	ld a, c
	cp WILDS_AREA_SIZE
	jr nz, .nearest_row
	ld a, [wWildHarvestQuantity]
	cp $ff
	ret

.Abs:
	bit 7, a
	ret z
	cpl
	inc a
	ret

WildIceBreakScript::
; The ice breaks under the player.
	playsound SFX_GLASS_TING_2
	callasm .Redraw
	showemote EMOTE_SHOCK, PLAYER, 15
	sjump WildIceFallScript
.Redraw:
	farcall WildRedrawMap
	ret

WildIceFallScript::
; The player falls through a hole, down to the surface.
	playsound SFX_KINESIS
	applymovement PLAYER, .HoleMovement
	callasm .Fall
	newloadmap MAPSETUP_LINKRETURN
	playsound SFX_KINESIS
	applymovement PLAYER, .LandMovement
	callasm .IsInWater
	iftrue .Water
	playsound SFX_STRENGTH
	earthquake 16
	end
.Water:
	playsound SFX_WATER_GUN
	callasm WildSkySplash
	end

.HoleMovement:
	step_dig 16
	hide_object
	step_end
.LandMovement:
	show_object
	skyfall
	step_end

.IsInWater:
	ld a, [wPlayerState]
	cp PLAYER_SURF
	ld a, TRUE
	jr z, .got_water
	xor a
.got_water
	ld [wScriptVar], a
	ret

.Fall:
	farcall WildFadeOut
	xor a
	ld [wWildSky], a
	assert PLAYER_NORMAL == 0
	ld [wPlayerState], a
	ld [wWildHarvestItem], a
	ld [wWildHarvestOtherItem], a
	farcall WildGenerateMap
	ld a, COLL_FLOOR
	call WildSkyFallScript.FindNearest
	ld a, COLL_FLOOR
	jr c, .got_place
; There's only the sea.
	ld a, COLL_WATER
	call WildSkyFallScript.FindNearest
	ld a, PLAYER_SURF
	ld [wPlayerState], a
	ld a, COLL_WATER
.got_place
	push af
	farcall WildMovePlayerToBlock
	pop af
	ld [wPlayerTileCollision], a
	ret

WildSkyUpScript:
	callasm WildCheckFastMoves
	iftrue .Go
	opentext
	writetext .Text
	yesorno
	closetext
	iffalse .end
.Go:
	playsound SFX_FLY
	callasm WildSkyRise
	callasm .Up
	newloadmap MAPSETUP_LINKRETURN
	callasm WildSkyRiseOut
.end
	end
.Up:
	farcall WildFadeOut
	ld a, TRUE
	ld [wWildSky], a
	farcall WildLeavePlace
	ret
.Text:
	text "There's an opening"
	line "in the clouds!"

	para "Fly up through it?"
	done

WildSkyDownScript:
	callasm WildCheckFastMoves
	iftrue .Go
	opentext
	writetext .Text
	yesorno
	closetext
	iffalse .end
.Go:
	playsound SFX_FLY
	callasm WildSkyDive
	callasm .Down
	newloadmap MAPSETUP_LINKRETURN
	callasm WildSkyDiveOut
.end
	end
.Down:
	farcall WildFadeOut
	xor a
	ld [wWildSky], a
	farcall WildLeavePlace
	ret
.Text:
	text "Dive back through"
	line "the clouds?"
	done

WildSkyChooseMon::
; Replace [wTempWildMonSpecies] in the sky. Each kind of islands has a family that lives nowhere else, as the biomes
; have below (see data/wild/wilds.asm): DRATINI on the normal ones, which are palm islands and flower meadows,
; CHIKORITA in the jungle, MAGNEMITE on the magnetic ones, SMOOCHUM on ice, MAREEP in storms, CYNDAQUIL by the lava.
	ld a, [wWildSky]
	and a
	ret z
	ld a, [wPlayerState]
	cp PLAYER_DIVE
	ld hl, .GrottoMons
	jp z, .got_mons
	ld hl, .WaterMons
	ld a, [wWildMonNewMovement]
	cp SPRITEMOVEDATA_SWIMMING_WILD_MON
	jr z, .got_mons
; Those that live higher up on the terraces are different, but the others are there as well.
	call WildGetSkyAltitude
	ld a, c
	cp SKY_HIGH_TERRACE
	jr c, .not_high
	call Random
	cp WILDS_CLOSER_CHANCE
	jr c, .not_high
	call WildGetSkyKind
	ld a, c
	ld hl, .HighJungleMons
	cp SKY_KIND_JUNGLE
	jr z, .got_mons
	ld hl, .HighMagnetMons
	cp SKY_KIND_MAGNET
	jr z, .got_mons
	ld hl, .HighIceMons
	cp SKY_KIND_ICE
	jr z, .got_mons
	ld hl, .HighStormMons
	cp SKY_KIND_STORM
	jr z, .got_mons
	call .IsFlooded
	ld hl, .LavaMons
	jr z, .got_mons
	ld hl, .HighFireMons
	jr .got_mons
.not_high
	call WildGetSkyKind
	ld a, c
	ld hl, .JungleMons
	cp SKY_KIND_JUNGLE
	jr z, .got_mons
	ld hl, .MagnetMons
	cp SKY_KIND_MAGNET
	jr z, .got_mons
	ld hl, .IceMons
	cp SKY_KIND_ICE
	jr z, .got_mons
	ld hl, .StormMons
	cp SKY_KIND_STORM
	jr z, .got_mons
	jr c, .normal
	call .IsFlooded
	ld hl, .LavaMons
	jr z, .got_mons
	ld hl, .FireMons
	jr .got_mons
.normal
	ld hl, .NightMons
	ld a, [wTimeOfDay]
	cp NITE_F
	jr nc, .got_mons
	ld hl, .DayMons
.got_mons
	call Random
	ld b, a
.loop
	ld a, [hli]
	cp b
	ld a, [hli]
	jr c, .loop
	ld [wTempWildMonSpecies], a
; The lakes and grottoes of all islands share their lists, but DRATINI and DRAGONAIR are only on the normal ones.
	assert DRATINI + 1 == DRAGONAIR && DRAGONAIR + 1 == DRAGONITE
	cp DRATINI
	ret c
	cp DRAGONITE
	jr z, .dragonite
	ret nc
	call WildGetSkyKind
	ld a, c
	assert SKY_KIND_NORMAL == 0
	and a
	ret z
	ld a, MANTINE
	ld [wTempWildMonSpecies], a
	ret

.dragonite
	ld a, [wCurPartyLevel]
	cp SKY_DRAGONITE_LEVEL
	ret nc
	ld a, SKY_DRAGONITE_LEVEL
	ld [wCurPartyLevel], a
	ret

.IsFlooded:
; Return z if there's lava everywhere on the lowest ground.
	ld a, [wWildFloodPhase]
	cp WILD_FLOOD_HIGH
	ret

DEF SKY_DRAGONITE_LEVEL EQU 55 ; at least

MACRO sky_mon
; species, chance out of 256
	DEF sky_mon_total += \2
	db sky_mon_total - 1, \1
ENDM

.DayMons::
	DEF sky_mon_total = 0
	sky_mon HOPPIP,    44
	sky_mon SKIPLOOM,  42
	sky_mon JUMPLUFF,  36
	sky_mon NATU,      30
	sky_mon PIDGEOTTO, 36
	sky_mon TOGETIC,   16
	sky_mon DRATINI,   36
	sky_mon CLEFAIRY,  6
	sky_mon DRAGONITE, 2
	sky_mon DRAGONAIR, 8
	assert sky_mon_total == 256
.NightMons::
	DEF sky_mon_total = 0
	sky_mon HOPPIP,    34
	sky_mon SKIPLOOM,  32
	sky_mon JUMPLUFF,  32
	sky_mon NATU,      38
	sky_mon PIDGEOTTO, 14
	sky_mon TOGETIC,   16
	sky_mon DRATINI,   36
	sky_mon CLEFAIRY,  44
	sky_mon DRAGONITE, 2
	sky_mon DRAGONAIR, 8
	assert sky_mon_total == 256
.JungleMons::
	DEF sky_mon_total = 0
	sky_mon BUTTERFREE,28
	sky_mon AIPOM,     24
	sky_mon EXEGGCUTE, 26
	sky_mon TANGELA,   22
	sky_mon YANMA,     26
	sky_mon BELLSPROUT,20
	sky_mon PARAS,     16
	sky_mon NATU,      20
	sky_mon HERACROSS, 12
	sky_mon PINSIR,    10
	sky_mon SCYTHER,   10
	sky_mon EXEGGUTOR, 10
	sky_mon CHIKORITA, 32
	assert sky_mon_total == 256
.MagnetMons::
	DEF sky_mon_total = 0
	sky_mon MAGNEMITE, 70
	sky_mon MAGNETON,  44
	sky_mon VOLTORB,   36
	sky_mon ELECTRODE, 12
	sky_mon GEODUDE,   30
	sky_mon GRAVELER,  14
	sky_mon CLEFAIRY,  30
	sky_mon PORYGON,   6
	sky_mon SKARMORY,  14
	assert sky_mon_total == 256
.IceMons::
	DEF sky_mon_total = 0
	sky_mon SWINUB,    50
	sky_mon SNEASEL,   40
	sky_mon SEEL,      34
	sky_mon SMOOCHUM,  44
	sky_mon JYNX,      18
	sky_mon DELIBIRD,  24
	sky_mon PILOSWINE, 18
	sky_mon DEWGONG,   16
	sky_mon CLEFAIRY,  12
	assert sky_mon_total == 256
.StormMons::
	DEF sky_mon_total = 0
	sky_mon MAREEP,    68
	sky_mon FLAAFFY,   26
	sky_mon ELEKID,    30
	sky_mon ELECTABUZZ,22
	sky_mon VOLTORB,   16
	sky_mon HOUNDOUR,  40
	sky_mon GROWLITHE, 26
	sky_mon MAGBY,     28
	assert sky_mon_total == 256
; from the second terrace up
.HighJungleMons::
	DEF sky_mon_total = 0
	sky_mon PIDGEOTTO, 44
	sky_mon HERACROSS, 34
	sky_mon SCYTHER,   30
	sky_mon PINSIR,    26
	sky_mon EXEGGUTOR, 30
	sky_mon NOCTOWL,   26
	sky_mon VICTREEBEL,18
	sky_mon PIDGEOT,   16
	sky_mon BAYLEEF,   22
	sky_mon MEGANIUM,  10
	assert sky_mon_total == 256
.HighMagnetMons::
	DEF sky_mon_total = 0
	sky_mon MAGNETON,  68
	sky_mon ELECTRODE, 34
	sky_mon SKARMORY,  38
	sky_mon GRAVELER,  34
	sky_mon CLEFABLE,  18
	sky_mon ELECTABUZZ,24
	sky_mon PORYGON,   12
	sky_mon STEELIX,   8
	sky_mon VOLTORB,   20
	assert sky_mon_total == 256
.HighIceMons::
	DEF sky_mon_total = 0
	sky_mon SNEASEL,   54
	sky_mon PILOSWINE, 46
	sky_mon JYNX,      58
	sky_mon DELIBIRD,  40
	sky_mon CLEFAIRY,  30
	sky_mon CLOYSTER,  16
	sky_mon DEWGONG,   12
	assert sky_mon_total == 256
.FireMons::
	DEF sky_mon_total = 0
	sky_mon SLUGMA,    60
	sky_mon PONYTA,    42
	sky_mon VULPIX,    34
	sky_mon CYNDAQUIL, 50
	sky_mon MAGBY,     30
	sky_mon HOUNDOUR,  40
	assert sky_mon_total == 256
.HighFireMons::
	DEF sky_mon_total = 0
	sky_mon RAPIDASH,  56
	sky_mon MAGMAR,    48
	sky_mon QUILAVA,   58
	sky_mon NINETALES, 26
	sky_mon HOUNDOOM,  30
	sky_mon MAGCARGO,  28
	sky_mon TYPHLOSION,10
	assert sky_mon_total == 256
; while there's lava everywhere
.LavaMons::
	DEF sky_mon_total = 0
	sky_mon SLUGMA,    104
	sky_mon MAGCARGO,  60
	sky_mon MAGMAR,    52
	sky_mon MAGBY,     32
	sky_mon TYPHLOSION,8
	assert sky_mon_total == 256
.HighStormMons::
	DEF sky_mon_total = 0
	sky_mon FLAAFFY,   62
	sky_mon ELECTABUZZ,46
	sky_mon HOUNDOUR,  34
	sky_mon HOUNDOOM,  26
	sky_mon MAGMAR,    34
	sky_mon SKARMORY,  32
	sky_mon AMPHAROS,  22
	assert sky_mon_total == 256
.GrottoMons::
	DEF sky_mon_total = 0
	sky_mon CORSOLA,   56
	sky_mon STARYU,    40
	sky_mon CHINCHOU,  50
	sky_mon LANTURN,   20
	sky_mon STARMIE,   12
	sky_mon DRATINI,   30
	sky_mon DRAGONAIR, 12
	sky_mon LAPRAS,    6
	sky_mon QWILFISH,  30
	assert sky_mon_total == 256
.WaterMons::
	DEF sky_mon_total = 0
	sky_mon GOLDEEN,   60
	sky_mon SEAKING,   40
	sky_mon MARILL,    54
	sky_mon AZUMARILL, 34
	sky_mon CORSOLA,   30
	sky_mon MANTINE,   22
	sky_mon DRATINI,   12
	sky_mon DRAGONAIR, 4
	assert sky_mon_total == 256
