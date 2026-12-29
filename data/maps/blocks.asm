SECTION "Map Blocks", ROMX

Pokecenter2F_Blocks:
	INCBIN "maps/Pokecenter2F.blk"

WildsPokecenter1F_Blocks:
	INCBIN "maps/Pokecenter1F.blk"

WildsHouse_Blocks:
	ds WILDS_HOUSE_WIDTH * WILDS_HOUSE_HEIGHT, 0 ; see WildMakeRoom

Colosseum_Blocks:
	INCBIN "maps/Colosseum.blk"

TradeCenter_Blocks:
TimeCapsule_Blocks:
	INCBIN "maps/TradeCenter.blk"

NavelRockInside_Blocks:
	INCBIN "maps/NavelRockInside.blk"

NavelRockRoof_Blocks:
	INCBIN "maps/NavelRockRoof.blk"

; These maps have no block data; WildGenerateMap makes it.
WildsCamp_Blocks:
Wilds_Blocks:

ENDSECTION
