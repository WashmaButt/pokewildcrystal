; Dungeons of the generated world: caves in cliffs, and ruins on the sea floor.
;
; Caves only have a single floor like this. What's below it is the underground, which has
; wWildDungeonFloor UNDERGROUND_FLOOR (see engine/overworld/wildunderground.asm). Ruins have two or
; three floors.
;
; A dungeon has a few floors, each as large as an area. Like the world, they aren't stored:
; a floor only depends on the seed, the place of the entrance and the floor's number.
; While wWildDungeonFloor isn't 0, WildGenerateMap makes that floor instead of the area
; around the entrance.
;
; A floor is a maze of 8x8 cells. Every cell has a path to the one above it or the one to its
; left, so all of them are connected. Then more walls are removed.
; The maze is made of the corners between blocks, like the cliffs of the surface: the cells
; are at odd coordinates, and the walls between them at even ones.

DEF DUNGEON_CORNERS EQU WILDS_AREA_SIZE + 1

WildGetDungeonHabitat:
; Return carry and the habitat for wild Pokemon in a if the player is in a dungeon.
	ld a, [wWildDungeonFloor]
	and a
	ret z
	ld a, [wMapTileset]
	sub TILESET_WILDS_UG_ROCK
	jr nc, .underground
	ld a, [wWildDungeonType]
	add BIOME_CAVE
	scf
	ret

.underground
	add BIOME_UNDERGROUND
	scf
	ret

WildGetDungeonHabitatInB::
; Likewise, but return it in b. In the underground, it's the habitat elsewhere that's the most
; similar.
	call WildGetDungeonHabitat
	ld b, a
	ret nc
	sub BIOME_UNDERGROUND
	jr nc, .in_underground
	scf
	ret

.in_underground
	ld hl, .UndergroundHabitats
	ld c, a
	ld b, 0
	add hl, bc
	ld b, [hl]
	scf
	ret

.UndergroundHabitats:
	table_width 1
	db BIOME_CAVE        ; UNDERGROUND_ROCK
	db BIOME_ICE_CAVE    ; UNDERGROUND_ICE
	db BIOME_LAVA_CAVE   ; UNDERGROUND_LAVA
	db BIOME_DEEP_FOREST ; UNDERGROUND_JUNGLE
	db BIOME_BEACH       ; UNDERGROUND_SPRING
	db BIOME_DESERT      ; UNDERGROUND_DESERT
	db BIOME_CAVE        ; UNDERGROUND_CRYSTAL
	db BIOME_SWAMP       ; UNDERGROUND_SWAMP
	db BIOME_DEEP_FOREST ; UNDERGROUND_PRIMAL
	assert_table_length NUM_UNDERGROUND_BIOMES

WildCheckStairs::
; Return carry if the player has walked into an entrance or onto stairs.
	call CheckWilds
	ret nc
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr z, .no
	ld a, [wPlayerTileCollision]
	cp COLL_CAVE_74
	ld hl, .DownScript
	jr z, .use
	cp COLL_LADDER
	jr z, .use
	cp COLL_STAIRCASE_73
	ld hl, .UpScript
	jr z, .use
.no
	and a
	ret

.use
	ld a, BANK(.DownScript)
	call CallScript
	scf
	ret

.DownScript:
	playsound SFX_ENTER_DOOR
	callasm WildGoDown
	iftrue .NavelRock
	newloadmap MAPSETUP_LINKRETURN ; it doesn't restore the blocks on the screen
	end

.NavelRock:
	warpfacing UP, NAVEL_ROCK_INSIDE, 49, 9
	end

.UpScript:
	playsound SFX_EXIT_BUILDING
	callasm WildGoUp
	newloadmap MAPSETUP_LINKRETURN
	end

WildEscapeDungeon::
; Go up from the first floor, whatever floor the player is on.
	call CheckWilds
	ld b, MAP_WILDS
	jr nc, .change_map
	farcall WildUndergroundEscape
	jr nc, .got_map
.change_map
	ld a, GROUP_WILDS
	ld [wMapGroup], a
	ld a, b
	ld [wMapNumber], a
	ld a, BANK(WildEscapeDungeon) ; it switches banks
	ld hl, LoadMapAttributes
	rst FarCall
