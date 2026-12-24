; Extra information in battle: icons for the status, the shiny Pokemon and the weather, and the
; details of the selected move. The layout and most of the graphics are from Polished Crystal.

BattleUI_LoadGFX::
; HP and exp bars, with the icons of the HUDs.
	ld de, BattleUIHPBarGFX
	ld hl, vTiles2 tile $60
	lb bc, BANK(BattleUIHPBarGFX), 12
	call Get2bppViaHDMA
	ld de, BattleUIHPBarGFX + 11 tiles ; the end of the player's bar
	ld hl, vTiles2 tile $6c
	lb bc, BANK(BattleUIHPBarGFX), 1
	call Get2bppViaHDMA
	ld de, BattleUIExpBarGFX
	ld hl, vTiles2 tile $55
	lb bc, BANK(BattleUIExpBarGFX), 11
	call Get2bppViaHDMA
	ld de, BattleUIExpBarGFX + 11 tiles
	ld hl, vTiles2 tile BATTLE_UI_EXP_EMPTY_TILE
	lb bc, BANK(BattleUIExpBarGFX), 1
	call Get2bppViaHDMA
	ld de, BattleUIExpBarGFX + 12 tiles
	ld hl, vTiles2 tile BATTLE_UI_EXP_FULL_TILE
	lb bc, BANK(BattleUIExpBarGFX), 1
	call Get2bppViaHDMA
	ld de, BattleUIExpBarGFX + 13 tiles
	ld hl, vTiles2 tile BATTLE_UI_EXP_LABEL_TILE_2
	lb bc, BANK(BattleUIExpBarGFX), 1
	call Get2bppViaHDMA
	ld de, BattleUIShinyGFX
	ld hl, vTiles1 tile (BATTLE_UI_SHINY_TILE - $80)
	lb bc, BANK(BattleUIShinyGFX), 1
	call Get2bppViaHDMA
	call LoadPlayerStatusGFX
	jp LoadEnemyStatusGFX

BattleUI_DrawPlayerIcons::
	call LoadPlayerStatusGFX
	call UpdateStatusPalette
	hlcoord 11, 8
	ld a, BATTLE_UI_PLAYER_STATUS_TILE
	ld [hli], a
	inc a
	ld [hl], a
	hlcoord 18, 8
	jr PlaceShinyIcon

BattleUI_DrawEnemyIcons::
	call LoadEnemyStatusGFX
	call UpdateStatusPalette
	hlcoord 2, 1
	ld a, BATTLE_UI_ENEMY_STATUS_TILE
	ld [hli], a
	inc a
	ld [hli], a
	; fallthrough

PlaceShinyIcon:
	push hl
	ld bc, wTempMonDVs
	farcall CheckShininess
	pop hl
	ret nc
	ld [hl], BATTLE_UI_SHINY_TILE
	ret

LoadPlayerStatusGFX:
	ld a, [wBattleMonStatus]
	ld hl, BattleUIStatusGFX
	ld de, vTiles1 tile (BATTLE_UI_PLAYER_STATUS_TILE - $80)
	jr LoadStatusGFX

LoadEnemyStatusGFX:
	ld a, [wEnemyMonStatus]
	ld hl, BattleUIEnemyStatusGFX
	ld de, vTiles1 tile (BATTLE_UI_ENEMY_STATUS_TILE - $80)
	; fallthrough

LoadStatusGFX:
	push de
	call GetStatusIconIndex
	ld bc, 2 tiles
	call AddNTimes
	ld d, h
	ld e, l
	pop hl
	lb bc, BANK(BattleUIStatusGFX), 2
	jp Get2bpp

GetStatusIconIndex:
; Return the icon of status a in a. Preserves hl.
	ld b, a
	and SLP_MASK
	ld a, 3
	ret nz
	ld a, 1
	bit PSN, b
	ret nz
	inc a
	bit PAR, b
	ret nz
	ld a, 4
	bit BRN, b
	ret nz
	inc a
	bit FRZ, b
	ret nz
	xor a
	ret

