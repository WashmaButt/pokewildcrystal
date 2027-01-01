; The field moves of the generated world get better when a Pokemon evolves. Each species has a STAGE_*
; (see data/wild/wild_mon_stages.asm):
; - CUT, SMASH, DIG and HEADBUTT: STAGE_FIRST is enough for what's small, such as a bush or a single rock.
;   STAGE_MIDDLE is for what fills a whole block, such as tall trees, and STAGE_LAST is for everything.
;   data/wild/wild_harvests.asm tells the size of each thing.
; - RIDE, FLY, SURF and DIVE: the player moves faster. WildMountSpeeds makes some faster than others.
; - REPEL: at STAGE_FIRST, only wild Pokemon that aren't stronger than the user stay away. At STAGE_MIDDLE they
;   can be WILD_REPEL_MIDDLE_LEVELS stronger, and at STAGE_LAST all of them do.

WildGetStage:
; Return the STAGE_* of species a in a. Preserves bc and de.
	push bc
	dec a
	ld c, a
	ld b, 0
	ld hl, WildMonStages
	add hl, bc
	ld a, [hl]
	pop bc
	ret

WildIsStrongEnough::
; Return carry if Pokemon [wCurPartyMon] of the party can harvest something of size [wWildHarvestSize].
; If not, remember it in wWildWeakMon.
	ld a, [wCurPartyMon]
	ld c, a
	ld b, 0
	ld hl, wPartySpecies
	add hl, bc
	ld a, [hl]
	call WildGetStage
	ld hl, wWildHarvestSize
	assert HARVEST_SMALL == STAGE_FIRST && HARVEST_MEDIUM == STAGE_MIDDLE && HARVEST_LARGE == STAGE_LAST
	cp [hl]
	ccf
	ret c
	ld a, c
	inc a
	ld [wWildWeakMon], a
	and a
	ret

WildTooWeakScript::
	callasm WildGetWeakMon
	iftrue .Fast
	opentext
.GotTextbox:
	readmem wWildHarvestSize
	ifequal HARVEST_LARGE, .Large
	writetext .EvolveText
	waitbutton
	closetext
	end

.Large:
	writetext .EvolveFullyText
	waitbutton
	closetext
	end

.Fast:
	callasm WildPopUpTooWeak
	end

.EvolveText:
	text_ram wStringBuffer3
	text " isn't"
	line "strong enough."

	para "It takes a #MON"
	line "that has evolved."
	done

.EvolveFullyText:
	text_ram wStringBuffer3
	text " isn't"
	line "strong enough."

	para "It takes a #MON"
	line "that has evolved"
	cont "all the way."
	done

WildTooWeakFromMenuScript::
	refreshmap
	special UpdateTimePals
	callasm WildGetWeakMon
	iffalse WildTooWeakScript.GotTextbox
	closetext
	sjump WildTooWeakScript.Fast

WildGetWeakMon:
; Get its nickname in wStringBuffer3, and set wScriptVar if field moves are fast.
	ld a, [wWildWeakMon]
	dec a
	ld [wCurPartyMon], a
	farcall GetPartyNickname
	farcall WildCheckFastMoves
	ret

WildPopUpTooWeak:
	ld de, SFX_WRONG
	call PlaySFX
	farcall WildPopUpWeak
	ret

WildGetMountStep::
; The player moves on [wWildMount]. Return the STEP_* for that in e, and set wWildStepUpdates if it's
; STEP_MOUNT.
	ld a, [wPlayerState]
	cp PLAYER_SURF_PIKA
	ld e, 24 ; PIKACHU has evolved once
	assert STAGE_MIDDLE == 2
	jr z, .got_speed
	cp PLAYER_SURF
	jr z, .surf
	cp PLAYER_DIVE
	jr z, .stage
	ld a, [wWildMount]
	ld b, a
	ld hl, WildMountSpeeds
.loop
	ld a, [hli]
	cp -1
	jr z, .stage
	cp b
	ld a, [hli]
	jr nz, .loop
	ld e, a
	jr .got_speed

.surf
	ld hl, .SurfSpeeds - 1
	jr .got_table
.stage
	ld hl, .Speeds - 1
.got_table
	push hl
	ld a, [wWildMount]
	call WildGetStage
	pop hl
	ld e, a
	ld d, 0
	add hl, de
	ld e, [hl]
.got_speed
; It's for four steps. If it isn't a multiple of 4, some of them are longer.
	ld a, [wXCoord]
	ld hl, wYCoord
	add [hl]
	and %11
	add e
	srl a
	srl a
	ld e, STEP_BIKE
	cp 4
	ret z
	ld e, STEP_WALK
	cp 8
	ret z
	ld [wWildStepUpdates], a
	ld e, STEP_MOUNT
	ret

.Speeds:
; entries correspond to STAGE_* constants
	table_width 1
	db 16, 15, 14
	assert_table_length NUM_STAGES

.SurfSpeeds:
	table_width 1
	db 32, 24, 16
	assert_table_length NUM_STAGES

WildIsRepelled::
; Return carry if a Pokemon of the party uses REPEL well enough for a wild one at level b. Preserves bc and de.
	ld a, [wWildRepel]
	cp WILD_USING_REPEL
	jr nz, .no
	ld a, [wWildCharmer] ; whoever uses it
	and a
	jr z, .yes ; an older version didn't remember that
	call WildGetStage
	cp STAGE_LAST
	jr z, .yes
	push bc
	push de
	ld c, 1
	cp STAGE_FIRST
	jr z, .got_levels
	ld c, 1 + WILD_REPEL_MIDDLE_LEVELS
.got_levels
	ld a, [wPartyCount]
	ld d, a
	ld hl, wPartyMon1Species
.loop
	ld a, [wWildCharmer]
	cp [hl]
	jr nz, .next
	push hl
	push bc
	ld bc, MON_LEVEL
	add hl, bc
	pop bc
	ld a, [hl]
	pop hl
	add c
	ld e, a
	ld a, b
	cp e
	jr c, .done
.next
	push bc
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	pop bc
	dec d
	jr nz, .loop
	and a
.done
	pop de
	pop bc
	ret

.yes
	scf
	ret
.no
	and a
	ret

INCLUDE "data/wild/wild_mon_stages.asm"
