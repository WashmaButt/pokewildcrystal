; The palettes that the light at night uses (see engine/overworld/wildlight.asm)

WildReloadPals::
; What the player has built can change the palettes (see WildSetFenceGround).
	ldh a, [rWBK]
	push af
	call WildApplyLightPals
	pop af
	ldh [rWBK], a
	ret

WildApplyLightPals::
; Show the lit palettes, and the normal ones that aren't lit anymore.
	ld hl, wWildLightFlags
	res WILD_LIGHT_NEW_PALS_F, [hl]
	ld a, BANK(wTimeOfDayPal)
	ldh [rWBK], a
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	ld hl, WildsPalette
	ld bc, 8 palettes
	call AddNTimes
	ld a, BANK(wWildLitTiles)
	ldh [rWBK], a
	ld a, BANK(WildsPalette)
	ld de, wBGPals1
	ld bc, PAL_BG_TEXT palettes
	call FarCopyBytes
	farcall WildLoadVolcanoColors
	ld a, TRUE
	ld c, 8
	call WildCopyLightPals
	ld hl, wBGPals1
	ld de, wBGPals2
	ld bc, 8 palettes
	call CopyBytes
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

WildLoadLightPals::
; The palettes of the map have just been loaded. Put the lit ones back.
	ld a, [wMapTileset]
	cp TILESET_WILDS
	ret nz
	farcall WildCheckIfDark
	ld d, FALSE
	jr nz, .got_time
	inc d
.got_time
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildLitTiles)
	ldh [rWBK], a
	ld a, d
	ld c, PAL_BG_TEXT
	call WildCopyLightPals
	pop af
	ldh [rWBK], a
	ret

WildCopyLightPals:
; Fill the palettes in wBGPals1 that the light uses, if they're below c. If a is FALSE, it's not night anymore, but
; the tiles still have them, so just copy the normal ones.
	ld b, a
	ld de, wWildLitPalettes
.loop
	ld a, [de]
	and a
	jr z, .next
	cp c
	jr nc, .next
	push de
	push bc
	push af
	ld a, e
	sub LOW(wWildLitPalettes)
	ld hl, wBGPals1
	dec b
	jr nz, .got_table
	cp PAL_BG_RED + 1
	assert PAL_BG_GRAY == 0 && PAL_BG_RED == 1
	jr nc, .usual_colors
	call .CheckVolcano
	jr nz, .volcano
	and a
	jr nz, .usual_colors
	ld hl, wWildVolcanoColors
	bit WILD_SWAMP_WATER_F, [hl]
	jr nz, .swamp
.usual_colors
	ld hl, wWildLightBrightness
	ld c, [hl]
	swap c
	srl c
	add c ; 8 palettes each
	ld hl, WildLightPalettes
.got_table
	call .GetPalette
.got_light
	ld d, h
	ld e, l
	pop af
	ld hl, wBGPals1
	call .GetPalette
	ld c, 1 palettes
.copy_loop
	ld a, [de]
	inc de
	ld [hli], a
	dec c
	jr nz, .copy_loop
	pop bc
	pop de
	call .FixFenceGround
.next
	inc e
	ld a, e
	cp LOW(wWildLitPalettes) + 8
	jr nz, .loop
	ret

.swamp
	ld a, [wWildLightBrightness]
	ld hl, WildSwampLightPalettes
	call .GetPalette
	jr .got_light

.volcano
	ld hl, wWildLightBrightness
	ld c, [hl]
	swap c ; 2 palettes each
	ld b, 0
	ld hl, WildVolcanoLightPalettes
	add hl, bc
	call .GetPalette
	jr .got_light

.FixFenceGround:
; If entry de in wWildLitPalettes is PAL_BG_RED, give it the ground behind the fences, as
; WildLoadVolcanoColors does. b is FALSE for the normal colors, which have it already. Preserves bc and de.
	ld a, b
	and a
	ret z
	ld a, e
	cp LOW(wWildLitPalettes) + PAL_BG_RED
	ret nz
	ld a, [wWildVolcanoColors]
	bit WILD_VOLCANO_LAVA_F, a
	ret nz
	and WILD_FENCE_GROUND_MASK
	ret z
	push bc
	push de
	push af
	ld a, [de]
	ld hl, wBGPals1
	call .GetPalette
	ld d, h
	ld e, l
	ld a, [wWildLightBrightness]
	swap a
	add a
	add a ; 8 palettes each
	ld c, a
	ld b, 0
	ld hl, WildLightPalettes
	add hl, bc
	pop af
	call WildGetFenceGroundColor
	pop de
	pop bc
	ret

.CheckVolcano:
; Return nz if palette a has the colors of a volcano. Clobbers only hl.
	ld hl, wWildVolcanoColors
	assert WILD_VOLCANO_LAVA_F == 0 && WILD_VOLCANO_GROUND_F == 1
	and a
	jr z, .gray
	bit WILD_VOLCANO_LAVA_F, [hl]
	ret
.gray
	bit WILD_VOLCANO_GROUND_F, [hl]
	ret

.GetPalette:
; Point hl to palette a from there.
	add a
	add a
	add a
	assert 1 palettes == 8
	ld c, a
	ld b, 0
	add hl, bc
	ret

WildLightPalettes:
; the day and night colors mixed, with a warm tint; three times, from dim to bright
	table_width 8 palettes
INCLUDE "gfx/tilesets/wilds_light.pal"
	assert_table_length NUM_WILD_LIGHT_LEVELS

WildSwampLightPalettes:
; likewise, for the water of swamps
	table_width 1 palettes
	RGB 22,15,07, 15,11,12, 12,09,11, 05,03,02
	RGB 24,16,06, 17,12,12, 14,10,11, 06,03,02
	RGB 26,17,06, 18,13,12, 15,11,11, 06,04,02
	assert_table_length NUM_WILD_LIGHT_LEVELS

WildVolcanoLightPalettes:
; likewise, for the rock and lava of volcanoes
	table_width 2 palettes
	RGB 08,06,08, 13,09,10, 05,03,06, 01,00,02
	RGB 08,06,08, 31,21,06, 26,08,03, 06,01,03
	RGB 11,08,08, 18,11,10, 07,04,05, 02,01,02
	RGB 11,08,08, 31,22,07, 27,08,03, 07,02,02
	RGB 16,11,09, 25,16,11, 11,06,05, 03,02,02
	RGB 16,11,09, 31,25,08, 29,10,03, 09,02,02
	assert_table_length NUM_WILD_LIGHT_LEVELS