BattleUI_InitStatusPalette::
	ld hl, wBGPals1 palette PAL_BATTLE_BG_STATUS
	ld bc, PALRGB_WHITE
	call SetPaletteColor
	ld hl, wBGPals1 palette PAL_BATTLE_BG_STATUS color 3
	ld bc, 0 ; black, for the animations that invert the colors
	call SetPaletteColor
	ld hl, wBGPals1 palette PAL_BATTLE_BG_STATUS color 1
	ld a, [wBattleMonStatus]
	call SetStatusColor
	ld hl, wBGPals1 palette PAL_BATTLE_BG_STATUS color 2
	ld a, [wEnemyMonStatus]
	; fallthrough

SetStatusColor:
; Set the color at hl to the one of status a.
	push hl
	call GetStatusIconIndex
	ld hl, BattleUIStatusPals
	call GetColor
	pop hl
	; fallthrough

SetPaletteColor:
; Set the color at hl to bc.
	ldh a, [rWBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rWBK], a
	ld a, c
	ld [hli], a
	ld [hl], b
	pop af
	ldh [rWBK], a
	ret

GetColor:
; Return color a of table hl in bc.
	ld c, a
	ld b, 0
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld c, a
	ld b, [hl]
	ret

UpdateStatusPalette:
	call BattleUI_InitStatusPalette
ShowStatusPalette:
	ld hl, wBGPals1 palette PAL_BATTLE_BG_STATUS
	ld de, wBGPals2 palette PAL_BATTLE_BG_STATUS
	; fallthrough

ShowPalette:
; Copy palette hl to de and show it, unless the screen is blank.
	ldh a, [rWBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rWBK], a
	ld a, [wBGPals2 palette PAL_BATTLE_BG_TEXT color 3 + 1]
	cp HIGH(PALRGB_WHITE)
	jr z, .done
	ld c, 1 palettes
.loop
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .loop
	ld a, TRUE
	ldh [hCGBPalUpdate], a
.done
	pop af
	ldh [rWBK], a
	ret

BattleUI_DrawMoveInfo::
; Fill the box of the selected move, which is in wPlayerMoveStruct.
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	cp EFFECT_HIDDEN_POWER
	jr nz, .got_type
	farcall GetHiddenPowerTypeAndPower
	ld a, d
	ld [wPlayerMoveStruct + MOVE_POWER], a
.got_type

	call .GetEffectiveness
	push af
	call .LoadPalettes
	pop af
	call .LoadGFX

; first row
	hlcoord 1, 9
	ld a, BATTLE_UI_CATEGORY_TILE
	ld c, BATTLE_UI_LABEL_TILE - BATTLE_UI_CATEGORY_TILE
.icons
	ld [hli], a
	inc a
	dec c
	jr nz, .icons
	hlcoord 1, 9, wAttrmap
	ld a, PAL_BATTLE_BG_MOVE | BG_BANK1
	ld bc, 6
	call ByteFill
	hlcoord 7, 9, wAttrmap
	ld a, PAL_BATTLE_BG_STATUS | BG_BANK1
	ld bc, 3
	call ByteFill

; labels
	ld a, BATTLE_UI_LABEL_TILE
	hlcoord 1, 10
	ld [hl], a
	inc a
	hlcoord 6, 10
	ld [hl], a
	inc a
	hlcoord 1, 11
	ld [hl], a
	ld a, PAL_BATTLE_BG_TEXT | BG_BANK1
	hlcoord 1, 10, wAttrmap
	ld [hl], a
	hlcoord 6, 10, wAttrmap
	ld [hl], a
	hlcoord 1, 11, wAttrmap
	ld [hl], a

; power
	ld a, [wPlayerMoveStruct + MOVE_POWER]
	cp 2 ; 1 is for the moves whose power depends on something else
	hlcoord 2, 10
	call .PrintNumber

