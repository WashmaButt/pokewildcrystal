; Celebi's shrine, the one from ILEX FOREST. There's one in the world, in a glade of a forest away
; from the camp.
;
; It's in one of the areas the player goes to where there's room for it. A hash of the area's place
; decides if it's there, but one of the first few areas has it for sure. From then on, wWildShrineX
; and wWildShrineY are its block coordinates in the world.

WildPlaceShrine::
; Put the shrine in wOverworldMapBlocks if it's in the current area or next to it.
	ld hl, wWildShrineX
	ld a, [hli]
	or [hl]
	jr nz, .chosen
	call .Choose
	ret nc
.chosen
	ld a, [wWildShrineX]
	ld d, a
	ld a, [wWildShrineY]
	ld e, a
	ld a, [wWildShrinePage]
	call WildIsBlockNear
	ret nz
	ld hl, .Glade
.loop
	ld a, [hli]
	cp -128
	ret z
	ld b, a
	ld a, [hli]
	ld c, a
	ld a, [hli]
	push hl
	call .Place
	pop hl
	jr .loop

.Glade:
; x and y from the shrine, and the block
	db -1, -1, WILDS_SHRINE_TREES
	db  0, -1, WILDS_SHRINE_TREES
	db  1, -1, WILDS_SHRINE_TREES
	db -1,  0, WILDS_SHRINE_TREES
	db  0,  0, WILDS_BLOCK_SHRINE
	db  1,  0, WILDS_SHRINE_TREES
	db -1,  1, WILDS_SHRINE_GROUND
	db  0,  1, WILDS_SHRINE_GROUND
	db  1,  1, WILDS_SHRINE_GROUND
	db -128

.Place:
; Put block a at b, c from the shrine, if that's in the buffer.
	push af
	ld a, [wWildOriginX]
	ld d, a
	ld a, [wWildShrineX]
	add b
	sub d
	add MAP_CONNECTION_PADDING_WIDTH
	ld b, a
	ld a, [wWildOriginY]
	ld d, a
	ld a, [wWildShrineY]
	add c
	sub d
	add MAP_CONNECTION_PADDING_WIDTH
	cp WILDS_BUFFER_SIZE
	jr nc, .outside
	ld c, a
	ld a, b
	cp WILDS_BUFFER_SIZE
	jr nc, .outside
	call WildGetShrineBlock
	pop af
	cp WILDS_SHRINE_TREES
	jr nz, .got_block
; Any trees will do.
	ld a, [hl]
	cp WILDS_LARGE_TREE_BLOCKS
	ret nc
	cp WILDS_BIOME_BLOCKS + BIOME_DEEP_FOREST * NUM_WILDS_BIOME_BLOCKS + WILDS_TREES
	ret z
	ld a, WILDS_SHRINE_TREES
.got_block
	ld [hl], a
	ret

.outside
	pop af
	ret

.IsNewArea:
; Return carry if WildPlaceShrine would look for a spot. d = the area, unless it's too close to the camp.
	ld a, [wWildOriginX]
	add WILDS_CAMP_X
	ld d, a
	ld a, [wWildOriginY]
	add WILDS_CAMP_Y
	ld e, a
	ld a, [wWildPage]
	call WildGetCampDistance
	cp WILD_SHRINE_DISTANCE
	ccf
	ret nc
; Never think twice about the same area in a row.
	ld a, [wWildOriginX]
	swap a
	ld b, a
	ld a, [wWildOriginY]
	or b
	ld d, a
	ld hl, wWildShrineLastArea
	cp [hl]
	jr nz, .new_area
	ld a, [wWildPage]
	ld hl, wWildShrineLastPage
	cp [hl]
	ret z ; without carry
.new_area
	scf
	ret

.Choose:
; Return carry if the shrine is in the current area from now on.
	call .IsNewArea
	ret nc
	push de
	call .FindSpot
	pop de
	ret nc
	ld hl, wWildSeed
	ld a, [wWildPage]
	add d
	ld e, 4
.hash_loop
	add [hl]
	inc hl
	ld c, a
	add a
	add a
	add c
	swap a
	dec e
	jr nz, .hash_loop
	and WILD_SHRINE_HASH_MASK
	jr z, .take
	ld hl, wWildShrineTries
	ld a, [hl]
	cp WILD_SHRINE_TRIES
	jr nc, .take
	inc [hl]
	ld a, d
	ld [wWildShrineLastArea], a
	ld a, [wWildPage]
	ld [wWildShrineLastPage], a
	and a
	ret

