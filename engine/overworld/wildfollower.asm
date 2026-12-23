; Pokemon out of their balls, like in PokeWilds: one from the party follows the player, and up to
; two can be left somewhere in the world, where they may have an egg.
;
; They are visible wild Pokemon (see wildmons_visible.asm) in slots of their own, "residents".
; Those in the world are kept in the variables of the Day-Care, which this game doesn't have
; otherwise, so their data is the same as in the original game.

	assert NUM_WILD_MONS == 4
DEF WILD_EGG_SLOT      EQU 0
DEF WILD_HOME_2_SLOT   EQU 1
DEF WILD_HOME_1_SLOT   EQU 2
DEF WILD_FOLLOWER_SLOT EQU 3

WildFollowFunction::
	call WildFindTalkedPartyMon
	farcall GetPartyNickname
	ld hl, WildFollowScript
	call QueueScript
	ld a, TRUE
	ld [wFieldMoveSucceeded], a
	ret

WildFindTalkedPartyMon:
; Remember the party Pokemon that was chosen.
	ld a, [wCurPartyMon]
	ld [wWildTalkPartyMon], a
	ret

WildFollowScript:
	refreshmap
	special UpdateTimePals
	callasm WildCheckChosenFollows
	iftrue .AlreadyFollows
	writetext WildWhatShouldItDoText
	loadmenu WildFollowMenuHeader
	verticalmenu
	closewindow
	ifequal 1, .Follow
	ifequal 2, .Drop
	closetext
	end

.AlreadyFollows:
	writetext WildWhatShouldItDoText
	loadmenu WildReturnMenuHeader
	verticalmenu
	closewindow
	ifequal 1, .Return
	ifequal 2, .Drop
	closetext
	end

.Follow:
	callasm WildCheckCanFollow
	ifequal 1, .OnlySwims
	ifequal 2, .Fainted
	ifequal 3, .NotNow
	callasm WildStartFollowing
	writetext WildFollowsText
	waitbutton
	closetext
	end

.OnlySwims:
	writetext WildCantWalkOnLandText
	waitbutton
	closetext
	end

.Fainted:
	writetext WildTooWeakText
	waitbutton
	closetext
	end

.NotNow:
	writetext WildFollowsLaterText
	callasm WildStartFollowing
	waitbutton
	closetext
	end

.Return:
	callasm WildStopFollowing
	writetext WildReturnedText
	playsound SFX_BALL_POOF
	waitbutton
	closetext
	end

.Drop:
	callasm WildCheckCanDrop
	ifequal 1, .LastMon
	ifequal 2, .Dangerous
	ifequal 3, .InTheWay
	ifequal 4, .NeedsWater
	ifequal 5, .NeedsLand
	ifequal 6, .TooMany
	ifequal 7, .HoldsMail
	callasm WildDropMon
	cry 0
	writetext WildDroppedText
	waitbutton
	closetext
	end

.LastMon:
	writetext WildLastMonText
	waitbutton
	closetext
	end

.Dangerous:
	writetext WildDangerousAreaText
	waitbutton
	closetext
	end

.InTheWay:
	writetext WildInTheWayText
	waitbutton
	closetext
	end

.NeedsWater:
	writetext WildNeedsWaterText
	waitbutton
	closetext
	end

.NeedsLand:
	writetext WildNeedsLandText
	waitbutton
	closetext
	end

.TooMany:
	writetext WildTooManyText
	waitbutton
	closetext
	end

.HoldsMail:
	writetext WildHoldsMailText
	waitbutton
	closetext
	end

WildFollowMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 10, 4, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR ; flags
	db 3 ; items
	db "FOLLOW@"
	db "DROP@"
	db "CANCEL@"

WildReturnMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 10, 4, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR ; flags
	db 3 ; items
	db "RETURN@"
	db "DROP@"
	db "CANCEL@"

WildGetChosenStruct:
; Point hl to the party struct of the chosen Pokemon, and set wCurPartyMon.
	ld a, [wWildTalkPartyMon]
	ld [wCurPartyMon], a
	ld hl, wPartyMon1
	ld bc, PARTYMON_STRUCT_LENGTH
	jp AddNTimes

