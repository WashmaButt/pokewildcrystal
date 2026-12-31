; The underground: one world below the whole surface, which connects all caves.
;
; The first floor of a cave is a maze of its own (see engine/overworld/wilddungeons.asm). The
; ladder at its end leads here, to the place right below the cave's entrance. Like on the surface,
; the player walks from area to area, wWildOriginX and Y are the same as above, and a block
; only depends on the seed and its coordinates.
;
; The world has 16x16 cells of UNDERGROUND_CELL_SIZE blocks.
; - Each has a room in the middle: two blobs around points close to the center, with a rough edge
;   from a layer of noise. The room and what's around it is in one of NUM_UNDERGROUND_BIOMES.
; - Two cells of every 4x2 are a giant cavern, whose room goes on from one to the other. Every
;   biome has some.
; - A single one of the 4x2 also has the primeval cave, of 2x2 cells: the half without the giant cavern.
;   There's only one in a world.
; - Each cell has a tunnel to the one above it or to the one to its left, so all of them are
;   connected, and most have both. They wind between the centers of the rooms.
; - A contour line of another layer makes more tunnels, which may go anywhere.
; - Each entrance of a cave in the area above has a ladder, and a tunnel to the paths of its cell.
; The corners of all paths between ladders and rooms are UNDERGROUND_PATH: nothing blocks these.
; - Everything is in the shade, but light falls through the ceiling of the rooms here and there. It
;   only reaches bare ground, whose PAL_BG_RED has the colors in the light and those in the shade.
;
; - The ground of giant caverns has pits, away from everything else. The player can jump down, and there
;   are always stairs that lead up again.
;
; The plants of the primeval cave are from PokeWilds (https://github.com/sheerst/pokewilds).
;
; Every biome has a tileset of its own, but the rock between the rooms is the same in all of
; them. The edges of cells only have rock, so the tiles can be replaced when the player walks into
; the next one (see LoadConnectedMapTileset).
;
; The lairs of legendary Pokemon are below the rooms: each in the closest room of its biome to
; the cave that has it (see WildChooseLair).

DEF UNDERGROUND_CELL_SIZE EQU 32
DEF UNDERGROUND_SEED      EQU $a7 ; xored with every byte of wWildSeed
DEF UNDERGROUND_CELLS_IN_REACH EQU 3 ; tunnels start this far away

; bits of UNDERGROUND_FEATURES
	const_def
	const UNDERGROUND_OPEN_F  ; 0
	const UNDERGROUND_PATH_F  ; 1
	const UNDERGROUND_BIOME_F ; 2: not the rock between the rooms
	const UNDERGROUND_POOL_F  ; 3
	const UNDERGROUND_GRASS_F ; 4
	const UNDERGROUND_KEEP_F  ; 5: this part of a pool isn't too thin
	const UNDERGROUND_LIGHT_F ; 6: light falls on it from above
	const UNDERGROUND_SMOOTH_F ; 7: the light before UndergroundSmoothLight
; from UndergroundDigPits on:
DEF UNDERGROUND_PIT_F       EQU UNDERGROUND_SMOOTH_F
DEF UNDERGROUND_PIT_START_F EQU UNDERGROUND_KEEP_F ; there could be one at the 2x2 corners from this one on

DEF UNDERGROUND_TUNNEL       EQU 61 ; tunnels are where the noise is from this value
DEF UNDERGROUND_TUNNEL_WIDTH EQU 7  ; to this much above it
DEF UNDERGROUND_ROOM_EDGE    EQU 54
DEF UNDERGROUND_BIOME_EDGE   EQU 68
DEF UNDERGROUND_POOL_EDGE    EQU 61
DEF UNDERGROUND_PILLAR       EQU 104
DEF UNDERGROUND_LIGHT_PLANTS EQU 56 ; light is where UNDERGROUND_PLANTS isn't below this
DEF UNDERGROUND_VEIN_HASH    EQU 110
DEF UNDERGROUND_NO_EDGE_HASH EQU 5 << 4
DEF UNDERGROUND_BOULDER_HASH EQU 14 ; between the rooms
DEF UNDERGROUND_ROUGH_HASH   EQU 60
DEF UNDERGROUND_SPECIAL_HASH EQU 90
DEF UNDERGROUND_LIT_SPECIAL_HASH EQU 45
DEF UNDERGROUND_TREASURE_HASH EQU 40
; there are no pits from this corner on, neither to the right nor down
DEF UNDERGROUND_UNKNOWN_PIT EQU UNDERGROUND_CORNERS - 2 - WILDS_AREA_SIZE
DEF UNDERGROUND_LIT_DETAIL_HASH  EQU 90

; coordinates in a cell
DEF UNDERGROUND_ROOM_X      EQU 12 ; or up to seven more
DEF UNDERGROUND_BIOME_START EQU 4
DEF UNDERGROUND_BIOME_END   EQU 28
DEF UNDERGROUND_BIOME_INSETS EQU 3 ; the biome may end up to this much earlier
DEF UNDERGROUND_POOL_START  EQU UNDERGROUND_BIOME_START + UNDERGROUND_BIOME_INSETS + 1

DEF UNDERGROUND_DUG_PATH EQU 1 << UNDERGROUND_OPEN_F | 1 << UNDERGROUND_PATH_F

; hashes
	const_def 1
	const UNDERGROUND_HASH_ROOM   ; 1
	const UNDERGROUND_HASH_ROOM2  ; 2
	const UNDERGROUND_HASH_PATHS  ; 3
	const UNDERGROUND_HASH_TREE   ; 4
	const UNDERGROUND_HASH_EDGE   ; 5: and 6
	const_skip
	const UNDERGROUND_HASH_CURVE  ; 7: and 8
	const_skip
	const UNDERGROUND_HASH_VEIN   ; 9
	const UNDERGROUND_HASH_BIOMES ; 10: and 11
	const_skip
	const UNDERGROUND_HASH_CAVERN ; 12

; sides of a cell where a giant cavern goes on in the next one
	const_def
	const UNDERGROUND_OPEN_LEFT_F  ; 0
	const UNDERGROUND_OPEN_RIGHT_F ; 1
	const UNDERGROUND_OPEN_UP_F    ; 2
	const UNDERGROUND_OPEN_DOWN_F  ; 3

DEF UNDERGROUND_CAVERN_SIZE EQU 10
DEF UNDERGROUND_PRIMAL_SIZE EQU 18 ; of the blob between all four cells
DEF UNDERGROUND_BLOB_SIZE EQUS "40 - 4 *" ; what .GetDistance adds, for a radius

UndergroundPermutation:
	assert LOW(UndergroundPermutation) == 0
INCLUDE "engine/overworld/wildsky_permutation.asm"

WildMakeUnderground::
; Fill wOverworldMapBlocks with the part of the underground below the current area.
	ld hl, wWildNextState
	ld a, [hl]
	ld [hl], WILD_NEXT_NONE
	cp WILD_NEXT_TAKEN
	jr z, .taken
	call WildPrepareUnderground
	jr .prepared
.taken
	farcall WildSwapNextVariables
.prepared
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildNextBlocks)
	ldh [rWBK], a
	ld hl, wWildNextBlocks
	ld de, wOverworldMapBlocks
	ld bc, WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE
	call CopyBytes
	pop af
	ldh [rWBK], a
	farcall WildMarkExplored
	call UndergroundFindLairs

; Place everything that isn't scattered.
	ld hl, UndergroundPlaceVein
	call UndergroundForEachCell
	call UndergroundPlaceLairs
	call UndergroundPlaceLadders
	farcall WildRemoveHarvested
	ret

WildPrepareUnderground::
; Fill wWildNextBlocks with everything that depends only on the seed.
; Entrances of caves are where the surface has them, so look for them there first.
	ld a, [wMapTileset]
	push af
	ld a, TILESET_WILDS
	ld [wMapTileset], a
	farcall WildFindSurfaceCaves
	pop af
	ld [wMapTileset], a
	call UndergroundFindEntrances
	call UndergroundSetSeed
	ld a, [wWildOriginX]
	sub UNDERGROUND_MARGIN
	ld [wWildGenX], a
	ld a, [wWildOriginY]
	sub UNDERGROUND_MARGIN
	ld [wWildGenY], a
	ld e, a
	ld a, [wWildGenX]
	ld d, a
	call WildGetBlockPage
	ld [wUndergroundPage], a

	ldh a, [rWBK]
	push af
	ld a, BANK(wWildGenRows)
	ldh [rWBK], a
	ld a, UNDERGROUND_CORNERS
	ld [wWildGenSize], a
	call UndergroundMakeCorners
; The light has to look at the pools before they're trimmed, because the outer ones never are.
	call UndergroundSmoothLight
	call UndergroundTrimLight
	call UndergroundTrimPools
	call UndergroundDigLadders
	call UndergroundDigPits
	call UndergroundPlaceBlocks
	pop af
	ldh [rWBK], a
	ret

UndergroundMakeCorners:
; Set the UNDERGROUND_FEATURES of wWildGenSize rows of corners from wWildGenX, wWildGenY.
	ld a, [wUndergroundPage]
	ld [wWildGenPage], a
	farcall WildUndergroundNoise
	call UndergroundDigTunnels
	ld hl, UndergroundDigCell
	jp UndergroundForEachCell

UndergroundSetSeed:
	ld hl, wWildSeed
	ld de, wWildGenSeed
	ld b, 4
.loop
	ld a, [hli]
	xor UNDERGROUND_SEED
	ld [de], a
	inc de
	dec b
	jr nz, .loop
	ret

WildStartUndergroundMap::
; Find the lairs for the map.
	call UndergroundSetSeed
	jp UndergroundFindLairs

WildMakeUndergroundMapArea::
; Set the UNDERGROUND_FEATURES of the area at wWildGenX, wWildGenY on page wUndergroundPage. This is called from WRAM bank 2.
; Return its biome in c. If wUndergroundMapMargin isn't 0, there are UNDERGROUND_MARGIN corners around
; it, and WildFindUndergroundEntrances has been called. Then turn wUndergroundEntrances into ladders.
	ld a, BANK(wWildSeed)
	ldh [rWBK], a
	call UndergroundSetSeed
	ld a, BANK(wWildGenRows)
	ldh [rWBK], a
	call UndergroundGetFirstCell
	call UndergroundGetCellBiome
	ld c, a
	push bc
	ld a, [wUndergroundMapMargin]
	ld b, a
	add a
	add WILDS_AREA_SIZE + 1
	ld [wWildGenSize], a
	ld hl, wWildGenX
	ld a, [wUndergroundPage]
	ld c, a
	ld a, [hl]
	sub b
	ld [hli], a
	jr nc, .same_column
	ld a, c
	xor 1 << WILDS_PAGE_X_F
	ld c, a
.same_column
	assert wWildGenX + 1 == wWildGenY
	ld a, [hl]
	sub b
	ld [hl], a
	ld a, c
	jr nc, .same_row
	xor 1 << WILDS_PAGE_Y_F
.same_row
	ld [wUndergroundPage], a
	push bc
	call UndergroundMakeCorners
	pop af
	and a
	call nz, .GetLadders
	pop bc
	ret

.GetLadders:
	call UndergroundDigLadders
	ld a, [wUndergroundNumEntrances]
	ld b, a
	ld hl, wUndergroundEntrances
.loop
	ld d, [hl]
	inc hl
	ld e, [hl]
	call UndergroundGetLadder
	ld a, e
	ld [hld], a
	ld a, d
	ld [hli], a
	inc hl
	inc hl
	dec b
	jr nz, .loop
	ret

WildFindUndergroundEntrances::
; List the entrances in the area at d, e of page c in wUndergroundEntrances. This is called from WRAM bank 2.
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildOriginX)
	ldh [rWBK], a
	ld hl, wWildPage
	ld a, [hl]
	ld [hl], c
	push af
	ld a, c
	ld hl, wWildOriginX
	push af
	ld a, [hl]
	ld [hl], d
	inc hl
	ld b, [hl]
	ld [hl], e
	ld c, a
	pop af
	push bc
	push af
	ld a, [wMapNumber]
	ld b, a
	ld a, [wMapTileset]
	ld c, a
	pop af
	push bc
	or d
	or e
	ld a, MAP_WILDS_CAMP
	jr z, .got_map
	ld a, MAP_WILDS
.got_map
	ld [wMapNumber], a
	ld a, TILESET_WILDS
	ld [wMapTileset], a
	farcall WildFindSurfaceCaves
	call UndergroundFindEntrances
	pop bc
	ld a, b
	ld [wMapNumber], a
	ld a, c
	ld [wMapTileset], a
	pop bc
	ld a, c
	ld [wWildOriginX], a
	ld a, b
	ld [wWildOriginY], a
	pop af
	ld [wWildPage], a
	pop af
	ldh [rWBK], a
	ret

