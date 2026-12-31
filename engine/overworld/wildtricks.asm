; Rare Pokemon that have to be outwitted. They can be anywhere on the ground, instead of another wild Pokemon, as
; well as in the habitats that they have in data/wild/wilds.asm.
;
; ABRA teleports away as soon as it sees the player coming, and is gone after a few times. It looks around, but
; it doesn't see what is behind its back: whoever gets there finds it asleep.
;
; DITTO looks like a Pokemon that lives there, but something is odd about it: it wobbles now and then, and its kind
; of trick (DITTO_* constant) gives it away. Talking to it unmasks it, but it slips away from those who
; walk into it for a battle without having noticed.

DEF WILD_ABRA_CHANCE  EQU 4 ; out of 256 new Pokemon
DEF WILD_DITTO_CHANCE EQU 4

DEF ABRA_SIGHT        EQU 3 ; cells
DEF ABRA_JUMP         EQU 4 ; likewise, from the player to where it teleports
DEF ABRA_JUMPS        EQU 3
DEF ABRA_JUMP_TIME    EQU 24 ; overworld updates
DEF ABRA_TURN_CHANCE  EQU 5 percent ; of a rest

	const_def
	const ABRA_CALM
	const ABRA_VANISHING
	const ABRA_APPEARING

	const_def
	const DITTO_COLOR  ; one of its colors is wrong
	const DITTO_WOBBLE ; it wobbles more often
	const DITTO_MIRROR ; it does what the player does
	const DITTO_MIRROR_2
DEF NUM_DITTO_KINDS EQU const_value

DEF DITTO_WOBBLE_TIME EQU 24 ; overworld updates
DEF DITTO_BUMP_TIME   EQU 20 ; likewise, that the player has to push it for

DEF TRICK_WANDER EQU $fe ; instead of a step: walk around like others

WildChooseTrick::
; Sometimes replace the new Pokemon, [wTempWildMonSpecies], with ABRA or a DITTO that looks like it.
	xor a
	ld [wWildDittoNext], a
; Is it the SUDOWOODO that looks like a tree (see engine/overworld/wildtree.asm)?
	ld a, [wWildTreeSlot]
	dec a
	ld hl, wWildMonSlot
	cp [hl]
	ret z
	ld a, [wWildMonNewMovement]
	cp SPRITEMOVEDATA_WILD_MON
	ret nz
	ld a, [wPlayerState]
	cp PLAYER_DIVE
	ret z
	ld a, [wTempWildMonSpecies]
	cp DITTO
	jr z, .natural_ditto
	call Random
	cp WILD_ABRA_CHANCE
	jr c, .abra
	cp WILD_ABRA_CHANCE + WILD_DITTO_CHANCE
	ret nc
.disguise
	ld a, [wWildDitto]
	and a
	ret nz
	ld a, [wTempWildMonSpecies]
	ld hl, .NoDisguises
	ld de, 1
	call IsInArray
	ret c
	ld a, TRUE
	ld [wWildDittoNext], a
	ret

.natural_ditto
; It isn't seen without a disguise. If there's another one already, this is what it looks like instead.
	call Random
	and %11
	ld e, a
	ld d, 0
	ld hl, .NaturalDisguises
	add hl, de
	ld a, [hl]
	ld [wTempWildMonSpecies], a
	jr .disguise

.abra
	ld a, [wWildAbra]
	and a
	ret nz
	ld a, ABRA
	ld [wTempWildMonSpecies], a
	ret

.NaturalDisguises:
; from the habitats of DITTO
	db DROWZEE, NATU, SNUBBULL, CLEFAIRY

.NoDisguises:
; the friendly ones, and those that do something of their own
	db CHANSEY, BLISSEY, BELLOSSOM, MARILL, JUMPLUFF, MAGNETON, UNOWN, ABRA, DITTO
	db -1

