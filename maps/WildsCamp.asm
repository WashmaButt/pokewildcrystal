	object_const_def
	const WILDSCAMP_POKE_BALL1
	const WILDSCAMP_POKE_BALL2
	const WILDSCAMP_POKE_BALL3

WildsCamp_MapScripts:
	def_scene_scripts

	def_callbacks

WildsCampCyndaquilScript:
	reanchormap
	pokepic CYNDAQUIL
	cry CYNDAQUIL
	waitbutton
	closepokepic
	opentext
	getmonname STRING_BUFFER_3, CYNDAQUIL
	writetext WildsCampTakeStarterText
	yesorno
	iffalse WildsCampDidntChooseScript
	givepoke CYNDAQUIL, 5, BERRY
	sjump WildsCampGotStarterScript

WildsCampTotodileScript:
	reanchormap
	pokepic TOTODILE
	cry TOTODILE
	waitbutton
	closepokepic
	opentext
	getmonname STRING_BUFFER_3, TOTODILE
	writetext WildsCampTakeStarterText
	yesorno
	iffalse WildsCampDidntChooseScript
	givepoke TOTODILE, 5, BERRY
	sjump WildsCampGotStarterScript

WildsCampChikoritaScript:
	reanchormap
	pokepic CHIKORITA
	cry CHIKORITA
	waitbutton
	closepokepic
	opentext
	getmonname STRING_BUFFER_3, CHIKORITA
	writetext WildsCampTakeStarterText
	yesorno
	iffalse WildsCampDidntChooseScript
	givepoke CHIKORITA, 5, BERRY
	sjump WildsCampGotStarterScript

WildsCampDidntChooseScript:
	closetext
	end

WildsCampGotStarterScript:
	closetext
	disappear WILDSCAMP_POKE_BALL1
	disappear WILDSCAMP_POKE_BALL2
	disappear WILDSCAMP_POKE_BALL3
	setevent EVENT_GOT_A_POKEMON_FROM_ELM
	setevent EVENT_GAVE_MYSTERY_EGG_TO_ELM ; opens the Cable Club
	setflag ENGINE_POKEDEX
	setflag ENGINE_FOGBADGE ; allows using Surf
	opentext
	writetext WildsCampSuppliesText
	promptbutton
	giveitem POKE_BALL, 10
	giveitem POTION, 5
	giveitem HM_SURF
	writetext WildsCampGotSuppliesText
	playsound SFX_ITEM
	waitsfx
	waitbutton
	closetext
	end

WildsCampPokecenterSign:
	jumpstd PokecenterSignScript

WildsCampTakeStarterText:
	text_ram wStringBuffer3
	text " is here!"

	para "Take it with you?"
	done

WildsCampSuppliesText:
	text "There's a note"
	line "with the balls."

	para "“Wild #MON get"
	line "stronger the"

	para "farther you go"
	line "from camp."

	para "Take these.”"
	done

WildsCampGotSuppliesText:
	text "<PLAYER> found a"
	line "#DEX, 10 #"
	cont "BALLS, 5 POTIONS"
	cont "and HM03!"

	para "HM03 is SURF. It"
	line "lets some #MON"
	cont "cross water."
	done

WildsCamp_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event 15, 15, WILDS_POKECENTER_1F, 1

	def_coord_events

	def_bg_events
	bg_event 16, 15, BGEVENT_READ, WildsCampPokecenterSign

	def_object_events
	object_event 13, 19, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, WildsCampCyndaquilScript, EVENT_CYNDAQUIL_POKEBALL_IN_ELMS_LAB
	object_event 15, 19, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, WildsCampTotodileScript, EVENT_TOTODILE_POKEBALL_IN_ELMS_LAB
	object_event 17, 19, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, WildsCampChikoritaScript, EVENT_CHIKORITA_POKEBALL_IN_ELMS_LAB
