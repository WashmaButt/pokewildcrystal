; Lightning on the storm islands above the clouds.
;
; A shadow blinks where it's about to strike: on a tree, on the ground, or under the player, who has a moment to
; get away. A tree burns down, and leaves some CHARCOAL. If the player is hit, their first Pokemon is
; paralyzed, or charged if it's an Electric type. Burnt trees are only in wOverworldMapBlocks, so they're back once
; the player has been in another area.

	const_def
	const WILD_STORM_WAIT   ; 0
	const WILD_STORM_SHADOW ; 1
	const WILD_STORM_FIRE   ; 2
	const WILD_STORM_CANCEL ; 3 the tiles of the weather have to be loaded again
DEF NUM_WILD_STORM_PHASES EQU const_value

; in overworld updates
DEF WILD_STORM_SHADOW_TIME EQU 42
DEF WILD_STORM_FIRE_TIME   EQU 150
; every other update counts for this one
DEF WILD_STORM_MIN_WAIT    EQU 80 ; plus up to 127
DEF WILD_STORM_PLAYER_CHANCE EQU 85 ; out of 256, to aim at the player

; there's only rain on these islands, so the shadow has the tiles for snow and sand
DEF WILD_STORM_TILE EQU WILD_WEATHER_TILE + 2

; Targets are cells of wOverworldMapBlocks, so the player's is this much further than their coordinates.
DEF WILD_STORM_MARGIN EQU MAP_CONNECTION_PADDING_WIDTH * 2

WildDrawStorm::
; Called on every overworld update.
	ld a, [wMapTileset]
	cp TILESET_WILDS_SKY_STORM
	ld a, [wWildStormPhase]
	jr nz, .cancel
	cp NUM_WILD_STORM_PHASES
	jr nc, .reset
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr z, .cancel_shadow
	ld a, [wScriptRunning]
	and a
	jr nz, .no_tick ; it waits for scripts
	ld a, [wWildStormPhase]
	and a
	assert WILD_STORM_WAIT == 0
	jr nz, .every_update
	ld a, [wWildWeatherTimer]
	rrca
	ret c
.every_update
	ld hl, wWildStormTimer
	ld a, [hl]
	and a
	jr z, .no_tick
	dec [hl]
.no_tick
	ld a, [wWildStormPhase]
	cp WILD_STORM_SHADOW
	ret nz
	jr .DrawShadow

.cancel_shadow
	ld a, [wWildStormPhase]
	cp WILD_STORM_SHADOW
	ret nz
	jr .has_shadow
.cancel
	and a
	ret z
	cp WILD_STORM_SHADOW
	jr nz, .reset
.has_shadow
	ld a, WILD_STORM_CANCEL
	jr .got_phase
.reset
	xor a ; WILD_STORM_WAIT
.got_phase
	ld [wWildStormPhase], a
	ld a, WILD_STORM_MIN_WAIT
	ld [wWildStormTimer], a
	ret

.DrawShadow:
; It grows and blinks faster.
	ld a, [wWildStormTimer]
	ld hl, .Small
	cp WILD_STORM_SHADOW_TIME - 8
	jr nc, .got_size
	bit 2, a
	jr z, .slow_blink
	cp 16
	ret nc
	bit 1, a
	ret nz
.slow_blink
	ld hl, .Medium
	cp WILD_STORM_SHADOW_TIME - 16
	jr nc, .got_size
	ld hl, .Large
.got_size
	ldh a, [hSCX]
	ld b, a
	ld a, [wWildStormPixelX]
	sub b
	ld d, a
	ldh a, [hSCY]
	ld b, a
	ld a, [wWildStormPixelY]
	sub b
	ld e, a
.sprite_loop
	ld a, [hli]
	cp -1
	ret z
	push de
	add d
	cp SCREEN_WIDTH_PX + OAM_X_OFS
	jr nc, .skip_x
	ld d, a
	ld a, [hli]
	add e
	cp SCREEN_HEIGHT_PX + OAM_Y_OFS
	jr nc, .skip_y
	ld e, a
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	push hl
	farcall WildAddSprite
	pop hl
.next_sprite
	pop de
	jr .sprite_loop
.skip_x
	inc hl
.skip_y
	inc hl
	inc hl
	jr .next_sprite

MACRO storm_shadow
; x, y from its center, tile, flips
	db \1 + OAM_X_OFS, \2 + OAM_Y_OFS, WILD_STORM_TILE + \3, PAL_OW_EMOTE | \4
ENDM