UndergroundHash:
; Return hash c of cell d, e in a. Preserves all other registers.
	push hl
	ld h, HIGH(UndergroundPermutation)
	ld a, [wWildGenSeed]
	xor d
	ld l, a
	ld a, [wWildGenSeed + 2]
	xor e
	xor [hl]
	ld l, a
	ld a, [wWildGenSeed + 3]
	xor c
	xor [hl]
	ld l, a
	ld a, [hl]
	pop hl
	ret

UndergroundGetCellBiome:
; Return the UNDERGROUND_* biome of cell d, e in a. Preserves bc, de and hl.
; Cells alternate between two groups of biomes like the squares of a chessboard, so neighbors never
; have the same one. Every 4x2 cells have four of each group, with all of its biomes in them. The
; giant caverns are an exception: the other half of one takes over its biome. Another one is acid,
; which takes the place of one of the eight biomes in every 4x2 cells.
	push bc
	call UndergroundGetCavern
	pop bc
	ret

UndergroundGetCavern:
; Return the biome of cell d, e in a, and the sides where a giant cavern goes on in c, or 0 if it
; isn't in one. Only the primeval cave has two of these. Preserves b, de and hl.
	call .GetCommonCavern
	cp UNDERGROUND_JUNGLE
	ret c
	cp UNDERGROUND_PRIMAL
	ret z
; The acid is in place of a biome without a lair, another one in every 4x2 cells.
	push hl
	push af
	ld a, d
	rrca
	rrca
	and %11
	ld l, a
	ld a, e
	and %1110
	add a
	or l
	ld l, a
	ld a, [wWildGenSeed + 3]
	xor l
	ld l, a
	ld h, HIGH(UndergroundPermutation)
	ld a, [hl]
	and %11
	add UNDERGROUND_JUNGLE
	assert UNDERGROUND_JUNGLE + 1 == UNDERGROUND_SPRING
	assert UNDERGROUND_JUNGLE + 2 == UNDERGROUND_DESERT
	assert UNDERGROUND_JUNGLE + 3 == UNDERGROUND_CRYSTAL
	assert UNDERGROUND_JUNGLE + 4 == UNDERGROUND_SWAMP
	cp UNDERGROUND_CRYSTAL
	jr nz, .got_replaced
	inc a
.got_replaced
	ld l, a
	pop af
	cp l
	pop hl
	ret nz
	ld a, UNDERGROUND_ACID
	ret

.GetCommonCavern:
; Likewise, but without acid.
	push hl
	call .GetBiome
	ld h, a
; the biome of the giant cavern in these 4x2 cells
	ld a, d
	rrca
	rrca
	and %11
	ld l, a
	ld a, e
	and %1110
	add a
	or l
	ld l, a
	ld a, [wWildGenSeed + 2]
	xor l
	and %11111
	ld c, a ; 0 if the primeval cave is here
	ld a, [wWildGenSeed + 1]
	xor l
	and NUM_UNDERGROUND_COMMON_BIOMES - 1
	assert NUM_UNDERGROUND_COMMON_BIOMES == 8
	ld l, a
	ld a, c
	and a
	jr nz, .not_primal
	call .CheckHalf
	jr nz, .primal
.not_primal
; Is it horizontal or vertical?
	push de
	srl d
	srl d
	srl e
	ld c, UNDERGROUND_HASH_CAVERN
	call UndergroundHash
	pop de
	and 1
	ld c, a
	ld a, h
	cp l
	jr z, .cavern
; This cell may be the other half.
	push de
	ld a, c
	xor 1
	xor d
	ld d, a
	ld a, c
	xor e
	ld e, a
	call .GetBiome
	pop de
	cp l
	jr z, .cavern
	ld a, h
	ld c, 0
	pop hl
	ret

.primal
	pop hl
	ld c, 1 << UNDERGROUND_OPEN_RIGHT_F
	bit 0, d
	jr z, .got_primal_x
	ld c, 1 << UNDERGROUND_OPEN_LEFT_F
.got_primal_x
	ld a, 1 << UNDERGROUND_OPEN_DOWN_F
	bit 0, e
	jr z, .got_primal_y
	ld a, 1 << UNDERGROUND_OPEN_UP_F
.got_primal_y
	or c
	ld c, a
	ld a, UNDERGROUND_PRIMAL
	ret

.cavern
	ld a, c
	and a
	jr nz, .vertical
	ld c, 1 << UNDERGROUND_OPEN_LEFT_F
	bit 0, d
	jr nz, .got_side
	ld c, 1 << UNDERGROUND_OPEN_RIGHT_F
	jr .got_side
.vertical
	ld c, 1 << UNDERGROUND_OPEN_UP_F
	bit 0, e
	jr nz, .got_side
	ld c, 1 << UNDERGROUND_OPEN_DOWN_F
.got_side
	ld a, l
	pop hl
	ret

.CheckHalf:
; Return z if one of the 2x2 cells around cell d, e has biome l. Preserves de and hl.
	push de
	ld c, 4
.half_loop
	call .GetBiome
	cp l
	jr z, .found
; left or right, above or below, and again
	bit 0, c
	jr nz, .other_row
	ld a, d
	xor 1
	ld d, a
	jr .next
.other_row
	ld a, e
	xor 1
	ld e, a
.next
	dec c
	jr nz, .half_loop
	inc c ; nz
.found
	pop de
	ret

.GetBiome:
; Return the biome of cell d, e in a, regardless of caverns. Preserves bc, de and hl.
	push hl
	push bc
	push de
	ld a, [wWildGenSeed]
	xor d
	xor e
	and 1
	ld h, a ; group
	add UNDERGROUND_HASH_BIOMES
	ld c, a
	ld a, e
	and 1
	add a
	bit 1, d
	jr z, .got_position
	inc a
.got_position
	ld l, a
	srl d
	srl d
	srl e
	call UndergroundHash
	ld c, a
; Shuffle the four positions.
	xor l
	and %11
	ld l, a
	ld a, c
	rrca
	rrca
	add l
	and %11
	ld l, a
	ld a, h
	and a
	jr z, .got_index
	set 2, l
.got_index
	ld a, l
	add LOW(.Biomes)
	ld l, a
	adc HIGH(.Biomes)
	sub l
	ld h, a
	ld a, [hl]
	pop de
	pop bc
	pop hl
	ret

.Biomes:
	table_width 1
	db UNDERGROUND_ROCK
	db UNDERGROUND_LAVA
	db UNDERGROUND_JUNGLE
	db UNDERGROUND_DESERT
	assert_table_length 4
	db UNDERGROUND_ICE
	db UNDERGROUND_SPRING
	db UNDERGROUND_CRYSTAL
	db UNDERGROUND_SWAMP
	assert_table_length NUM_UNDERGROUND_COMMON_BIOMES

WildGetUndergroundTileset::
; Return the TILESET_* of the player's cell in c.
	call UndergroundGetPlayerBiome
	add TILESET_WILDS_UG_ROCK
	ld c, a
	ret

WildIsInCavern::
; Return carry if the player is in one of the giant caverns of the underground. Preserves bc and de.
	ld a, [wMapTileset]
	cp TILESET_WILDS_UG_ROCK
	ccf
	ret nc
	push bc
	push de
	call UndergroundGetPlayerBiome
	ld a, c
	pop de
	pop bc
	and a
	ret z
	scf
	ret

WildIsInPit::
; Return carry if the player is in a pit. Pits have an edge everywhere, so go right until there's one, and then
; left if the blocks end before that.
	ld a, [wMapTileset]
	cp TILESET_WILDS_UG_ROCK
	ccf
	ret nc
	ld a, [wYCoord]
	inc a
	srl a
	add MAP_CONNECTION_PADDING_WIDTH
	ld hl, wOverworldMapBlocks
	ld bc, WILDS_BUFFER_SIZE
	call AddNTimes
	ld a, [wXCoord]
	inc a
	srl a
	add MAP_CONNECTION_PADDING_WIDTH
	ld c, a
	ld b, 0
	add hl, bc
; hl = the block at the lower right of the corner next to the player
	push hl
	push bc
	ld a, WILDS_BUFFER_SIZE
	sub c
	ld b, a
.right_loop
	ld a, [hli]
	call .IsEdge
	jr c, .right_edge
	dec b
	jr nz, .right_loop
	pop bc
	pop hl
.left_loop
	dec hl
	ld a, [hl]
	call .IsEdge
	jr c, .left_edge
	dec c
	jr nz, .left_loop
	and a
	ret

.right_edge
	pop bc
	pop hl
	and %0001 ; the upper left corner isn't in the pit
	ret nz
	scf
	ret

.left_edge
	and %0010 ; the upper right one
	ret nz
	scf
	ret

.IsEdge:
; Return carry if block a is the edge of a pit, and which of its corners aren't in the pit in a.
	sub UNDERGROUND_PIT_BLOCKS
	ccf
	ret nc
	inc a
	cp UNDERGROUND_PIT_TREASURE - UNDERGROUND_PIT_BLOCKS + 1
	ret

UndergroundGetPlayerBiome:
; Call UndergroundGetCavern for the player's cell.
	ld hl, wWildSeed
	ld de, wWildGenSeed
	ld b, 4
.seed_loop
	ld a, [hli]
	xor UNDERGROUND_SEED
	ld [de], a
	inc de
	dec b
	jr nz, .seed_loop
	call UndergroundGetPlayerCell
	jp UndergroundGetCavern

UndergroundGetPlayerCell:
; Return the cell of the current area in d, e.
	ld a, [wWildOriginX]
	ld d, a
	ld a, [wWildOriginY]
	ld e, a
	ld a, [wWildPage]
	jr UndergroundGetCell

UndergroundGetFirstCell:
; Likewise for wWildGenX and wWildGenY.
	ld a, [wWildGenX]
	ld d, a
	ld a, [wWildGenY]
	ld e, a
	ld a, [wUndergroundPage]
	; fallthrough

UndergroundGetCell:
; Turn block d, e of page a into its cell. Preserves bc and hl.
	push bc
	rrca
	assert WILDS_PAGE_X_F == 0 && WILDS_PAGE_Y_F == 1
	ld b, a
	ld a, d
	call .Convert
	ld d, a
	ld a, b
	rrca
	ld a, e
	call .Convert
	ld e, a
	pop bc
	ret

.Convert:
	assert UNDERGROUND_CELL_SIZE == 32
	rra
	swap a
	and %1111
	ret

UndergroundFindEntrances:
; List the entrances of caves in the current area, from the blocks of the surface.
	xor a
	ld [wUndergroundNumEntrances], a
	ld hl, wWildNextBlocks + MAP_CONNECTION_PADDING_WIDTH * (WILDS_BUFFER_SIZE + 1)
	ld e, 0
.row
	ld d, 0
.column
	ld a, BANK(wWildNextBlocks)
	ldh [rWBK], a
	ld b, [hl]
	inc hl
	ld a, BANK(wWildOriginX)
	ldh [rWBK], a
	ld a, b
	cp WILDS_CLIFF_BLOCKS + WILDS_CLIFF_ENTRANCE
	jr z, .found
	cp WILDS_CLIFF_BLOCKS + NUM_WILDS_CLIFF_BLOCKS + WILDS_CLIFF_ENTRANCE
	jr z, .found
	cp WILDS_CLIFF_BLOCKS + NUM_WILDS_CLIFF_BLOCKS * 2 + WILDS_CLIFF_ENTRANCE
	jr z, .found
.next
	inc d
	ld a, d
	cp WILDS_AREA_SIZE
	jr nz, .column
	ld bc, WILDS_BUFFER_SIZE - WILDS_AREA_SIZE
	add hl, bc
	inc e
	ld a, e
	cp WILDS_AREA_SIZE
	jr nz, .row

; The cave that the player came from is always there, too.
	ld a, [wWildDungeonX]
	ld d, a
	ld a, [wWildDungeonY]
	ld e, a
	ld a, [wWildDungeonPage]
	call WildIsBlockNear
	ret nz
	ld a, [wWildDungeonX]
	ld hl, wWildOriginX
	sub [hl]
	cp WILDS_AREA_SIZE
	ret nc
	ld d, a
	ld a, [wWildDungeonY]
	ld hl, wWildOriginY
	sub [hl]
	cp WILDS_AREA_SIZE
	ret nc
	ld e, a
	ld a, [wUndergroundNumEntrances]
	and a
	jr z, .add_last
	ld b, a
	ld hl, wUndergroundEntrances
.check_loop
	ld a, [hli]
	cp d
	ld a, [hli]
	jr nz, .check_next
	cp e
	ret z