.got_map
	ld a, 1
	ld [wWildDungeonFloor], a
	jr WildGoUp

WildGoDown:
; Set wScriptVar if that's into NAVEL ROCK. Its maps count as the first floor.
	farcall FadeOutToWhite
	ld hl, wWildDungeonFloor
	ld a, [hl]
	and a
	call z, WildEnterDungeon
	ld hl, wWildDungeonFloor
	inc [hl]
	farcall WildIsNavelRock
	ld a, FALSE
	jr nc, .got_result
	assert FALSE + 1 == TRUE
	inc a
.got_result
	ld [wScriptVar], a
	and a
	ret nz
	farcall WildUndergroundGoDown
	jr c, WildMovePlayerToBlock
	call WildGetDungeonStairs
	jr WildMovePlayerToBlock

WildGoUp:
	farcall FadeOutToWhite
	farcall WildUndergroundGoUp
	ld hl, wWildDungeonFloor
	jr nc, .not_below
	dec [hl]
	jr WildMovePlayerToBlock
.not_below
	dec [hl]
	jr z, .leave
	call WildGetDungeonStairs
	ld d, b
	ld e, c
	jr WildMovePlayerToBlock

.leave
	call WildGetEntrance
	jr WildMovePlayerToBlock

WildLeaveNavelRock::
; Called when the player takes a warp. The one out of NAVEL ROCK leads to its entrance.
	call CheckWilds
	ret nc
	ld hl, wWildDungeonFloor
	ld a, [hl]
	and a
	ret z
	ld [hl], 0
	call WildGetEntrance
	ld a, d
	add a
	ld [wXCoord], a
	ld a, e
	add a
	inc a
	ld [wYCoord], a
	ret

WildGetEntrance:
; Return the block with the entrance of the current dungeon in d, e.
	ld a, [wWildOriginX]
	ld b, a
	ld a, [wWildDungeonX]
	sub b
	ld d, a
	ld a, [wWildOriginY]
	ld b, a
	ld a, [wWildDungeonY]
	sub b
	ld e, a
	ret

WildMovePlayerToBlock:
; Put the player in the lower left cell of block d, e. The stairs or the entrance are above it.
	ld a, d
	add a
	ld [wXCoord], a
	ld a, e
	add a
	inc a
	ld [wYCoord], a
	ld a, COLL_FLOOR
	ld [wPlayerTileCollision], a
	farcall RefreshPlayerCoords
	farcall GetMapScreenCoords
	farcall SpawnInFacingDown
; The stairs of a lair are behind the player.
	call WildIsLairFloor
	jr nc, .got_direction
	ld a, UP << 2
	ld [wPlayerDirection], a
.got_direction
	jp WildLeavePlace

WildEnterDungeon:
; Find out where the player is.
	ld a, [wXCoord]
	srl a
	ld c, a
	ld a, [wWildOriginX]
	add c
	ld [wWildDungeonX], a
	ld a, [wYCoord]
	srl a
	ld b, a
	ld a, [wWildOriginY]
	add b
	ld [wWildDungeonY], a
	ld e, a
	ld a, [wWildDungeonX]
	ld d, a
	call WildGetBlockPage
	ld [wWildDungeonPage], a
	call WildCheckSeaFloor
	ld a, DUNGEON_RUINS
	jr z, .got_type
	ld a, b
	ld b, 0
	ld hl, wOverworldMapBlocks + MAP_CONNECTION_PADDING_WIDTH
	add hl, bc
	add MAP_CONNECTION_PADDING_WIDTH
	ld bc, WILDS_BUFFER_SIZE
	call AddNTimes
	push hl
	add hl, bc
	ld a, [hl] ; the ground before the entrance
	call WildGetBlockBiome
	jr c, .got_biome
	ld [wWildBiome], a