.Small:
	storm_shadow -4, -4, 0, 0
	db -1
.Medium:
	storm_shadow -8, -8, 1, 0
	storm_shadow  0, -8, 1, OAM_XFLIP
	storm_shadow -8,  0, 1, OAM_YFLIP
	storm_shadow  0,  0, 1, OAM_XFLIP | OAM_YFLIP
	db -1
.Large:
	storm_shadow -12, -8, 1, 0
	storm_shadow  -4, -8, 2, 0
	storm_shadow   4, -8, 1, OAM_XFLIP
	storm_shadow -12,  0, 1, OAM_YFLIP
	storm_shadow  -4,  0, 2, OAM_YFLIP
	storm_shadow   4,  0, 1, OAM_XFLIP | OAM_YFLIP
	db -1

WildCheckStorm::
; Called above the clouds between the player's steps, unless they're flying. Return carry if lightning strikes.
	ld a, [wWildStormPhase]
	cp WILD_STORM_CANCEL
	jr z, .reload
	ld a, [wMapTileset]
	cp TILESET_WILDS_SKY_STORM
	jr nz, .no
	ld a, [wWildStormPhase]
	and a
	assert WILD_STORM_WAIT == 0
	jr z, .wait
	push af
	call .CheckOrigin
	jr nz, .left
	pop af
	cp WILD_STORM_FIRE
	jr z, .fire
	call WildStormFindPixel
	ld a, [wWildStormTimer]
	and a
	jr nz, .no
	ld a, BANK(WildStormScript)
	ld hl, WildStormScript
	call CallScript
	scf
	ret

.left
; It's the same as if it had been canceled.
	pop af
	cp WILD_STORM_SHADOW
	jr nz, .start_waiting
.reload
	xor a ; WILD_STORM_WAIT
	ld [wWildStormPhase], a
	farcall WildLoadWeatherGFX
.start_waiting
	call WildStormWait
.no
	and a
	ret

.wait
	ld a, [wWildStormTimer]
	and a
	jr nz, .no
	call .FindTarget
	jr nc, .start_waiting
	ld a, [wWildOriginX]
	ld [wWildStormOriginX], a
	ld a, [wWildOriginY]
	ld [wWildStormOriginY], a
	call WildStormFindPixel
	ld a, WILD_STORM_SHADOW_TIME
	ld [wWildStormTimer], a
	ld a, WILD_STORM_SHADOW
	ld [wWildStormPhase], a
	call WildLoadStormGFX
	and a
	ret

.fire
	call WildStormGetTargetBlock
	ld a, [hl]
	sub STORM_BURNING_TREE
	cp 2
	jr nc, .start_waiting ; the area was made again
	ld a, [wWildStormTimer]
	and a
	jr z, .burnt_down
	ldh a, [hJoyDown]
	and PAD_CTRL_PAD
	jr nz, .no
	ld a, [wWildStormTimer]
	and %1000
	ld b, STORM_BURNING_TREE
	jr z, .got_frame
	inc b
.got_frame
	ld a, [hl]
	cp b
	jr z, .no
	ld [hl], b
	farcall WildRedrawMap
	jr .no

.burnt_down
	ld [hl], STORM_CHARCOAL
	farcall WildRedrawMap
	jr .start_waiting

.CheckOrigin:
; Return z if the player is still in the area with the target.
	ld a, [wWildOriginX]
	ld hl, wWildStormOriginX
	cp [hl]
	ret nz
	ld a, [wWildOriginY]
	inc hl
	assert wWildStormOriginY == wWildStormOriginX + 1
	cp [hl]
	ret

.FindTarget:
; Choose where to strike: at the player, a tree on the screen or another place there. Return carry if there's one.
	call Random
	cp WILD_STORM_PLAYER_CHANCE
	jr nc, .not_player
	ld a, [wXCoord]
	add WILD_STORM_MARGIN
	ld [wWildStormX], a
	ld a, [wYCoord]
	add WILD_STORM_MARGIN
	ld [wWildStormY], a
	scf
	ret
.not_player
	ld c, 32 ; tries
	ld b, FALSE ; whether there's a place already
.try
	call Random
	and %1111
	cp SCREEN_WIDTH / 2
	jr nc, .next_try
	ld d, a
	call Random
	swap a
	and %111
	inc a
	ld e, a
	ld a, [wXCoord]
	add d
	add WILD_STORM_MARGIN - 4 ; where the player is on the screen
	ld d, a
	ld a, [wYCoord]
	add e
	add WILD_STORM_MARGIN - 4
	ld e, a
	push bc
	call WildStormGetBlock
	pop bc
	ld a, [hl]
	cp STORM_TREE
	jr z, .tree