WildStartTrick::
; The new Pokemon is in slot [wWildMonSlot]. Return carry if it's a DITTO.
	ld a, [wWildMonSlot]
	ld c, a
	call WildGetTrickSpecies
	cp ABRA
	jr z, .abra
	ld b, a
	ld a, [wWildDittoNext]
	and a
	ret z
	xor a
	ld [wWildDittoNext], a
	ld [wWildDittoTimer], a
	ld [wWildDittoBumps], a
	ld a, b
	ld [wWildDittoSpecies], a
	ld a, c
	inc a
	ld [wWildDitto], a
	call Random
	and NUM_DITTO_KINDS - 1
	assert NUM_DITTO_KINDS == 4
	ld [wWildDittoKind], a
	farcall WildLoadMonPals
	farcall ApplyWildMonPals
	scf
	ret

.abra
	ld a, c
	inc a
	ld [wWildAbra], a
	ld a, ABRA_JUMPS
	ld [wWildAbraJumps], a
	xor a
	ld [wWildAbraState], a
	ld [wWildAbraTimer], a
	ret

WildUpdateTricks::
; Called on every overworld update without a script.
	ld a, [wWildAbra]
	and a
	call nz, WildUpdateAbra
	ld a, [wWildDitto]
	and a
	ret z
	; fallthrough

WildUpdateDitto:
	dec a
	ld c, a
	call WildGetTrickSpecies
	ld hl, wWildDittoSpecies
	cp [hl]
	ld hl, wWildDitto
	jr nz, .gone
	call WildGetTrickStruct
	ret nc
	ldh a, [hJoyDown]
	and PAD_CTRL_PAD
	jr nz, .pushing
	ld [wWildDittoBumps], a
.pushing
	ld hl, wWildDittoTimer
	inc [hl]
	ld a, [wWildDittoKind]
	cp DITTO_WOBBLE
	ld a, [hl]
	jr nz, .seldom
	and %01111111
.seldom
	ld e, 0
	cp DITTO_WOBBLE_TIME
	jr nc, .got_offset
	rrca
	rrca
	and %11
	ld e, a
	ld d, 0
	ld hl, .Wobble
	add hl, de
	ld e, [hl]
.got_offset
	ld hl, OBJECT_SPRITE_X_OFFSET
	add hl, bc
	ld [hl], e

	ld a, [wWildDittoKind]
	cp DITTO_MIRROR
	ret c
; Don't rest while the player walks.
	ld a, [wPlayerWalking]
	cp STANDING
	ret z
	ld hl, OBJECT_STEP_TYPE
	add hl, bc
	ld a, [hl]
	cp STEP_TYPE_SLEEP
	ret nz
	ld hl, OBJECT_STEP_DURATION
	add hl, bc
	ld [hl], 1
	ret

.gone
	ld [hl], 0
	ret

.Wobble:
	db 1, 0, -1, 0

WildGetTrickSpecies:
; Return the species in slot c in a. Preserves bc.
	push bc
	ld b, 0
	ld hl, wWildMonSpecies
	add hl, bc
	ld a, [hl]
	pop bc
	ret

WildGetTrickStruct:
; Point bc to the object struct of slot c. Return no carry if there's none.
	ld a, c
	add FIRST_WILD_MON_OBJECT
	call GetMapObject
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	ret z ; no carry
	call GetObjectStruct
	scf
	ret

WildUpdateAbra:
	dec a
	ld c, a
	call WildGetTrickSpecies
	cp ABRA
	jr z, .here
	xor a
	ld [wWildAbra], a
	ret

.here
	call WildGetTrickStruct
	ret nc
	ld a, [wWildAbraState]
	and a
	jp nz, .teleporting

; Has it seen the player?
	ld a, [wPlayerState]
	cp PLAYER_FLY
	ret z
	call WildDoesAbraSeePlayer
	ret nc
	ld a, ABRA_VANISHING
	ld [wWildAbraState], a
	ld a, ABRA_JUMP_TIME
	ld [wWildAbraTimer], a
	ld de, SFX_WARP_TO
	jp PlaySFX

.teleporting
	ld hl, wWildAbraTimer
	dec [hl]
	ld a, [hl]
	jr z, .done
; It rises and flickers, or the other way around.
	ld e, a
	ld a, [wWildAbraState]
	cp ABRA_APPEARING
	ld a, e
	jr z, .got_height
	ld a, ABRA_JUMP_TIME
	sub e
