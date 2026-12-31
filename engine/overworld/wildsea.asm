; The sea floor of the generated world.
;
; It's below all deep water: while the player is in PLAYER_DIVE state, WildGenerateMap makes
; the same area as always, and then WildMakeSeaFloor turns deep water into floor and the
; rest into rock. Every open spot has water above it, so the player can surface anywhere.
; Small ponds have no room for this (see WildCheckSeaRoom).

WildCheckSeaFloor::
; Return z if the player is on the sea floor.
	ld a, [wPlayerState]
	cp PLAYER_DIVE
	ret

WildSetTileset:
; Set wMapTileset for the surface or the sea floor. Every map setup script loads the
; tileset after the blocks.
; After losing a battle or using TELEPORT, the player is on land.
	ldh a, [hMapEntryMethod]
	cp MAPSETUP_WARP
	jr z, .land
	cp MAPSETUP_TELEPORT
	jr nz, .got_state
.land
	xor a
	ld [wWildDungeonFloor], a
	ld [wWildSky], a
	call WildCheckSeaFloor
	jr nz, .got_state
	xor a ; PLAYER_NORMAL
	ld [wPlayerState], a
.got_state
	call WildGetTileset
	ld [wMapTileset], a
	ret

WildGetTileset:
; Return the TILESET_* of where the player is in a.
	ld a, [wWildDungeonFloor]
	and a
	jr z, .outside
	cp UNDERGROUND_FLOOR
	ld a, [wWildDungeonType]
	jr nz, .dungeon
	cp DUNGEON_RUINS
	jr z, .dungeon
	farcall WildGetUndergroundTileset
	ld a, c
	ret
.dungeon
	add TILESET_WILDS_CAVE
	ret

.outside
	ld a, [wWildSky]
	and a
	jr nz, .sky
	call WildCheckSeaFloor
	ld a, TILESET_WILDS_SEA
	ret z
	ld a, TILESET_WILDS
	ret

.sky
	farcall WildFindSkyShrines
	call WildCheckSeaFloor
	ld a, TILESET_WILDS_GROTTO
	ret z
	farcall WildIsNearPavilion
	ld a, TILESET_WILDS_PAVILION
	ret c
	farcall WildIsInPavilionAreas
	ld a, TILESET_WILDS_SKY_FOG
	ret c
	farcall WildIsSkyShrineArea
	ld a, c
	jr nc, .no_shrine
	add TILESET_WILDS_SKY_SHRINE_ICE
	ret
.no_shrine
	farcall WildGetSkyKind
	ld a, c
	and a
	ld a, TILESET_WILDS_SKY
	ret z
	ld a, c
	add TILESET_WILDS_SKY_JUNGLE - SKY_KIND_JUNGLE
	ret

WildMakeSeaFloor:
; Replace the blocks in wOverworldMapBlocks with those of the sea floor.
	ld hl, wOverworldMapBlocks
	ld a, [wWildOriginY]
	sub MAP_CONNECTION_PADDING_WIDTH
	ld e, a
	ld b, WILDS_BUFFER_SIZE
.row
	ld a, [wWildOriginX]
	sub MAP_CONNECTION_PADDING_WIDTH
	ld d, a
	ld c, WILDS_BUFFER_SIZE
.column
	ld a, [hl]
	call .GetBlock
	ld [hli], a
	inc d
	dec c
	jr nz, .column
	inc e
	dec b
	jr nz, .row

; Nothing is in the way where the player comes down.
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
	cp WILDS_SEA_FLOOR
	jr c, .got_floor
	cp WILDS_SEA_ENTRANCE
	jr nz, .clear
; Only its right side is in the way.
	ld a, [wXCoord]
	and 1
	jr z, .got_floor
.clear
	ld [hl], WILDS_SEA_FLOOR
.got_floor
	jp WildRemovePickedBerries

.GetBlock:
; Return the sea floor's block below block a at d, e in the world.
	cp WILDS_BLOCK_WATER
	jr z, .open
	sub WILDS_BLOCK_SHALLOWS
	jr z, .rock
	cp %1111 ; the masks of deep water
	ret c
.rock
	ld a, WILDS_SEA_ROCK
	ret

.open
	push hl
	ld h, HIGH(WildPermutation)