.take
	ld hl, wWildGenCellX
	ld a, [wWildOriginX]
	sub MAP_CONNECTION_PADDING_WIDTH
	add [hl]
	ld [wWildShrineX], a
	ld d, a
	inc hl
	ld a, [wWildOriginY]
	sub MAP_CONNECTION_PADDING_WIDTH
	add [hl]
	ld [wWildShrineY], a
	ld e, a
	call WildGetBlockPage
	ld [wWildShrinePage], a
	scf
	ret

.FindSpot:
; Return carry if there's room for the shrine at wWildGenCellX, wWildGenCellY of the buffer.
	ld c, MAP_CONNECTION_PADDING_WIDTH + 5
.row
	ld b, MAP_CONNECTION_PADDING_WIDTH + 4
.column
	push bc
	call .CheckSpot
	pop bc
	jr c, .found
	inc b
	ld a, b
	cp MAP_CONNECTION_PADDING_WIDTH + 12
	jr nz, .column
	inc c
	ld a, c
	cp MAP_CONNECTION_PADDING_WIDTH + 11
	jr nz, .row
	and a
	ret
.found
	ld hl, wWildGenCellX
	ld a, b
	ld [hli], a
	ld [hl], c
	scf
	ret

.CheckSpot:
; All around must be forest, and there must be a way in from below.
	dec b
	dec c
	call WildGetShrineBlock
	ld de, WILDS_BUFFER_SIZE - 3
	ld b, 3
.check_row
	ld c, 3
.check_block
	ld a, [hli]
	push hl
	call .GetKind
	pop hl
	ret nc
	dec c
	jr nz, .check_block
	add hl, de
	dec b
	jr nz, .check_row
	ld b, 2
.open_row
	ld c, 3
.open_block
	ld a, [hli]
	push hl
	call .GetKind
	pop hl
	ret nc
	and a
	ret nz ; without carry
	dec c
	jr nz, .open_block
	add hl, de
	dec b
	jr nz, .open_row
	scf
	ret

.GetKind:
; Return carry if block a is in a forest, and a = 0 if it can be walked on.
	push bc
	ld c, a
	ld hl, .Kinds
.kind_loop
	ld a, [hli]
	ld b, a
	inc a
	jr z, .none
	ld a, c
	sub b
	cp [hl]
	inc hl
	ld a, [hli]
	jr nc, .kind_loop
	pop bc
	scf
	ret
.none
	pop bc
	and a
	ret

.Kinds:
; first block, number of blocks, FALSE if they can be walked on
	db WILDS_BIOME_BLOCKS + BIOME_FOREST * NUM_WILDS_BIOME_BLOCKS, 2, FALSE
	db WILDS_BIOME_BLOCKS + BIOME_FOREST * NUM_WILDS_BIOME_BLOCKS + 2, 2, TRUE
	db WILDS_BIOME_BLOCKS + BIOME_DEEP_FOREST * NUM_WILDS_BIOME_BLOCKS, 2, FALSE
	db WILDS_BIOME_BLOCKS + BIOME_DEEP_FOREST * NUM_WILDS_BIOME_BLOCKS + 2, 2, TRUE
	db WILDS_GRASS_BLOCKS + BIOME_FOREST * NUM_WILDS_GRASS_BLOCKS, NUM_WILDS_GRASS_BLOCKS, FALSE
	db WILDS_GRASS_BLOCKS + BIOME_DEEP_FOREST * NUM_WILDS_GRASS_BLOCKS, NUM_WILDS_GRASS_BLOCKS, FALSE
	db WILDS_LARGE_TREE_BLOCKS + 1, 2, TRUE ; of both
	db -1 ; end

WildCheckNextShrine::
; Return carry if the shrine is in the area that's being prepared, or if it may be there when the player gets
; there.
	ld a, 1
	ldh [rWBK], a
	ld hl, wWildShrineX
	ld a, [hli]
	or [hl]
	jr z, .not_chosen
	ld a, [wWildOriginX]
	sub MAP_CONNECTION_PADDING_WIDTH + 1
	ld b, a
	ld a, [wWildShrineX]
	ld d, a
	sub b
	cp WILDS_BUFFER_SIZE + 2
	ret nc
	ld a, [wWildOriginY]
	sub MAP_CONNECTION_PADDING_WIDTH + 1
	ld b, a
	ld a, [wWildShrineY]
	ld e, a
	sub b
	cp WILDS_BUFFER_SIZE + 2
	ret nc
	ld a, [wWildShrinePage]
	call WildIsBlockNear
	scf
	ret z
	and a
	ret

.not_chosen
	call WildPlaceShrine.IsNewArea
	ret nc
	ld a, BANK(wWildLoadBlocks)
	ldh [rWBK], a
	call WildPlaceShrine.FindSpot
	ld a, 1
	ldh [rWBK], a
	ret

