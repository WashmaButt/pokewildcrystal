; Tilesets indexes (see data/tilesets.asm)
	const_def 1
	const TILESET_JOHTO                ; 01
	const TILESET_JOHTO_MODERN         ; 02
	const TILESET_KANTO                ; 03
	const TILESET_BATTLE_TOWER_OUTSIDE ; 04
	const TILESET_HOUSE                ; 05
	const TILESET_PLAYERS_HOUSE        ; 06
	const TILESET_POKECENTER           ; 07
	const TILESET_GATE                 ; 08
	const TILESET_PORT                 ; 09
	const TILESET_LAB                  ; 0a
	const TILESET_FACILITY             ; 0b
	const TILESET_MART                 ; 0c
	const TILESET_MANSION              ; 0d
	const TILESET_GAME_CORNER          ; 0e
	const TILESET_ELITE_FOUR_ROOM      ; 0f
	const TILESET_TRADITIONAL_HOUSE    ; 10
	const TILESET_TRAIN_STATION        ; 11
	const TILESET_CHAMPIONS_ROOM       ; 12
	const TILESET_LIGHTHOUSE           ; 13
	const TILESET_PLAYERS_ROOM         ; 14
	const TILESET_POKECOM_CENTER       ; 15
	const TILESET_BATTLE_TOWER_INSIDE  ; 16
	const TILESET_TOWER                ; 17
	const TILESET_CAVE                 ; 18
	const TILESET_PARK                 ; 19
	const TILESET_RUINS_OF_ALPH        ; 1a
	const TILESET_RADIO_TOWER          ; 1b
	const TILESET_UNDERGROUND          ; 1c
	const TILESET_ICE_PATH             ; 1d
	const TILESET_DARK_CAVE            ; 1e
	const TILESET_FOREST               ; 1f
	const TILESET_BETA_WORD_ROOM       ; 20
	const TILESET_HO_OH_WORD_ROOM      ; 21
	const TILESET_KABUTO_WORD_ROOM     ; 22
	const TILESET_OMANYTE_WORD_ROOM    ; 23
	const TILESET_AERODACTYL_WORD_ROOM ; 24
	const TILESET_NAVEL_ROCK           ; 25
	const TILESET_WILDS                ; 26
	const TILESET_WILDS_SEA            ; 27
	const TILESET_WILDS_CAVE           ; 28
	const TILESET_WILDS_ICE_CAVE       ; 29
	const TILESET_WILDS_LAVA_CAVE      ; 2a
	const TILESET_WILDS_RUINS          ; 2b
	const TILESET_WILDS_SKY            ; 2c
	const TILESET_WILDS_PAVILION       ; 2d
	const TILESET_WILDS_GROTTO         ; 2e
	const TILESET_WILDS_SKY_JUNGLE     ; 2f
	const TILESET_WILDS_SKY_MAGNET     ; 30
	const TILESET_WILDS_SKY_ICE        ; 31
	const TILESET_WILDS_SKY_STORM      ; 32
	const TILESET_WILDS_SKY_FIRE       ; 33
	const TILESET_WILDS_SKY_SHRINE_ICE   ; 34
	const TILESET_WILDS_SKY_SHRINE_STORM ; 35
	const TILESET_WILDS_SKY_SHRINE_FIRE  ; 36
	const TILESET_WILDS_SKY_FOG        ; 37
; one for each UNDERGROUND_* biome; these have to be the last ones
	const TILESET_WILDS_UG_ROCK         ; 38
	const TILESET_WILDS_UG_ICE          ; 39
	const TILESET_WILDS_UG_LAVA         ; 3a
	const TILESET_WILDS_UG_JUNGLE       ; 3b
	const TILESET_WILDS_UG_SPRING       ; 3c
	const TILESET_WILDS_UG_DESERT       ; 3d
	const TILESET_WILDS_UG_CRYSTAL      ; 3e
	const TILESET_WILDS_UG_SWAMP        ; 3f
	const TILESET_WILDS_UG_PRIMAL       ; 40
	const TILESET_WILDS_UG_ACID         ; 41
DEF NUM_TILESETS EQU const_value - 1

; wTileset struct size
DEF TILESET_LENGTH EQU 15

; roof length (see gfx/tilesets/roofs)
DEF ROOF_LENGTH EQU 9

; bg palette values (see gfx/tilesets/*_palette_map.asm)
; TilesetBGPalette indexes (see gfx/tilesets/bg_tiles.pal)
	const_def
	const PAL_BG_GRAY   ; 0
	const PAL_BG_RED    ; 1
	const PAL_BG_GREEN  ; 2
	const PAL_BG_WATER  ; 3
	const PAL_BG_YELLOW ; 4
	const PAL_BG_BROWN  ; 5
	const PAL_BG_ROOF   ; 6
	const PAL_BG_TEXT   ; 7

; the same, but colors 1-3 of the tile are drawn above sprites
	const_next BG_PRIO
	const PAL_BG_PRIORITY_GRAY   ; 83
	const PAL_BG_PRIORITY_RED    ; 84
	const PAL_BG_PRIORITY_GREEN  ; 85
	const PAL_BG_PRIORITY_WATER  ; 86
	const PAL_BG_PRIORITY_YELLOW ; 87
	const PAL_BG_PRIORITY_BROWN  ; 88
	const PAL_BG_PRIORITY_ROOF   ; 89
	const PAL_BG_PRIORITY_TEXT   ; 8a