.got_biome
	pop hl
	ld a, [hl]
	ld b, DUNGEON_ICE_CAVE
	cp WILDS_BLOCK_SNOWY_CAVE
	jr z, .got_type_in_b
	assert DUNGEON_CAVE == 0 && DUNGEON_ICE_CAVE == 1 && DUNGEON_LAVA_CAVE == 2 ; the order of the cliffs
	dec b
	cp WILDS_CLIFF_BLOCKS + NUM_WILDS_CLIFF_BLOCKS
	jr c, .got_type_in_b
	inc b
	cp WILDS_CLIFF_BLOCKS + NUM_WILDS_CLIFF_BLOCKS * 2
	jr c, .got_type_in_b
	inc b
.got_type_in_b
	ld a, b
.got_type
	ld [wWildDungeonType], a
	farcall WildChooseLair
	ret

WildGetDungeonFloors:
; Return the number of floors in a, without the lair. Preserves de.
	ld a, [wWildDungeonType]
	cp DUNGEON_RUINS
	ld a, UNDERGROUND_FLOOR
	ret nz
	call WildStartDungeonHash
	and 1
	add DUNGEON_MIN_FLOORS
	ret

WildIsLairFloor::
; Return carry if the player is in the lair below a dungeon.
	ld a, [wWildDungeonFloor]
	cp DUNGEON_MIN_FLOORS + 1
	ccf
	ret nc
	call WildGetDungeonFloors
	ld hl, wWildDungeonFloor
	cp [hl]
	ret

WildIsQuiet::
; Return carry if there are no wild Pokemon because of a legendary one: in its lair, or above it.
	ld a, [wMapTileset]
	cp TILESET_WILDS_UG_ROCK
	jr c, .not_underground
	farcall WildIsUndergroundQuiet
	ret
.not_underground
	ld a, [wWildDungeonFloor]
	cp DUNGEON_MIN_FLOORS
	ccf
	ret nc
	call WildGetDungeonFloors
	ld hl, wWildDungeonFloor
	cp [hl]
	ret c
	jr z, .last_floor
	and a
	ret
.last_floor
	farcall WildIsLairOccupied
	ret

WildStartDungeonHash:
; Prepare WildHashDungeon for the current floor. Return a hash of the whole dungeon in a.
	ld h, HIGH(WildPermutation)
	ld a, [wWildDungeonX]
	ld l, a
	ld a, [wWildSeed]
	xor l
	ld l, a
	ld a, [wWildDungeonY]
	xor [hl]
	ld l, a
	ld a, [wWildSeed + 3]
	xor [hl]
	ld l, a
	ld b, [hl]
	ld a, [wWildDungeonFloor]
	ld c, a
	ld a, b
.loop
	add 37
	dec c
	jr nz, .loop
	ld l, a
	ld a, [hl]
	ld [wWildGenHash], a
	ld a, b
	ret

WildHashDungeon:
; Return hash number b of place c on the current floor in a. Preserves bc and de.
	push hl
	ld h, HIGH(WildPermutation)
	ld a, [wWildGenHash]
	xor c
	ld l, a
	ld a, [hl]
	add b
	ld l, a
	ld a, [hl]
	pop hl
	ret

; hashes
	const_def 1
	const DUNGEON_HASH_PATH  ; 1
	const DUNGEON_HASH_GAP   ; 2
	const DUNGEON_HASH_ROOM  ; 3
	const DUNGEON_HASH_BLOCK ; 4

WildGetDungeonStairs:
; Return the blocks with the stairs of the current floor: up in d, e and down in b, c.
	call WildIsLairFloor
	lb de, WILD_LAIR_STAIRS_X, WILD_LAIR_STAIRS_Y
	ret c
	call WildStartDungeonHash
	lb bc, 1, 0
	call .GetColumn
	ld d, a
	inc b
	call WildHashDungeon
	and %11
	call .GetCoord
	ld e, a
	push de
	inc b
	call .GetColumn
	ld d, a
	inc b
	call WildHashDungeon
	and %11
	add 4
	cp 7
	jr nz, .got_row
	ld a, 5
.got_row
	call .GetCoord
	ld e, a
	inc b
	call WildHashDungeon
	pop bc
	rrca
	ret c
; Swap them.
	push bc
	ld b, d
	ld c, e
	pop de
	ret

.GetColumn:
	call WildHashDungeon
	and %111
	cp 7
	jr nz, .GetCoord
	ld a, 3
.GetCoord:
; Turn a cell's coordinate into its corner's, which is also that of the block below and to the right.
	add a
	inc a
	ret