.got_height
	cpl
	inc a
	ld hl, OBJECT_SPRITE_Y_OFFSET
	add hl, bc
	ld [hl], a
	ld hl, OBJECT_FLAGS1
	add hl, bc
	res INVISIBLE_F, [hl]
	bit 1, e
	ret z
	set INVISIBLE_F, [hl]
	ret

.done
	ld a, [wWildAbraState]
	cp ABRA_VANISHING
	jr z, .jump
	xor a
	ld [wWildAbraState], a
	ld hl, OBJECT_SPRITE_Y_OFFSET
	add hl, bc
	ld [hl], a
	ld hl, OBJECT_FLAGS1
	add hl, bc
	res INVISIBLE_F, [hl]
	ret

.jump
	ld hl, wWildAbraJumps
	ld a, [hl]
	and a
	jr z, .leave
	dec [hl]
	call WildFindAbraPlace
	jr nc, .leave
	ld a, d
	ld [wWildMonNewX], a
	ld a, e
	ld [wWildMonNewY], a
	ld a, SPRITEMOVEDATA_WILD_MON
	ld [wWildMonNewMovement], a

; Keep its level, and its colors if it's shiny.
	ld a, [wWildAbra]
	dec a
	ld [wWildMonSlot], a
	ld c, a
	ld b, 0
	ld hl, wWildMonLevels
	add hl, bc
	ld a, [hl]
	ld [wCurPartyLevel], a
	ld a, [wWildMonAlert]
	push af
	farcall WildRemoveMon
	ld a, ABRA
	ld [wTempWildMonSpecies], a
	farcall WildAddMon
	pop af
	ld [wWildMonAlert], a
	farcall WildLoadMonPals
	farcall ApplyWildMonPals

	ld a, ABRA_APPEARING
	ld [wWildAbraState], a
	ld a, ABRA_JUMP_TIME
	ld [wWildAbraTimer], a
	ld a, [wWildAbra]
	dec a
	ld c, a
	call WildGetTrickStruct
	ret nc
	call Random
	and %1100
	ld hl, OBJECT_DIRECTION
	add hl, bc
	ld [hl], a
	ld hl, OBJECT_FLAGS1
	add hl, bc
	set INVISIBLE_F, [hl]
	ld de, SFX_WARP_FROM
	jp PlaySFX

.leave
	ld a, [wWildAbra]
	dec a
	ld c, a
	farcall WildRemoveMon
	xor a
	ld [wWildAbra], a
	ret

WildDoesAbraSeePlayer:
; Return carry if the ABRA with object struct bc sees the player, who has to be near and not behind it.
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, [wPlayerMapX]
	sub [hl]
	ld d, a ; to the right
	inc hl
	ld a, [wPlayerMapY]
	sub [hl]
	ld e, a ; down
	ld a, d
	call .Absolute
	cp ABRA_SIGHT + 1
	ret nc
	ld a, e
	call .Absolute
	cp ABRA_SIGHT + 1
	ret nc
; d = distance behind it, e = to a side
	ld hl, OBJECT_DIRECTION
	add hl, bc
	ld a, [hl]
	and %1100
	assert DOWN == 0 && UP == 1 && LEFT == 2 && RIGHT == 3
	cp LEFT << 2
	jr nc, .horizontal
	ld h, d
	ld d, e
	ld e, h
	xor UP << 2
	jr .got_axis
.horizontal
	cp LEFT << 2
.got_axis
; When it faces up or left, the player is behind it if the distance is positive.
	jr z, .positive
	ld a, d
	cpl
	inc a
	ld d, a
.positive
	ld a, d
	dec a
	bit 7, a
	jr nz, .seen
	ld a, e
	call .Absolute
	cp d
	jr z, .unseen
	jr c, .unseen
.seen
	scf
	ret
.unseen
	and a
	ret

.Absolute:
	bit 7, a
	ret z
	cpl
	inc a
	ret

WildFindAbraPlace:
; Find somewhere on the screen to teleport to, just out of its sight. Return carry and the place in d, e.
	ld b, 32
