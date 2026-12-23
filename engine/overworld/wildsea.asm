; The sea floor of the generated world.
;
; It's below all deep water: while the player is in PLAYER_DIVE state, WildGenerateMap makes
; the same area as always, and then WildMakeSeaFloor turns deep water into floor and the
; rest into rock. Every open spot has water above it, so the player can surface anywhere.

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
	ld a, [wWildDungeonType]
	add TILESET_WILDS_CAVE
	ret

.outside
	call WildCheckSeaFloor
	ld a, TILESET_WILDS_SEA
	ret z
	ld a, TILESET_WILDS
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
; Return z if the player is surfing or already on the sea floor.
	ld a, [wPlayerState]
	cp PLAYER_SURF
	ret z
	cp PLAYER_SURF_PIKA
	ret z
	cp PLAYER_DIVE
	ret

WildDiveFunction::
	ld hl, WildSurfaceFromMenuScript
	ld a, [wPlayerState]
	cp PLAYER_DIVE
	jp z, WildQueueFieldMove
	ld hl, WildDiveFromMenuScript
	jp WildQueueMountScript

WildDiveFromMenuScript:
	refreshmap
	special UpdateTimePals
	writetext WildDiveText
	waitbutton
	closetext
	sjump WildDiveScript

WildSurfaceFromMenuScript:
	refreshmap
	special UpdateTimePals
	closetext
	sjump WildSurfaceScript

WildDiveScript:
	callasm .GoDown
	playsound SFX_WATER_GUN
	newloadmap MAPSETUP_LINKRETURN ; it doesn't restore the blocks on the screen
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
	callasm .GoUp
	playsound SFX_WATER_GUN
	newloadmap MAPSETUP_LINKRETURN ; it doesn't restore the blocks on the screen
	end

.GoUp:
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
	ld a, BANK(.Script)
	ld hl, .Script
	call CallScript
	scf
	ret

.Script:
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

; Find a Pokemon that can dive.
	ld hl, wPartySpecies
.party_loop
	ld a, [hli]
	cp -1
	jr z, .no
	ld [wWildNextMount], a
	push hl
	ld hl, WildDiveMons
	ld de, 1
	call IsInArray
	pop hl
	jr nc, .party_loop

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
	text "The water is deep"
	line "here. Use DIVE?"
	done

WildAskSurfaceText:
	text "Go back up to the"
	line "surface?"
	done