WildCheckChosenFollows:
; Set wScriptVar if the chosen Pokemon is the one that follows the player.
	xor a
	ld [wScriptVar], a
	call WildFindFollower
	ret nc
	ld a, [wWildTalkPartyMon]
	cp e
	ret nz
	ld a, TRUE
	ld [wScriptVar], a
	ret

WildCheckCanFollow:
	call WildGetChosenStruct
	ld a, [hl]
	ld de, 1
	push hl
	ld hl, WildSwimmingMons
	call IsInArray
	pop hl
	ld a, 1
	jr c, .done
	ld de, MON_HP
	add hl, de
	ld a, [hli]
	or [hl]
	ld a, 2
	jr z, .done
	call WildIsPlayerOnFoot
	ld a, 3
	jr nc, .done
	xor a
.done
	ld [wScriptVar], a
	ret

WildIsPlayerOnFoot:
; Return carry if the player isn't on or in anything.
	ld a, [wPlayerState]
	cp PLAYER_NORMAL
	scf
	ret z
	cp PLAYER_RUN
	scf
	ret z
	and a
	ret

WildStartFollowing:
	call WildStopFollowing
	call WildGetChosenStruct
	call WildGetIdentity
	ld hl, wWildFollowerID
	ld a, b
	ld [hli], a
	ld a, c
	ld [hli], a
	ld a, d
	ld [hli], a
	ld [hl], e
	xor a
	ld [wWildFollowerSteps], a
	ld hl, wWildFollowerFlags
	set WILD_FOLLOWER_F, [hl]
	ret

WildStopFollowing:
	ld hl, wWildFollowerFlags
	res WILD_FOLLOWER_F, [hl]
	bit WILD_FOLLOWER_SHOWN_F, [hl]
	ret z
	res WILD_FOLLOWER_SHOWN_F, [hl]
	ld c, WILD_FOLLOWER_SLOT
	farcall WildRemoveMon
	ret

WildGetIdentity:
; Return the original trainer's ID and the DVs of the party struct at hl in bc and de. These
; never change, unlike the place in the party and the species.
	push hl
	ld de, MON_OT_ID
	add hl, de
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ld de, MON_DVS - (MON_OT_ID + 1)
	add hl, de
	ld a, [hli]
	ld e, [hl]
	ld d, a
	pop hl
	ret

WildFindFollower:
; Return carry if there's a follower in the party, its place in the party in e, and its struct
; in hl.
	ld a, [wWildFollowerFlags]
	bit WILD_FOLLOWER_F, a
	jr z, .no
	ld a, [wPartyCount]
	and a
	ret z
	ld hl, wPartyMon1
	ld d, 0
.loop
	ld a, [wPartyCount]
	cp d
	jr z, .no
	push de
	ld e, d
	ld d, 0
	push hl
	ld hl, wPartySpecies
	add hl, de
	ld a, [hl]
	pop hl
	cp EGG
	jr z, .next
	call WildGetIdentity
	push hl
	ld hl, wWildFollowerID
	ld a, [hli]
	cp b
	jr nz, .other
	ld a, [hli]
	cp c
	jr nz, .other
	ld a, [hli]
	cp d
	jr nz, .other
	ld a, [hl]
	cp e
	jr nz, .other
	pop hl
	pop de
	ld e, d
	scf
	ret
.other
	pop hl
.next
	ld de, PARTYMON_STRUCT_LENGTH
	add hl, de
	pop de
	inc d
	jr .loop

.no
	and a
	ret

WildCheckCanDrop:
	call WildGetChosenStruct
	push hl
	call WildCheckOutdoors
	pop hl
	ld a, 2
	jp nc, .done
	push hl
	farcall CheckCurPartyMonFainted
	pop hl
	ld a, 1
	jp c, .done
	push hl
	ld de, MON_ITEM
	add hl, de
	ld d, [hl]
	farcall ItemIsMail
	pop hl
	ld a, 7
	jp c, .done
	ld a, [wDayCareMan]
	bit DAYCAREMAN_HAS_MON_F, a
	jr z, .room
	ld a, [wDayCareLady]
	bit DAYCARELADY_HAS_MON_F, a
	ld a, 6
	jp nz, .done
