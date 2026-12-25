; LoadMenuMonIcon.Jumptable indexes (see engine/gfx/mon_icons.asm)
	const_def
	const MONICON_PARTYMENU
	const MONICON_NAMINGSCREEN
	const MONICON_MOVES
	const MONICON_TRADE
	const MONICON_MOBILE1
	const MONICON_MOBILE2
	const MONICON_UNUSED

; party menu icon palettes (see gfx/stats/party_menu_ob.pal)
	const_def
	const PAL_ICON_RED    ; 0

DEF NAMED_MON_ICON_PAL EQU 7 ; in the naming screen

; OAM attribute of a sprite that uses its object's own icon palette
DEF PAL_ICON_DYNAMIC EQU -1