; accuracy
	hlcoord 7, 10
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	cp EFFECT_ALWAYS_HIT
	scf
	jr z, .PrintNumber
	push hl
	xor a
	ldh [hMultiplicand + 0], a
	ldh [hMultiplicand + 1], a
	ld a, [wPlayerMoveStruct + MOVE_ACC]
	ldh [hMultiplicand + 2], a
	ld a, 100
	ldh [hMultiplier], a
	call Multiply
; Accuracies are percentages of 255, rounded down.
	ldh a, [hProduct + 3]
	add 254
	ldh [hDividend + 3], a
	ldh a, [hProduct + 2]
	adc 0
	ldh [hDividend + 2], a
	ld a, 255
	ldh [hDivisor], a
	ld b, 4
	call Divide
	pop hl
	ldh a, [hQuotient + 3]
	and a
	; fallthrough

.PrintNumber:
; Print a at hl, or dashes if carry.
	jr c, .none
	ld de, wStringBuffer1
	ld [de], a
	lb bc, 1, 3
	jp PrintNum

.none
	ld de, .NoneString
	jp PlaceString

.NoneString:
	db "---@"

.GetEffectiveness:
; Return the index of the badge in a.
	ld a, [wPlayerMoveStruct + MOVE_POWER]
	and a
	ret z
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	cp EFFECT_FUTURE_SIGHT ; no type
	jr z, .normal
	farcall BattleCheckTypeMatchup
	ld a, [wTypeMatchup]
	and a
	ld b, 1
	jr z, .got_badge
	push af
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	ld hl, .FixedDamageEffects
	ld de, 1
	call IsInArray
	pop bc
	jr c, .normal
	ld a, b
	ld b, 2
	cp NOT_VERY_EFFECTIVE
	jr c, .got_badge
	inc b
	cp EFFECTIVE
	jr c, .got_badge
	jr z, .normal
	inc b
	cp SUPER_EFFECTIVE + 1
	jr c, .got_badge
	inc b
.got_badge
	ld a, b
	ret

.normal
	xor a
	ret

.FixedDamageEffects:
; Only an immunity matters for these.
	db EFFECT_BIDE
	db EFFECT_OHKO
	db EFFECT_SUPER_FANG
	db EFFECT_STATIC_DAMAGE
	db EFFECT_LEVEL_DAMAGE
	db EFFECT_PSYWAVE
	db EFFECT_COUNTER
	db EFFECT_MIRROR_COAT
	db -1

.GetCategory:
; 0: physical, 1: special, 2: status
	ld a, [wPlayerMoveStruct + MOVE_POWER]
	and a
	ld a, 2
	ret z
	ld a, [wPlayerMoveStruct + MOVE_TYPE]
	cp SPECIAL
	ld a, 0
	ret c
	inc a
	ret

.GetTypeIcon:
	ld a, [wPlayerMoveStruct + MOVE_TYPE]
	ld c, a
	ld b, 0
	ld hl, .TypeIcons
	add hl, bc
	ld a, [hl]
	ret

.TypeIcons:
	table_width 1
	db  0,  1,  2,  3,  4,  5, 18,  6,  7,  8 ; NORMAL to STEEL
	ds UNUSED_TYPES_END - UNUSED_TYPES, 18
	db  9, 10, 11, 12, 13, 14, 15, 16 ; FIRE to DARK
	assert_table_length TYPES_END

.LoadPalettes:
; a: effectiveness badge
	push af
	call BattleUI_InitStatusPalette
	pop af
	ld hl, .EffectivenessPals
	call GetColor
	ld hl, wBGPals1 palette PAL_BATTLE_BG_STATUS color 3
	call SetPaletteColor
	ld hl, wBGPals1 palette PAL_BATTLE_BG_MOVE
	ld bc, PALRGB_WHITE
	call SetPaletteColor
	call .GetCategory
	add a
	push af
	ld hl, BattleUICategoryPals
	call GetColor
	ld hl, wBGPals1 palette PAL_BATTLE_BG_MOVE color 1
	call SetPaletteColor
	pop af
	inc a
	ld hl, BattleUICategoryPals
	call GetColor
	ld hl, wBGPals1 palette PAL_BATTLE_BG_MOVE color 2
	call SetPaletteColor
	call .GetTypeIcon
	ld hl, BattleUITypePals
	call GetColor
	ld hl, wBGPals1 palette PAL_BATTLE_BG_MOVE color 3
	call SetPaletteColor
	call ShowStatusPalette
	; fallthrough