.check_next
	inc hl
	dec b
	jr nz, .check_loop
.add_last
	xor a
	jr .Add

.found
	call .IsFree
	call c, .Add
	jr .next

.IsFree:
; Return carry if neither Celebi's shrine nor the camp has replaced the block at d, e.
; Preserves a, de and hl.
	ld b, a
	push hl
	ld hl, wWildShrineX
	ld a, [hli]
	or [hl]
	jr z, .no_shrine
	ld a, [wWildOriginY]
	add e
	sub [hl]
	inc a
	cp 3
	jr nc, .no_shrine
	dec hl
	ld a, [wWildOriginX]
	add d
	sub [hl]
	inc a
	cp 3
	jr nc, .no_shrine
	push de
	ld d, [hl]
	inc hl
	ld e, [hl]
	ld a, [wWildShrinePage]
	call WildIsBlockNear
	pop de
	jr nz, .no_shrine
	pop hl
	ld a, b
	and a
	ret

.no_shrine
	pop hl
	ld a, [wMapNumber]
	cp MAP_WILDS_CAMP
	jr nz, .free
	ld a, d
	sub WILDS_CAMP_X - 3
	cp 6
	jr nc, .free
	ld a, e
	sub WILDS_CAMP_Y - 2
	cp 5
	jr nc, .free
	ld a, b
	and a
	ret

.free
	ld a, b
	scf
	ret

.Add:
; Add the entrance at d, e with block a. Preserves de and hl.
	push hl
	ld b, a
; NAVEL ROCK has its own maps.
	ld a, [wWildOriginX]
	add d
	ld hl, wWildNavelRock
	cp [hl]
	jr nz, .not_navel_rock
	inc hl
	ld a, [wWildOriginY]
	add e
	cp [hl]
	jr nz, .not_navel_rock
	push de
	ld e, [hl]
	dec hl
	ld d, [hl]
	ld a, [wWildNavelRockPage]
	call WildIsBlockNear
	pop de
	jr z, .done
.not_navel_rock
	ld hl, wUndergroundNumEntrances
	ld a, [hl]
	cp MAX_UNDERGROUND_ENTRANCES
	jr nc, .done
	inc [hl]
	ld c, a
	add a
	add c
	add LOW(wUndergroundEntrances)
	ld l, a
	adc HIGH(wUndergroundEntrances)
	sub l
	ld h, a
	ld a, d
	ld [hli], a
	ld a, e
	ld [hli], a
	ld [hl], b
.done
	pop hl
	ret

UndergroundGetLadder:
; Turn the block of an entrance at d, e into the one of its ladder. They keep some distance from
; the sides of the area, so that there's room for a tunnel.
	ld a, d
	cp 4
	jr nc, .not_left
	ld a, 4
.not_left
	cp 11
	jr c, .got_x
	ld a, 11
.got_x
	ld d, a
	ld a, e
	srl a
	add 4
	ld e, a
	ret

UndergroundFindLairs:
; Find the cells with the lairs that the player has heard of, and set wWildUndergroundLairs.
	xor a
	ld [wWildUndergroundLairs], a
	ld c, a
.loop
	ld b, 0
	ld hl, wWildLairs
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld d, a
	ld e, [hl]
	or e
	ld a, -1
	jr z, .got_cell
	push bc
	call .Find
	pop bc
	ld a, d
	swap a
	or e
.got_cell
	ld hl, wUndergroundLairCells
	add hl, bc
	ld [hl], a
	inc a
	jr z, .next
	push de
	call UndergroundGetPlayerCell
	pop hl
	ld a, d
	cp h
	jr nz, .next
	ld a, e
	cp l
	jr nz, .next
	ld hl, UndergroundLairMasks
	add hl, bc
	ld a, [wWildUndergroundLairs]
	or [hl]
	ld [wWildUndergroundLairs], a
.next
	inc c
	ld a, c
	cp NUM_UNDERGROUND_LAIRS
	jr nz, .loop
	ret

.Find:
; Return the closest cell to block d, e, the place of LAIR_* c, that has its biome, in d, e.
	ld hl, wWildLairPages
	add hl, bc
	ld a, [hl]
	call UndergroundGetCell
	ld a, d
	ld [wUndergroundCellX], a
	ld [wUndergroundLeft], a
	ld a, e
	ld [wUndergroundCellY], a
	ld [wUndergroundTop], a
	ld hl, .Biomes
	add hl, bc
	ld c, [hl]
	ld b, -1 ; distance
; Look at the 8x8 cells around it, which have all biomes.
	ld a, e
	add 3
	and %1111
	ld e, a
.row
	ld a, [wUndergroundCellX]
	add 3
	and %1111
	ld d, a
.cell
	ld a, d
	and e
	cp %1111
	jr z, .next_cell ; -1 would be no cell at all
	call UndergroundGetCellBiome
	cp c
	jr nz, .next_cell
	ld a, [wUndergroundCellX]
	sub d
	call .Distance
	ld l, a
	ld a, [wUndergroundCellY]
	sub e
	call .Distance
	add l
	cp b
	jr nc, .next_cell
	ld b, a
	ld a, d
	ld [wUndergroundLeft], a
	ld a, e
	ld [wUndergroundTop], a
.next_cell
	ld a, d
	dec a
	and %1111
	ld d, a
	ld a, [wUndergroundCellX]
	sub 5
	xor d
	and %1111
	jr nz, .cell
	ld a, e
	dec a
	and %1111
	ld e, a
	ld a, [wUndergroundCellY]
	sub 5
	xor e
	and %1111
	jr nz, .row
	ld a, [wUndergroundLeft]
	ld d, a
	ld a, [wUndergroundTop]
	ld e, a
	ret

.Distance:
; The world wraps around.
	and %1111
	cp 9
	ret c
	cpl
	add 16 + 1
	ret

.Biomes:
	table_width 1
	db UNDERGROUND_ICE     ; LAIR_ICE
	db UNDERGROUND_ROCK    ; LAIR_CAVE
	db UNDERGROUND_LAVA    ; LAIR_LAVA
	db UNDERGROUND_CRYSTAL ; LAIR_FAR
	assert_table_length NUM_UNDERGROUND_LAIRS

UndergroundLairMasks:
	db 1 << LAIR_ICE, 1 << LAIR_CAVE, 1 << LAIR_LAVA, 1 << LAIR_FAR

UndergroundForEachCell:
; Call hl for the cells in reach of the area, with the cell in d, e. wUndergroundLeft and Top are
; the coordinates of its first corner in wWildGenRows; they may be negative.
	ld a, l
	ld [wUndergroundCallback], a
	ld a, h
	ld [wUndergroundCallback + 1], a
	call UndergroundGetFirstCell
	ld a, e
	ld [wUndergroundCellY], a
	ld a, [wWildGenY]
	call .GetStart
	ld [wUndergroundTop], a
	ld b, UNDERGROUND_CELLS_IN_REACH
.row
	push bc
	call UndergroundGetFirstCell
	ld a, d
	ld [wUndergroundCellX], a
	ld a, [wWildGenX]
	call .GetStart
	ld [wUndergroundLeft], a
	ld b, UNDERGROUND_CELLS_IN_REACH
.column
	push bc
	ld a, [wUndergroundCellX]
	ld d, a
	ld a, [wUndergroundCellY]
	ld e, a
	ld hl, wUndergroundCallback
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call _hl_
	pop bc
	ld hl, wUndergroundLeft
	call .Next
	dec b
	jr nz, .column
	ld hl, wUndergroundTop
	call .Next
	pop bc
	dec b
	jr nz, .row
	ret

.GetStart:
	and UNDERGROUND_CELL_SIZE - 1
	cpl
	inc a
	ret

.Next:
	ld a, [hl]
	add UNDERGROUND_CELL_SIZE
	ld [hli], a
	inc hl
	assert wUndergroundLeft + 2 == wUndergroundCellX && wUndergroundTop + 2 == wUndergroundCellY
	ld a, [hl]
	inc a
	and %1111
	ld [hl], a
	ret

UndergroundDigTunnels:
; Start UNDERGROUND_FEATURES with the tunnels that aren't between two cells.
	ld hl, wWildGenRows + UNDERGROUND_TUNNELS
	ld de, wWildGenRows + UNDERGROUND_FEATURES
	ld a, [wWildGenSize]
	ld b, a
.row
	push hl
	push de
	ld a, [wWildGenSize]
	ld c, a
.column
	ld a, [hli]
	sub UNDERGROUND_TUNNEL
	cp UNDERGROUND_TUNNEL_WIDTH
	sbc a
	and 1 << UNDERGROUND_OPEN_F
	ld [de], a
	inc de
	dec c
	jr nz, .column
	pop de
	pop hl
	ld a, l
	add WILDS_ROW_STRIDE
	ld l, a
	ld e, UNDERGROUND_FEATURES
	jr nc, .no_carry
	inc h
	jr .got_row
.no_carry
	set 7, e
.got_row
	ld d, h
	dec b
	jr nz, .row
	ret

UndergroundDigCell:
; Dig the room of cell d, e, the paths in it, and the tunnels to its neighbors on the left and above.
	ld a, [wUndergroundLeft]
	call .IsInReach
	jp nc, .tunnels
	ld a, [wUndergroundTop]
	call .IsInReach
	jp nc, .tunnels
	call UndergroundGetCavern
	ld b, a
	ld a, c
	ld [wUndergroundSide], a
	ld c, b
	ld b, 0
	ld hl, .PoolLevels
	add hl, bc
	ld a, [hl]
	ld [wUndergroundPoolLevel], a
	ld hl, .GrassLevels
	add hl, bc
	ld a, [hl]
	ld [wUndergroundGrassLevel], a
	ld hl, .LightLevels
	add hl, bc
	ld a, [hl]
	ld [wUndergroundLightLevel], a

; the first blob
	ld c, UNDERGROUND_HASH_ROOM
	call UndergroundHash
	ld b, a
	and %111
	add UNDERGROUND_ROOM_X
	ld [wUndergroundBlob1X], a
	ld a, b
	rrca
	rrca
	rrca
	and %111
	add UNDERGROUND_ROOM_X
	ld [wUndergroundBlob1Y], a
	ld c, UNDERGROUND_HASH_ROOM2
	call UndergroundHash
	ld b, a
	swap a
	rrca
	and %111
	add LOW(.Sizes)
	ld l, a
	adc HIGH(.Sizes)
	sub l
	ld h, a
	ld a, [hl]
	ld [wUndergroundBlob1Size], a
; the second one
	ld a, b
	and %111
	add a
	add LOW(.Offsets)
	ld l, a
	adc HIGH(.Offsets)
	sub l
	ld h, a
	ld a, [wUndergroundBlob1X]
	add [hl]
	ld [wUndergroundBlob2X], a
	inc hl
	ld a, [wUndergroundBlob1Y]
	add [hl]
	ld [wUndergroundBlob2Y], a
; It has a size from 4 to 7.
	srl b
	ld a, b
	and %1100
	cpl
	add UNDERGROUND_BLOB_SIZE 4 + 1
	ld [wUndergroundBlob2Size], a
	call .GetLimits
	push de
	call .DigRoom
	pop de

; Paths go through the middle in the shape of an H, which may lie on its side.
	push de
	ld c, UNDERGROUND_HASH_PATHS
	call UndergroundHash
	and $80
	ld [wUndergroundFlipped], a
	lb de, 12, 12
	ld b, 9
.path_loop
	push de
	call .DigPath
	ld e, 20
	call .DigPath
	pop de
	push de
	ld e, d
	ld d, 16
	call .DigPath
	pop de
	inc d
	dec b
	jr nz, .path_loop
; Make room for what's in the corners of the middle.
	ld hl, .FeatureCorners
.feature_row
	ld a, [hli]
	ld e, a
	and a
	jr z, .features_done
	push hl
	ld hl, .FeatureCorners
.feature_column
	ld a, [hli]
	ld d, a
	and a
	jr z, .feature_row_done
	push hl
	call .DigPath
	pop hl
	jr .feature_column
.feature_row_done
	pop hl
	jr .feature_row
.features_done
	pop de

.tunnels
	ld a, [wUndergroundLeft]
	ld b, a
	ld a, [wUndergroundTop]
	ld c, a
	push bc
	call .IsTunnelInReach
	ld a, 0
	call c, UndergroundDigEdge
	pop bc
	ld a, b
	ld b, c
	ld c, a
	call .IsTunnelInReach
	ret nc
	ld a, 1
	jp UndergroundDigEdge

.IsTunnelInReach:
; Return carry if a tunnel with its middle at b, in the cell that starts at c in the other axis, may
; be in wWildGenRows.
	ld a, b
	add UNDERGROUND_CELL_SIZE / 2
	cp UNDERGROUND_CORNERS + UNDERGROUND_CELL_SIZE
	ret nc
	ld a, c