.room
; Is there water in front of the player?
	push hl
	call GetFacingTileCoord
	pop hl
	ld b, 0
	cp COLL_WATER
	jr z, .water
	inc b
	cp COLL_FLOOR
	jr z, .land
	cp COLL_TALL_GRASS
	jr z, .land
	cp COLL_SHALLOW_WATER
	ld a, 3
	jp nz, .done
.land
	push de
	ld a, [hl]
	ld de, 1
	ld hl, WildSwimmingMons
	call IsInArray
	pop de
	ld a, 4
	jp c, .done
	jr .check_free

.water
	push de
	push hl
	ld a, [hl]
	ld [wCurSpecies], a
	call GetBaseData
	pop hl
	pop de
	ld a, [wBaseType1]
	cp WATER
	jr z, .check_free
	ld a, [wBaseType2]
	cp WATER
	ld a, 5
	jp nz, .done

.check_free
	ld a, PLAYER
	ldh [hMapObjectIndex], a
	push de
	farcall IsNPCAtCoord
	pop de
	jr nc, .no_mon
; The follower makes room, unless someone else is dropped there.
	ld hl, OBJECT_MOVEMENT_TYPE
	add hl, bc
	ld a, [hl]
	cp SPRITEMOVEDATA_FOLLOWER
	ld a, 3
	jp nz, .done
	call WildCheckChosenFollows
	ld a, [wScriptVar]
	and a
	ld a, 3
	jr z, .done
	xor a
	jr .done
.no_mon
	farcall WildIsCampfireAt
	ld a, 3
	jp c, .done
	xor a
.done
	ld [wScriptVar], a
	ret

WildCheckOutdoors:
; Return carry if Pokemon can live here: outdoors, but not on the sea floor or in a dungeon.
	ld a, [wWildDungeonFloor]
	and a
	ret nz
	ld a, [wPlayerState]
	cp PLAYER_DIVE
	jr z, .no
	jp CheckWilds
.no
	and a
	ret

WildDropMon:
; Leave the chosen Pokemon in front of the player. Set wScriptVar to its species.
	call WildCheckChosenFollows
	ld a, [wScriptVar]
	and a
	call nz, WildStopFollowing
	call WildGetChosenStruct
	ld a, [hl]
	ld [wScriptVar], a
	ld [wCurPartySpecies], a

	ld hl, wDayCareMan
	bit DAYCAREMAN_HAS_MON_F, [hl]
	jr nz, .second
	set DAYCAREMAN_HAS_MON_F, [hl]
	farcall DepositMonWithDayCareMan
	ld hl, wWildHome1
	jr .got_home
.second
	ld hl, wDayCareLady
	set DAYCARELADY_HAS_MON_F, [hl]
	farcall DepositMonWithDayCareLady
	ld hl, wWildHome2
.got_home
	push hl
	call GetFacingTileCoord
	pop hl
	call .GetCoord
	ld [hli], a
	ld b, c
	ld d, e
	ld a, [wWildOriginY]
	call .GetCoordFromOrigin
	ld [hli], a
	sla c
	ld a, b
	or c
	ld [hli], a ; also not shown yet
	ld a, [wCurDay]
	ld [hl], a
	; fallthrough

WildCheckPair:
; Get the two Pokemon to breed if they live close to each other.
	ld hl, wDayCareMan
	res DAYCAREMAN_MONS_COMPATIBLE_F, [hl]
	bit DAYCAREMAN_HAS_MON_F, [hl]
	ret z
	ld a, [wDayCareLady]
	bit DAYCARELADY_HAS_MON_F, a
	ret z
	ld a, [wWildHome1X]
	ld hl, wWildHome2X
	call .GetDistance
	cp WILD_PAIR_DISTANCE + 1
	ret nc
	ld a, [wWildHome1Y]
	ld hl, wWildHome2Y
	call .GetDistance
	cp WILD_PAIR_DISTANCE + 1
	ret nc
	farcall DayCare_InitBreeding
	ret

.GetDistance:
	sub [hl]
	bit 7, a
	ret z
	cpl
	inc a
	ret

WildDropMon.GetCoord:
	ld a, [wWildOriginX]
WildDropMon.GetCoordFromOrigin:
; Turn map coordinate d into a block of the world. a = that of the current area. Return the
; half of the block in c.
	push af
	ld a, d
	and 1
	ld c, a
	ld a, d
	sub 4
	sra a
	ld d, a
	pop af
	add d
	ret

