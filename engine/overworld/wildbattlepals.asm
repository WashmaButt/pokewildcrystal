WildTintBattlePals::
; Battles in the wilds have a background in the colors of the place, the time of day and the weather.
; Every BG palette but the one of the text box gets it as its lightest color.
	ld a, [wLinkMode]
	and a
	ret nz
	call CheckWilds
	ret nc
	call WildGetDungeonHabitat
	ld b, a
	jr c, .got_place
	ld a, [wPlayerState]
	cp PLAYER_DIVE
	ld b, BIOME_SEA
	jr z, .got_place
	ld a, [wWildWeather]
	cp WILD_WEATHER_RAIN
	ld b, NUM_WILDS_BATTLE_PLACES - 1
	jr z, .got_place
	call CheckOnWater
	ld b, BIOME_WATER
	jr z, .got_place
	ld a, [wWildBiome]
	ld b, a
.got_place
	ld a, b
	add a
	add a
	ld b, a
	ld a, [wTimeOfDay]
	maskbits NUM_DAYTIMES
	ld c, a
	add b
	add a
	ld e, a
	ld d, 0
	ld hl, .Colors
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a ; de = color

	ldh a, [rWBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rWBK], a
	push bc
	ld hl, wBGPals1
	ld bc, PALETTE_SIZE - 1
	ld a, PAL_BATTLE_BG_EXP + 1
.bg_loop
	ld [hl], e
	inc hl
	ld [hl], d
	add hl, bc
	dec a
	jr nz, .bg_loop
	pop bc

	ld a, c
	cp NITE_F
	jr c, .done
	ld hl, wBGPals1 palette PAL_BATTLE_BG_PLAYER color 1
	call .Darken
	ld hl, wBGPals1 palette PAL_BATTLE_BG_ENEMY color 1
	call .Darken
	ld hl, wOBPals1 palette PAL_BATTLE_OB_ENEMY color 1
	call .Darken
	ld hl, wOBPals1 palette PAL_BATTLE_OB_PLAYER color 1
	call .Darken
.done
	pop af
	ldh [rWBK], a
	ret

.Darken:
; Take a quarter of the red and the green out of the two colors at hl.
	call .DarkenColor
.DarkenColor:
	ld a, [hli]
	ld e, a
	ld a, [hld]
	ld d, a
	push hl
; hl = red / 4 and green / 4
	ld h, d
	ld l, e
	srl h
	rr l
	srl h
	rr l
	ld a, l
	and %11100111
	ld l, a
	ld h, 0
; de -= hl
	ld a, e
	sub l
	ld e, a
	ld a, d
	sbc h
	ld d, a
	pop hl
	ld a, e
	ld [hli], a
	ld a, d
	ld [hli], a
	ret

.Colors:
; morn, day, nite, dark
	table_width COLOR_SIZE * NUM_DAYTIMES
	RGB 31,29,22, 27,31,23, 15,19,22, 15,19,22 ; BIOME_GRASSLAND
	RGB 28,28,19, 23,29,20, 12,17,19, 12,17,19 ; BIOME_FOREST
	RGB 31,27,20, 31,29,20, 19,18,22, 19,18,22 ; BIOME_DESERT
	RGB 31,28,29, 27,30,31, 18,20,27, 18,20,27 ; BIOME_SNOWFIELD
	RGB 31,26,21, 30,27,22, 18,17,21, 18,17,21 ; BIOME_HIGHLANDS
	RGB 31,28,20, 30,28,18, 18,17,20, 18,17,20 ; BIOME_SAVANNA
	RGB 24,27,18, 19,26,17, 10,15,17, 10,15,17 ; BIOME_DEEP_FOREST
	RGB 28,26,21, 25,24,18, 14,15,18, 14,15,18 ; BIOME_SWAMP
	RGB 25,25,28, 22,24,29, 12,13,21, 12,13,21 ; BIOME_GRAVEYARD
	RGB 31,24,20, 29,22,19, 20,13,15, 20,13,15 ; BIOME_VOLCANO
	RGB 31,28,22, 30,30,23, 18,18,23, 18,18,23 ; BIOME_BEACH
	RGB 30,27,28, 23,29,31, 13,17,26, 13,17,26 ; BIOME_WATER
	RGB 16,22,26, 15,23,28, 08,12,20, 08,12,20 ; BIOME_SEA
	RGB 25,21,16, 25,21,16, 21,17,15, 21,17,15 ; BIOME_CAVE
	RGB 24,29,31, 24,29,31, 18,24,29, 18,24,29 ; BIOME_ICE_CAVE
	RGB 26,17,14, 26,17,14, 23,14,13, 23,14,13 ; BIOME_LAVA_CAVE
	RGB 17,23,24, 17,23,24, 13,18,22, 13,18,22 ; BIOME_RUINS
DEF NUM_WILDS_BATTLE_PLACES EQU NUM_WILDS_HABITATS + 1
	RGB 23,23,26, 22,25,27, 12,14,21, 12,14,21 ; in the rain
	assert_table_length NUM_WILDS_BATTLE_PLACES