.IsInReach:
; Return carry if any part of a cell that starts at a is.
	add UNDERGROUND_CELL_SIZE - 1
	cp UNDERGROUND_CORNERS + UNDERGROUND_CELL_SIZE - 1
	ret

.GetRange:
; Leave out what's not in wWildGenRows from the range b to c of a cell that starts at a.
; Return no carry if there is nothing left.
	ld e, a
	ld a, [wWildGenSize]
	sub e
	cp c
	jr nc, .got_end
	ld c, a
.got_end
	xor a
	sub e
	bit 7, a
	jr nz, .got_start
	cp b
	jr c, .got_start
	ld b, a
.got_start
	ld a, b
	cp c
	ret

.GetLimits:
; Set the limits of the room. A giant cavern has no wall at the side of its other half. It has a
; blob of the same size in both cells, and one more right between them. In the primeval cave,
; that's the corner between all four, and the blob is much larger.
	ld hl, wUndergroundSide
	lb bc, UNDERGROUND_BIOME_START, UNDERGROUND_BIOME_END
	bit UNDERGROUND_OPEN_LEFT_F, [hl]
	jr z, .not_left
	ld b, 0
.not_left
	bit UNDERGROUND_OPEN_RIGHT_F, [hl]
	jr z, .not_right
	ld c, UNDERGROUND_CELL_SIZE
.not_right
	ld a, b
	ld [wUndergroundStartX], a
	ld a, c
	ld [wUndergroundEndX], a
	lb bc, UNDERGROUND_BIOME_START, UNDERGROUND_BIOME_END
	bit UNDERGROUND_OPEN_UP_F, [hl]
	jr z, .not_up
	ld b, 0
.not_up
	bit UNDERGROUND_OPEN_DOWN_F, [hl]
	jr z, .not_down
	ld c, UNDERGROUND_CELL_SIZE
.not_down
	ld a, b
	ld [wUndergroundStartY], a
	ld a, c
	ld [wUndergroundEndY], a
	ld a, [hl]
	and a
	ret z

	ld a, UNDERGROUND_BLOB_SIZE UNDERGROUND_CAVERN_SIZE
	ld [wUndergroundBlob1Size], a
	ld [wUndergroundBlob2Size], a
	lb bc, UNDERGROUND_CELL_SIZE / 2, UNDERGROUND_CELL_SIZE / 2
	ld a, [hl]
	and 1 << UNDERGROUND_OPEN_LEFT_F | 1 << UNDERGROUND_OPEN_RIGHT_F
	jr z, .got_middle_x
	ld b, 0
	bit UNDERGROUND_OPEN_LEFT_F, a
	jr nz, .got_middle_x
	ld b, UNDERGROUND_CELL_SIZE
.got_middle_x
	ld a, [hl]
	and 1 << UNDERGROUND_OPEN_UP_F | 1 << UNDERGROUND_OPEN_DOWN_F
	jr z, .got_middle_y
	ld c, 0
	bit UNDERGROUND_OPEN_UP_F, a
	jr nz, .got_middle_y
	ld c, UNDERGROUND_CELL_SIZE
.got_middle_y
; Is it open at two sides?
	ld a, [hl]
	dec a
	and [hl]
	jr z, .got_middle
	ld a, LOW(UNDERGROUND_BLOB_SIZE UNDERGROUND_PRIMAL_SIZE)
	ld [wUndergroundBlob2Size], a
.got_middle
	ld a, b
	ld [wUndergroundBlob2X], a
	ld a, c
	ld [wUndergroundBlob2Y], a
	ret

.DigPath:
; Dig corner d, e of the cell. Preserves bc and de.
	push de
	push bc
	ld a, [wUndergroundFlipped]
	and a
	jr z, .not_flipped
	ld a, d
	ld d, e
	ld e, a
.not_flipped
	ld a, [wUndergroundLeft]
	add d
	ld d, a
	ld a, [wUndergroundTop]
	add e
	ld e, a
	ld b, UNDERGROUND_DUG_PATH
	call UndergroundDig
	pop bc
	pop de
	ret

.FeatureCorners:
	db 14, 15, 17, 18, 0 ; around the blocks of UndergroundPlaceFeature

.PoolLevels:
; Corners with a wetness from this value up are in a pool.
	table_width 1
	db 90 ; UNDERGROUND_ROCK
	db 80 ; UNDERGROUND_ICE
	db 78 ; UNDERGROUND_LAVA
	db 86 ; UNDERGROUND_JUNGLE
	db 58 ; UNDERGROUND_SPRING
	db 92 ; UNDERGROUND_DESERT
	db 86 ; UNDERGROUND_CRYSTAL
	db 74 ; UNDERGROUND_SWAMP
	db 58 ; UNDERGROUND_PRIMAL
	db 72 ; UNDERGROUND_ACID
	assert_table_length NUM_UNDERGROUND_BIOMES

.GrassLevels:
; Corners below this value have tall grass.
	table_width 1
	db 34 ; UNDERGROUND_ROCK
	db 40 ; UNDERGROUND_ICE
	db 30 ; UNDERGROUND_LAVA
	db 62 ; UNDERGROUND_JUNGLE
	db 40 ; UNDERGROUND_SPRING
	db 40 ; UNDERGROUND_DESERT
	db 34 ; UNDERGROUND_CRYSTAL
	db 58 ; UNDERGROUND_SWAMP
	db 46 ; UNDERGROUND_PRIMAL
	db 34 ; UNDERGROUND_ACID
	assert_table_length NUM_UNDERGROUND_BIOMES

.LightLevels:
; Light falls on corners with a shape below this value. More of them if there's much grass and water,
; because it only reaches bare ground.
	table_width 1
	db  70 ; UNDERGROUND_ROCK
	db  70 ; UNDERGROUND_ICE
	db  70 ; UNDERGROUND_LAVA
	db 100 ; UNDERGROUND_JUNGLE
	db  84 ; UNDERGROUND_SPRING
	db  66 ; UNDERGROUND_DESERT
	db  70 ; UNDERGROUND_CRYSTAL
	db  80 ; UNDERGROUND_SWAMP
	db  76 ; UNDERGROUND_PRIMAL
	db  70 ; UNDERGROUND_ACID
	assert_table_length NUM_UNDERGROUND_BIOMES

.Sizes:
	db UNDERGROUND_BLOB_SIZE 5
	db UNDERGROUND_BLOB_SIZE 6
	db UNDERGROUND_BLOB_SIZE 7
	db UNDERGROUND_BLOB_SIZE 8
	db UNDERGROUND_BLOB_SIZE 8
	db UNDERGROUND_BLOB_SIZE 9
	db UNDERGROUND_BLOB_SIZE 10
	db UNDERGROUND_BLOB_SIZE 10

.Offsets:
	db  5,  0
	db  4,  4
	db  0,  5
	db -4,  4
	db -5,  0
	db -4, -4
	db  0, -5
	db  4, -4

.DigRoom:
; Go through all corners of the biome that are in wWildGenRows.
	ld hl, wUndergroundStartX
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ld a, [wUndergroundLeft]
	call .GetRange
	ret nc
	ld [hl], c ; wUndergroundEndX
	ld a, b
	ld [wUndergroundFirstX], a
	inc hl
	ld a, [hli] ; wUndergroundStartY
	ld b, a
	ld c, [hl]
	ld a, [wUndergroundTop]
	call .GetRange
	ret nc
	ld [hl], c ; wUndergroundEndY
	ld a, b
.room_row
	ld [wUndergroundY], a
	ld b, a
	call .GetMarginY
	ld [wUndergroundMargin], a
	ld a, [wUndergroundTop]
	add b
	call UndergroundGetRow
	ld a, l
	ld [wUndergroundRow], a
	ld a, h
	ld [wUndergroundRow + 1], a
	ld a, [wUndergroundBlob1Y]
	sub b
	call UndergroundAbsolute
	ld [wUndergroundBlob1DistanceY], a
	ld a, [wUndergroundBlob2Y]
	sub b
	call UndergroundAbsolute
	ld [wUndergroundBlob2DistanceY], a
	ld a, [wUndergroundFirstX]
	ld c, a
.room_column
	ld a, [wUndergroundLeft]
	add c
	ld hl, wUndergroundRow
	add [hl]
	inc hl
	ld h, [hl]
	ld l, a
	push hl

; d = distance to the edge of the closer blob
	ld hl, wUndergroundBlob1X
	call .GetDistance
	ld d, a
	call .GetDistance
	cp d
	jr nc, .got_distance
	ld d, a
.got_distance
	pop hl
; Most of them are too far away from both.
	assert UNDERGROUND_ROOM_EDGE <= UNDERGROUND_BIOME_EDGE
	ld a, d
	cp UNDERGROUND_BIOME_EDGE
	jp nc, .next_column
	ld e, 0 ; new features
; The rooms keep one more block of distance from the edges at the left and the top.
	ld a, c
	cp UNDERGROUND_BIOME_START
	jr z, .not_open_x
.check_y
	ld a, [wUndergroundY]
	cp UNDERGROUND_BIOME_START
	jr nz, .check_shape
	ld a, [wUndergroundStartY]
	and a
	jr nz, .not_open
	jr .check_shape
.not_open_x
	ld a, [wUndergroundStartX]
	and a
	jr z, .check_y
	jr .not_open
.check_shape
	ld a, [hl] ; UNDERGROUND_SHAPE
	srl a
	srl a
	srl a
	ld b, a
	srl a
	add b
	add d
	cp UNDERGROUND_ROOM_EDGE
	jr nc, .not_open
	set UNDERGROUND_OPEN_F, e
.not_open
	ld a, l
	add UNDERGROUND_PLANTS - UNDERGROUND_SHAPE
	ld l, a
	ld b, [hl]
	ld a, b
	cp UNDERGROUND_PILLAR
	jr c, .no_pillar
	res UNDERGROUND_OPEN_F, e
.no_pillar
	push bc
	call .CheckBiome
	pop bc
	jr nc, .not_biome
	set UNDERGROUND_BIOME_F, e
	ld a, [wUndergroundGrassLevel]
	dec a
	cp b
	jr c, .no_grass
	set UNDERGROUND_GRASS_F, e
.no_grass
	ld a, b
	cp UNDERGROUND_LIGHT_PLANTS
	jr c, .no_light
	ld a, l
	sub UNDERGROUND_PLANTS - UNDERGROUND_SHAPE
	ld l, a
	ld a, [wUndergroundLightLevel]
	dec a
	cp [hl]
	jr c, .no_light_here
	set UNDERGROUND_SMOOTH_F, e
.no_light_here
	ld a, l
	add UNDERGROUND_PLANTS - UNDERGROUND_SHAPE
	ld l, a
.no_light
	ld a, l
	add UNDERGROUND_WETNESS - UNDERGROUND_PLANTS
	ld l, a
	ld a, [wUndergroundPoolLevel]
	dec a
	cp [hl]
	jr nc, .no_pool
	call .CheckPool
	jr nc, .no_pool
	set UNDERGROUND_POOL_F, e
.no_pool
; Tell UndergroundDigPits if this isn't just ground.
	ld a, e
	xor 1 << UNDERGROUND_OPEN_F
	and 1 << UNDERGROUND_OPEN_F | 1 << UNDERGROUND_POOL_F
	ld [hl], a
	ld a, l
	add UNDERGROUND_PLANTS - UNDERGROUND_WETNESS
	ld l, a
.not_biome
	ld a, l
	add UNDERGROUND_FEATURES - UNDERGROUND_PLANTS
	ld l, a
	ld a, [hl]
	or e
	ld [hl], a

.next_column
	inc c
	ld a, [wUndergroundEndX]
	cp c
	jp nz, .room_column
	ld a, [wUndergroundY]
	inc a
	ld hl, wUndergroundEndY
	cp [hl]
	jp nz, .room_row
	ret

.CheckBiome:
; Return carry if the corner in column c, with UNDERGROUND_PLANTS at hl and distance d, is in the
; biome. Its edge is as rough as the one of the room, so it doesn't end in a straight line.
	ld a, l
	sub UNDERGROUND_PLANTS - UNDERGROUND_SHAPE
	ld l, a
	ld b, [hl]
	add UNDERGROUND_PLANTS - UNDERGROUND_SHAPE
	ld l, a
	ld a, c
	call .GetMarginX
	ld c, a
	ld a, b
	swap a
	rrca
	and UNDERGROUND_BIOME_INSETS
	add UNDERGROUND_BIOME_START - 1
	cp c
	ret nc
	push hl
	ld hl, wUndergroundMargin
	cp [hl]
	pop hl
	ret nc
	ld a, b
	srl a
	srl a
	srl a
	add d
	cp UNDERGROUND_BIOME_EDGE
	ret

