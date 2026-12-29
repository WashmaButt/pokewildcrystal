; Inside of the player's houses (see engine/overworld/wildhouse.asm)

WildsHouse_MapScripts:
	def_scene_scripts

	def_callbacks

WildsHouse_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  0,  0, WILDS, 1 ; WildMakeRoom replaces this

	def_coord_events

	def_bg_events

	def_object_events