; the ground, but not the air
	cp SKY_GROUND
	jr z, .ground
	cp SKY_SAND
	jr z, .ground
	cp STORM_ASHES
	jr c, .next_try
.ground
	ld b, TRUE
	ld a, d
	ld [wWildStormX], a
	ld a, e
	ld [wWildStormY], a
.next_try
	dec c
	jr nz, .try
	ld a, b
	cp TRUE
	ccf
	ret
.tree
	res 0, d
	res 0, e
	ld a, d
	ld [wWildStormX], a
	ld a, e
	ld [wWildStormY], a
	scf
	ret

WildLoadStormGFX::
; If there's a shadow, replace some tiles of the weather with those for it.
	ld a, [wWildStormPhase]
	cp WILD_STORM_SHADOW
	ret nz
	ld de, .GFX
	ld hl, vTiles0 tile WILD_STORM_TILE
	lb bc, BANK(.GFX), 3
	jp Get2bpp

.GFX:
INCBIN "gfx/overworld/wild_storm.2bpp"

WildStormWait:
	xor a ; WILD_STORM_WAIT
	ld [wWildStormPhase], a
	call Random
	and %1111111
	add WILD_STORM_MIN_WAIT
	ld [wWildStormTimer], a
	ret

WildStormGetTargetBlock:
; Point hl to the block of the target.
	ld a, [wWildStormX]
	ld d, a
	ld a, [wWildStormY]
	ld e, a
	; fallthrough

WildStormGetBlock:
; Point hl to the block with cell d, e. Preserves de.
	ld a, e
	srl a
	ld hl, wOverworldMapBlocks
	ld bc, WILDS_BUFFER_SIZE
	call AddNTimes
	ld c, d
	srl c
	ld b, 0
	add hl, bc
	ret

WildStormFindPixel:
; Set wWildStormPixelX and wWildStormPixelY to the center of the shadow on the background map. The player can't be in
; the middle of a step.
	call WildStormGetTargetBlock
	ld a, [hl]
	ld bc, 0
	cp STORM_TREE
	jr nz, .got_offset
	lb bc, TILE_WIDTH, 2 * TILE_WIDTH ; the foot of the tree
.got_offset
	ld a, [wXCoord]
	add WILD_STORM_MARGIN - 4
	cpl
	inc a
	add d
	swap a
	add b
	add TILE_WIDTH
	ld hl, hSCX
	add [hl]
	ld [wWildStormPixelX], a
	ld a, [wYCoord]
	add WILD_STORM_MARGIN - 4
	cpl
	inc a
	add e
	swap a
	add c
	add TILE_WIDTH
	ld hl, hSCY
	add [hl]
	ld [wWildStormPixelY], a
	ret

WildStormScript:
	callasm .Strike
	ifequal WILD_STORM_PARALYZED, .Paralyzed
	ifequal WILD_STORM_CHARGED, .Charged
	ifequal WILD_STORM_GROUNDED, .Grounded
	iffalse .end
; It hit the player, but nothing else happens.
	showemote EMOTE_SHOCK, PLAYER, 15
.end
	end
.Paralyzed:
	showemote EMOTE_BOLT, PLAYER, 15
	opentext
	writetext .ParalyzedText
	playsound SFX_THUNDERSHOCK
	waitbutton
	closetext
	end
.Charged:
	showemote EMOTE_BOLT, PLAYER, 15
	opentext
	writetext .ChargedText
	playsound SFX_FULL_HEAL
	waitbutton
	closetext
	end
.Grounded:
	showemote EMOTE_BOLT, PLAYER, 15
	opentext
	writetext .GroundedText
	waitbutton
	closetext
	end

.ParalyzedText:
	text "Lightning struck!"

	para "@"
	text_ram wStringBuffer1
	text " is"
	line "paralyzed!"
	done

.ChargedText:
	text "Lightning struck!"

	para "@"
	text_ram wStringBuffer1
	text " is"
	line "charged up!"

	para "Its HP and PP were"
	line "restored!"
	done

.GroundedText:
	text "Lightning struck!"

	para "It doesn't affect"
	line "@"
	text_ram wStringBuffer1
	text "!"
	done

.Strike:
	ld b, 0 ; the ground
	call WildStormGetTargetBlock
	ld a, [hl]
	cp STORM_TREE
	jr nz, .got_height
	ld b, 2 * TILE_WIDTH ; the top of the tree