.CheckPool:
; Return carry if a pool can be in column c, with UNDERGROUND_WETNESS at hl and distance d. They
; keep away from the edge of the biome, because the rock around it has no water. Preserves de and hl.
	ld a, c
	call .GetMarginX
	cp UNDERGROUND_POOL_START
	ccf
	ret nc
	ld a, [wUndergroundMargin]
	cp UNDERGROUND_POOL_START
	ccf
	ret nc
	push hl
	ld a, l
	sub UNDERGROUND_WETNESS - UNDERGROUND_SHAPE
	ld l, a
	ld a, [hl]
	pop hl
	srl a
	srl a
	srl a
	add d
	cp UNDERGROUND_POOL_EDGE
	ret

.GetMarginX:
; Return how far coordinate a is from the closer side of the cell that has a wall. Preserves all
; other registers.
	push hl
	ld hl, wUndergroundSide
	bit UNDERGROUND_OPEN_LEFT_F, [hl]
	jr nz, .from_end
	bit UNDERGROUND_OPEN_RIGHT_F, [hl]
	jr .check_end

.GetMarginY:
	push hl
	ld hl, wUndergroundSide
	bit UNDERGROUND_OPEN_UP_F, [hl]
	jr nz, .from_end
	bit UNDERGROUND_OPEN_DOWN_F, [hl]
.check_end
	pop hl
	ret nz
	cp UNDERGROUND_CELL_SIZE / 2
	ret c
	jr .invert

.from_end
	pop hl
.invert
	cpl
	add UNDERGROUND_CELL_SIZE ; - 1 - a
	ret

.GetDistance:
; Return the distance of column c from the blob at hl, and point hl to the next one:
; (longer axis * 2 + shorter axis) * 2 + size, or 0 if that's less
	ld a, [hli]
	sub c
	jr nc, .positive
	cpl
	inc a
.positive
	cp [hl]
	jr c, .higher
	add a
	add [hl]
	jr .got_sum
.higher
	ld e, a
	ld a, [hl]
	add a
	add e
.got_sum
	add a
	inc hl
	bit 7, [hl]
	jr nz, .large
	add [hl]
	inc hl
	ret

.large
	add [hl]
	inc hl
	ret c
	xor a
	ret

UndergroundAbsolute:
	bit 7, a
	ret z
	cpl
	inc a
	ret

UndergroundGetRow:
; Point hl to row a of wWildGenRows. Preserves bc and de.
	assert LOW(wWildGenRows) == 0 && WILDS_ROW_STRIDE == $80
	srl a
	ld h, a
	ld a, 0
	rra
	ld l, a
	ld a, h
	add HIGH(wWildGenRows)
	ld h, a
	ret

UndergroundDig:
; Set the bits b of corner d, e, if that's in wWildGenRows. Preserves bc and de.
	ld a, d
	cp UNDERGROUND_CORNERS
	ret nc
	ld a, e
	cp UNDERGROUND_CORNERS
	ret nc
	call UndergroundGetRow
	ld a, l
	add d
	add UNDERGROUND_FEATURES
	ld l, a
	ld a, [hl]
	or b
	ld [hl], a
	ret

UndergroundDigEdge:
; Dig the tunnel from cell d, e to the one at its left (a = 0) or above it (a = 1), if there is one.
; Preserves de.
	ld [wUndergroundAxis], a
	ld b, a
; One of the two is always there, except for the first cell. The cells at the left side and the top
; of the world only have it to the side where that leads to the first one.
	ld a, d
	or e
	jr z, .maybe
	ld a, d
	and a
	ld a, 1
	jr z, .got_axis
	ld a, e
	and a
	jr z, .got_axis
	ld c, UNDERGROUND_HASH_TREE
	call UndergroundHash
	and 1
.got_axis
	cp b
	ld a, UNDERGROUND_HASH_EDGE
	jr z, .always
.maybe
	ld a, UNDERGROUND_HASH_EDGE
	add b
	ld c, a
	call UndergroundHash
	cp UNDERGROUND_NO_EDGE_HASH
	ret c
	jr .got_edge
.always
	add b
	ld c, a
	call UndergroundHash
.got_edge
	and $f
	add 8
	ld [wUndergroundCrossing], a
	ld a, UNDERGROUND_HASH_CURVE
	add b
	ld c, a
	call UndergroundHash
	push de
	push af
	ld b, 1
	call .DigCurve
	pop af
	rrca
	rrca
	ld b, -1
	call .DigCurve
	pop de
	ret

.DigCurve:
; Dig from the edge to the center, into direction b. a & 3 = shape
	and %11
	ld c, a
	ld a, b
	ld [wUndergroundDirection], a
	ld a, c
	swap a
	add c ; * 17
	add LOW(.Curves)
	ld l, a
	adc HIGH(.Curves)
	sub l
	ld h, a
	ld a, l
	ld [wUndergroundCurve], a
	ld a, h
	ld [wUndergroundCurve + 1], a

	ld a, [wUndergroundAxis]
	and a
	ld a, [wUndergroundLeft]
	ld b, a
	ld a, [wUndergroundTop]
	ld c, a
	jr z, .got_axis_start
	ld b, a
	ld a, [wUndergroundLeft]
	ld c, a
.got_axis_start
	ld a, b
	ld [wUndergroundAlong], a
	ld a, c
	ld [wUndergroundAcross], a

; a straight line from the crossing to the middle, in 1/16
	ld a, [wUndergroundCrossing]
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld c, a
	ld a, 16
	sub c
	ld [wUndergroundSlope], a
	ld b, 17
.step
	push hl
	ld a, l
	and $f0
	or h
	swap a
	ld c, a
	ld hl, wUndergroundCurve
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, c
	add [hl]
	inc hl
	ld c, a
	ld a, l
	ld [wUndergroundCurve], a
	ld a, h
	ld [wUndergroundCurve + 1], a
	ld a, b
	cp 17
	jr nz, .not_first
	ld a, c
	ld [wUndergroundPrevious], a
.not_first
	push bc
	call .DigStep
	pop bc
	ld a, c
	ld [wUndergroundPrevious], a
	ld hl, wUndergroundAlong
	ld a, [wUndergroundDirection]
	add [hl]
	ld [hl], a
	pop hl
	ld a, [wUndergroundSlope]
	ld e, a
	rla
	sbc a
	ld d, a
	add hl, de
	dec b
	jr nz, .step
	ret

.DigStep:
; Dig from the previous height to c.
	ld a, [wUndergroundAlong]
	cp UNDERGROUND_CORNERS
	ret nc
	ld d, a
	ld a, [wUndergroundPrevious]
	ld b, a
	sub c
	jr nc, .got_length
; Start with the smaller one.
	cpl
	inc a
	ld c, b
.got_length
	inc a
	ld b, a
	ld a, [wUndergroundAcross]
	add c
	ld e, a
.dig_loop
	push bc
	ld b, UNDERGROUND_DUG_PATH
	call .Dig
	inc e
	ld b, 1 << UNDERGROUND_OPEN_F
	call .Dig
	pop bc
	dec b
	jr nz, .dig_loop
	ret

.Dig:
	ld a, [wUndergroundAxis]
	and a
	jp z, UndergroundDig
	push de
	ld a, d
	ld d, e
	ld e, a
	call UndergroundDig
	pop de
	ret

.Curves:
; how far the tunnel is from a straight line, at every step from the edge to the center
	table_width 17
	db 0,  1,  1,  2,  2,  2,  1,  1,  0, -1, -1, -2, -2, -2, -1, -1,  0
	db 0, -1, -2, -2, -3, -3, -3, -2, -2, -1, -1,  0,  1,  1,  1,  1,  0
	db 0,  0,  1,  2,  3,  3,  3,  3,  2,  2,  1,  1,  0,  0, -1, -1,  0
	db 0, -1, -1, -1,  0,  0,  1,  2,  2,  3,  3,  2,  2,  1,  1,  0,  0
	assert_table_length 4

UndergroundTrimPools:
; Pools keep some distance from paths, there are no walls around them, and every part of them is at
; least two corners wide, so there are no puddles. This only depends on the corners right next to
; each other: areas have to agree about the blocks that are visible from both of them.
; Outside of wWildGenRows, everything counts as a part of a pool.
	ld hl, wWildGenRows + UNDERGROUND_FEATURES - 1
	ld b, UNDERGROUND_CORNERS
	ld a, 1 << UNDERGROUND_POOL_F
.sides_loop
	ld [hl], a
	ld de, UNDERGROUND_CORNERS + 1
	add hl, de
	ld [hli], a ; UNDERGROUND_ROW_END
	ld [hl], a ; UNDERGROUND_HAS_POOL
	ld de, WILDS_ROW_STRIDE - (UNDERGROUND_CORNERS + 2)
	add hl, de
	dec b
	jr nz, .sides_loop

	ld hl, .RemoveBlocked
	call .ForEachPoolCorner
	ld hl, .OpenAround
	call .ForEachPoolCorner
; Mark the corners that are part of a square of four in a pool.
	ld hl, .Mark
	call .ForEachPoolCorner
	ld hl, .RemoveUnmarked
	; fallthrough

.ForEachPoolCorner:
; Call hl for all corners of pools, with the corner in hl and its row in e.
	ld a, l
	ld [wUndergroundCallback], a
	ld a, h
	ld [wUndergroundCallback + 1], a
	ld e, 0
.pool_row
	ld a, e
	call UndergroundGetRow
; Skip the row if there were none the last time.
	ld a, l
	add UNDERGROUND_HAS_POOL
	ld l, a
	ld a, [hl]
	and a
	jr z, .next_pool_row
	ld [hl], 0
	ld a, l
	sub UNDERGROUND_HAS_POOL - UNDERGROUND_FEATURES
	ld l, a
	ld d, UNDERGROUND_CORNERS
.pool_column
	bit UNDERGROUND_POOL_F, [hl]
	jr z, .next_pool_corner
	push hl
	ld a, l
	or WILDS_ROW_STRIDE - 1
	ld l, a
	dec l
	assert UNDERGROUND_HAS_POOL == WILDS_ROW_STRIDE - 2
	ld [hl], 1
	pop hl
	push hl
	ld b, h
	ld c, l
	ld hl, wUndergroundCallback
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call _hl_
	pop hl
.next_pool_corner
	inc l
	dec d
	jr nz, .pool_column
.next_pool_row
	inc e
	ld a, e
	cp UNDERGROUND_CORNERS
	jr nz, .pool_row
	ret

.RemoveBlocked:
	ld h, b
	ld l, c
	ld a, [hl]
	and UNDERGROUND_DUG_PATH
	cp 1 << UNDERGROUND_OPEN_F
	ret z
	res UNDERGROUND_POOL_F, [hl]
	ret

.OpenAround:
	ld h, b
	ld l, c
	call .OpenThree
	ld a, e
	and a
	jr z, .no_row_above
	push hl
	ld bc, -WILDS_ROW_STRIDE
	add hl, bc
	call .OpenThree
	pop hl
.no_row_above
	ld a, e
	cp UNDERGROUND_CORNERS - 1
	ret z
	ld bc, WILDS_ROW_STRIDE
	add hl, bc
	; fallthrough

.OpenThree:
; Open the corner at hl, and the ones to its left and right. Preserves hl.
	dec hl
	set UNDERGROUND_OPEN_F, [hl]
	inc hl
	set UNDERGROUND_OPEN_F, [hl]
	inc hl
	set UNDERGROUND_OPEN_F, [hl]
	dec hl
	ret

.RemoveUnmarked:
	ld h, b
	ld l, c
	bit UNDERGROUND_KEEP_F, [hl]
	ret nz
	res UNDERGROUND_POOL_F, [hl]
	ret

.Mark:
	push de
	ld h, b
	ld l, c
	call .GetPairs
	ld d, a
	ld a, e
	and a
	ld a, %11
	jr z, .got_pairs_above
	push hl
	ld bc, -WILDS_ROW_STRIDE
	add hl, bc
	call .GetPairs
	pop hl
.got_pairs_above
	ld b, a
	ld a, e
	cp UNDERGROUND_CORNERS - 1
	ld a, %11
	jr z, .got_pairs_below
	push hl
	push bc
	ld bc, WILDS_ROW_STRIDE
	add hl, bc
	pop bc
	call .GetPairs
	pop hl
.got_pairs_below
	or b
	and d
	pop de
	ret z
	set UNDERGROUND_KEEP_F, [hl]
	ret

