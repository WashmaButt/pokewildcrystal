; What the legendary Pokemon do before they're battled in their lairs, and when a beast shows up.
;
; Nothing else moves during a scene. It redraws the sprites by itself every other frame, and then
; adds its particles to them. The colors of the map fade halfway to the ones of the scene, or
; further for a flash.

DEF WILD_SCENE_TILE_1 EQU WILD_WEATHER_TILE + 0 ; there's no weather during a scene
DEF WILD_SCENE_TILE_2 EQU WILD_WEATHER_TILE + 1

; in updates of two frames
DEF WILD_SCENE_CLIMAX       EQU 44
DEF WILD_SCENE_LENGTH       EQU 66
DEF WILD_BEAST_SCENE_LENGTH EQU 30
DEF WILD_BEAST_SCENE_CRY    EQU 8
DEF WILD_BEAST_SCENE_MARGIN EQU 8 ; pixels from the borders of the screen
DEF WILD_BOLT_LENGTH        EQU 7
DEF WILD_STRIKE_LENGTH      EQU 11

DEF WILD_SCENE_FADE  EQU 1 ; for WildSetSceneColors
DEF WILD_SCENE_FLASH EQU 2

WildLegendScene::
; Before the battle starts
	farcall WildIsLegendBattle ; LEGEND_* in c
	ret nc
	ld a, c
	cp NUM_WILD_LAIRS
	jr c, .lair
	ld a, [wTempWildMonSpecies]
	cp MEW
	jr nz, .cry
	farcall WildMewAppears
	ld a, MEW
.cry
; A beast already had its scene.
	call PlayMonCry
	ld c, 10
	jp DelayFrames

.lair
	ld a, [wWildMonSlot]
	ld b, a
	call WildPlayScene
	ld c, 10
	jp DelayFrames

WildCheckBeast::
; Start a scene and return carry if a beast that just appeared is on the screen.
	ld a, [wWildNewBeast] ; its slot plus one
	and a
	ret z
	dec a
	ld c, a
	ld b, 0
	ld hl, wWildMonSpecies
	add hl, bc
	ld a, [hl]
	sub RAIKOU
	cp SUICUNE - RAIKOU + 1
	jr nc, .gone
	ld a, c
	call WildGetSceneStruct
	jr nc, .gone
	ld hl, OBJECT_SPRITE_X
	add hl, bc
	ld a, [hl]
	sub WILD_BEAST_SCENE_MARGIN
	cp SCREEN_WIDTH_PX - 2 * TILE_WIDTH - 2 * WILD_BEAST_SCENE_MARGIN + 1
	jr nc, .not_yet
	ld hl, OBJECT_SPRITE_Y
	add hl, bc
	ld a, [hl]
	sub WILD_BEAST_SCENE_MARGIN
	cp SCREEN_HEIGHT_PX - 2 * TILE_WIDTH - 2 * WILD_BEAST_SCENE_MARGIN + 1
	jr nc, .not_yet
	ld a, BANK(.Script)
	ld hl, .Script
	call CallScript
	scf
	ret

.gone
	xor a
	ld [wWildNewBeast], a
	ret

.not_yet
	and a
	ret

.Script:
	callasm .Play
	end

.Play:
	ld hl, wWildNewBeast
	ld a, [hl]
	ld [hl], 0
	dec a
	ld b, a
	ld e, a
	ld d, 0
	ld hl, wWildMonSpecies
	add hl, de
	ld a, [hl]
	sub RAIKOU - LEGEND_RAIKOU
	ld c, a
	; fallthrough

WildPlayScene:
; Play the scene of LEGEND_* c, the visible Pokemon in slot b.
	ld a, c
	ld [wWildSceneLegend], a
	ld a, b
	push bc
	call WildGetSceneStruct
	ld a, c
	ld [wWildSceneStruct], a
	ld a, b
	ld [wWildSceneStruct + 1], a
	pop de
	ret nc

; find its center, in OAM coordinates of an 8x8 sprite there
	ld hl, OBJECT_SPRITE_X
	add hl, bc
	ld a, [wPlayerBGMapOffsetX]
	add [hl]
	ld hl, OBJECT_SPRITE_X_OFFSET
	add hl, bc
	add [hl]
	add OAM_X_OFS + 4
	ld [wWildSceneX], a
	ld hl, OBJECT_SPRITE_Y
	add hl, bc
	ld a, [wPlayerBGMapOffsetY]
	add [hl]
	add OAM_Y_OFS
	ld [wWildSceneY], a

	call WildStartScene
	xor a