.got_height
	ld hl, hSCX
	ld a, [wWildStormPixelX]
	sub [hl]
	add OAM_X_OFS - TILE_WIDTH / 2
	ld [wWildSceneX], a
	ld hl, hSCY
	ld a, [wWildStormPixelY]
	sub [hl]
	sub b
	add OAM_Y_OFS - TILE_WIDTH / 2
	ld [wWildSceneY], a
	xor a ; WILD_STORM_WAIT
	ld [wWildStormPhase], a
	farcall WildPlayStrike

; What did it hit?
	ld a, [wWildStormPhase]
	cp WILD_STORM_FIRE
	ld a, WILD_STORM_MISSED
	jr z, .got_result
	call WildStormWait
	ld a, [wXCoord]
	add WILD_STORM_MARGIN
	ld hl, wWildStormX
	cp [hl]
	ld a, WILD_STORM_MISSED
	jr nz, .got_result
	ld a, [wYCoord]
	add WILD_STORM_MARGIN
	ld hl, wWildStormY
	cp [hl]
	ld a, WILD_STORM_MISSED
	jr nz, .got_result
	call .HitMon
.got_result
	ld [wScriptVar], a
	ret

.HitMon:
; Return the WILD_STORM_* for the first Pokemon that hasn't fainted in a, and its nickname in wStringBuffer1.
	call WildFindLeadMon
	ld a, WILD_STORM_HIT
	ret nc
	ld c, ELECTRIC
	call WildIsBaseType
	jr z, .charge
	ld c, GROUND
	call WildIsBaseType
	ld a, WILD_STORM_GROUNDED
	ret z
	ld a, [wCurPartyMon]
	ld hl, wPartyMon1Status
	call GetPartyLocation
	ld a, [hl]
	and a
	ld a, WILD_STORM_HIT
	ret nz
	ld [hl], 1 << PAR
	ld a, WILD_STORM_PARALYZED
	ret
.charge
	farcall HealPartyMon
	ld a, WILD_STORM_CHARGED
	ret

	const_def
	const WILD_STORM_MISSED    ; 0
	const WILD_STORM_HIT       ; 1
	const WILD_STORM_PARALYZED ; 2
	const WILD_STORM_CHARGED   ; 3
	const WILD_STORM_GROUNDED  ; 4

WildFindLeadMon:
; Find the first Pokemon that hasn't fainted. Return carry if there's one, with its place in wCurPartyMon, its
; nickname in wStringBuffer1 and its base data loaded.
	ld a, [wPartyCount]
	and a
	ret z
	ld c, a
	ld b, 0
.mon_loop
	ld a, b
	push bc
	ld hl, wPartySpecies
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]
	cp EGG
	jr z, .next_mon
	ld a, c
	ld hl, wPartyMon1HP
	call GetPartyLocation
	ld a, [hli]
	or [hl]
	jr nz, .got_mon
.next_mon
	pop bc
	inc b
	ld a, b
	cp c
	jr c, .mon_loop
	and a
	ret

.got_mon
	pop bc
	ld a, b
	ld [wCurPartyMon], a
	ld hl, wPartyMonNicknames
	call SkipNames
	ld de, wStringBuffer1
	ld bc, MON_NAME_LENGTH
	call CopyBytes
	ld a, [wCurPartyMon]
	ld hl, wPartyMon1Species
	call GetPartyLocation
	ld a, [hl]
	ld [wCurSpecies], a
	call GetBaseData
	scf
	ret

WildIsBaseType:
; Return z if one of the types in the base data is c.
	ld a, [wBaseType1]
	cp c
	ret z
	ld a, [wBaseType2]
	cp c
	ret

WildStormHitBlock::
; Set the tree on fire, or leave a mark on plain ground.
	call WildStormGetTargetBlock
	ld a, [hl]
	cp STORM_TREE
	jr z, .tree
	cp SKY_GROUND
	jr z, .ground
	cp SKY_SAND
	ret nz
.ground
	ld a, e
	and 1
	add a
	ld b, a
	ld a, d
	and 1
	add b
	add STORM_SCORCHED
	ld [hl], a
	jr .redraw
.tree
	ld [hl], STORM_BURNING_TREE
	ld a, WILD_STORM_FIRE
	ld [wWildStormPhase], a
	ld a, WILD_STORM_FIRE_TIME
	ld [wWildStormTimer], a
.redraw
	farcall WildRedrawMap
	ret