.loop
	push bc
	call .TryPlace
	pop bc
	ret c
	dec b
	jr nz, .loop
	and a
	ret

.TryPlace:
	ld a, ABRA_JUMP * 2 + 1
	call RandomRange
	sub ABRA_JUMP
	ld d, a
	ld e, ABRA_JUMP
	call Random
	ld b, a
	bit 0, b
	jr z, .got_side
	ld e, -ABRA_JUMP
.got_side
	bit 1, b
	jr z, .got_offsets
	ld a, d
	ld d, e
	ld e, a
.got_offsets
	ld a, [wPlayerMapX]
	add d
	ld d, a
	ld a, [wPlayerMapY]
	add e
	ld e, a
	farcall WildIsPointInBuffer
	ret nc
	farcall WildIsObjectAt
	ccf
	ret nc
	farcall WildIsFencedIn
	ccf
	ret nc
	push de
	call GetCoordTileCollision
	pop de
	cp COLL_FLOOR
	jr z, .yes
	cp COLL_TALL_GRASS
	jr z, .yes
	and a
	ret
.yes
	scf
	ret

WildGetTrickStep::
; Return carry if the Pokemon with object struct bc in slot [wWildMonSlot] is one of these, and its step (see
; WildGetMonStep) or TRICK_WANDER in e. Otherwise, preserves de. Preserves bc.
	ld a, [wWildMonSlot]
	inc a
	ld hl, wWildAbra
	cp [hl]
	jr z, .abra
	ld hl, wWildDitto
	cp [hl]
	jr z, .ditto
	and a
	ret

.ditto
	ld a, [wWildDittoKind]
	cp DITTO_MIRROR
	ld a, TRICK_WANDER
	jr c, .got_step
; Come near enough to be seen first.
	ld a, d
	call WildDoesAbraSeePlayer.Absolute
	cp 5
	ld a, TRICK_WANDER
	jr nc, .got_step
	ld a, e
	call WildDoesAbraSeePlayer.Absolute
	cp 5
	ld a, TRICK_WANDER
	jr nc, .got_step
	ld a, [wPlayerWalking]
	cp STANDING
	jr z, .same_direction
	and %11
	add STEP_WALK << 2
.got_step
	ld e, a
	scf
	ret
.same_direction
	ld a, [wPlayerDirection]
	and %1100
	jr .turn

.abra
	ld a, [wWildAbraState]
	and a
	jr nz, .stand
; It's too late once the player is next to it.
	ld a, d
	call WildDoesAbraSeePlayer.Absolute
	ld h, a
	ld a, e
	call WildDoesAbraSeePlayer.Absolute
	add h
	cp 2
	jr c, .stand
	call Random
	cp ABRA_TURN_CHANCE
	jr nc, .stand
; Turn to a side, but not around.
	and 1
	ld e, a
	ld hl, OBJECT_DIRECTION
	add hl, bc
	ld a, [hl]
	and LEFT << 2
	xor LEFT << 2
	srl a
	srl a
	or e
	add a
	add a
.turn
	ld hl, OBJECT_DIRECTION
	add hl, bc
	ld [hl], a
.stand
	ld e, STANDING
	scf
	ret

WildTouchTrick::
; The player walks into the Pokemon in slot c, or [hJoyPressed] has PAD_A if they talk to it. Return carry if a script
; starts, nz if nothing happens yet, or z if it's a normal one. Preserves c.
	ld a, c
	inc a
	ld hl, wWildAbra
	cp [hl]
	jr z, .abra
	ld hl, wWildDitto
	cp [hl]
	jr z, .ditto
	xor a
	ret

.abra
	ld a, [wWildAbraState]
	and a
	ret nz
	push bc
	call WildGetTrickStruct
	call WildDoesAbraSeePlayer
	pop bc
	jr c, .wait ; it's about to teleport
	ld hl, WildAbraScript
	jr .start