WildMakeDungeon:
; Fill wOverworldMapBlocks with the current floor.
	xor a
	ld [wWildWetWeather], a
	ld a, [wMapTileset]
	cp TILESET_WILDS_UG_ROCK
	jr c, .not_underground
	farcall WildMakeUnderground
	ret
.not_underground
	call WildIsLairFloor
	jr nc, .not_lair
	farcall WildMakeLair
	ret
.not_lair
; Get everything from WRAM bank 1 first.
	ld a, [wWildDungeonType]
	ld [wWildGenBlockBiome], a
	call WildGetDungeonStairs
	ld hl, wWildGenCellX
	ld a, d
	ld [hli], a
	ld a, e
	ld [hli], a
	ld a, b
	ld [hli], a
	ld [hl], c
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildGenRows)
	ldh [rWBK], a
	ld hl, wWildGenRows
	ld bc, DUNGEON_CORNERS * WILDS_ROW_STRIDE
	xor a
	call ByteFill

; Some floors are mirrored.
	lb bc, 6, 0
	call WildHashDungeon
	ld [wWildGenRow], a

; Dig the cells and the paths between them. d, e = coordinates
	ld e, 1
.cell_row
	ld d, 1
.cell
	call .DigMirrored
	ld a, d
	and e
	dec a
	jr nz, .not_first
	ld a, d
	or e
	dec a
	jr z, .next_cell
.not_first
	ld a, e
	dec a
	jr z, .left
	ld a, d
	dec a
	jr z, .up
	ld b, DUNGEON_HASH_PATH
	call .Hash
	rrca
	jr nc, .up
.left
	dec d
	call .DigMirrored
	inc d
	jr .next_cell
.up
	dec e
	call .DigMirrored
	inc e
.next_cell
	inc d
	inc d
	ld a, d
	cp DUNGEON_CORNERS
	jr c, .cell
	inc e
	inc e
	ld a, e
	cp DUNGEON_CORNERS
	jr c, .cell_row

; Remove more walls.
	ld e, 1
.corner_row
	ld d, 1
.corner
	ld a, d
	xor e
	rrca
	jr nc, .not_gap
	ld b, DUNGEON_HASH_GAP
	call .Hash
	cp DUNGEON_GAP_HASH
	call c, .Dig
	jr .next_corner
.not_gap
	ld a, d
	rrca
	jr nc, .next_corner
	ld b, DUNGEON_HASH_ROOM
	call .Hash
	cp DUNGEON_ROOM_HASH
	call c, .DigRoom
.next_corner
	inc d
	ld a, d
	cp DUNGEON_CORNERS - 1
	jr nz, .corner
	inc e
	ld a, e
	cp DUNGEON_CORNERS - 1
	jr nz, .corner_row

; Make room for the stairs.
	call .GetStairs
	push bc
	call .DigStairs
	pop de
	call .DigStairs

; Turn the corners into blocks.
	ld hl, wOverworldMapBlocks
	ld e, -MAP_CONNECTION_PADDING_WIDTH
.block_row
	ld d, -MAP_CONNECTION_PADDING_WIDTH
.block
	push hl
	call .GetBlock
	pop hl
	ld [hli], a
	inc d
	ld a, d
	cp WILDS_AREA_SIZE + MAP_CONNECTION_PADDING_WIDTH
	jr nz, .block
	inc e
	ld a, e
	cp WILDS_AREA_SIZE + MAP_CONNECTION_PADDING_WIDTH
	jr nz, .block_row

	pop af
	ldh [rWBK], a

; Add the stairs.
	call .GetStairs
	push bc
	ld a, DUNGEON_STAIRS_UP
	call .PlaceBlock
	pop de
	call WildGetDungeonFloors
	ld hl, wWildDungeonFloor
	cp [hl]
	jr nz, .stairs_down
; This is the last floor, unless there's a lair below it.
	push de
	farcall WildGetLair
	pop de
	ld a, DUNGEON_VEIN
	jr nc, .got_block
.stairs_down
	ld a, DUNGEON_STAIRS_DOWN
.got_block
	call .PlaceBlock
	farcall WildRemoveHarvested
	ret

