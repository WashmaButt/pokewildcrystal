; The summit of NAVEL ROCK. Ho-Oh's scene is the one from Emerald: the screen moves up to it, it
; cries, and flies down to the player together with the screen.

	object_const_def
	const NAVELROCKROOF_HO_OH
	const NAVELROCKROOF_CHRIS
	const NAVELROCKROOF_KRIS

NavelRockRoof_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_OBJECTS, NavelRockRoofObjectsCallback

NavelRockRoofObjectsCallback:
	disappear NAVELROCKROOF_CHRIS
	disappear NAVELROCKROOF_KRIS
	disappear NAVELROCKROOF_HO_OH
	callasm .CheckHoOh
	ifequal HO_OH_HERE, .Appear
	endcallback

.Appear:
	appear NAVELROCKROOF_HO_OH
	endcallback

.CheckHoOh:
	xor a
	ld [wWildHoOhMoves], a
	farcall WildCheckHoOh
	ret

NavelRockRoofHoOhScript:
	callasm .CheckHoOh
	ifequal HO_OH_WAITS, .Cries
	ifequal HO_OH_HERE, .Fight
	end

.Cries:
	callasm .BeastCries
	end

.Fight:
; The player's double stays in place while the player moves the screen. Ho-Oh isn't on it yet.
	readvar VAR_XCOORD
	ifequal 7, .got_place
	disappear NAVELROCKROOF_HO_OH
	moveobject NAVELROCKROOF_HO_OH, 8, 2
	appear NAVELROCKROOF_HO_OH
	moveobject NAVELROCKROOF_CHRIS, 8, 8
	moveobject NAVELROCKROOF_KRIS, 8, 8
.got_place
	checkflag ENGINE_PLAYER_IS_FEMALE
	iftrue .Kris
	appear NAVELROCKROOF_CHRIS
	sjump .PanUp
.Kris
	appear NAVELROCKROOF_KRIS
.PanUp
	playsound SFX_WING_ATTACK
	applymovement PLAYER, .PlayerPansUp
	playsound SFX_WING_ATTACK
	applymovement NAVELROCKROOF_HO_OH, .HoOhFlaps
	playsound SFX_WING_ATTACK
	applymovement NAVELROCKROOF_HO_OH, .HoOhFlaps
	applymovement NAVELROCKROOF_HO_OH, .HoOhFlaps
	cry HO_OH
	applymovement NAVELROCKROOF_HO_OH, .HoOhFlaps
	applymovement NAVELROCKROOF_HO_OH, .HoOhFlaps
	playsound SFX_WING_ATTACK
	applymovement NAVELROCKROOF_HO_OH, .HoOhComes
	callasm .StartMoving
	playsound SFX_WING_ATTACK
	applymovement PLAYER, .PlayerPansDown
	callasm .StopMoving
	playsound SFX_WING_ATTACK
	applymovement NAVELROCKROOF_HO_OH, .HoOhFlaps
	applymovement PLAYER, .PlayerComesBack
	disappear NAVELROCKROOF_CHRIS
	disappear NAVELROCKROOF_KRIS
	loadvar VAR_BATTLETYPE, BATTLETYPE_FORCEITEM
	loadwildmon HO_OH, 70
	startbattle
	disappear NAVELROCKROOF_HO_OH
	reloadmapafterbattle
	callasm .CheckCaught
	iftrue .Caught
	opentext
	writetext NavelRockRoofHoOhFlewAwayText
	waitbutton
	closetext
.Caught:
	end

.CheckHoOh:
	farcall WildCheckHoOh
	ret

.BeastCries:
	farcall WildBeastCries
	ret

.StartMoving:
	ld a, TRUE
	ld [wWildHoOhMoves], a
	ret

.StopMoving:
	xor a
	ld [wWildHoOhMoves], a
	ret

.CheckCaught:
	ld a, [wWildHoOh]
	cp WILD_LEGEND_CAUGHT
	ld a, TRUE
	jr z, .got_result
	xor a ; FALSE
.got_result
	ld [wScriptVar], a
	ret

.PlayerPansUp:
	hide_object
	slow_step UP
	slow_step UP
	slow_step UP
	step_end

.PlayerPansDown:
	slow_step DOWN
	slow_step DOWN
	slow_step DOWN
	step_end

.PlayerComesBack:
	turn_head UP
	show_object
	step_end

.HoOhFlaps:
	step_sleep 32
	step_end

.HoOhComes:
; two of its five steps down; the screen takes it along for the others
	slow_step DOWN
	slow_step DOWN
	step_end

NavelRockRoofHiddenSacredAsh:
	hiddenitem SACRED_ASH, EVENT_WHIRL_ISLAND_B1F_HIDDEN_FULL_RESTORE ; that map can't be reached

NavelRockRoofHoOhFlewAwayText:
	text "HO-OH flew away!"
	done

NavelRockRoof_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  9, 15, NAVEL_ROCK_INSIDE, 14

	def_coord_events
	coord_event  7,  8, -1, NavelRockRoofHoOhScript
	coord_event  8,  8, -1, NavelRockRoofHoOhScript

	def_bg_events
	bg_event  7,  7, BGEVENT_ITEM, NavelRockRoofHiddenSacredAsh
	bg_event  8,  7, BGEVENT_ITEM, NavelRockRoofHiddenSacredAsh

	def_object_events
	object_event  7,  2, SPRITE_WILD_HO_OH, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_TIN_TOWER_ROOF_HO_OH
	object_event  7,  8, SPRITE_CHRIS, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
	object_event  7,  8, SPRITE_KRIS, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
