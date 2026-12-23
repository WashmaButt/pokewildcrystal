WildsCamp_MapScripts:
	def_scene_scripts

	def_callbacks

WildsCampGotStarterScript::
; from WildStarterScript in engine/overworld/wildmons_visible.asm
	setevent EVENT_GOT_A_POKEMON_FROM_ELM
	setevent EVENT_GAVE_MYSTERY_EGG_TO_ELM ; opens the Cable Club
	setflag ENGINE_POKEDEX
	opentext
	writetext WildsCampSuppliesText
	promptbutton
	giveitem POKE_BALL, 10
	giveitem POTION, 5
	giveitem HM_SURF
	giveitem GOOD_ROD
	giveitem MOVE_REMINDER
	giveitem MOVE_DELETER
	writetext WildsCampGotSuppliesText
	playsound SFX_ITEM
	waitsfx
	waitbutton
	closetext
	end

WildsCampPokecenterSign:
	jumpstd PokecenterSignScript

WildsCampSuppliesText:
	text "It left a bag at"
	line "your feet, with a"
	cont "note inside."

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

	para "There's also a"
	line "GOOD ROD, a REMIN-"
	cont "DER and a DELETER."

	para "The last two let"
	line "#MON recall or"
	cont "forget moves."
	done

WildsCamp_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event 15, 15, WILDS_POKECENTER_1F, 1

	def_coord_events

	def_bg_events
	bg_event 16, 15, BGEVENT_READ, WildsCampPokecenterSign

	def_object_events