.loop
	ld [wWildSceneTimer], a
	ldh a, [hOAMUpdate]
	push af
	ld a, TRUE ; don't show the sprites until the particles are there too
	ldh [hOAMUpdate], a
	farcall _UpdateSprites
	call .Flap
	call WildGetScene
	ld de, 2 + 3 * COLOR_SIZE
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wWildSceneTimer]
	call _hl_
	pop af
	ldh [hOAMUpdate], a
	ld c, 2
	call DelayFrames
	ld a, [wWildSceneLegend]
	cp NUM_WILD_LAIRS
	ld b, WILD_SCENE_LENGTH
	jr c, .got_length
	ld b, WILD_BEAST_SCENE_LENGTH
.got_length
	ld a, [wWildSceneTimer]
	inc a
	cp b
	jr c, .loop

; back to normal
	ld a, [wWildSceneScroll]
	ldh [hSCY], a
	xor a
	call WildSetSceneHeight
	call WildEndScene
	jp WaitSFX

.Flap:
; Switch between its standing and walking frames.
	ld a, [wWildSceneTimer]
	and %11
	ret nz
	call WildGetSceneObject
	ld hl, OBJECT_FACING
	add hl, bc
	ld a, [hl]
	cp FACING_STEP_RIGHT_3 + 1
	ret nc
	xor 1
	ld [hl], a
	ret

WildStartScene:
; Load the tiles and colors of scene [wWildSceneLegend].
; Remove the weather before its tiles change.
	farcall _UpdateSprites
	call DelayFrame
	call WildGetScene
	push hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld d, h
	ld e, l
	ld hl, vTiles0 tile WILD_SCENE_TILE_1
	lb bc, BANK(WildSceneGFX), 2
	call Get2bpp
	pop hl
	inc hl
	inc hl
	ld de, wOBPals2 palette PAL_OW_EMOTE color 1
	ld bc, 3 * COLOR_SIZE
	ld a, BANK(wOBPals2)
	call FarCopyWRAM
	ld a, TRUE
	ldh [hCGBPalUpdate], a

	ldh a, [hSCY]
	ld [wWildSceneScroll], a
	ret

WildEndScene:
	farcall _UpdateSprites
	ld hl, wBGPals1
	ld de, wBGPals2
	ld bc, 8 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	farcall ApplyWildMonPals
	call DelayFrame
	farcall WildLoadWeatherGFX
	ret

WildPlayStrike::
; Lightning strikes at wWildSceneX, wWildSceneY (see engine/overworld/wildstorm.asm).
	ld a, LEGEND_RAIKOU ; it has the same tiles and colors
	ld [wWildSceneLegend], a
	call WildStartScene
	xor a
.loop
	ld [wWildSceneTimer], a
	ldh a, [hOAMUpdate]
	push af
	ld a, TRUE
	ldh [hOAMUpdate], a
	farcall _UpdateSprites
	ld hl, .Bolts
	call WildDrawBolts
	pop af
	ldh [hOAMUpdate], a
	ld c, 2
	call DelayFrames
	ld a, [wWildSceneTimer]
	and a
	jr nz, .no_hit
	farcall WildStormHitBlock
.no_hit
	ld a, [wWildSceneTimer]
	inc a
	cp WILD_STRIKE_LENGTH
	jr c, .loop
	jp WildEndScene

.Bolts:
	db 0, 0, 0
	db -1

WildGetSceneStruct:
; Point bc to the object struct of the visible Pokemon in slot a. Return carry if it has one.
	add FIRST_WILD_MON_OBJECT
	call GetMapObject
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	ret z
	call GetObjectStruct
	scf
	ret

WildGetSceneObject:
	ld hl, wWildSceneStruct
	ld a, [hli]
	ld b, [hl]
	ld c, a
	ret

WildSetSceneHeight:
; Make it hover a pixels above the ground.
	cpl
	inc a
	ld e, a
	call WildGetSceneObject
	ld hl, OBJECT_SPRITE_Y_OFFSET
	add hl, bc
	ld [hl], e
	ret