WildGetHomeCoord:
; Return the map coordinates of home hl in d, e, and carry if it's in the current area or close
; to it.
	push hl
	call WildCheckOutdoors
	pop hl
	ret nc
	ld a, [wWildOriginX]
	ld b, a
	ld a, [hli]
	sub b
	call .GetCoord
	ret nc
	ld d, a
	ld a, [wWildOriginY]
	ld b, a
	ld a, [hli]
	sub b
	call .GetCoord
	ret nc
	ld e, a
	ld a, [hl]
	and 1 << WILD_HOME_RIGHT_F
	add d
	ld d, a
	ld a, [hl]
	and 1 << WILD_HOME_LOWER_F
	assert WILD_HOME_LOWER_F == 1
	rrca
	add e
	ld e, a
	scf
	ret

.GetCoord:
	add MAP_CONNECTION_PADDING_WIDTH
	cp WILDS_BUFFER_SIZE
	ret nc
	add a
	add 4 - 2 * MAP_CONNECTION_PADDING_WIDTH
	scf
	ret

WildGetHome:
; Point hl to the home of slot c, and return nz if someone is living there. The egg is with the
; first Pokemon.
	ld a, c
	and a
	jr z, .egg
	cp WILD_HOME_1_SLOT
	jr z, .first
	ld hl, wWildHome2
	ld a, [wDayCareLady]
	bit DAYCARELADY_HAS_MON_F, a
	ret
.first
	ld hl, wWildHome1
	ld a, [wDayCareMan]
	bit DAYCAREMAN_HAS_MON_F, a
	ret
.egg
	ld hl, wWildHome1
	ld a, [wDayCareMan]
	bit DAYCAREMAN_HAS_EGG_F, a
	ret

WildIsSlotReserved::
; Return carry if no wild Pokemon should appear in slot c.
	call .Check
	ret c
	call WildSetNotShown
	and a
	ret

.Check:
	ld a, c
	cp WILD_FOLLOWER_SLOT
	jr nz, .home
	ld a, [wWildFollowerFlags]
	bit WILD_FOLLOWER_F, a
	ret z
	scf
	ret
.home
	call WildGetHome
	jr nz, WildGetHomeCoord
	and a
	ret

WildIsResident::
; Return carry if the Pokemon in slot c is one of the player's, or the egg. Preserves bc and de.
	push bc
	push de
	ld b, 0
	ld hl, wWildMonSpecies
	add hl, bc
	ld a, [hl]
	and a
	jr z, .done
	ld hl, .Bits
	add hl, bc
	ld a, [wWildFollowerFlags]
	and [hl]
	jr z, .done
	scf
.done
	pop de
	pop bc
	ret

.Bits:
	db 1 << WILD_EGG_SHOWN_F
	db 1 << WILD_HOME_2_SHOWN_F
	db 1 << WILD_HOME_1_SHOWN_F
	db 1 << WILD_FOLLOWER_SHOWN_F

WildSetShown:
; Mark slot c as one of the player's Pokemon.
	push bc
	ld b, 0
	ld hl, WildIsResident.Bits
	add hl, bc
	ld a, [hl]
	ld hl, wWildFollowerFlags
	or [hl]
	ld [hl], a
	pop bc
	ret

WildSetNotShown:
	push bc
	ld b, 0
	ld hl, WildIsResident.Bits
	add hl, bc
	ld a, [hl]
	cpl
	ld hl, wWildFollowerFlags
	and [hl]
	ld [hl], a
	pop bc
	ret

WildUpdateResidents::
; Put the player's Pokemon on the map or take them away. Not every time, to save time.
	ld a, [wWildMonTimer]
	and %11
	ret nz
	ld a, [wPartyCount]
	and a
	ret z

	call WildUpdateFollower
	ld c, WILD_HOME_1_SLOT
	call .UpdateHome
	ld c, WILD_HOME_2_SLOT
	call .UpdateHome
	ld c, WILD_EGG_SLOT
.UpdateHome:
	call WildGetHome
	jr z, .remove
	push hl
	call WildIsResident
	pop hl
	ret c
	push bc
	call WildGetHomeCoord
	pop bc
	ret nc
	call .IsNearScreen
	ret nc
	ld a, c
	and a ; WILD_EGG_SLOT
	jr z, .egg
	call .CheckFree
	ret nc
	jr .add