.ditto
	ldh a, [hJoyPressed]
	and PAD_A
	ld hl, WildDittoFoundScript
	jr nz, .start
	ld hl, wWildDittoBumps
	inc [hl]
	ld a, [hl]
	cp DITTO_BUMP_TIME
	jr c, .wait
	ld hl, WildDittoLostScript
.start
	ld a, c
	ld [wWildMonSlot], a
	add FIRST_WILD_MON_OBJECT
	ldh [hLastTalked], a
	ld a, BANK(@)
	call CallScript
	scf
	ret

.wait
	or 1
	ret

WildLoadDittoColor::
; One of the colors of a DITTO in disguise is its own.
	ld a, [wWildDitto]
	and a
	ret z
	dec a
	ld c, a
	call WildGetTrickSpecies
	ld hl, wWildDittoSpecies
	cp [hl]
	ret nz
	ld a, [wWildDittoKind]
	assert DITTO_COLOR == 0
	and a
	ret nz
	farcall WildGetMonPalette
	ld a, e
	add a
	add a
	add a
	ld e, a
	ld d, 0
	ld hl, wOBPals1 + 2 * COLOR_SIZE
	add hl, de
	ld d, h
	ld e, l
	ld hl, .Color
	ld bc, COLOR_SIZE
	ld a, BANK(wOBPals1)
	jp FarCopyWRAM

.Color:
	RGB 23, 11, 28

WildAbraScript:
	showemote EMOTE_SHOCK, LAST_TALKED, 15
	opentext
	writetext .Text
	cry ABRA
	waitbutton
	closetext
	callasm .Prepare
	farsjump WildMonBattleScript

.Prepare:
	call WildPrepareTrickBattle
	ld hl, wWildMonFriendly
	set WILD_BATTLE_ASLEEP_F, [hl]
	ret

.Text:
	text "ABRA was dozing!"

	para "It didn't sense"
	line "<PLAYER> behind it!"
	done

WildDittoFoundScript:
	faceplayer
	callasm WildGetDisguiseName
	getmonname STRING_BUFFER_3, USE_SCRIPT_VAR
	opentext
	writetext .OddText
	cry DITTO
	waitbutton
	closetext
	showemote EMOTE_SHOCK, LAST_TALKED, 15
	playsound SFX_DITTO_TRANSFORM
	callasm WildUnmaskDitto
	pause 20
	opentext
	writetext .FoundText
	waitbutton
	closetext
	callasm WildPrepareTrickBattle
	farsjump WildMonBattleScript

.OddText:
	text "This @"
	text_ram wStringBuffer3
	text ""
	line "looks odd<……>"
	done

.FoundText:
	text "It's a DITTO in"
	line "disguise!"
	done

WildDittoLostScript:
	callasm WildGetDisguiseName
	getmonname STRING_BUFFER_3, USE_SCRIPT_VAR
	playsound SFX_DITTO_TRANSFORM
	callasm WildUnmaskDitto
	cry DITTO
	opentext
	writetext .Text
	waitbutton
	closetext
	playsound SFX_RUN
	callasm .Remove
	end

.Remove:
	farcall WildRemoveTalkedMon
	ret

.Text:
	text "That was no"
	line "@"
	text_ram wStringBuffer3
	text "!"

	para "The DITTO melted"
	line "and slipped away<……>"
	done

WildGetDisguiseName:
	farcall WildSetScriptVarToMon
	ret

WildPrepareTrickBattle:
	ld a, [wWildMonSlot]
	ld c, a
	farcall WildPrepareContact
	ret

WildUnmaskDitto:
; Give the DITTO in slot [wWildMonSlot] its own looks.
	xor a
	ld [wWildDitto], a
	ld a, [wWildMonSlot]
	ld c, a
	ld b, 0
	ld hl, wWildMonSpecies
	add hl, bc
	ld [hl], DITTO
	call WildGetTrickStruct
	jr nc, .no_struct
	ld hl, OBJECT_SPRITE_X_OFFSET
	add hl, bc
	ld [hl], 0
.no_struct
	farcall WildCheckHovers
	farcall WildLoadMonGFX
	farcall WildLoadMonPals
	farcall ApplyWildMonPals
	farcall WildRollShiny
	ret
