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
	cp LOW(wWildLitPalettes) + PAL_BG_TEXT
	jr z, .fix_swamp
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

.fix_swamp
; Likewise, that one has the colors of swamps.
	ld a, [wWildVolcanoColors]
	bit WILD_SWAMP_PLANTS_F, a
	ret z
	push bc
	push de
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
	call WildGetSwampPalette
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

WildDarkenPalette:
; Darken colors 1 and 2 of the palette at wOBPals1 + c: halve their red and green, and some of the
; blue.
	push bc
	farcall WildCheckIfDark
	pop bc
	ld b, 0
	ld hl, wOBPals1 + COLOR_SIZE
	add hl, bc
	ld b, FALSE
	jr nz, .got_time
	inc b
.got_time
	ldh a, [rWBK]
	push af
	ld a, BANK(wOBPals1)
	ldh [rWBK], a
	dec b
	ld b, 2
	jr nz, .shade_loop
.color_loop
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ld a, d
	rrca
	rrca
	and %11111
	ld c, a ; blue
	srl d
	rr e
	ld a, d
	and %1
	ld d, a
	ld a, e
	and %11101111
	ld e, a
; blue * 5 / 8 + 4
	ld a, c
	srl a
	srl c
	srl c
	srl c
	add c
	add 4
	add a
	add a
	or d
	ld [hld], a
	ld a, e
	ld [hli], a
	inc hl
	dec b
	jr nz, .color_loop
	pop af
	ldh [rWBK], a
	ret

.shade_loop
; The shade during the day and in the underground isn't as dark: red and green * 5 / 8, blue * 3 / 4.
	ld a, [hli]
	ld e, a
	ld d, [hl]
	push bc
	ld a, d
	and %01111100
	ld c, a
	srl a
	srl c
	srl c
	add c
	and %01111100
	push af ; blue
	ld a, e
	and %00011111
	call .FiveEighths
	ld c, a ; red
	sla e
	rl d
	sla e
	rl d
	sla e
	rl d
	ld a, d
	and %00011111
	call .FiveEighths
	ld e, a ; green
	and %00000111
	swap a
	add a
	or c
	ld c, a
	ld a, e
	rrca
	rrca
	rrca
	and %00000011
	ld e, a
	pop af
	or e
	ld [hld], a
	ld a, c
	ld [hli], a
	inc hl
	pop bc
	dec b
	jr nz, .shade_loop
	pop af
	ldh [rWBK], a
	ret

.FiveEighths:
; Preserves everything but a.
	push bc
	srl a
	ld b, a
	srl b
	srl b
	add b
	pop bc
	ret