ShowMovePalette:
	ld hl, wBGPals1 palette PAL_BATTLE_BG_MOVE
	ld de, wBGPals2 palette PAL_BATTLE_BG_MOVE
	jp ShowPalette

BattleUI_DrawMoveInfo.EffectivenessPals:
	RGB 00, 00, 00 ; no badge
	RGB 17, 17, 17 ; no effect
	RGB 27, 07, 04
	RGB 29, 14, 05
	RGB 07, 21, 07
	RGB 00, 16, 04

BattleUI_DrawMoveInfo.LoadGFX:
; a: effectiveness badge
	ld hl, BattleUIEffectivenessGFX
	ld bc, 3 tiles
	call AddNTimes
	ld d, h
	ld e, l
	ld hl, vTiles4 tile (BATTLE_UI_EFFECT_TILE - $80)
	lb bc, BANK(BattleUIEffectivenessGFX), 3
	call Get2bppBank1
	call BattleUI_DrawMoveInfo.GetCategory
	ld hl, BattleUICategoryGFX
	ld bc, 2 tiles
	call AddNTimes
	ld d, h
	ld e, l
	ld hl, vTiles4 tile (BATTLE_UI_CATEGORY_TILE - $80)
	lb bc, BANK(BattleUICategoryGFX), 2
	call Get2bppBank1
	call BattleUI_DrawMoveInfo.GetTypeIcon
	ld hl, BattleUITypeGFX
	ld bc, 4 tiles
	call AddNTimes
	ld d, h
	ld e, l
	ld hl, vTiles4 tile (BATTLE_UI_TYPE_TILE - $80)
	lb bc, BANK(BattleUITypeGFX), 4
	call Get2bppBank1
	ld de, BattleUIMoveLabelsGFX
	ld hl, vTiles4 tile (BATTLE_UI_LABEL_TILE - $80)
	lb bc, BANK(BattleUIMoveLabelsGFX), 3
	; fallthrough

Get2bppBank1:
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	call Get2bpp
	pop af
	ldh [rVBK], a
	ret

BattleUI_ShowWeather::
; Show the weather to the left of the battle menu, with the number of turns left if it won't last.
	ld a, [wBattleWeather]
	call GetWeatherIndex
	ret nc

	push af
	add a
	push af
	ld hl, BattleUIWeatherPals
	call GetColor
	ld hl, wBGPals1 palette PAL_BATTLE_BG_MOVE color 1
	call SetPaletteColor
	pop af
	inc a
	ld hl, BattleUIWeatherPals
	call GetColor
	ld hl, wBGPals1 palette PAL_BATTLE_BG_MOVE color 2
	call SetPaletteColor
	ld hl, wBGPals1 palette PAL_BATTLE_BG_MOVE
	ld bc, PALRGB_WHITE
	call SetPaletteColor
	ld hl, wBGPals1 palette PAL_BATTLE_BG_MOVE color 3
	ld bc, 0 ; black
	call SetPaletteColor
	call ShowMovePalette
	pop af

	ld hl, BattleUIWeatherGFX
	ld bc, 4 tiles
	call AddNTimes
	ld d, h
	ld e, l
	ld hl, vTiles4 tile (BATTLE_UI_WEATHER_TILE - $80)
	lb bc, BANK(BattleUIWeatherGFX), 4
	call Get2bppBank1

	ld a, BATTLE_UI_WEATHER_TILE
	hlcoord 2, 14
	ld [hli], a
	inc a
	ld [hl], a
	inc a
	hlcoord 2, 15
	ld [hli], a
	inc a
	ld [hl], a
	ld a, [wWeatherCount]
	cp 10
	jr nc, .no_count
	add '0'
	hlcoord 5, 15
	ld [hl], a
