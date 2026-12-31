; Lava on the fire islands above the clouds.
;
; From time to time, the ground shakes and its cracks glow. Then lava floods the lowest ground: what's a beach
; on other islands. After a while it drains away, and leaves some treasures. While the player stands in lava,
; their first Pokemon is burned and loses HP, but never the last one. A FIRE type recovers instead.
;
; The lava is only in wOverworldMapBlocks. Every block of low ground has a flooded one (see .Ranges).

	const_def
	const WILD_FLOOD_WAIT  ; 0
	const WILD_FLOOD_WARN  ; 1
	const WILD_FLOOD_RISE  ; 2
	const WILD_FLOOD_HIGH  ; 3
	const WILD_FLOOD_DRAIN ; 4
DEF NUM_WILD_FLOOD_PHASES EQU const_value

; in overworld updates, but every fourth counts for the first and the last ones
DEF WILD_FLOOD_MIN_WAIT  EQU 150 ; plus up to 63
DEF WILD_FLOOD_WARN_TIME EQU 120
DEF WILD_FLOOD_STEP_TIME EQU 12
DEF WILD_FLOOD_HIGH_TIME EQU 75
DEF WILD_FLOOD_BURN_TIME EQU 30
DEF WILD_FLOOD_MON_TIME  EQU 6
DEF WILD_FLOOD_HP_SHIFT  EQU 3 ; each time, 1/8 of all HP

DEF WILD_FLOOD_TREASURE_CHANCE EQU 8 ; out of 256, for each block
DEF WILD_FLOOD_CRACKS_CHANCE   EQU 90

WildUpdateFlood::
; Called on every overworld update.
	ld a, [wMapTileset]
	cp TILESET_WILDS_SKY_FIRE
	jp nz, WildFloodWait
	ld a, [wScriptRunning]
	and a
	ret nz ; it waits for scripts
	ld hl, wWildFloodBurnTimer
	ld a, [hl]
	and a
	jr z, .no_burn_tick
	dec [hl]
.no_burn_tick
	ld a, [wWildFloodPhase]
	assert WILD_FLOOD_WAIT == 0
	and a
	jr z, .slow
	cp WILD_FLOOD_HIGH
	jr nz, .every_update
.slow
	ld a, [wWildWeatherTimer]
	and %11
	ret nz
.every_update
	ld hl, wWildFloodTimer
	ld a, [hl]
	and a
	jr z, .no_tick
	dec [hl]
.no_tick
	ld a, [wWildFloodPhase]
	cp WILD_FLOOD_HIGH
	jr z, .more_mons
	cp WILD_FLOOD_WARN
	ret nz

; The cracks blink, and faster in the end.
	ld a, [hl]
	and a
	jr z, WildCoolCracks
	and %11111
	ld de, SFX_STRENGTH
	call z, PlaySFX
	ld a, [wWildFloodTimer]
	ld b, a
	and %11
	ret nz
	ld a, b
	cp 48
	jr c, .fast
	srl b
.fast
	bit 2, b
	jr z, WildCoolCracks
	ld hl, .HotColors
	ld de, wBGPals2 palette PAL_BG_ROOF color 1
	ld bc, 3 * COLOR_SIZE
	ld a, BANK(wBGPals2)
	call FarCopyWRAM
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.more_mons
; Pokemon come out of the lava one after the other.
	ld hl, wWildMonTimer
	ld a, [hl]
	cp WILD_FLOOD_MON_TIME + 1
	ret c
	ld [hl], WILD_FLOOD_MON_TIME
	ret

.HotColors:
	RGB 31,14,02
	RGB 31,24,08
	RGB 31,31,22

WildCoolCracks:
	ldh a, [rWBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rWBK], a
	ld hl, wBGPals1 palette PAL_BG_ROOF color 1
	ld de, wBGPals2 palette PAL_BG_ROOF color 1
	ld bc, 3 * COLOR_SIZE
	call CopyBytes
	pop af
	ldh [rWBK], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

WildFloodWait:
	xor a
	assert WILD_FLOOD_WAIT == 0
	ld [wWildFloodPhase], a
	ld [wWildFloodStep], a
	ld a, WILD_FLOOD_MIN_WAIT
	ld [wWildFloodTimer], a
	ret

WildFloodArea::
; An area above the clouds has just been made. Flood it if the last one was.
	ld a, [wMapTileset]
	cp TILESET_WILDS_SKY_FIRE
	ret nz
	ld a, [wWildFloodPhase]
	cp WILD_FLOOD_RISE
	ret c
	cp NUM_WILD_FLOOD_PHASES
	ret nc
	ld b, 4
	jp WildRaiseLava

WildCheckFlood::
; Called above the clouds between the player's steps. Return carry if there's a script.
	ld a, [wMapTileset]
	cp TILESET_WILDS_SKY_FIRE
	jr nz, .no
	ld a, [wWildFloodPhase]
	cp NUM_WILD_FLOOD_PHASES
	call nc, WildFloodWait
	ld a, [wWildFloodTimer]
	and a
	jr nz, .no_change
	call .NextPhase
	ret c
