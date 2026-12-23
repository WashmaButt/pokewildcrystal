	object_const_def
	const WILDSPOKECENTER1F_NURSE
	const WILDSPOKECENTER1F_CLERK

WildsPokecenter1F_MapScripts:
	def_scene_scripts

	def_callbacks

WildsPokecenter1FNurseScript:
	jumpstd PokecenterNurseScript

WildsPokecenter1FClerkScript:
	faceplayer
	opentext
	checkitem MOVE_DELETER
	iftrue .Mart
; for games started before these came with the bag at camp
	writetext WildsPokecenter1FClerkGiftText
	promptbutton
	giveitem GOOD_ROD
	giveitem MOVE_REMINDER
	giveitem MOVE_DELETER
	writetext WildsPokecenter1FClerkGotGiftText
	playsound SFX_ITEM
	waitsfx
	waitbutton
	closetext
	end

.Mart:
	pokemart MARTTYPE_STANDARD, MART_CHERRYGROVE_DEX
	closetext
	end

WildsPokecenter1FClerkGiftText:
	text "You're out there"
	line "every day!"

	para "These will help"
	line "you in the wild."
	done

WildsPokecenter1FClerkGotGiftText:
	text "<PLAYER> received a"
	line "GOOD ROD, a REMIN-"
	cont "DER and a DELETER!"

	para "The last two let"
	line "#MON recall or"
	cont "forget moves."
	done

WildsPokecenter1F_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  3,  7, WILDS_CAMP, 1
	warp_event  4,  7, WILDS_CAMP, 1
	warp_event  0,  7, POKECENTER_2F, 1

	def_coord_events

	def_bg_events

	def_object_events
	object_event  3,  1, SPRITE_NURSE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, WildsPokecenter1FNurseScript, -1
	object_event  8,  6, SPRITE_CLERK, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, WildsPokecenter1FClerkScript, -1