.egg
	ld hl, .EggOffsets
	ld b, 4
.egg_loop
	push de
	ld a, [hli]
	add d
	ld d, a
	ld a, [hli]
	add e
	ld e, a
	push hl
	push bc
	call .CheckFree
	pop bc
	pop hl
	jr c, .got_egg
	pop de
	dec b
	jr nz, .egg_loop
	ret
.got_egg
	pop hl
	ld b, SPRITEMOVEDATA_STANDING_DOWN
	ld a, EGG
	jp WildAddResident

.add
; Is it in the water?
	push bc
	push de
	call GetCoordTileCollision
	pop de
	pop bc
	cp COLL_WATER
	ld b, SPRITEMOVEDATA_SWIMMING_WILD_MON
	jr z, .got_movement
	ld b, SPRITEMOVEDATA_WILD_MON
.got_movement
	ld a, c
	cp WILD_HOME_1_SLOT
	ld a, [wBreedMon1Species]
	jr z, .got_species
	ld a, [wBreedMon2Species]
.got_species
	jp WildAddResident

.remove
; It has just been taken away.
	call WildIsResident
	ret nc
	call WildSetNotShown
	farcall WildRemoveMon
	ret

.EggOffsets:
	db  1,  0
	db -1,  0
	db  0,  1
	db  0, -1

.IsNearScreen:
; Return carry if an object at d, e wouldn't be deleted right away.
	ld a, [wXCoord]
	ld b, a
	ld a, d
	inc a
	sub b
	cp MAPOBJECT_SCREEN_WIDTH
	ret nc
	ld a, [wYCoord]
	ld b, a
	ld a, e
	inc a
	sub b
	cp MAPOBJECT_SCREEN_HEIGHT
	ret

.CheckFree:
; Return carry if there's room for a Pokemon at d, e. Preserves bc and de.
	push bc
	push de
	call GetCoordTileCollision
	pop de
	cp COLL_FLOOR
	jr z, .free
	cp COLL_TALL_GRASS
	jr z, .free
	cp COLL_SHALLOW_WATER
	jr z, .free
	cp COLL_WATER
	jr nz, .not_free
.free
	push de
	ld a, -1
	ldh [hMapObjectIndex], a
	farcall IsNPCAtCoord
	pop de
	pop bc
	ccf
	ret
.not_free
	pop bc
	and a
	ret

WildAddResident:
; Put species a in slot c at map coordinates d, e, with movement b.
	ld [wTempWildMonSpecies], a
	ld a, b
	ld [wWildMonNewMovement], a
	ld a, d
	ld [wWildMonNewX], a
	ld a, e
	ld [wWildMonNewY], a
	ld a, c
	ld [wWildMonSlot], a
	ld b, 0
	ld hl, wWildMonSpecies
	add hl, bc
	ld a, [hl]
	and a
	jr z, .free
	farcall WildRemoveMon
.free
	call WildSetShown
	push bc
	farcall WildAddMon
	pop bc
; It's friendly, so it never attacks.
	ld b, 0
	ld hl, .Bits
	add hl, bc
	ld a, [hl]
	ld hl, wWildMonFriendly
	or [hl]
	ld [hl], a
	ret

.Bits:
	db 1 << 0, 1 << 1, 1 << 2, 1 << 3

WildUpdateFollower:
	ld a, [wWildFollowerFlags]
	and 1 << WILD_FOLLOWER_F
	ret z
	call WildFindFollower
	jp nc, WildStopFollowing ; not in the party anymore
	call WildIsPlayerOnFoot
	jr nc, .hide
; It can't walk after fainting.
	push hl
	ld de, MON_HP
	add hl, de
	ld a, [hli]
	or [hl]
	pop hl
	jr z, .hide
	ld b, [hl]
	ld c, WILD_FOLLOWER_SLOT
	call WildIsResident
	jr nc, .show
; Has it evolved?
	ld a, [wWildMonSpecies + WILD_FOLLOWER_SLOT]
	cp b
	ret z
	jr .hide