; Seaweed grows in patches of 2x2 blocks.
	ld a, e
	srl a
	ld l, a
	ld a, [wWildSeed + 1]
	xor l
	ld l, a
	ld a, d
	srl a
	xor [hl]
	xor $a7
	ld l, a
	ld a, [hl]
	cp 90
	push af
; hash of this block
	ld a, [wWildSeed + 2]
	xor e
	ld l, a
	ld a, d
	xor [hl]
	xor $39
	ld l, a
	pop af
	ld a, [hl]
	jr nc, .no_weed
	cp 180
	ld h, WILDS_SEA_WEED
	jr c, .got_floor_block
	ld h, WILDS_SEA_SPARSE_WEED
	jr .got_floor_block
.no_weed
	cp -WILDS_SEA_ENTRANCE_CHANCE
	ld h, WILDS_SEA_ENTRANCE
	jr nc, .got_floor_block
	cp 7
	ld h, WILDS_SEA_CLAM
	jr c, .got_floor_block
	cp 22
	ld h, WILDS_SEA_CORAL
	jr c, .got_floor_block
	cp 34
	ld h, WILDS_SEA_BOULDER
	jr c, .got_floor_block
	cp 90
	ld h, WILDS_SEA_RIPPLES
	jr c, .got_floor_block
	ld h, WILDS_SEA_FLOOR
.got_floor_block
	ld a, h
	pop hl
	ret

WildCheckDiveState:
; Return z if the player is surfing where they can dive, or already on the sea floor.
	ld a, [wPlayerState]
	cp PLAYER_DIVE
	ret z
	cp PLAYER_SURF
	jr z, .surfing
	cp PLAYER_SURF_PIKA
	ret nz
.surfing
; The pools of the underground are shallow.
	ld a, [wWildDungeonFloor]
	and a
	ret nz
	ld a, [wWildSky]
	and a
	jr z, WildCheckSeaRoom
	push de
	farcall WildCheckLagoon
	ccf
	sbc a
	pop de
	ret

WildCheckSeaRoom:
; Return z if at least WILDS_MIN_SEA_BLOCKS blocks of deep water are connected to the one that
; the player is on. Only the area and its border are searched.
; Preserves de.
	push de
; Start from the four blocks at the corner closest to the player: at the edge of deep water, only
; that corner of the player's block is deep.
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
	ldh a, [rWBK]
	push af
	call WildRestartNextArea
	ld a, BANK(wWildGenRows)
	ldh [rWBK], a
	assert LOW(wWildGenRows) == 0

; b = blocks found, c = blocks whose neighbors were checked
; The x of each block is in the first page of wWildGenRows, and the y in the second one.
	ld bc, 0
	call .TryBlock
	dec d
	call .TryBlock
	dec e
	call .TryBlock
	inc d
	call .TryBlock

.loop
	ld a, b
	cp WILDS_MIN_SEA_BLOCKS
	ld l, 0
	jr nc, .done
	ld a, c
	cp b
	ld l, 1
	jr z, .done
	ld l, c
	inc c
	ld h, HIGH(wWildGenRows)
	ld d, [hl]
	inc h
	ld e, [hl]
	inc d
	call .TryBlock
	dec d
	dec d
	call .TryBlock
	inc d
	inc e
	call .TryBlock
	dec e
	dec e
	call .TryBlock
	jr .loop

.done
	pop af
	ldh [rWBK], a
	pop de
	ld a, l
	and a
	ret

.TryBlock:
; Add the block at d, e in wOverworldMapBlocks to the list if it's deep water. Preserves c and de.
	ld a, d
	cp WILDS_BUFFER_SIZE
	ret nc
	ld a, e
	cp WILDS_BUFFER_SIZE
	ret nc
	push bc
	ld hl, wOverworldMapBlocks
	ld bc, WILDS_BUFFER_SIZE
	call AddNTimes
	ld c, d
	ld b, 0
	add hl, bc
	ld a, [hl]
	pop bc
	cp WILDS_BLOCK_WATER
	ret nz
	ld l, b
	inc l
.list_loop
	dec l
	jr z, .new
	dec l
	ld h, HIGH(wWildGenRows)
	ld a, [hl]
	inc h
	cp d
	jr nz, .next
	ld a, [hl]
	cp e
	ret z
.next
	inc l
	jr .list_loop