WildGetShrineBlock:
; Point hl to the block at b, c of the buffer.
	push bc
	ld hl, wOverworldMapBlocks
	ldh a, [rWBK]
	and %111
	cp BANK(wWildLoadBlocks)
	jr nz, .got_area
	ld hl, wWildLoadBlocks
.got_area
	ld a, c
	ld bc, WILDS_BUFFER_SIZE
	call AddNTimes
	pop bc
	ld c, b
	ld b, 0
	add hl, bc
	ret

WildTryShrine::
; Called when the player presses A. Return carry if the shrine is in front of them.
	ld a, [wPlayerDirection]
	and %1100
	cp OW_UP
	jr nz, .no
	ld a, [wMapTileset]
	cp TILESET_WILDS
	jr nz, .no
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr z, .no
	call GetFacingTileCoord
	cp COLL_WALL
	jr nz, .no
	call GetBlockLocation
	ld a, [hl]
	cp WILDS_BLOCK_SHRINE
	jr nz, .no
	ld a, BANK(WildShrineScript)
	ld hl, WildShrineScript
	call CallScript
	scf
	ret
.no
	and a
	ret

WildCanMakeGSBall::
; Return carry if the menu has the recipe of the GS BALL: once the player has seen what it's for,
; and as long as it's of use. Preserves bc and de.
	push bc
	push de
	ld a, [wWildShrineFlags]
	and 1 << WILD_SHRINE_FOUND_F | 1 << WILD_CELEBI_CAUGHT_F
	cp 1 << WILD_SHRINE_FOUND_F
	jr nz, .no
	call WildHasGSBall
	ccf
	jr .done
.no
	and a
.done
	pop de
	pop bc
	ret

WildHasGSBall:
	ld a, GS_BALL
	ld [wCurItem], a
	jp CheckItem

WildShrineScript:
	callasm .Look
	iftrue .HasGSBall
	jumptext WildShrineText

.HasGSBall:
	opentext
	writetext WildShrineGSBallText
	yesorno
	iftrue .Insert
	closetext
	end

.Insert:
; the same as in ILEX FOREST
	takeitem GS_BALL
	writetext WildInsertGSBallText
	waitbutton
	closetext
	callasm .HideMons
	pause 20
	showemote EMOTE_SHOCK, PLAYER, 20
	special FadeOutMusic
	applymovement PLAYER, .StepBack
	pause 30
	turnobject PLAYER, DOWN
	pause 20
	callasm .LoadCelebiPal
	special CelebiShrineEvent
	loadwildmon CELEBI, 30
	startbattle
	special CheckCaughtCelebi
	iffalse .NotCaught
	callasm .Caught
.NotCaught:
	reloadmapafterbattle
	end

.StepBack:
	fix_facing
	slow_step DOWN
	remove_fixed_facing
	step_end

.Look:
; Set wScriptVar if the player has the GS BALL.
	ld hl, wWildShrineFlags
	set WILD_SHRINE_FOUND_F, [hl]
	xor a
	ld [wScriptVar], a
	bit WILD_CELEBI_CAUGHT_F, [hl]
	ret nz
	ld a, [wPlayerState]
	and a ; PLAYER_NORMAL
	ret nz
	call WildHasGSBall
	ret nc
	ld a, TRUE
	ld [wScriptVar], a
	ret

.Caught:
	ld hl, wWildShrineFlags
	set WILD_CELEBI_CAUGHT_F, [hl]
	ret

.HideMons:
; Everyone else leaves, even the player's Pokemon. It comes back after the battle.
	ld hl, wWildFollowerFlags
	res WILD_FOLLOWER_SHOWN_F, [hl]
	ld c, 0
.hide_loop
	push bc
	farcall WildRemoveMon
	pop bc
	inc c
	ld a, c
	cp NUM_WILD_MONS
	jr nz, .hide_loop
	ret

.LoadCelebiPal:
; This palette has the colors of a wild Pokemon.
	ld hl, .CelebiPal
	ld de, wOBPals2 palette PAL_OW_GREEN
	ld bc, PALETTE_SIZE
	ld a, BANK(wOBPals2)
	call FarCopyWRAM
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.CelebiPal:
	RGB 27,31,27, 31,19,10, 07,23,03, 00,00,00

WildShrineText:
	text "A small SHRINE…"

	para "It's in honor of"
	line "the forest's"
	cont "protector…"

	para "There's a hole the"
	line "size of a BALL."
	done

WildShrineGSBallText:
	text "A small SHRINE…"

	para "It looks like the"
	line "GS BALL would fit"
	cont "inside its hole."

	para "Want to put the GS"
	line "BALL here?"
	done

WildInsertGSBallText:
	text "<PLAYER> put in the"
	line "GS BALL."
	done