WildSceneHover:
; Rise slowly to 6 pixels, and stay about there.
	ld a, [wWildSceneTimer]
	ld b, a
	rrca
	rrca
	and %111111
	cp 6
	jr c, WildSetSceneHeight
	ld a, b
	rrca
	rrca
	rrca
	and 1
	add 5
	jr WildSetSceneHeight

WildSceneCry:
	call WildGetSceneSpecies
	jp PlayMonCry2

WildGetSceneSpecies:
	ld a, [wWildSceneLegend]
	ld c, a
	ld b, 0
	ld hl, .Species
	add hl, bc
	ld a, [hl]
	ret

.Species:
	table_width 1
	db ARTICUNO
	db ZAPDOS
	db MOLTRES
	db MEWTWO
	db LUGIA
	db RAIKOU
	db ENTEI
	db SUICUNE
	assert_table_length LEGEND_MEW ; it has its own scene

WildShakeScene:
; Shake the ground by a pixels.
	ld b, a
	ld a, [wWildSceneTimer]
	rrca
	ld a, b
	jr c, .down
	cpl
	inc a
.down
	ld hl, hSCY
	ld b, a
	ld a, [wWildSceneScroll]
	add b
	ld [hl], a
	ret

WildGetScene:
	ld a, [wWildSceneLegend]
	ld hl, WildScenes
	ld bc, WILD_SCENE_DATA_LENGTH
	jp AddNTimes

MACRO wild_scene
; first tile, function, and the light, normal and dark color of the particles
	dw WildSceneGFX tile (\1)
	RGB \3, \4, \5
	RGB \6, \7, \8
	RGB \9, \<10>, \<11>
	dw \2
ENDM

DEF WILD_SCENE_DATA_LENGTH EQU 2 + 3 * COLOR_SIZE + 2

WildScenes:
	table_width WILD_SCENE_DATA_LENGTH
	wild_scene 0, WildSceneArticuno, 31, 31, 31, 20, 27, 31, 08, 14, 28
	wild_scene 2, WildSceneZapdos,   31, 31, 28, 31, 27, 04, 24, 16, 00
	wild_scene 4, WildSceneMoltres,  31, 30, 10, 31, 17, 02, 26, 04, 00
	wild_scene 6, WildSceneMewtwo,   31, 26, 31, 24, 09, 29, 12, 02, 18
	wild_scene 8, WildSceneLugia,    30, 31, 31, 12, 20, 31, 04, 08, 26
	wild_scene 2, WildSceneRaikou,   31, 31, 28, 31, 27, 04, 24, 16, 00
	wild_scene 4, WildSceneEntei,    31, 30, 10, 31, 17, 02, 26, 04, 00
	wild_scene 8, WildSceneSuicune,  30, 31, 31, 10, 23, 31, 02, 12, 26
	assert_table_length LEGEND_MEW ; it has its own scene

WildSceneGFX:
INCBIN "gfx/overworld/wild_legend_scenes.2bpp"

DEF WILD_COLOR_WHITE  EQU 31 + 31 << 5 + 31 << 10
DEF WILD_COLOR_ICE    EQU 07 + 14 << 5 + 27 << 10
DEF WILD_COLOR_DARK   EQU 02 + 02 << 5 + 07 << 10
DEF WILD_COLOR_FIRE   EQU 31 + 10 << 5 + 02 << 10
DEF WILD_COLOR_EMBER  EQU 24 + 03 << 5 + 00 << 10
DEF WILD_COLOR_MIND   EQU 09 + 00 << 5 + 16 << 10
DEF WILD_COLOR_PINK   EQU 31 + 18 << 5 + 31 << 10
DEF WILD_COLOR_WATER  EQU 03 + 10 << 5 + 26 << 10
DEF WILD_COLOR_YELLOW EQU 31 + 31 << 5 + 16 << 10

WildSceneArticuno:
; A blizzard whirls around it.
	and a
	jr z, .shine
	cp 15
	jr z, .shine
	cp 30
	jr z, .shine
	cp WILD_SCENE_CLIMAX
	jr nz, .no_sfx
	call WildSceneCry
	jr .no_sfx
.shine
	ld de, SFX_SHINE
	call PlaySFX
.no_sfx
	call WildSceneHover
	ld de, WILD_COLOR_ICE
	call WildSceneFadeAndFlash
	ld c, 18
.loop
	push bc
	ld a, c
	add a
	add a
	add a
	sub c ; 7 apart
	ld b, a
	ld a, [wWildSceneTimer]
	ld e, a
	cp WILD_SCENE_CLIMAX
	jr c, .got_speed
	add a
	sub WILD_SCENE_CLIMAX ; faster
