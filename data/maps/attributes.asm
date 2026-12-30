MACRO map_attributes
;\1: map name
;\2: map id
;\3: border block
	REDEF CURRENT_MAP_ID EQUS "\2"
	DEF CURRENT_MAP_WIDTH = \2_WIDTH
	DEF CURRENT_MAP_HEIGHT = \2_HEIGHT
\1_MapAttributes::
	db \3
	db CURRENT_MAP_HEIGHT, CURRENT_MAP_WIDTH
	db BANK(\1_Blocks)
	dw \1_Blocks
	db BANK(\1_MapScripts) ; aka BANK(\1_MapEvents)
	dw \1_MapScripts
	dw \1_MapEvents
	db MAP_CONNECTIONS_\2
	; Define `MAP_CONNECTIONS_\2` after `db`ing it so that the `db`ed value
	; gets updated when subsequent `connection`s modify `MAP_CONNECTIONS_\2`.
	DEF MAP_CONNECTIONS_\2 = 0
ENDM

; Connections go in order: north, south, west, east
MACRO connection
;\1: direction
;\2: map name
;\3: map id
;\4: offset of the target map relative to the current map
;    (x offset for east/west, y offset for north/south)

	; LEGACY: Support for old connection macro
	if _NARG == 6
		connection \1, \2, \3, (\4) - (\5)
	else

		; Calculate tile offsets for source (current) and target maps
		DEF _src = 0
		DEF _tgt = (\4) + MAP_CONNECTION_PADDING_WIDTH
		if _tgt < 0
			DEF _src = -_tgt
			DEF _tgt = 0
		endc

		if "\1" === "north"
			if MAP_CONNECTIONS_{CURRENT_MAP_ID} & (NORTH | SOUTH | WEST | EAST)
				fail "Invalid order for 'connection' (must be north, south, west, east)"
			endc
			DEF MAP_CONNECTIONS_{CURRENT_MAP_ID} |= NORTH
			DEF _blk = \3_WIDTH * (\3_HEIGHT - MAP_CONNECTION_PADDING_WIDTH) + _src
			DEF _map = _tgt
			DEF _win = (\3_WIDTH + MAP_CONNECTION_PADDING_WIDTH * 2) * \3_HEIGHT + 1
			DEF _y = \3_HEIGHT * 2 - 1
			DEF _x = (\4) * -2
			DEF _len = CURRENT_MAP_WIDTH + MAP_CONNECTION_PADDING_WIDTH - (\4)
			if _len > \3_WIDTH
				DEF _len = \3_WIDTH
			endc

		elif "\1" === "south"
			if MAP_CONNECTIONS_{CURRENT_MAP_ID} & (SOUTH | WEST | EAST)
				fail "Invalid order for 'connection' (must be north, south, west, east)"
			endc
			DEF MAP_CONNECTIONS_{CURRENT_MAP_ID} |= SOUTH
			DEF _blk = _src
			DEF _map = (CURRENT_MAP_WIDTH + MAP_CONNECTION_PADDING_WIDTH * 2) * (CURRENT_MAP_HEIGHT + MAP_CONNECTION_PADDING_WIDTH) + _tgt
			DEF _win = \3_WIDTH + MAP_CONNECTION_PADDING_WIDTH * 2 + 1
			DEF _y = 0
			DEF _x = (\4) * -2
			DEF _len = CURRENT_MAP_WIDTH + MAP_CONNECTION_PADDING_WIDTH - (\4)
			if _len > \3_WIDTH
				DEF _len = \3_WIDTH
			endc

		elif "\1" === "west"
			if MAP_CONNECTIONS_{CURRENT_MAP_ID} & (WEST | EAST)
				fail "Invalid order for 'connection' (must be north, south, west, east)"
			endc
			DEF MAP_CONNECTIONS_{CURRENT_MAP_ID} |= WEST
			DEF _blk = (\3_WIDTH * _src) + \3_WIDTH - MAP_CONNECTION_PADDING_WIDTH
			DEF _map = (CURRENT_MAP_WIDTH + MAP_CONNECTION_PADDING_WIDTH * 2) * _tgt
			DEF _win = (\3_WIDTH + MAP_CONNECTION_PADDING_WIDTH * 2) * 2 - MAP_CONNECTION_PADDING_WIDTH * 2
			DEF _y = (\4) * -2
			DEF _x = \3_WIDTH * 2 - 1
			DEF _len = CURRENT_MAP_HEIGHT + MAP_CONNECTION_PADDING_WIDTH - (\4)
			if _len > \3_HEIGHT
				DEF _len = \3_HEIGHT
			endc

		elif "\1" === "east"
			if MAP_CONNECTIONS_{CURRENT_MAP_ID} & EAST
				fail "Invalid order for 'connection' (must be north, south, west, east)"
			endc
			DEF MAP_CONNECTIONS_{CURRENT_MAP_ID} |= EAST
			DEF _blk = (\3_WIDTH * _src)
			DEF _map = (CURRENT_MAP_WIDTH + MAP_CONNECTION_PADDING_WIDTH * 2) * _tgt + CURRENT_MAP_WIDTH + MAP_CONNECTION_PADDING_WIDTH
			DEF _win = \3_WIDTH + MAP_CONNECTION_PADDING_WIDTH * 2 + 1
			DEF _y = (\4) * -2
			DEF _x = 0
			DEF _len = CURRENT_MAP_HEIGHT + MAP_CONNECTION_PADDING_WIDTH - (\4)
			if _len > \3_HEIGHT
				DEF _len = \3_HEIGHT
			endc

		else
			fail "Invalid direction for 'connection'."
		endc

	map_id \3
	dw \2_Blocks + _blk
	dw wOverworldMapBlocks + _map
	db _len - _src
	db \3_WIDTH
	db _y, _x
	dw wOverworldMapBlocks + _win

	endc
ENDM


	map_attributes Pokecenter2F, POKECENTER_2F, $00
	map_attributes TradeCenter, TRADE_CENTER, $00
	map_attributes Colosseum, COLOSSEUM, $00
	map_attributes TimeCapsule, TIME_CAPSULE, $00
SECTION "Maps 2", ROMX

	map_attributes WildsPokecenter1F, WILDS_POKECENTER_1F, $00
	map_attributes WildsHouse, WILDS_HOUSE, $00

; Every area of the generated world connects to another one.
; EnterMapConnection picks WILDS_CAMP or WILDS as the area to enter.
; The long hall leaves the map at the bottom and goes on at the top.
	map_attributes NavelRockInside, NAVEL_ROCK_INSIDE, $01
	connection north, NavelRockInside, NAVEL_ROCK_INSIDE, 11
	connection south, NavelRockInside, NAVEL_ROCK_INSIDE, -11

	map_attributes NavelRockRoof, NAVEL_ROCK_ROOF, $22

	map_attributes WildsCamp, WILDS_CAMP, WILDS_BLOCK_WATER
	connection north, Wilds, WILDS, 0
	connection south, Wilds, WILDS, 0
	connection west, Wilds, WILDS, 0
	connection east, Wilds, WILDS, 0

	map_attributes Wilds, WILDS, WILDS_BLOCK_WATER
	connection north, Wilds, WILDS, 0
	connection south, Wilds, WILDS, 0
	connection west, Wilds, WILDS, 0
	connection east, Wilds, WILDS, 0