.GetPairs:
; Return in a if the corner at hl is in a pool together with the one at its left (bit 0) and at its
; right (bit 1).
	xor a
	bit UNDERGROUND_POOL_F, [hl]
	ret z
	dec hl
	bit UNDERGROUND_POOL_F, [hl]
	jr z, .not_left
	or 1 << 0
.not_left
	inc hl
	inc hl
	bit UNDERGROUND_POOL_F, [hl]
	dec hl
	ret z
	or 1 << 1
	ret

UndergroundDigLadders:
; Connect all ladders with the closest path of their cell.
	ld a, [wUndergroundNumEntrances]
	and a
	ret z
	ld b, a
	ld hl, wUndergroundEntrances
.loop
	push bc
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld e, a
	inc hl
	push hl
	call UndergroundGetLadder
	call .Dig
	inc d
	call .Dig
	inc e
	call .Dig
	dec d
	call .Dig
	dec e

; Go diagonally as far as possible.
	ld a, [wWildGenX]
	call .GetPath
	ld b, a
	ld a, [wWildGenY]
	call .GetPath
	ld c, a
.step
	ld a, d
	cp b
	jr z, .got_x
	call .StepA
	ld d, a
	call .Dig
.got_x
	ld a, e
	cp c
	jr z, .got_y
	call .StepA
	ld e, a
	call .Dig
	jr .step
.got_y
	ld a, d
	cp b
	jr nz, .step
	pop hl
	pop bc
	dec b
	jr nz, .loop
	ret

.StepA:
; Move a towards what it was compared to.
	jr c, .up
	dec a
	ret
.up
	inc a
	ret

.GetPath:
; Return the coordinate of the paths in the area that has world coordinate a.
	add UNDERGROUND_MARGIN
	and WILDS_AREA_SIZE
	ld a, 12
	ret z
	ld a, 20 - WILDS_AREA_SIZE
	ret

.Dig:
; Dig corner d, e of the area. Preserves bc and de.
	push bc
	push de
	ld a, d
	add UNDERGROUND_MARGIN
	ld d, a
	ld a, e
	add UNDERGROUND_MARGIN
	ld e, a
	ld b, UNDERGROUND_DUG_PATH
	call UndergroundDig
	res UNDERGROUND_POOL_F, [hl]
	pop de
	pop bc
	ret

UndergroundDigPits:
; Pits are made of squares of 2x2 corners, and only have bare ground and grass around them. Blocks where only
; the bottom right corner is in a pit have stairs. The upper left corner of a pit is such a block, and there's
; ground above it. The only other thing that it can be is a block where another pit is at its upper left corner,
; and those have stairs that connect both.

; Areas have to agree about all the blocks that are in both of them, because those stay when the player moves on.
; So a square and the corners that it changes can only depend on corners that every area with it knows. The ones
; at UNDERGROUND_UNKNOWN_PIT would need the corners after the last ones in the area to the left or above.

	ld b, ~(1 << UNDERGROUND_PIT_START_F)
	call .ClearFlag
	ld hl, .FindInCell
	call UndergroundForEachCell
	ld b, ~(1 << UNDERGROUND_PIT_F)
	call .ClearFlag

; Now dig them.
	ld e, 1
.dig_row
	ld a, e
	call UndergroundGetRow
	ld a, l
	add UNDERGROUND_FEATURES + 1
	ld l, a
	ld d, 1
.dig_column
	bit UNDERGROUND_PIT_START_F, [hl]
	call nz, .Dig
	inc l
	inc l
	inc d
	inc d
	ld a, d
	cp UNDERGROUND_CORNERS
	jr c, .dig_column
	inc e
	inc e
	ld a, e
	cp UNDERGROUND_CORNERS
	jr c, .dig_row
	ret

.ClearFlag:
; Only keep the flags in b.
	ld e, UNDERGROUND_CORNERS - 1
.clear_row
	ld a, e
	call UndergroundGetRow
	ld a, l
	add UNDERGROUND_FEATURES
	ld l, a
	ld d, UNDERGROUND_CORNERS
.clear_column
	ld a, [hl]
	and b
	ld [hli], a
	dec d
	jr nz, .clear_column
	dec e
	bit 7, e
	jr z, .clear_row
	ret

.Dig:
; Preserves de and hl.
	push de
	push hl
; Nothing can be in the way above the stairs.
	ld bc, -WILDS_ROW_STRIDE - 1
	add hl, bc
	set UNDERGROUND_PATH_F, [hl]
	inc l
	set UNDERGROUND_PATH_F, [hl]
	inc l
	set UNDERGROUND_PATH_F, [hl]
	ld bc, WILDS_ROW_STRIDE - 2
	add hl, bc
	call .DigTwo
	call .DigTwo
	pop hl
	pop de
	ret

.DigTwo:
	set UNDERGROUND_PATH_F, [hl]
rept 2
	inc l
	set UNDERGROUND_PATH_F, [hl]
	set UNDERGROUND_PIT_F, [hl]
endr
	add hl, bc
	ret

.FindInCell:
; Set UNDERGROUND_PIT_START_F for the squares in cell d, e that have ground around them.
	call UndergroundGetCavern
	cp UNDERGROUND_PRIMAL
	ret z
	ld a, c
	and a
	ret z
	ld a, [wUndergroundTop]
	call .GetLimits
	ret nc
	ld e, b
	ld a, c
	ld [wUndergroundY], a ; the end
	ld a, [wUndergroundLeft]
	call .GetLimits
	ret nc
	ld a, c
	ld [wUndergroundX], a
.find_row
	ld a, e
	and WILDS_AREA_SIZE - 1
	cp UNDERGROUND_UNKNOWN_PIT
	jr z, .next_square_row
	ld d, b
	ld a, e
	call UndergroundGetRow
	ld a, l
	add d
	add UNDERGROUND_FEATURES
	ld l, a
	push bc
.find_column
	ld a, d
	and WILDS_AREA_SIZE - 1
	cp UNDERGROUND_UNKNOWN_PIT
	jr z, .next_square
	push hl
	call .IsGround
	pop hl
	jr nz, .next_square
	set UNDERGROUND_PIT_START_F, [hl]
.next_square
	inc l
	inc l
	inc d
	inc d
	ld a, [wUndergroundX]
	cp d
	jr z, .found_row
	jr nc, .find_column
.found_row
	pop bc
.next_square_row
	inc e
	inc e
	ld a, [wUndergroundY]
	cp e
	ret z
	jr nc, .find_row
	ret

.GetLimits:
; Return the first odd coordinate in b, and where to stop in c, for a cell that starts at a. Return carry if there
; are any.
	bit 7, a
	jr z, .starts_inside
	add UNDERGROUND_CELL_SIZE
	ld c, a
	ld b, 1
	cp b
	jr z, .outside
	bit 7, a
	jr nz, .outside
	and a
	jr z, .outside
	cp UNDERGROUND_CORNERS
	ret c
	ld c, UNDERGROUND_CORNERS
	scf
	ret
.starts_inside
	ld b, a
	inc b
	ld c, UNDERGROUND_CORNERS
	cp UNDERGROUND_CORNERS - 1
	ret
.outside
	and a
	ret

.IsGround:
; Return z if there's nothing at the 4x4 corners around the square at hl. UndergroundTrimPools and
; UndergroundSmoothLight don't know all about the outer corners, so this uses what was there before them.
	push de
	push bc
	ld bc, -WILDS_ROW_STRIDE - 1
	add hl, bc
	ld bc, WILDS_ROW_STRIDE - 3
	ld d, 4
.ground_row
	ld e, 4
.ground_column
	ld a, [hl]
	bit UNDERGROUND_PATH_F, a
	jr nz, .path
.check_ground
	and 1 << UNDERGROUND_OPEN_F | 1 << UNDERGROUND_BIOME_F | 1 << UNDERGROUND_SMOOTH_F
	cp 1 << UNDERGROUND_OPEN_F | 1 << UNDERGROUND_BIOME_F
	jr nz, .not_ground
	ld a, l
	sub UNDERGROUND_FEATURES - UNDERGROUND_WETNESS
	ld l, a
	ld a, [hl]
	and a
	jr nz, .not_ground
	ld a, l
	add UNDERGROUND_FEATURES - UNDERGROUND_WETNESS + 1
	ld l, a
	dec e
	jr nz, .ground_column
	dec hl
	add hl, bc
	dec d
	jr nz, .ground_row
.not_ground
	pop bc
	pop de
	ret

.path
; Only the area with the ladder knows about its path, which goes up to the first corner of the next one.
; So paths can be there, at the left of the square or above it.
	ld b, a
	ld a, e
	cp 4
	jr nz, .check_path_row
	ld a, l
	sub UNDERGROUND_FEATURES
	and WILDS_AREA_SIZE - 1
	jr z, .allow_path
.check_path_row
	ld a, d
	cp 4
	jr nz, .not_ground
	assert LOW(wWildGenRows) == 0 && WILDS_ROW_STRIDE == $80
	ld a, l
	and WILDS_ROW_STRIDE
	jr nz, .not_ground
	ld a, h
	sub HIGH(wWildGenRows)
	and WILDS_AREA_SIZE / 2 - 1
	jr nz, .not_ground
.allow_path
	ld a, b
	ld b, 0
	jr .check_ground

UndergroundSmoothLight:
; Round off the edges of the light, and leave out tiny spots and holes: at a corner next to three or
; more others with light there is some, and next to one or none there isn't. Set UNDERGROUND_LIGHT_F
; from UNDERGROUND_SMOOTH_F, except for the outer corners, which aren't part of any block.
	ld e, 1
.row
	ld a, e
	call UndergroundGetRow
	ld a, l
	add UNDERGROUND_FEATURES + 1
	ld l, a
	ld d, UNDERGROUND_CORNERS - 2
.column
	bit UNDERGROUND_BIOME_F, [hl]
	call nz, .Check
	inc l
	dec d
	jr nz, .column
	inc e
	ld a, e
	cp UNDERGROUND_CORNERS - 1
	jr nz, .row
	ret

.Check:
; Preserves de and hl.
	assert UNDERGROUND_SMOOTH_F == 7
	push hl
	ld b, 0
	dec l
	ld a, [hli]
	add a
	rl b
	inc l
	ld a, [hld]
	add a
	ld a, 0
	adc b
	ld b, a
	push de
	ld de, -WILDS_ROW_STRIDE
	add hl, de
	ld a, [hl]
	add a
	ld a, 0
	adc b
	ld b, a
	ld de, 2 * WILDS_ROW_STRIDE
	add hl, de
	pop de
	ld a, [hl]
	add a
	ld a, 0
	adc b
	pop hl
	cp 2
	ret c
	jr nz, .light
	bit UNDERGROUND_SMOOTH_F, [hl]
	ret z
.light
	set UNDERGROUND_LIGHT_F, [hl]
	ret

UndergroundTrimLight:
; Light only stays at corners with nothing but bare ground around them. This depends on the corners
; right next to each other, like UndergroundTrimPools. The outer ones aren't part of any block.
	ld e, 1
.row
	ld a, e
	call UndergroundGetRow
	ld a, l
	add UNDERGROUND_FEATURES + 1
	ld l, a
	ld d, UNDERGROUND_CORNERS - 2
.column
	bit UNDERGROUND_LIGHT_F, [hl]
	call nz, .Check
	inc l
	dec d
	jr nz, .column
	inc e
	ld a, e
	cp UNDERGROUND_CORNERS - 1
	jr nz, .row
	ret

.Check:
; Preserves de and hl.
	push de
	push hl
	ld bc, -WILDS_ROW_STRIDE - 1
	add hl, bc
	ld bc, WILDS_ROW_STRIDE - 2
	ld e, 3
.check_loop
rept 3
	ld a, [hli]
	and 1 << UNDERGROUND_OPEN_F | 1 << UNDERGROUND_BIOME_F | 1 << UNDERGROUND_POOL_F | 1 << UNDERGROUND_GRASS_F
	cp 1 << UNDERGROUND_OPEN_F | 1 << UNDERGROUND_BIOME_F
	jr nz, .remove
endr
	dec hl
	add hl, bc
	dec e
	jr nz, .check_loop
	pop hl
	pop de
	ret

.remove
	pop hl
	pop de
	res UNDERGROUND_LIGHT_F, [hl]
	ret

UndergroundPlaceBlocks:
; Turn the corners into blocks.
; any cell that's far away
	call UndergroundGetFirstCell
	ld a, d
	xor %1000
	ld [wUndergroundScatterCell], a
	ld de, wWildNextBlocks
	assert UNDERGROUND_MARGIN == MAP_CONNECTION_PADDING_WIDTH + 1
	ld a, 1
.row
	ld [wUndergroundY], a
	call UndergroundGetRow
	ld a, l
	add UNDERGROUND_FEATURES + 1
	ld l, a
	push hl