.got_speed
	add b
	and 64 - 1
	add 10
	ld d, a ; distance
	rrca
	and %1111111
	add e
	add b
	add b
	add b
	ld e, a ; angle
	ld a, c
	and 1
	add WILD_SCENE_TILE_1
	ld b, a
	call WildDrawAround
	pop bc
	dec c
	jr nz, .loop
	ret

WildSceneZapdos:
; Three bolts strike around it, and then one strikes it.
	cp WILD_SCENE_CLIMAX
	call z, WildSceneCry
	call WildSceneHover
	ld hl, .Bolts
	call WildDrawBolts
	ld a, [wWildSceneTimer]
	cp WILD_SCENE_CLIMAX + 4
	ret c
; sparks
	ld b, a
	ld c, 6
.loop
	push bc
	bit 0, b
	jr z, .next
	ld a, c
	add a
	add b
	ld l, a
	ld h, HIGH(WildPermutation)
	ld a, BANK(WildPermutation)
	call GetFarByte
	ld e, a
	swap a
	and %1111
	add 10
	ld d, a
	ld b, WILD_SCENE_TILE_2
	call WildDrawAround
.next
	pop bc
	dec c
	jr nz, .loop
	ret

.Bolts:
; time, and distance from its center
	db 6, -36, 12
	db 18, 40, -4
	db 30, -20, -14
	db WILD_SCENE_CLIMAX, 0, 4
	db WILD_SCENE_CLIMAX + 9, 28, 14
	db -1

WildSceneMoltres:
; Flames light up around it one by one, and then they spread.
	cp WILD_SCENE_CLIMAX
	jr z, .cry
	jr nc, .no_sfx
	and %111
	jr nz, .no_sfx
	ld de, SFX_EMBER
	call PlaySFX
	jr .no_sfx
.cry
	call WildSceneCry
.no_sfx
	call WildSceneHover
	ld a, [wWildSceneTimer]
	ld de, WILD_COLOR_FIRE
	bit 2, a
	jr z, .got_color
	ld de, WILD_COLOR_EMBER
.got_color
	call WildSceneFadeAndFlash
	ld a, [wWildSceneTimer]
	ld e, a
	rrca
	rrca
	and %111111
	inc a
	cp 8 + 1
	jr c, .got_number
	ld a, 8
.got_number
	ld c, a
	ld d, 26
	ld a, e
	sub WILD_SCENE_CLIMAX
	jr c, .got_distance
	add a
	add a
	add d
	ld d, a
.got_distance
	call WildDrawRing
; embers
	ld c, 8
.loop
	push bc
	ld l, c
	ld h, HIGH(WildPermutation)
	ld a, BANK(WildPermutation)
	call GetFarByte
	and 64 - 1
	ld d, a
	ld a, [wWildSceneX]
	sub 32
	add d
	ld d, a
	ld a, c
	add a
	add a
	add a
	add c
	ld b, a
	ld a, [wWildSceneTimer]
	add a
	add b
	and 64 - 1
	ld b, a
	ld a, [wWildSceneY]
	add 24
	sub b
	ld e, a
	ld a, c
	and 1
	add WILD_SCENE_TILE_1
	ld b, a
	call WildAddSceneSprite
	pop bc
	dec c
	jr nz, .loop
	ret

WildSceneMewtwo:
; Everything goes dark as it gathers its power, and then lets it go.
	cp 2
	jr z, .psychic
	cp 24
	jr z, .psychic
	cp WILD_SCENE_CLIMAX
	jr nz, .no_sfx
	call WildSceneCry
	jr .no_sfx
.psychic
	ld de, SFX_PSYCHIC
	call PlaySFX
.no_sfx
	call WildSceneHover
	ld a, [wWildSceneTimer]
	ld b, 2
	sub WILD_SCENE_CLIMAX
	jr c, .gather
	cp 14
	jr c, .shake
	ld b, 0
.shake
	push af
	ld a, b
	call WildShakeScene
	pop af
	ld de, WILD_COLOR_PINK
	ld c, WILD_SCENE_FLASH
	cp 4
	jr c, .got_colors
	ld de, WILD_COLOR_MIND
	ld c, WILD_SCENE_FADE