.show
; It comes out where the player is, and it's only seen once the player walks away.
	ld a, [wPlayerWalking]
	cp STANDING
	ret nz
	ld a, [wPlayerMapX]
	ld d, a
	ld a, [wPlayerMapY]
	ld e, a
	ld a, b
	ld b, SPRITEMOVEDATA_FOLLOWER
	call WildAddResident
	ld c, WILD_FOLLOWER_SLOT
	call WildGetResidentStruct
	ret nc
	ld hl, OBJECT_FLAGS1
	add hl, bc
	set INVISIBLE_F, [hl]
	ret

.hide
	ld c, WILD_FOLLOWER_SLOT
	call WildIsResident
	ret nc
	call WildSetNotShown
	farcall WildRemoveMon
	ret

WildGetResidentStruct:
; Point bc to the object struct of slot c. Return carry if there is one.
	ld a, c
	add FIRST_WILD_MON_OBJECT
	call GetMapObject
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	ret z
	call GetObjectStruct
	scf
	ret

WildGetFollowerStep::
; Return in e what the follower with object struct bc does next: a direction, plus 4 times its
; speed, or STANDING. It walks to where the player comes from, whatever is in the way.
	ld a, [wPlayerMapX]
	ld d, a
	ld a, [wPlayerMapY]
	ld e, a
; Don't show it while it's in the same place as the player.
	call .GetDistance
	ld hl, OBJECT_FLAGS1
	add hl, bc
	res INVISIBLE_F, [hl]
	and a
	jr nz, .visible
	set INVISIBLE_F, [hl]
.visible
	ld h, a
	ld a, [wPlayerWalking]
	cp STANDING
	jr z, .player_stands
	ld l, a
	ld a, [wPlayerLastMapX]
	cp d
	jr nz, .player_walks
	ld a, [wPlayerLastMapY]
	cp e
	jr nz, .player_walks

.player_stands
	ld a, h
	cp 2
	jr c, .stand
	ld l, STEP_BIKE << 2
	jr .go

.player_walks
	ld a, [wPlayerLastMapX]
	ld d, a
	ld a, [wPlayerLastMapY]
	ld e, a
	push hl
	call .GetDistance
	pop hl
	and a
	jr z, .stand
	cp 2
	jr c, .go
; It has fallen behind.
	ld l, STEP_BIKE << 2
.go
; Keep the speed.
	ld a, l
	and %1100
	push af
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, d
	sub [hl]
	jr z, .vertical
	ld e, RIGHT
	jr nc, .got_direction
	ld e, LEFT
	jr .got_direction
.vertical
	ld hl, OBJECT_MAP_Y
	add hl, bc
	ld a, e
	sub [hl]
	ld e, DOWN
	jr nc, .got_direction
	ld e, UP
.got_direction
	pop af
	or e
	ld e, a
	ret

.stand
	ld e, STANDING
	ret

.GetDistance:
; Return the number of steps from object struct bc to d, e in a.
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, d
	sub [hl]
	jr nc, .got_x
	cpl
	inc a
.got_x
	push af
	ld hl, OBJECT_MAP_Y
	add hl, bc
	ld a, e
	sub [hl]
	jr nc, .got_y
	cpl
	inc a
.got_y
	ld h, a
	pop af
	add h
	ret

WildGetHomeStep::
; Return carry if the Pokemon with object struct bc in slot [wWildMonSlot] should walk back to
; its home, and the direction in e.
	ld a, [wWildMonSlot]
	cp WILD_HOME_2_SLOT
	jr z, .home
	cp WILD_HOME_1_SLOT
	jr nz, .no
.home
	push bc
	ld c, a
	call WildIsResident
	jr nc, .not_resident
	call WildGetHome
	call WildGetHomeCoord
	pop bc
	ret nc
	call WildGetFollowerStep.GetDistance
	cp WILD_HOME_RANGE + 1
	ccf
	ret nc
	ld l, STEP_SLOW << 2
	call WildGetFollowerStep.go
	scf
	ret

.not_resident
	pop bc
.no
	and a
	ret

WildLoadShinyPals::
; Shiny Pokemon of the player have other colors. The palettes of all slots are already loaded.
	ld c, WILD_HOME_2_SLOT
.loop
	push bc
	call WildIsResident
	call c, .LoadPal
	pop bc
	inc c
	ld a, c
	cp NUM_WILD_MONS
	jr nz, .loop
	ret