.no_change

	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr z, .no
	ld a, [wPlayerTileCollision]
	cp COLL_LAVA
	jr nz, .no
	ld a, [wWildFloodBurnTimer]
	and a
	jr nz, .no
	ld a, WILD_FLOOD_BURN_TIME
	ld [wWildFloodBurnTimer], a
	call WildTouchLava
	jr nc, .no
	ld a, BANK(WildLavaScript)
	ld hl, WildLavaScript
	call CallScript
	scf
	ret
.no
	and a
	ret

.NextPhase:
	ld a, [wWildFloodPhase]
	ld hl, .Phases
	rst JumpTable
	ret

.Phases:
	table_width 2
	dw .Warn
	dw .Rise
	dw .RiseStep
	dw .Drain
	dw .DrainStep
	assert_table_length NUM_WILD_FLOOD_PHASES

.Warn:
	ld a, WILD_FLOOD_WARN
	ld [wWildFloodPhase], a
	ld a, WILD_FLOOD_WARN_TIME
	ld [wWildFloodTimer], a
	xor a
	ld [wWildFloodTold], a
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr z, .no
	ld a, BANK(WildFloodWarnScript)
	ld hl, WildFloodWarnScript
	call CallScript
	scf
	ret

.Rise:
	call WildCoolCracks
	ld de, SFX_EMBER
	call PlaySFX
	ld a, WILD_FLOOD_RISE
	ld [wWildFloodPhase], a
	xor a
	ld [wWildFloodStep], a
	; fallthrough

.RiseStep:
	call .NextStep
	call WildRaiseLava
	farcall WildRedrawMap
	ld a, [wWildFloodStep]
	cp 3
	jr nz, .no
	ld a, WILD_FLOOD_HIGH
	ld [wWildFloodPhase], a
	ld a, WILD_FLOOD_HIGH_TIME
	ld [wWildFloodTimer], a
	and a
	ret

.Drain:
	ld a, WILD_FLOOD_DRAIN
	ld [wWildFloodPhase], a
	xor a
	ld [wWildFloodStep], a
	; fallthrough

.DrainStep:
	call .NextStep
	call WildDrainLava
	farcall WildRedrawMap
	ld a, [wWildFloodStep]
	cp 3
	jr nz, .no
	call WildFloodWait
	call Random
	and %111111
	add WILD_FLOOD_MIN_WAIT
	ld [wWildFloodTimer], a
	and a
	ret

.NextStep:
; Return in b how many quarters of the blocks have to change.
	ld a, WILD_FLOOD_STEP_TIME
	ld [wWildFloodTimer], a
	ld hl, wWildFloodStep
	inc [hl]
	ld b, [hl]
	ld a, b
	cp 3
	ret c
	ld b, 4
	ret

MACRO flood_blocks
; Call \1 for all blocks: address in hl
	ld hl, wOverworldMapBlocks
	ld de, WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE
.loop\@
	push de
	call \1
	pop de
	inc hl
	dec de
	ld a, d
	or e
	jr nz, .loop\@
	ret
ENDM

WildRaiseLava:
; Flood b quarters of the low ground, and wherever there are cracks or lava already.
	flood_blocks .Raise

.Raise:
	ld a, [hl]
	cp FIRE_CRACKS
	jr c, .no_cracks
	cp FIRE_CRACKS + 3
	jr c, .flood
.no_cracks
	cp SKY_WATER + 1
	jr c, .no_shore
	cp SKY_WATER + %1111
	jr c, .find
.no_shore
	call WildIsFloodTurn
	ret nc
	ld a, [hl]
	cp SKY_SAND
	jr z, .flood
	cp SKY_FEATHER
	jr z, .flood
	cp SKY_ROCK
	jr z, .flood
	cp FIRE_TREASURE
	jr z, .flood
.find
	ld e, a
	ld d, 0 ; from the ground to lava
	call WildFindFloodBlock
	ret nc
	ld [hl], a
	ret
.flood
	ld [hl], FIRE_FLOOD
	ret

WildDrainLava:
; Likewise for draining.
	flood_blocks .Drain

.Drain:
	call WildIsFloodTurn
	ret nc
	ld a, [hl]
	cp FIRE_FLOOD
	jr z, .ground
	ld e, a
	ld d, 1
	call WildFindFloodBlock
	ret nc
	ld [hl], a
	ret

.ground
	push hl
	push bc
	call Random
	pop bc
	pop hl
	ld d, SKY_SAND
	cp WILD_FLOOD_CRACKS_CHANCE
	jr nc, .got_ground
	ld d, FIRE_TREASURE
	cp WILD_FLOOD_TREASURE_CHANCE
	jr c, .got_ground