; Hash the y coordinate once per row.
	ld a, [wUndergroundY]
	ld hl, wWildGenY
	add [hl]
	ld hl, wWildGenSeed + 1
	xor [hl]
	ld l, a
	ld h, HIGH(UndergroundPermutation)
	ld a, [wWildGenSeed + 3]
	xor [hl]
	ld l, a
	ld a, [hl]
	ld [wUndergroundRowHash], a
	pop hl
	ld a, 1
.column
	ld [wUndergroundX], a
	push de
	push hl
	call .GetBlock
	pop hl
	pop de
	ld [de], a
	inc de
	inc l
	ld a, [wUndergroundX]
	inc a
	cp WILDS_BUFFER_SIZE + 1
	jr nz, .column
	ld a, [wUndergroundY]
	inc a
	cp WILDS_BUFFER_SIZE + 1
	jr nz, .row
	ret

.GetBlock:
; Return the block for the corners at hl in a.
; d, e, b, c = features at the top left, top right, bottom left and bottom right
	ld a, [hli]
	ld d, a
	ld e, [hl]
	ld bc, WILDS_ROW_STRIDE - 1
	add hl, bc
	ld a, [hli]
	ld b, a
	ld c, [hl]
	and c
	and d
	and e
	rra
	jr c, .open
	assert UNDERGROUND_OPEN_F == 0
	call .GetMask
	xor %1111
	bit UNDERGROUND_BIOME_F, d
	ret z
	add UNDERGROUND_BIOME_BLOCKS
	ret

.open
	ld a, b
	or c
	or d
	or e
	ld h, a
	bit UNDERGROUND_BIOME_F, d
	jp z, .rock
	bit UNDERGROUND_POOL_F, h
	jr z, .no_pool
	call .ShiftThree
	call .GetMask
	add UNDERGROUND_POOL_BLOCKS
	ret
.no_pool
	assert UNDERGROUND_PIT_F == 7
	bit UNDERGROUND_PIT_F, h
	jr nz, .pit
.no_pit
	bit UNDERGROUND_GRASS_F, h
	jr z, .no_grass
	call .ShiftThree
	srl b
	srl c
	srl d
	srl e
	call .GetMask
	add UNDERGROUND_GRASS_BLOCKS
	ret

.no_grass
	bit UNDERGROUND_LIGHT_F, h
	jr nz, .light
	push hl
	call .GetHash
	ld b, a
	call .GetScatter
	pop de
	ld c, UNDERGROUND_FIRST_PROP
	ld e, UNDERGROUND_NUM_PROPS
.scatter_loop
	ld a, b
	cp [hl]
	jr c, .got_scatter
	inc hl
	inc c
	dec e
	jr nz, .scatter_loop
; It's something that the player can walk on.
	cp [hl]
	ld a, UNDERGROUND_BIOME_BLOCKS + DUNGEON_ROUGH_FLOOR
	ret c
	inc hl
	ld a, b
	cp [hl]
	ld a, UNDERGROUND_BIOME_BLOCKS + DUNGEON_SPECIAL
	ret c
	inc hl
	ld a, b
	cp [hl]
	ld a, UNDERGROUND_DETAIL
	ret c
.floor
	ld a, UNDERGROUND_BIOME_BLOCKS + DUNGEON_FLOOR
	ret

.pit
	push bc
	push de
	rlc b
	rlc c
	rlc d
	rlc e
	call .GetMask
	pop de
	pop bc
	xor %1111
	jr z, .bottom
	add UNDERGROUND_PIT_BLOCKS - 1
	ret
.bottom
	push hl
	call .GetHash
	pop hl
	cp UNDERGROUND_TREASURE_HASH
	jr nc, .no_pit
	ld a, UNDERGROUND_PIT_TREASURE
	ret

.light
	swap b
	swap c
	swap d
	swap e
	assert UNDERGROUND_LIGHT_F == 6
	srl b
	srl b
	srl c
	srl c
	srl d
	srl d
	srl e
	srl e
	call .GetMask
	add UNDERGROUND_LIGHT_BLOCKS
	cp UNDERGROUND_LIGHT_BLOCKS + %1111
	ret nz
	call .GetHash
	cp UNDERGROUND_LIT_SPECIAL_HASH
	ld c, UNDERGROUND_LIT_SPECIAL
	jr c, .got_rock
	cp UNDERGROUND_LIT_DETAIL_HASH
	ld c, UNDERGROUND_LIT_DETAIL
	jr c, .got_rock
	ld c, UNDERGROUND_LIGHT_BLOCKS + %1111
	jr .got_rock

.got_scatter
	bit UNDERGROUND_PATH_F, d
	jr nz, .floor
	ld a, c
	cp UNDERGROUND_FIRST_PROP + UNDERGROUND_NUM_PROPS - 1
	ret nz
	ld a, UNDERGROUND_BIOME_BLOCKS + DUNGEON_BOULDER
	ret

.rock
	push hl
	call .GetHash
	pop de
	cp UNDERGROUND_BOULDER_HASH
	jr nc, .no_boulder
	bit UNDERGROUND_PATH_F, d
	ld a, DUNGEON_BOULDER
	ret z
	ld a, DUNGEON_FLOOR
	ret
.no_boulder
	cp UNDERGROUND_ROUGH_HASH
	ld c, DUNGEON_ROUGH_FLOOR
	jr c, .got_rock
	cp UNDERGROUND_SPECIAL_HASH
	ld c, DUNGEON_SPECIAL
	jr c, .got_rock
	ld c, DUNGEON_FLOOR
.got_rock
	ld a, c
	ret

.ShiftThree:
rept 3
	srl b
	srl c
	srl d
	srl e
endr
	ret

.GetMask:
; Return bit 0 of d, e, b and c as a mask in a. Preserves these.
	xor a
	bit 0, d
	jr z, .no_top_left
	or 1 << 0
.no_top_left
	bit 0, e
	jr z, .no_top_right
	or 1 << 1
.no_top_right
	bit 0, b
	jr z, .no_bottom_left
	or 1 << 2
.no_bottom_left
	bit 0, c
	ret z
	or 1 << 3
	ret

.GetHash:
; Return the hash of this block in a.
	ld a, [wUndergroundX]
	ld hl, wWildGenX
	add [hl]
	ld hl, wUndergroundRowHash
	xor [hl]
	ld l, a
	ld h, HIGH(UndergroundPermutation)
	ld a, [hl]
	ret

.GetScatter:
; Point hl to the entry of UndergroundScatter for this block's biome. Preserves bc.
	push bc
	ld a, [wUndergroundPage]
	ld c, a
	ld a, [wUndergroundX]
	ld hl, wWildGenX
	add [hl]
	ld d, a
	ld a, c
	jr nc, .same_column
	xor 1 << WILDS_PAGE_X_F
.same_column
	ld c, a
	ld a, [wUndergroundY]
	ld hl, wWildGenY
	add [hl]
	ld e, a
	ld a, c
	jr nc, .same_row
	xor 1 << WILDS_PAGE_Y_F
.same_row
	call UndergroundGetCell
	pop bc
; It's mostly the same cell as for the last block.
	ld hl, wUndergroundScatterCell
	ld a, e
	swap a
	or d
	cp [hl]
	ld [hli], a
	jr z, .got_biome
	call UndergroundGetCellBiome
	ld [hl], a
.got_biome
	ld a, [hl]
	add a
	add a
	add a
	assert UNDERGROUND_NUM_PROPS + 3 == 8
	add LOW(UndergroundScatter)
	ld l, a
	adc HIGH(UndergroundScatter)
	sub l
	ld h, a
	ret

UndergroundScatter:
; For a block hash below each of these values: UNDERGROUND_FIRST_PROP, the next three, a boulder;
; rough floor, special floor, UNDERGROUND_DETAIL.
	table_width UNDERGROUND_NUM_PROPS + 3
	db  8, 16, 30, 40, 52,  80, 120, 150 ; UNDERGROUND_ROCK
	db 18, 40, 50, 62, 70,  90, 130, 150 ; UNDERGROUND_ICE
	db 12, 26, 40, 52, 62,  90, 150, 175 ; UNDERGROUND_LAVA
	db 36, 52, 68, 84, 86,  96, 126, 170 ; UNDERGROUND_JUNGLE
	db 14, 28, 42, 58, 66,  86, 130, 165 ; UNDERGROUND_SPRING
	db 16, 34, 46, 58, 66,  90, 120, 150 ; UNDERGROUND_DESERT
	db 18, 30, 52, 70, 78, 100, 140, 165 ; UNDERGROUND_CRYSTAL
	db 22, 44, 56, 66, 70,  88, 136, 180 ; UNDERGROUND_SWAMP
	db 26, 42, 62, 82, 85,  92, 108, 160 ; UNDERGROUND_PRIMAL
	db 24, 48, 62, 70, 78, 104, 141, 168 ; UNDERGROUND_ACID
	assert_table_length NUM_UNDERGROUND_BIOMES

UndergroundPlaceVein:
; Some rooms have a vein of ore, at the last of UndergroundFeatures. Giant caverns have two.
	call UndergroundGetCavern
	ld a, c
	and a
	jr nz, .has_vein
	ld c, UNDERGROUND_HASH_VEIN
	call UndergroundHash
	cp UNDERGROUND_VEIN_HASH
	ret nc
.has_vein
	ld c, UNDERGROUND_VEIN_FEATURE
	ld b, UNDERGROUND_BIOME_BLOCKS + DUNGEON_VEIN
	; fallthrough

UndergroundPlaceFeature:
; Put block b at entry c of UndergroundFeatures, in the cell at wUndergroundLeft and Top.
	push bc
	ld b, 0
	ld hl, UndergroundFeatures
	add hl, bc
	add hl, bc
	ld a, [wUndergroundLeft]
	add [hl]
	ld d, a
	inc hl
	ld a, [wUndergroundTop]
	add [hl]
	ld e, a
	pop bc
	; fallthrough

UndergroundPlaceBlock:
; Put block b below corner d, e into wOverworldMapBlocks, if that's in it, and keep it in the shade.
	push bc
	push de
	ld hl, .Neighbors
.neighbor_loop
	ld a, [hli]
	and a
	jr z, .got_neighbors
	ld b, a
	pop de
	push de
	ld a, d
	add [hl]
	inc hl
	ld d, a
	ld a, e
	add [hl]
	inc hl
	ld e, a
	push hl
	call .RemoveLight
	pop hl
	jr .neighbor_loop

.got_neighbors
	pop de
	pop bc
	call .GetPointer
	ret nc
	ld [hl], b
	ret

.Neighbors:
; corners that they share with the block, x, y
	db %1000, -1, -1
	db %1100,  0, -1
	db %0100,  1, -1
	db %1010, -1,  0
	db %0101,  1,  0
	db %0010, -1,  1
	db %0011,  0,  1
	db %0001,  1,  1
	db 0

.RemoveLight:
; Turn off the light at corners b of the block below corner d, e.
	call .GetPointer
	ret nc
	ld a, [hl]
	sub UNDERGROUND_LIGHT_BLOCKS
	ret c
	cp %1111
	jr c, .got_mask
	ld a, %1111 ; UNDERGROUND_LIT_*
.got_mask
	ld c, a
	ld a, b
	cpl
	and c
	add UNDERGROUND_LIGHT_BLOCKS
	ld [hl], a
	ret

.GetPointer:
; Return carry if there is a block below corner d, e in wOverworldMapBlocks, and point hl to it.
; Preserves b.
	dec d
	ld a, d
	cp WILDS_BUFFER_SIZE
	ret nc
	ld a, e
	dec a
	cp WILDS_BUFFER_SIZE
	ret nc
	push bc
	ld hl, wOverworldMapBlocks
	ld bc, WILDS_BUFFER_SIZE
	call AddNTimes
	ld c, d
	ld b, 0
	add hl, bc
	pop bc
	scf
	ret

UndergroundFeatures:
; blocks in the middle of each cell; the first ones have the stairs to the lair of LAIR_*
	table_width 2
	db 14, 14 ; LAIR_ICE
	db 17, 17 ; LAIR_CAVE
	db 17, 14 ; LAIR_LAVA
	db 14, 17 ; LAIR_FAR
	assert_table_length NUM_UNDERGROUND_LAIRS
DEF UNDERGROUND_VEIN_FEATURE EQU LAIR_FAR

UndergroundPlaceLairs:
; Put the stairs to the lairs in their rooms.
	ld hl, .PlaceForCell
	jp UndergroundForEachCell

.PlaceForCell:
	ld a, d
	swap a
	or e
	ld e, a
	ld c, 0