.LoadPal:
	push bc
	call WildGetResidentMonStruct
	jr nc, .not_shiny
	ld bc, MON_DVS
	add hl, bc
	ld b, h
	ld c, l
	farcall CheckShininess
.not_shiny
	pop bc
	ret nc
	farcall WildGetMonPalette ; in e
	ld b, 0
	ld hl, wWildMonSpecies
	add hl, bc
	ld c, [hl]
	dec c
	ld hl, WildShinyColors
	add hl, bc
	ld c, [hl]
	sla c
	ld hl, .Colors
	add hl, bc
	push hl
	ld l, e
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, wOBPals1 + 2 * COLOR_SIZE
	add hl, de
	ld d, h
	ld e, l
	pop hl
	ld bc, COLOR_SIZE
	ld a, BANK(wOBPals1)
	jp FarCopyWRAM

.Colors:
	table_width COLOR_SIZE
	RGB 31, 07, 01 ; WILD_MON_RED
	RGB 10, 09, 31 ; WILD_MON_BLUE
	RGB 07, 23, 03 ; WILD_MON_GREEN
	RGB 15, 10, 03 ; WILD_MON_BROWN
	RGB 29, 02, 20 ; WILD_MON_PINK
	RGB 06, 07, 05 ; WILD_MON_GRAY
	RGB 15, 03, 12 ; WILD_MON_PURPLE
	RGB 31, 28, 00 ; WILD_MON_YELLOW
	assert_table_length NUM_WILD_MON_PALS

WildGetResidentMonStruct:
; Point hl to the struct of the player's Pokemon in slot c. Return carry if there is one.
	ld a, c
	ld hl, wBreedMon1
	cp WILD_HOME_1_SLOT
	scf
	ret z
	ld hl, wBreedMon2
	cp WILD_HOME_2_SLOT
	scf
	ret z
	and a ; WILD_EGG_SLOT
	ret z
	jp WildFindFollower

WildCountResidentStep::
; Called for every step.
	ld a, [wStepCount]
	and %11
	ret nz
	ld c, WILD_FOLLOWER_SLOT
	call WildIsResident
	ret nc
	ld hl, wWildFollowerSteps
	inc [hl]
	ret nz
	dec [hl]
	ret

INCLUDE "engine/overworld/wildtalk.asm"
INCLUDE "data/wild/shiny_colors.asm"

WildSwimmingMons:
; These can't walk on land in PokeWilds.
	db TENTACOOL
	db TENTACRUEL
	db HORSEA
	db SEADRA
	db GOLDEEN
	db SEAKING
	db MAGIKARP
	db CHINCHOU
	db LANTURN
	db QWILFISH
	db REMORAID
	db MANTINE
	db KINGDRA
	db -1 ; end

WildWhatShouldItDoText:
	text "What should"
	line "@"
	text_ram wStringBuffer3
	text " do?"
	done

WildFollowsText:
	text_ram wStringBuffer3
	text " is"
	line "following you"
	cont "around!"
	done

WildFollowsLaterText:
	text_ram wStringBuffer3
	text " will"
	line "follow you once"
	cont "you're on foot."
	done

WildReturnedText:
	text_ram wStringBuffer3
	text " went"
	line "back in its ball."
	done

WildCantWalkOnLandText:
	text_ram wStringBuffer3
	text " can't"
	line "walk on land."
	done

WildTooWeakText:
	text_ram wStringBuffer3
	text " is too"
	line "weak to walk."
	done

WildDroppedText:
	text_ram wStringBuffer3
	text " will"
	line "stay around here."
	done

WildLastMonText:
	text "You need at least"
	line "1 healthy #MON"
	cont "in your party."
	done

WildDangerousAreaText:
	text "Can't leave"
	line "#MON in a"
	cont "dangerous area."
	done

WildInTheWayText:
	text "Something is in"
	line "the way!"
	done

WildNeedsWaterText:
	text_ram wStringBuffer3
	text " must"
	line "be placed in"
	cont "water."
	done

WildNeedsLandText:
	text_ram wStringBuffer3
	text " can't"
	line "be placed in"
	cont "water."
	done

WildTooManyText:
	text "Two #MON are"
	line "already living"
	cont "out here."
	done

WildHoldsMailText:
	text "Take its MAIL"
	line "first."
	done
