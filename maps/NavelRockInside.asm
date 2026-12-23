; The cave from FireRed, LeafGreen and Emerald, up to the summit. The blocks are from Polished
; Crystal. Its entrance in the wilds is chosen by WildChooseLair.

NavelRockInside_MapScripts:
	def_scene_scripts

	def_callbacks

NavelRockInside_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event 49,  9, WILDS, 1 ; see WildLeaveNavelRock
	warp_event 28, 44, NAVEL_ROCK_INSIDE, 3
	warp_event 43, 47, NAVEL_ROCK_INSIDE, 2
	warp_event 49, 49, NAVEL_ROCK_INSIDE, 5
	warp_event 35, 33, NAVEL_ROCK_INSIDE, 4
	warp_event 13,  3, NAVEL_ROCK_INSIDE, 7
	warp_event 51, 39, NAVEL_ROCK_INSIDE, 6
	warp_event 48, 36, NAVEL_ROCK_INSIDE, 9
	warp_event 48, 26, NAVEL_ROCK_INSIDE, 8
	warp_event 51, 29, NAVEL_ROCK_INSIDE, 11
	warp_event 51, 19, NAVEL_ROCK_INSIDE, 10
	warp_event 48, 16, NAVEL_ROCK_INSIDE, 13
	warp_event 26,  2, NAVEL_ROCK_INSIDE, 12
	warp_event 29,  5, NAVEL_ROCK_ROOF, 1

	def_coord_events

	def_bg_events

	def_object_events
