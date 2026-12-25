WildStarterScript:
; A new game starts with a wild Pokemon from around the camp making friends with the
; player.
	pause 40
	callasm .AddStarter
	iftrue .FromRight
	applymovement FIRST_WILD_MON_OBJECT + 1, .ApproachRightMovement
	showemote EMOTE_SHOCK, PLAYER, 15
	turnobject PLAYER, LEFT
	pause 15
	applymovement FIRST_WILD_MON_OBJECT + 1, .GreetRightMovement
	sjump .Met

.FromRight:
	applymovement FIRST_WILD_MON_OBJECT + 1, .ApproachLeftMovement
	showemote EMOTE_SHOCK, PLAYER, 15
	turnobject PLAYER, RIGHT
	pause 15
	applymovement FIRST_WILD_MON_OBJECT + 1, .GreetLeftMovement
.Met:
	callasm WildSetScriptVarToMon
	cry 0
	showemote EMOTE_HEART, FIRST_WILD_MON_OBJECT + 1, 30
	callasm WildSetScriptVarToMon
	reanchormap
	pokepic 0
	waitbutton
	closepokepic
	callasm WildSetScriptVarToMon
	opentext
	getmonname STRING_BUFFER_3, USE_SCRIPT_VAR
	writetext WildStarterText
	promptbutton
	writetext WildStarterJoinedText
	playsound SFX_CAUGHT_MON
	waitsfx
	promptbutton
	callasm WildGiveMon
	closetext
	callasm WildJoinEffect
	callasm WildRemoveTalkedMon
	farsjump WildsCampGotStarterScript

.ApproachRightMovement:
	step RIGHT
	step RIGHT
	step_end

.GreetRightMovement:
	slow_step RIGHT
	slow_step RIGHT
	step_end

.ApproachLeftMovement:
	step LEFT
	step LEFT
	step LEFT
	step_end

.GreetLeftMovement:
	slow_step LEFT
	slow_step LEFT
	step_end

.AddStarter:
; Put it on the player's row, just outside the screen. Set wScriptVar if it's on the
; right. The ground is always clear there (see WildPlaceCamp).
	xor a
	ld [wWildMonSlot], a
	ld a, SPRITEMOVEDATA_WILD_MON
	ld [wWildMonNewMovement], a
	farcall WildChooseStarter
	ld a, WILD_STARTER_LEVEL
	ld [wCurPartyLevel], a

	ld a, [wPlayerMapY]
	ld [wWildMonNewY], a
	call Random
	and 1
	push af
	ld a, [wPlayerMapX]
	ld b, a
	jr z, .left
	ld a, b
	add WILD_STARTER_RIGHT_DISTANCE
	jr .got_x
.left
	ld a, b
	sub WILD_STARTER_LEFT_DISTANCE
.got_x
	ld [wWildMonNewX], a
	farcall WildAddMon
	farcall WildRollShiny
	pop af
	ld [wScriptVar], a
	ret

WildStarterText:
	text "A wild @"
	text_ram wStringBuffer3
	text ""
	line "came up to you!"

	para "It seems friendly"
	line "and wants to come"
	cont "along!"
	done

WildStarterJoinedText:
	text "<PLAYER> and"
	line "@"
	text_ram wStringBuffer3
	text ""
	cont "became friends!"
	done