.got_colors
	push af
	call WildSetSceneColors
	pop af
	ld b, a
	add a
	add a
	add b
	add 14
	jr .got_distance

.gather
	ld a, [wWildSceneTimer]
	cp 24
	ld c, WILD_SCENE_FADE
	jr c, .got_fade
	ld a, 1
	call WildShakeScene
	ld c, WILD_SCENE_FLASH
.got_fade
	ld de, WILD_COLOR_MIND
	call WildSetSceneColors
	ld a, [wWildSceneTimer]
	ld b, a
	rrca
	rrca
	and %111111
	add b
	cpl
	add 70 + 1
.got_distance
	cp 90
	ret nc
	ld d, a
	ld c, 8
	jp WildDrawRing

WildSceneLugia:
; The ground shakes, and a waterspout rises around it.
	and a
	jr z, .surf
	cp 22
	jr z, .aeroblast
	cp WILD_SCENE_CLIMAX
	jr nz, .no_sfx
	call WildSceneCry
	jr .no_sfx
.surf
	ld de, SFX_SURF
	jr .got_sfx
.aeroblast
	ld de, SFX_AEROBLAST
.got_sfx
	call PlaySFX
.no_sfx
	call WildSceneHover
	ld de, WILD_COLOR_WATER
	call WildSceneFadeAndFlash
	ld a, [wWildSceneTimer]
	cp 20
	jr c, .shake
	sub WILD_SCENE_CLIMAX
	cp 12
	ld a, 0
	jr nc, .got_shake
.shake
	ld a, 1
.got_shake
	call WildShakeScene
	ld c, 20
.loop
	push bc
	ld a, c
	add a
	add c ; 3 apart
	ld b, a
	ld a, [wWildSceneTimer]
	ld e, a
	add a
	add b
	and 64 - 1
	ld b, a ; height
; it isn't there from the beginning
	srl a
	cp e
	jr nc, .next
	ld a, b
	rrca
	rrca
	and %1111
	add 12
	ld d, a ; wider at the top
	ld a, e
	sub WILD_SCENE_CLIMAX
	jr c, .got_width
	add a
	add a
	add d
	ld d, a
.got_width
	ld a, e
	add a
	add e
	ld e, a
	ld a, c
	swap a
	and %11110000
	add c
	add e
	call WildSceneCosine
	ld hl, wWildSceneX
	add [hl]
	ld d, a
	ld a, [wWildSceneY]
	add 12
	sub b
	ld e, a
	ld a, c
	and 1
	add WILD_SCENE_TILE_1
	ld b, a
	call WildAddSceneSprite
.next
	pop bc
	dec c
	jr nz, .loop
	ret

WildSceneRaikou:
	call WildBeastSceneCry
	ld hl, .Bolts
	jp WildDrawBolts

.Bolts:
	db 2, 0, 4
	db 13, -24, 8
	db 18, 26, -2
	db -1

WildSceneEntei:
	call WildBeastSceneCry
	and a
	jr nz, .no_sfx
	ld de, SFX_BURN
	call PlaySFX
.no_sfx
	ld de, WILD_COLOR_FIRE
	jr WildBeastSceneRing

WildSceneSuicune:
	call WildBeastSceneCry
	and a
	jr nz, .no_sfx
	ld de, SFX_SURF
	call PlaySFX
.no_sfx
	ld de, WILD_COLOR_ICE
	; fallthrough

WildBeastSceneRing:
; Two rings spread from it.
	ld c, WILD_SCENE_FADE
	call WildSetSceneColors
	ld a, [wWildSceneTimer]
	push af
	call .Draw
	pop af
	sub 10
	ret c
.Draw:
	ld b, a
	add a
	add b
	add 6
	cp 80
	ret nc
	ld d, a
	ld c, 8
	jp WildDrawRing

WildBeastSceneCry:
; Preserves a.
	cp WILD_BEAST_SCENE_CRY
	ret nz
	push af
	call WildSceneCry
	pop af
	ret

WildSceneFadeAndFlash:
; Fade to color de, with a white flash when it cries.
	ld a, [wWildSceneTimer]
	ld c, WILD_SCENE_FADE
	sub WILD_SCENE_CLIMAX
	cp 4
	jr nc, WildSetSceneColors
	ld de, WILD_COLOR_WHITE
	ld c, WILD_SCENE_FLASH
	; fallthrough

