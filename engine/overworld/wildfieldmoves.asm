; Field moves from PokeWilds, for the generated world. A Pokemon has them because of its
; species or type, whatever moves it knows. Only one can be used at a time.
; - RIDE: move faster, and jump up and down cliffs (see .TryCliff in player_movement.asm).
; - FLY: go anywhere. The Pokemon can land on open ground, on cliffs, and on water if
;   there's a Pokemon that knows SURF in the party.
; - REPEL: wild Pokemon stay away.
; - DIVE: go down to the sea floor while surfing (see wildsea.asm).
; - CAMPFIRE: light a campfire (see wildcampfire.asm). This one isn't undone by the others.
; B gets the player off a Pokemon, and so does choosing the move again. A lands too.

WildGetFieldMoves::
; Return the field moves of species [wCurPartySpecies] in e, as a set of WILD_*_F bits.
	ld e, 0
	ld hl, WildRideMons
	call .IsInList
	jr nc, .no_ride
	set WILD_RIDE_F, e
.no_ride
	ld a, [wWildDungeonFloor]
	and a
	jr nz, .no_dive
	ld hl, WildFlyMons
	call .IsInList
	jr nc, .no_fly
	set WILD_FLY_F, e
.no_fly
; DIVE is only for deep water with enough room below.
	call WildCheckDiveState
	jr nz, .no_dive
	ld hl, WildDiveMons
	call .IsInList
	jr nc, .no_dive
	set WILD_DIVE_F, e
.no_dive
	push de
	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a
	call GetBaseData
	pop de
	ld a, [wMapTileset]
	cp TILESET_WILDS
	jr nz, .no_campfire
	ld a, [wBaseType1]
	cp FIRE
	jr z, .campfire
	ld a, [wBaseType2]
	cp FIRE
	jr nz, .no_campfire
.campfire
	set WILD_CAMPFIRE_F, e
.no_campfire
	ld a, [wBaseType1]
	cp POISON
	jr z, .repel
	ld a, [wBaseType2]
	cp POISON
	ret nz
.repel
	set WILD_REPEL_F, e
	ret

.IsInList:
	push de
	ld a, [wCurPartySpecies]
	ld de, 1
	call IsInArray
	pop de
	ret

WildRideFunction::
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr z, WildFieldMoveFailed
	cp PLAYER_SURF
	jr z, WildFieldMoveFailed
	cp PLAYER_SURF_PIKA
	jr z, WildFieldMoveFailed
	cp PLAYER_DIVE
	jr z, WildFieldMoveFailed
	ld hl, WildRideScript
	cp PLAYER_RIDE
	jr nz, WildQueueMountScript
	jr WildCheckSameMount

WildFlyFunction::
	ld hl, WildFlyScript
	ld a, [wPlayerState]
	cp PLAYER_DIVE
	jr z, WildFieldMoveFailed
	cp PLAYER_FLY
	jr nz, WildQueueMountScript
	; fallthrough

WildCheckSameMount:
; Choosing the same Pokemon again is for getting off.
	ld a, [wWildMount]
	ld b, a
	ld a, [wCurPartySpecies]
	cp b
	jr nz, WildQueueMountScript
	ld hl, WildGetOffFromMenuScript
	jr WildQueueFieldMove

WildQueueMountScript:
	ld a, [wCurPartySpecies]
	ld [wWildNextMount], a
	; fallthrough

WildQueueFieldMove:
	call QueueScript
	farcall GetPartyNickname
	ld a, TRUE
	ld [wFieldMoveSucceeded], a
	ret

WildRepelFunction::
	ld hl, WildStopRepelScript
	ld a, [wWildRepel]
	and a
	jr nz, WildQueueFieldMove
	ld hl, WildRepelScript
	ld a, [wPlayerState]
	cp PLAYER_RIDE
	jr c, WildQueueFieldMove
	; fallthrough

WildFieldMoveFailed:
	ld hl, WildCantUseText
	call MenuTextboxBackup
	xor a
	ld [wFieldMoveSucceeded], a
	ret

WildRideScript:
	refreshmap
	special UpdateTimePals
	writetext WildRideText
	waitbutton
	closetext
	loadvar VAR_MOVEMENT, PLAYER_RIDE
	callasm WildGetOn
	end

WildFlyScript:
	refreshmap
	special UpdateTimePals
	writetext WildFlyText
	waitbutton
	closetext
	loadvar VAR_MOVEMENT, PLAYER_FLY
	callasm WildGetOn
	playsound SFX_FLY
	special PlayMapMusic ; the player may have been surfing
	end

WildGetOn:
	ld a, [wWildNextMount]
	ld [wWildMount], a
	xor a
	ld [wWildRepel], a
	ld [wWildFlyHeight], a
	call WildLoadMonPals
	farcall ApplyWildMonPals
	call UpdatePlayerSprite
	ld a, [wWildMount]
	jp PlayMonCry2