.no_count
	ld a, PAL_BATTLE_BG_MOVE | BG_BANK1
	jr FillWeatherAttributes

BattleUI_HideWeather::
	ld a, [wBattleWeather]
	call GetWeatherIndex
	ret nc
	hlcoord 2, 14
	lb bc, 2, 4
	call ClearBox
	ld a, PAL_BATTLE_BG_TEXT
	; fallthrough

FillWeatherAttributes:
	hlcoord 2, 14, wAttrmap
	ld [hli], a
	ld [hl], a
	hlcoord 2, 15, wAttrmap
	ld [hli], a
	ld [hl], a
	jp CGBOnly_CopyTilemapAtOnce

GetWeatherIndex:
; Return carry and the index of the icon for weather a, if there is one.
	dec a ; WEATHER_RAIN
	cp WEATHER_SANDSTORM
	ret

BattleUIStatusPals:
	RGB 31, 31, 31
	RGB 27, 11, 27 ; PSN
	RGB 30, 20, 00 ; PAR
	RGB 17, 17, 17 ; SLP
	RGB 31, 08, 02 ; BRN
	RGB 09, 18, 31 ; FRZ

BattleUICategoryPals:
	RGB 31, 28, 00, 27, 04, 02 ; physical
	RGB 27, 31, 31, 00, 14, 29 ; special
	RGB 31, 31, 31, 21, 21, 14 ; status

BattleUIWeatherPals:
	RGB 24, 29, 31, 08, 16, 28 ; rain
	RGB 31, 29, 10, 30, 17, 02 ; sun
	RGB 31, 27, 17, 22, 15, 07 ; sandstorm

BattleUITypePals:
	RGB 21, 21, 14 ; NORMAL
	RGB 27, 04, 02 ; FIGHTING
	RGB 22, 17, 30 ; FLYING
	RGB 22, 07, 19 ; POISON
	RGB 29, 24, 12 ; GROUND
	RGB 24, 20, 07 ; ROCK
	RGB 21, 23, 06 ; BUG
	RGB 15, 11, 18 ; GHOST
	RGB 23, 23, 25 ; STEEL
	RGB 31, 15, 04 ; FIRE
	RGB 11, 18, 30 ; WATER
	RGB 11, 25, 11 ; GRASS
	RGB 31, 24, 06 ; ELECTRIC
	RGB 31, 09, 15 ; PSYCHIC
	RGB 16, 27, 27 ; ICE
	RGB 15, 07, 31 ; DRAGON
	RGB 15, 11, 09 ; DARK
	RGB 31, 20, 29 ; unused
	RGB 13, 19, 19 ; ???

BattleUIHPBarGFX: ; label (2 tiles), 0 to 8 pixels, end
INCBIN "gfx/battle/ui/hp_bar.2bpp"

BattleUIExpBarGFX: ; 1 to 7 pixels, corner of the party icons, caught icon, left of the label, end, 0 and
; 8 pixels, right of the label
INCBIN "gfx/battle/ui/exp_bar.2bpp"

BattleUIShinyGFX:
INCBIN "gfx/battle/ui/shiny.2bpp"

BattleUIStatusGFX:
INCBIN "gfx/battle/ui/status.2bpp"

BattleUIEnemyStatusGFX:
INCBIN "gfx/battle/ui/status_enemy.2bpp"

BattleUICategoryGFX:
INCBIN "gfx/battle/ui/categories.2bpp"

BattleUITypeGFX:
INCBIN "gfx/battle/ui/types.2bpp"

BattleUIEffectivenessGFX:
INCBIN "gfx/battle/ui/effectiveness.2bpp"

BattleUIMoveLabelsGFX:
INCBIN "gfx/battle/ui/move_labels.2bpp"

BattleUIWeatherGFX:
INCBIN "gfx/battle/ui/weather.2bpp"