.GetStairs:
; Do the same as WildGetDungeonStairs, in any WRAM bank.
	ld hl, wWildGenCellX
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ret

.Hash:
; Return hash b of d, e in a.
	ld a, e
	swap a
	or d
	ld c, a
	jp WildHashDungeon

.GetCorner:
; Point hl to corner d, e.
	assert LOW(wWildGenRows) == 0 && WILDS_ROW_STRIDE == $80
	ld a, e
	srl a
	ld h, a
	ld a, 0
	rra
	or d
	ld l, a
	ld a, h
	add HIGH(wWildGenRows)
	ld h, a
	ret

.DigMirrored:
	push de
	ld a, [wWildGenRow]
	rrca
	jr nc, .got_x
	push af
	ld a, DUNGEON_CORNERS - 1
	sub d
	ld d, a
	pop af
.got_x
	rrca
	jr nc, .got_y
	ld a, DUNGEON_CORNERS - 1
	sub e
	ld e, a
.got_y
	call .Dig
	pop de
	ret

.Dig:
	call .GetCorner
	ld [hl], TRUE
	ret

.DigInside:
; Likewise, but leave the walls around the floor.
	ld a, d
	and a
	ret z
	cp DUNGEON_CORNERS - 1
	ret z
	ld a, e
	and a
	ret z
	cp DUNGEON_CORNERS - 1
	ret z
	jr .Dig

.DigRoom:
; Dig 3x3 corners around d, e.
	push de
	dec e
	dec d
	ld b, 3
.room_row
	push de
rept 2
	call .DigInside
	inc d
endr
	call .DigInside
	pop de
	inc e
	dec b
	jr nz, .room_row
	pop de
	ret

.DigStairs:
; Dig all corners of block d, e.
	call .Dig
	inc d
	call .Dig
	inc e
	call .Dig
	dec d
	jr .Dig

.PlaceBlock:
; Put block a at d, e.
	push af
	ld a, e
	add MAP_CONNECTION_PADDING_WIDTH
	ld hl, wOverworldMapBlocks + MAP_CONNECTION_PADDING_WIDTH
	ld bc, WILDS_BUFFER_SIZE
	call AddNTimes
	ld c, d
	ld b, 0
	add hl, bc
	pop af
	ld [hl], a
	ret

.GetBlock:
; Return the block at d, e in a.
	ld a, d
	cp WILDS_AREA_SIZE
	jr nc, .rock
	ld a, e
	cp WILDS_AREA_SIZE
	jr nc, .rock
	call .GetCorner
	ld b, 0
	ld a, [hli]
	and a
	jr nz, .no_top_left
	set 0, b
.no_top_left
	ld a, [hl]
	and a
	jr nz, .no_top_right
	set 1, b
.no_top_right
	push de
	ld de, WILDS_ROW_STRIDE
	add hl, de
	pop de
	ld a, [hld]
	and a
	jr nz, .no_bottom_right
	set 3, b
.no_bottom_right
	ld a, [hl]
	and a
	jr nz, .no_bottom_left
	set 2, b
.no_bottom_left
	ld a, b
	and a
	ret nz

	ld b, DUNGEON_HASH_BLOCK
	call .Hash
	ld b, a
	cp DUNGEON_BOULDER_HASH
	ld a, DUNGEON_BOULDER
	ret c
	ld a, b
	cp DUNGEON_ROUGH_HASH
	ld a, DUNGEON_ROUGH_FLOOR
	ret c
	ld a, [wWildGenBlockBiome]
	cp DUNGEON_RUINS
	ld c, DUNGEON_WEED_HASH
	jr z, .got_hash
	ld c, DUNGEON_SPECIAL_HASH
	cp DUNGEON_ICE_CAVE
	jr nz, .got_hash
; Leave space between patches of ice, or the player could slide past the stairs.
	ld a, d
	xor e
	rrca
	ld a, DUNGEON_FLOOR
	ret c
.got_hash
	ld a, b
	cp c
	ld a, DUNGEON_SPECIAL
	ret c
	ld a, DUNGEON_FLOOR
	ret

.rock
	ld a, DUNGEON_ROCK
	ret