.new
	ld l, b
	ld h, HIGH(wWildGenRows)
	ld [hl], d
	inc h
	ld [hl], e
	inc b
	ret

WildDiveFunction::
	ld hl, WildSurfaceFromMenuScript
	ld a, [wPlayerState]
	cp PLAYER_DIVE
	jr nz, .dive
	call WildCheckRockAbove
	jp nc, WildQueueFieldMove
	ld hl, WildRockAboveScript
	jp WildQueueFieldMove
.dive
	ld hl, WildDiveFromMenuScript
	jp WildQueueMountScript

WildCheckRockAbove:
; Return carry if the player is in a grotto of the sky, but not below the lagoon.
	ld a, [wWildSky]
	and a
	ret z
	farcall WildCheckLagoon
	ccf
	ret

WildRockAboveScript:
	refreshmap
	special UpdateTimePals
	writetext .Text
	waitbutton
	closetext
	end

.Text:
	text_far _WildRockAboveText
	text_end

WildDiveFromMenuScript:
	refreshmap
	special UpdateTimePals
	callasm WildCheckFastMoves
	iftrue .Fast
	writetext WildDiveText
	waitbutton
.Fast:
	closetext
	sjump WildDiveScript

WildSurfaceFromMenuScript:
	refreshmap
	special UpdateTimePals
	closetext
	sjump WildSurfaceScript

WildDiveScript:
	callasm WildDiveEffect
	callasm .GoDown
	newloadmap MAPSETUP_LINKRETURN ; it doesn't restore the blocks on the screen
	callasm WildBubbles
	end

.GoDown:
	ld a, [wWildNextMount]
	ld [wWildMount], a
	ld a, PLAYER_DIVE
	ld c, COLL_FLOOR
	; fallthrough

WildChangeDepth:
; Set the player's state to a, on tile c. The map has to be loaded again after this.
	ld [wPlayerState], a
	ld a, c
	ld [wPlayerTileCollision], a
	xor a
	ld [wWildRepel], a
	; fallthrough

WildLeavePlace:
; Remove all visible Pokemon, and set the weather for the place where the player is now.
	ld c, 0
.loop
	call WildGetMonSpecies
	call nz, WildRemoveMon
	inc c
	ld a, c
	cp NUM_WILD_MONS
	jr nz, .loop
	jp WildUpdateWeather

WildSurfaceScript:
	callasm WildSurfaceEffect
	callasm .GoUp
	newloadmap MAPSETUP_LINKRETURN ; it doesn't restore the blocks on the screen
	callasm WildSplash
	end

.GoUp:
	ld a, TRUE
	ld [wWildSurfing], a ; on the same Pokemon
	ld a, PLAYER_SURF
	ld c, COLL_WATER
	jr WildChangeDepth

WildCheckSurface:
; Ask about going back up when the player presses B. Return carry if so.
	ld a, [wWildDungeonFloor]
	and a
	ret nz
	ldh a, [hJoyPressed]
	and PAD_B
	ret z
	call WildCheckRockAbove
	ccf
	ret nc
	ld a, BANK(.Script)
	ld hl, .Script
	call CallScript
	scf
	ret

.Script:
	callasm WildCheckFastMoves
	iftrue WildSurfaceScript
	opentext
	writetext WildAskSurfaceText
	yesorno
	closetext
	iftrue WildSurfaceScript
	end

WildTryDiveOW::
; Ask about diving when the player presses A while surfing. Return carry if so.
	call CheckWilds
	ret nc
	call WildCheckSeaFloor
	jr z, .no
	call WildCheckDiveState
	jr nz, .no
	ld a, [wFacingTileID]
	cp COLL_WATER
	jr nz, .no

	farcall WildFindDivingMon
	jr nc, .no

	ld a, BANK(.Script)
	ld hl, .Script
	call CallScript
	scf
	ret

.no
	and a
	ret

.Script:
	callasm WildCheckFastMoves
	iftrue WildDiveScript
	opentext
	writetext WildAskDiveText
	yesorno
	closetext
	iftrue WildDiveScript
	end

WildDiveText:
	text_ram wStringBuffer3
	text " is"
	line "using DIVE!"
	done

WildAskDiveText:
	text_far _WildAskDiveText
	text_end

WildAskSurfaceText:
	text_far _WildAskSurfaceText
	text_end