.modulo
	sub 3
	jr nc, .modulo
	add FIRE_CRACKS + 3
	ld d, a
.got_ground
	ld [hl], d
	ret

WildIsFloodTurn:
; Return carry if the block at hl is one of b quarters.
	ld a, l
	swap a
	xor l
	ld e, a
	rrca
	rrca
	rrca
	xor e
	and %11
	cp b
	ret

WildFindFloodBlock:
; Return carry and the flooded block for block e in a. If d is 1, it's the other way round. Preserves hl and b.
	push hl
	push bc
	ld hl, .Ranges
.loop
	ld a, [hli]
	ld b, a ; how many
	and a
	jr z, .not_found
	ld a, [hli]
	ld c, a ; first block
	ld a, [hli] ; first flooded one
	bit 0, d
	jr z, .got_direction
	push de
	ld d, a
	ld a, c
	ld c, d
	pop de
.got_direction
	push af
	ld a, e
	sub c
	cp b
	jr c, .found
	pop af
	jr .loop
.found
	ld c, a
	pop af
	add c
	pop bc
	pop hl
	scf
	ret
.not_found
	pop bc
	pop hl
	and a
	ret

.Ranges:
; blocks, first one, first flooded one
	db 14, 1, FIRE_FLOODED_COASTS
	db 14, SKY_GRASS + 1, FIRE_FLOODED_CLIFFS
	db 14, SKY_WATER + 1, FIRE_FLOODED_SHORES
	db 9 + 2, SKY_COAST_BELOW_COAST, FIRE_FLOODED_LOWER_COASTS
	assert SKY_SIDE_BELOW_COAST == SKY_COAST_BELOW_COAST + 9
	db 1, MAGNET_STAIRS, FIRE_FLOODED_STAIRS
	db 0

WildTouchLava:
; Change the HP of the first Pokemon that hasn't fainted. Return carry if the player has to be told, with
; whether it's burned in wScriptVar.
	call WildFindLeadMon
	ret nc
	ld c, FIRE
	call WildIsBaseType
	jr z, .fire

	ld a, [wCurPartyMon]
	ld hl, wPartyMon1Status
	call GetPartyLocation
	ld a, [hl]
	and a
	jr nz, .has_status
	ld [hl], 1 << BRN
.has_status
	call .GetHP
; de = de - bc, at least 1
	ld a, e
	sub c
	ld e, a
	ld a, d
	sbc b
	ld d, a
	jr c, .one_left
	or e
	jr nz, .got_hp
.one_left
	ld de, 1
.got_hp
	call .SetHP
	ld de, SFX_BURN
	call PlaySFX
	ld a, TRUE
	jr .tell

.fire
	call .GetHP
	push hl
; Is it healthy already?
	inc hl
	inc hl
	ld a, [hli]
	cp d
	jr nz, .heal
	ld a, [hl]
	cp e
	jr nz, .heal
	pop hl
	and a
	ret
.heal
	pop hl
	push hl
	ld a, e
	add c
	ld e, a
	ld a, d
	adc b
	ld d, a
; at most all of it
	inc hl
	inc hl
	ld a, [hli]
	ld b, a
	ld c, [hl]
	pop hl
	ld a, c
	sub e
	ld a, b
	sbc d
	jr nc, .got_healed
	ld d, b
	ld e, c
.got_healed
	call .SetHP
	ld de, SFX_POTION
	call PlaySFX
	xor a ; FALSE
.tell
	ld [wScriptVar], a
	ld hl, wWildFloodTold
	ld a, [hl]
	and a
	ret nz
	inc [hl]
	scf
	ret

.GetHP:
; Point hl to the HP, and return them in de, and how many are lost or restored in bc.
	ld a, [wCurPartyMon]
	ld hl, wPartyMon1HP
	call GetPartyLocation
	push hl
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld b, a
	ld c, [hl]
rept WILD_FLOOD_HP_SHIFT
	srl b
	rr c
endr
	ld a, b
	or c
	jr nz, .got_part
	inc c
.got_part
	pop hl
	ret

.SetHP:
	ld a, d
	ld [hli], a
	ld [hl], e
	ret

WildFloodWarnScript:
	playsound SFX_STRENGTH
	earthquake 20
	showemote EMOTE_SHOCK, PLAYER, 10
	end

WildLavaScript:
	iffalse .Fire
	showemote EMOTE_SHOCK, PLAYER, 10
	opentext
	writetext .BurnText
	waitbutton
	closetext
	end

.Fire:
	opentext
	writetext .FireText
	waitbutton
	closetext
	end

.BurnText:
	text "The lava burns"
	line "@"
	text_ram wStringBuffer1
	text "!"

	para "It loses HP until"
	line "you get out!"
	done

.FireText:
	text_ram wStringBuffer1
	text " loves"
	line "the lava!"

	para "It's recovering"
	line "HP!"
	done