WildRepelScript:
	refreshmap
	special UpdateTimePals
	writetext WildRepelText
	waitbutton
	closetext
	callasm .Start
	end

.Start:
	ld a, TRUE
	ld [wWildRepel], a
	ret

WildStopRepelScript:
	refreshmap
	special UpdateTimePals
	writetext WildStopRepelText
	waitbutton
	closetext
	callasm .Stop
	end

.Stop:
	xor a
	ld [wWildRepel], a
	ret

WildCheckGetOff:
; Return carry if the player gets off a Pokemon by pressing B, or lands by pressing A.
	ld a, [wPlayerState]
	cp PLAYER_RIDE
	ccf
	ret nc
	cp PLAYER_DIVE
	jp z, WildCheckSurface
	cp PLAYER_FLY
	ld b, PAD_B
	jr nz, .got_buttons
	ld b, PAD_A | PAD_B
.got_buttons
	ldh a, [hJoyPressed]
	and b
	ret z
	ld a, BANK(WildGetOffScript)
	ld hl, WildGetOffScript
	call CallScript
	scf
	ret

WildGetOffFromMenuScript:
	refreshmap
	special UpdateTimePals
	closetext
	; fallthrough

WildGetOffScript:
	callasm .CheckGround
	iffalse .NoGround
	callasm .GetOff
	end

.NoGround:
	opentext
	readvar VAR_MOVEMENT
	ifequal PLAYER_FLY, .NoLanding
	writetext WildCantGetOffText
	waitbutton
	closetext
	end

.NoLanding:
	callasm .CheckWater
	iftrue .NoSurfer
	writetext WildCantLandText
	waitbutton
	closetext
	end

.NoSurfer:
	writetext WildCantLandOnWaterText
	waitbutton
	closetext
	end

.CheckWater:
; Set wScriptVar if the player is above free water, so only a Pokemon to surf on is
; missing.
	xor a
	ld [wScriptVar], a
	ld a, [wPlayerTileCollision]
	cp COLL_WATER
	ret nz
	jr .CheckFree

.CheckGround:
; Set wScriptVar if the player can stand here, or surf after flying. Return the player's
; next state in wSurfingPlayerState.
	xor a
	ld [wScriptVar], a
	assert PLAYER_NORMAL == 0
	ld [wSurfingPlayerState], a
	ld a, [wPlayerTileCollision]
	cp COLL_FLOOR
	jr z, .CheckFree
	cp COLL_TALL_GRASS
	jr z, .CheckFree
	cp COLL_SHALLOW_WATER
	jr z, .CheckFree
	cp COLL_CLIFF
	jr z, .CheckFree
	cp COLL_WATER
	ret nz
	ld a, [wPlayerState]
	cp PLAYER_FLY
	ret nz
	farcall FindSurfingMon
	ret c
.CheckFree:
; Is there someone else already?
	ld a, [wPlayerMapX]
	ld d, a
	ld a, [wPlayerMapY]
	ld e, a
	xor a
	ldh [hMapObjectIndex], a
	farcall IsNPCAtCoord
	ret c
	farcall WildIsCampfireAt
	ret c
	ld a, TRUE
	ld [wScriptVar], a
	ret

.GetOff:
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr nz, .landed
.land_loop
	ld hl, wWildFlyHeight
	ld a, [hl]
	and a
	jr z, .landed
	dec [hl]
	farcall _UpdateSprites
	call DelayFrame
	jr .land_loop
.landed
	ld a, [wSurfingPlayerState]
	ld [wPlayerState], a
	ld a, WILD_MON_BATTLE_COOLDOWN
	ld [wWildMonCooldown], a
	call UpdatePlayerSprite
	ld a, [wPlayerState]
	and a ; PLAYER_NORMAL
	ret z
	jp PlayMapMusic ; surfing

WildTakeOff:
; Gain height after starting to fly.
	ld a, [wPlayerState]
	cp PLAYER_FLY
	ret nz
	ld hl, wWildFlyHeight
	ld a, [hl]
	cp WILD_FLY_MAX_HEIGHT
	ret nc
	inc [hl]
	ret

WildRideText:
	text_ram wStringBuffer3
	text " is"
	line "using RIDE!"
	done

WildFlyText:
	text_ram wStringBuffer3
	text " is"
	line "using FLY!"
	done

WildRepelText:
	text_ram wStringBuffer3
	text " is"
	line "using REPEL!"
	done

WildStopRepelText:
	text_ram wStringBuffer3
	text " is"
	line "using REPEL no"
	cont "more."
	done

WildCantUseText:
	text "Can't use this"
	line "right now."
	prompt

WildCantGetOffText:
	text "You can't get off"
	line "here!"
	done

WildCantLandText:
	text "There's no room"
	line "to land here!"
	done

WildCantLandOnWaterText:
	text "You need a #MON"
	line "that knows SURF to"
	cont "land on water!"
	done

INCLUDE "data/wild/wild_field_moves.asm"