.loop
	ld b, 0
	ld hl, wUndergroundLairCells
	add hl, bc
	ld a, [hl]
	cp e
	jr nz, .next
	push de
	push bc
	ld b, UNDERGROUND_BIOME_BLOCKS + DUNGEON_STAIRS_DOWN
	call UndergroundPlaceFeature
	pop bc
	pop de
.next
	inc c
	ld a, c
	cp NUM_UNDERGROUND_LAIRS
	jr nz, .loop
	ret

UndergroundPlaceLadders:
	ld a, [wUndergroundNumEntrances]
	and a
	ret z
	ld b, a
	ld hl, wUndergroundEntrances
.loop
	push bc
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld e, a
	inc hl
	push hl
	call UndergroundGetLadder
	ld a, d
	add UNDERGROUND_MARGIN
	ld d, a
	ld a, e
	add UNDERGROUND_MARGIN
	ld e, a
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildGenRows)
	ldh [rWBK], a
	ld a, e
	call UndergroundGetRow
	ld a, l
	add d
	add UNDERGROUND_FEATURES
	ld l, a
	ld b, DUNGEON_STAIRS_UP
	bit UNDERGROUND_BIOME_F, [hl]
	jr z, .got_ladder
	ld b, UNDERGROUND_BIOME_BLOCKS + DUNGEON_STAIRS_UP
.got_ladder
	pop af
	ldh [rWBK], a
	call UndergroundPlaceBlock
	pop hl
	pop bc
	dec b
	jr nz, .loop
	ret

WildIsUnderground::
; Return carry if the player is in the underground, or in a lair below it.
	ld a, [wWildDungeonFloor]
	cp UNDERGROUND_FLOOR
	ccf
	ret nc
	ld a, [wWildDungeonType]
	cp DUNGEON_RUINS
	ret

WildUndergroundGoDown::
; Called after the player has gone down to wWildDungeonFloor. If that's in the underground or a
; lair below it, return carry and the block above which they arrive in d, e.
	call WildIsUnderground
	ret nc
	ld a, [wWildDungeonFloor]
	cp UNDERGROUND_FLOOR
	jr nz, .lair
	ld a, [wWildDungeonX]
	and WILDS_AREA_SIZE - 1
	ld d, a
	ld a, [wWildDungeonY]
	and WILDS_AREA_SIZE - 1
	ld e, a
	call UndergroundGetLadder
	scf
	ret

.lair
; Find out which stairs the player took: the features are on both sides of the areas' edges.
	ld a, [wXCoord]
	srl a
	ld d, a
	ld a, [wYCoord]
	srl a
	ld e, a
	ld c, 0
	ld hl, UndergroundFeatures
.loop
	ld a, [hli]
	and WILDS_AREA_SIZE - 1
	cp d
	ld a, [hli]
	jr nz, .next
	and WILDS_AREA_SIZE - 1
	cp e
	jr z, .found
.next
	inc c
	ld a, c
	cp NUM_UNDERGROUND_LAIRS - 1
	jr nz, .loop
.found
	ld b, 0
	ld hl, wWildLairs
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld [wWildDungeonX], a
	ld a, [hl]
	ld [wWildDungeonY], a
	ld hl, wWildLairPages
	add hl, bc
	ld a, [hl]
	ld [wWildDungeonPage], a
	ld hl, .Types
	add hl, bc
	ld a, [hl]
	ld [wWildDungeonType], a
	lb de, WILD_LAIR_STAIRS_X, WILD_LAIR_STAIRS_Y
	scf
	ret

.Types:
	table_width 1
	db DUNGEON_ICE_CAVE  ; LAIR_ICE
	db DUNGEON_CAVE      ; LAIR_CAVE
	db DUNGEON_LAVA_CAVE ; LAIR_LAVA
	db DUNGEON_CAVE      ; LAIR_FAR
	assert_table_length NUM_UNDERGROUND_LAIRS

WildUndergroundGoUp::
; Called before the player goes up from wWildDungeonFloor. From a lair to the underground, return
; carry and the block above which they arrive in d, e. From the underground, make the cave that the
; ladder leads to the current dungeon.
	call WildIsUnderground
	ret nc
	ld a, [wWildDungeonFloor]
	cp UNDERGROUND_FLOOR
	jr z, .cave
	farcall WildGetLair
	ld b, 0
	ld hl, UndergroundFeatures
	add hl, bc
	add hl, bc
	ld a, [hli]
	and WILDS_AREA_SIZE - 1
	ld d, a
	ld a, [hl]
	and WILDS_AREA_SIZE - 1
	ld e, a
	scf
	ret

.cave
; The list of entrances may be gone.
	call WildMakeUnderground
	ld a, [wXCoord]
	srl a
	ld d, a
	ld a, [wYCoord]
	srl a
	ld e, a
	ld a, [wUndergroundNumEntrances]
	and a
	ret z
	ld b, a
	ld c, 0 ; found one?
	ld hl, wUndergroundEntrances
.loop
	push bc
	push de
	ld b, d
	ld c, e
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld e, a
	push de
	call UndergroundGetLadder
	ld a, d
	cp b
	jr nz, .compared
	ld a, e
	cp c
.compared
	pop bc
	pop de
	jr nz, .next
; If two of them share a ladder, it leads to the one the player came from, or to the first one.
	ld a, [wWildOriginX]
	add b
	ld b, a
	ld a, [wWildOriginY]
	add c
	ld c, a
	ld a, [wWildDungeonX]
	cp b
	jr nz, .other
	ld a, [wWildDungeonY]
	cp c
	jr nz, .other
	ld a, [hl]
	pop bc
	jr .GetType

.other
	ld a, b
	ld [wUndergroundCellX], a
	ld a, c
	ld [wUndergroundCellY], a
	ld a, [hl]
	pop bc
	bit 0, c
	jr nz, .next_entrance
	set 0, c
	ld [wUndergroundCaveBlock], a
	ld a, [wUndergroundCellX]
	ld [wUndergroundLeft], a
	ld a, [wUndergroundCellY]
	ld [wUndergroundTop], a
	jr .next_entrance

.next
	pop bc
.next_entrance
	inc hl
	dec b
	jr nz, .loop
	bit 0, c
	jr z, .no_carry
	ld a, [wUndergroundLeft]
	ld [wWildDungeonX], a
	ld d, a
	ld a, [wUndergroundTop]
	ld [wWildDungeonY], a
	ld e, a
	call WildGetBlockPage
	ld [wWildDungeonPage], a
	xor a ; not BIOME_HIGHLANDS: the player is already past the entrance of NAVEL ROCK
	ld [wWildBiome], a
	ld a, [wUndergroundCaveBlock]
	call .GetType
	farcall WildChooseLair
.no_carry
	and a
	ret

.GetType:
; Set the type of dungeon for entrance block a, unless that's unknown.
	and a
	ret z
	ld b, DUNGEON_ICE_CAVE
	cp WILDS_CLIFF_BLOCKS + NUM_WILDS_CLIFF_BLOCKS + WILDS_CLIFF_ENTRANCE
	jr z, .got_type
	ld b, DUNGEON_CAVE
	jr c, .got_type
	ld b, DUNGEON_LAVA_CAVE
.got_type
	ld a, b
	ld [wWildDungeonType], a
	and a
	ret

WildUndergroundEscape::
; Called when the player leaves a dungeon at once. From the underground, that's out of the last
; cave they were in: return carry and its map in b.
	call WildIsUnderground
	ret nc
	ld a, [wWildDungeonX]
	and -WILDS_AREA_SIZE
	ld [wWildOriginX], a
	ld b, a
	ld a, [wWildDungeonY]
	and -WILDS_AREA_SIZE
	ld [wWildOriginY], a
	or b
	ld b, a
	ld a, [wWildDungeonPage]
	ld [wWildPage], a
	or b
	ld b, MAP_WILDS_CAMP
	scf
	ret z
	ld b, MAP_WILDS
	ret

WildIsUndergroundQuiet::
; Return carry if there are no wild Pokemon because of a legendary one below the room.
	ld c, 0
.loop
	ld b, 0
	ld hl, UndergroundLairMasks
	add hl, bc
	ld a, [wWildUndergroundLairs]
	and [hl]
	jr z, .next
	farcall WildIsLairAwake
	ret c
.next
	inc c
	ld a, c
	cp NUM_UNDERGROUND_LAIRS
	jr nz, .loop
	and a
	ret

WildCheckPlayerStuck::
; Return carry if the player is in the wilds, but where they can't be. This happens to
; games saved before the generator changed. The rooms of houses also have changed.
	ld a, [wWildVersion]
	cp WILDS_VERSION
	jp nz, .old_world
	farcall WildIsRoomStuck
	ret c
	call CheckWilds
	ret nc
	farcall WildGenerateMap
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

	ld l, a
	ld h, b
	add hl, hl
	add hl, hl
	ld a, [wYCoord]
	and 1
	add a
	ld c, a
	ld a, [wXCoord]
	and 1
	add c
	ld c, a
	add hl, bc
	push hl
	ld a, [wMapTileset]
	sub TILESET_WILDS
	ld c, a
	ld b, 0
	ld hl, .Collisions
	add hl, bc
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld b, [hl]
	ld c, a
	pop hl
	add hl, bc
	ld a, d
	call GetFarByte
	ld b, a
	ld a, [wPlayerState]
	cp PLAYER_FLY
	ret z
	cp PLAYER_SURF
	ld a, b
	jr z, .surfing
	cp COLL_FLOOR
	ret z
	cp COLL_TALL_GRASS
	ret z
	cp COLL_SHALLOW_WATER
	ret z
	cp COLL_LAVA
	ret z
	cp COLL_CLIFF
	ret z
	cp COLL_ICE
	ret z
	cp COLL_LADDER
	ret z
	cp COLL_STAIRCASE_73
	ret z
	cp COLL_CAVE_74
	ret z
; the edges of a plateau in the sky
	and -8
	cp COLL_RIGHT_WALL
	ret z
	ld a, b
	farcall WildClearPlayerSpot
	ret

.surfing
	cp COLL_WATER
	ret z
	scf
	ret

.old_world
; The world was smaller, and what was at the camp may be a sea now. Make a new one.
	farcall WildInitWorld
	scf
	ret

.Collisions:
	table_width 3 ; from TILESET_WILDS on
	dba TilesetWildsColl
	dba TilesetWildsSeaColl
	dba TilesetWildsCaveColl
	dba TilesetWildsIceCaveColl
	dba TilesetWildsLavaCaveColl
	dba TilesetWildsRuinsColl
	dba TilesetWildsSkyColl
	dba TilesetWildsPavilionColl
	dba TilesetWildsGrottoColl
	dba TilesetWildsSkyJungleColl
	dba TilesetWildsSkyMagnetColl
	dba TilesetWildsSkyIceColl
	dba TilesetWildsSkyStormColl
	dba TilesetWildsSkyFireColl
	dba TilesetWildsSkyShrineIceColl
	dba TilesetWildsSkyShrineStormColl
	dba TilesetWildsSkyShrineFireColl
	dba TilesetWildsSkyFogColl
	dba TilesetWildsUgRockColl
	dba TilesetWildsUgIceColl
	dba TilesetWildsUgLavaColl
	dba TilesetWildsUgJungleColl
	dba TilesetWildsUgSpringColl
	dba TilesetWildsUgDesertColl
	dba TilesetWildsUgCrystalColl
	dba TilesetWildsUgSwampColl
	dba TilesetWildsUgPrimalColl
	dba TilesetWildsUgAcidColl
	assert_table_length TILESET_WILDS_UG_ACID - TILESET_WILDS + 1

WildGetDungeonMusic::
; Return the music of the current dungeon in de.
	call CheckWilds
	ld de, MUSIC_MT_MOON ; NAVEL ROCK
	ret nc
	farcall WildIsQuiet
	ld de, MUSIC_NONE
	ret c
	ld a, [wMapTileset]
	cp TILESET_WILDS_UG_ROCK
	ld de, MUSIC_DARK_CAVE
	ret nc
	ld a, [wWildDungeonType]
	add a
	add LOW(.Music)
	ld e, a
	adc HIGH(.Music)
	sub e
	ld d, a
	ld a, [de]
	push af
	inc de
	ld a, [de]
	ld d, a
	pop af
	ld e, a
	ret

.Music:
	table_width 2
	dw MUSIC_UNION_CAVE             ; DUNGEON_CAVE
	dw MUSIC_DARK_CAVE              ; DUNGEON_ICE_CAVE
	dw MUSIC_MT_MOON                ; DUNGEON_LAVA_CAVE
	dw MUSIC_RUINS_OF_ALPH_INTERIOR ; DUNGEON_RUINS
	assert_table_length NUM_DUNGEON_TYPES