WildSetSceneColors:
; Show the palettes of the map halfway to color de, or closer if c is WILD_SCENE_FLASH.
	srl d
	rr e
	ld a, d
	and HIGH(%0011110111101111)
	ld d, a
	ld a, e
	and LOW(%0011110111101111)
	ld e, a
	ldh a, [rWBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rWBK], a
	ld hl, wBGPals1
	push bc
	call .Mix
	pop bc
	dec c
	ld hl, wBGPals2
	call nz, .Mix
	pop af
	ldh [rWBK], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.Mix:
; wBGPals2 = hl / 2 + de
	ld bc, wBGPals2
.loop
	push bc
	ld a, [hli]
	ld c, a
	ld a, [hli]
	srl a
	rr c
	and HIGH(%0011110111101111)
	ld b, a
	ld a, c
	and LOW(%0011110111101111)
	add e
	ld c, a
	ld a, b
	adc d
	ld [wWildGenColumn], a
	ld a, c
	pop bc
	ld [bc], a
	inc bc
	ld a, [wWildGenColumn]
	ld [bc], a
	inc bc
	ld a, c
	cp LOW(wBGPals2 + 8 palettes)
	jr nz, .loop
	ret

WildDrawBolts:
; Draw the bolts at hl that strike now. It's dark between them.
.loop
	ld a, [hli]
	cp -1
	jr z, .dark
	ld b, a
	ld a, [wWildSceneTimer]
	sub b
	jr z, .strike
	cp WILD_BOLT_LENGTH
	jr c, .draw
	inc hl
	inc hl
	jr .loop

.dark
	ld de, WILD_COLOR_DARK
	ld c, WILD_SCENE_FADE
	jr WildSetSceneColors

.strike
	push hl
	push af
	ld a, [wWildSceneTimer]
	cp WILD_SCENE_CLIMAX
	jr z, .no_sfx ; it cries instead
	ld de, SFX_THUNDER
	call PlaySFX
.no_sfx
	pop af
	pop hl
.draw
	push hl
	cp 2
	ld de, WILD_COLOR_YELLOW
	ld c, WILD_SCENE_FLASH
	jr c, .got_colors
	ld de, WILD_COLOR_DARK
	ld c, WILD_SCENE_FADE
.got_colors
	push af
	call WildSetSceneColors
	pop af
	pop hl
	cp 3 ; it flickers
	ret z
	ld a, [wWildSceneX]
	add [hl]
	inc hl
	ld d, a
	ld a, [wWildSceneY]
	add [hl]
	ld e, a
	push de
	ld b, WILD_SCENE_TILE_2
	call WildAddSceneSprite
	pop de
	ld c, PAL_OW_EMOTE
.bolt
	ld a, e
	sub TILE_WIDTH
	ret c
	cp OAM_Y_OFS - TILE_WIDTH + 1
	ret c
	ld e, a
	ld a, c
	xor OAM_XFLIP
	ld c, a
	ld b, WILD_SCENE_TILE_1
	push bc
	push de
	call WildAddSceneSprite.got_attributes
	pop de
	pop bc
	jr .bolt

WildDrawRing:
; Draw c out of 8 particles at distance d around it.
.loop
	push bc
	push de
	ld a, [wWildSceneTimer]
	ld b, a
	ld a, c
	add a
	add a
	add a
	add b
	ld e, a
	ld a, b
	rrca
	add c
	and 1
	add WILD_SCENE_TILE_1
	ld b, a
	call WildDrawAround
	pop de
	pop bc
	dec c
	jr nz, .loop
	ret

WildDrawAround:
; Draw tile b at distance d and angle e (out of 64) from it.
	push bc
	push de
	ld a, e
	call WildSceneCosine
	ld hl, wWildSceneX
	add [hl]
	pop de
	ld b, a
	push bc
	ld a, e
	call WildSceneSine
	ld hl, wWildSceneY
	add [hl]
	ld e, a
	pop bc
	ld d, b
	pop bc
	; fallthrough

WildAddSceneSprite:
; Add tile b at OAM coordinates d, e.
	ld c, PAL_OW_EMOTE
.got_attributes
	farcall WildAddSprite
	ret

WildSceneCosine:
; a = d * cos(a * pi/32). Preserves bc.
	add %010000
	; fallthrough

WildSceneSine:
; a = d * sin(a * pi/32). Preserves bc.
	calc_sine_wave
