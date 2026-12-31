; Weather in the generated world.
;
; Bad weather covers regions of 4x4 areas. Now and then, one of them has it for 8 minutes of
; play time, and it's clear the rest of the time. Like the world, it only depends on the
; seed, the place and the time.
; What it looks like depends on the biome the player is in.
;
; The raindrops and so on aren't stored either: their places come from the timer.

WildSetWeatherFront::
; Set wWildWetWeather to a WILD_FRONT_* for the current area and time.
; The clock isn't used, because it stands still in some emulators.
	ld a, [wGameTimeMinutes]
	rrca
	rrca
	rrca
	and %111
	ld b, a
	ld a, [wGameTimeHours + 1]
	add a
	add a
	add a
	add b
	ld h, HIGH(WildPermutation)
	ld l, a
	ld a, [wWildSeed + 1]
	xor [hl]
	ld l, a
	ld a, [wWildOriginX]
	rlca
	rlca
	and %11
	ld b, a
	ld a, [wWildOriginY]
	rrca
	rrca
	rrca
	rrca
	and %1100
	or b
	ld b, a
	ld a, [wWildPage]
	swap a
	or b
	xor [hl]
	ld l, a
	ld a, [wWildSeed + 2]
	xor [hl]
	ld l, a
	ld a, [hl]
	cp WILD_WEATHER_CHANCE
	jr nc, .clear
	and 1
	inc a
	assert WILD_FRONT_STORM == 1 && WILD_FRONT_HEAT == 2
	jr .got_front
.clear
	xor a ; WILD_FRONT_NONE
.got_front
	ld [wWildWetWeather], a
	ret

WildUpdateWeather::
; Set wWildWeather for the place where the player is. Return nz if it changed.
	ld a, [wPlayerState]
	cp PLAYER_DIVE
	ld a, WILD_WEATHER_SEA
	jr z, .got_weather
	ld a, [wWildDungeonFloor]
	and a
	jr z, .outside
.clear
	ld hl, wWildWeather
	ld a, [hl]
	and a
	assert WILD_WEATHER_CLEAR == 0
	jp z, .no_change
	ld b, WILD_WEATHER_CLEAR
	jp .change

.outside
	call WildSetWeatherFront
	call WildUpdateBiome
; There's no bad weather above the clouds.
	ld a, [wWildSky]
	and a
	jr nz, .sky
; It always snows on the summits.
	ld a, [wWildBiome]
	cp BIOME_SNOWFIELD
	jr nz, .no_summit
	farcall WildGetAltitude
	ld a, c
	cp WILDS_SUMMIT_ALTITUDE
	ld a, WILD_WEATHER_SNOW
	jp nc, .got_weather
.no_summit
	ld a, [wWildWetWeather]
	and a ; WILD_FRONT_NONE
	jr z, .got_weather
	ld b, a
	ld a, [wWildBiome]
	cp BIOME_DESERT
	jr nz, .not_heat
	ld a, b
	cp WILD_FRONT_HEAT
	jr nz, .not_heat
	ld a, [wTimeOfDay]
	cp DAY_F
	ld a, WILD_WEATHER_SUN
	jr z, .got_weather
	xor a ; WILD_WEATHER_CLEAR
	jr .got_weather

.sky
; But for some snow on the ice islands, and the storm around those with burnt trees.
	farcall WildGetSkyKind
	ld a, c
	cp SKY_KIND_STORM
	ld a, WILD_WEATHER_RAIN
	jr z, .got_weather
	ld a, c
	cp SKY_KIND_ICE
	jr nz, .clear
	ld a, [wWildWetWeather]
	and a
	jr z, .got_weather
	ld a, WILD_WEATHER_SNOW
	jr .got_weather

.not_heat
	ld a, [wWildBiome]
	ld c, a
	ld b, 0
	ld hl, .Weathers
	add hl, bc
	ld a, [hl]

.got_weather
	ld b, a
	ld hl, wWildWeather
	ld a, [hl]
	cp b
	jr z, .no_change
; Diving and surfacing change it at once. Otherwise, wait a bit, as biomes have ragged
; borders and it would keep going back and forth there.
	cp WILD_WEATHER_SEA
	jr z, .change
	ld a, b
	cp WILD_WEATHER_SEA
	jr z, .change
	ld a, [wWildWeatherDelay]
	inc a
	ld [wWildWeatherDelay], a
	cp WILD_WEATHER_DELAY
	jr nc, .change
	xor a
	ret

.change
	ld [hl], b
	xor a
	ld [wWildWeatherDelay], a
	inc a
	ret

.no_change
	xor a
	ld [wWildWeatherDelay], a
	ret

.Weathers:
	table_width 1
	db WILD_WEATHER_RAIN      ; BIOME_GRASSLAND
	db WILD_WEATHER_RAIN      ; BIOME_FOREST
	db WILD_WEATHER_SANDSTORM ; BIOME_DESERT
	db WILD_WEATHER_SNOW      ; BIOME_SNOWFIELD
	db WILD_WEATHER_RAIN      ; BIOME_HIGHLANDS
	db WILD_WEATHER_RAIN      ; BIOME_SAVANNA
	db WILD_WEATHER_RAIN      ; BIOME_DEEP_FOREST
	db WILD_WEATHER_RAIN      ; BIOME_SWAMP
	db WILD_WEATHER_RAIN      ; BIOME_GRAVEYARD
	db WILD_WEATHER_SANDSTORM ; BIOME_VOLCANO (ashes)
	db WILD_WEATHER_RAIN      ; BIOME_BEACH
	assert_table_length NUM_BIOMES

WildGetWeatherColor::
; Return the address of the color of raindrops and so on in hl.
	ld a, [wWildWeather]
	add a
	add LOW(.Colors)
	ld l, a
	adc HIGH(.Colors)
	sub l
	ld h, a
	ret

.Colors:
	table_width COLOR_SIZE
	RGB 14, 20, 31 ; WILD_WEATHER_CLEAR (for splashes)
	RGB 14, 20, 31 ; WILD_WEATHER_RAIN
	RGB 20, 24, 31 ; WILD_WEATHER_SNOW
	RGB 22, 15, 05 ; WILD_WEATHER_SANDSTORM
	RGB 14, 20, 31 ; WILD_WEATHER_SUN
	RGB 24, 30, 31 ; WILD_WEATHER_SEA
	assert_table_length NUM_WILD_WEATHERS

WildLoadWeatherGFX::
	ld de, WildWeatherGFX
	ld hl, vTiles0 tile WILD_WEATHER_TILE
	lb bc, BANK(WildWeatherGFX), (WildWeatherGFX.End - WildWeatherGFX) / TILE_SIZE
	call Get2bpp
	farcall WildLoadRipeBerryGFX
	farcall WildLoadStormGFX
	farcall WildLoadTrapGFX
	ret

WildWeatherGFX:
INCBIN "gfx/overworld/wild_weather.2bpp"
.End

DEF WILD_RAINDROP_TILE EQU WILD_WEATHER_TILE + 0
DEF WILD_RIPPLE_TILE   EQU WILD_WEATHER_TILE + 1
DEF WILD_SNOW_TILE     EQU WILD_WEATHER_TILE + 2
DEF WILD_SAND_TILE     EQU WILD_WEATHER_TILE + 3 ; and the next one
DEF WILD_SPLASH_TILE   EQU WILD_WEATHER_TILE + 5

; the splashes to both sides of the player, who is always at the same place on the screen
DEF WILD_SPLASH_X     EQU 58 + OAM_X_OFS
DEF WILD_SPLASH_Y     EQU 67 + OAM_Y_OFS
DEF WILD_SPLASH_WIDTH EQU 20

WildDrawWeather::
; Add the weather to the sprites. Called on every overworld update.
	call CheckWilds
	ret nc
; A flying player is above the treetops and roofs that cover everyone else.
; Without this bit of rLCDC, all sprites are above all tiles.
	ld hl, rLCDC
	set B_LCDC_PRIO, [hl]
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr nz, .got_priority
	res B_LCDC_PRIO, [hl]
.got_priority
	ld a, [wStateFlags]
	bit SPRITE_UPDATES_DISABLED_F, a
	ret z
	ld hl, wWildWeatherTimer
	inc [hl]
	ld a, [hl]
	and 16 - 1
	jr nz, .check_berry
	farcall WildUpdateMusic
	call WildUpdateWeather
	jr nz, .load_colors
.check_berry
	ld a, [wWildTreeBerryChanged]
	and a
	jr z, .no_update
.load_colors
	xor a
	ld [wWildTreeBerryChanged], a
	call WildLoadMonPals
	farcall ApplyWildMonPals
.no_update
	call WildUpdateLight
	call WildDrawSplash
	farcall WildDrawStorm
	farcall WildDrawTraps
	farcall WildUpdateFlood
	ld c, WILD_BUBBLES
	ld a, [wWildWeather]
	ld hl, WildDrawBubble
	cp WILD_WEATHER_SEA
	jr z, .got_function
	ld c, WILD_WEATHER_PARTICLES
	ld hl, WildDrawSnowflake
	cp WILD_WEATHER_SNOW
	jr z, .got_function
	ld hl, WildDrawSand
	cp WILD_WEATHER_SANDSTORM
	jr z, .got_function
	ld hl, WildDrawRaindrop
	cp WILD_WEATHER_RAIN
	ret nz
.got_function
	ld a, l
	ld [wWildGenColumn], a
	ld a, h
	ld [wWildGenFractionX], a
.loop
	push bc
	ld hl, wWildGenColumn
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call _hl_
	pop bc
	ldh a, [hUsedSpriteIndex]
	cp OAM_SIZE
	ret nc
	dec c
	jr nz, .loop
	ret

WildDrawRaindrop:
; Each drop falls for 11 updates on a tile and leaves a ripple there.
	ld a, c
	add a
	add a
	add c
	ld hl, wWildWeatherTimer
	add [hl]
	ld b, a ; timer of this drop
	and $f0
	ld e, a
	ld a, c
	swap a
	xor c
	add e
	ld h, HIGH(WildPermutation)
	ld l, a
	ld d, [hl]
	xor $5b
	ld l, a
	ld e, [hl]
	ld a, b
	and $f
	cp 14
	ret nc
	sub 11
	jr nc, .ripple
	cpl
	inc a ; updates before it lands
	ld b, a
	add b
	add b
	add d
	ld d, a ; 3 pixels to the left per update
	ld a, b
	add a
	add b
	add a
	add a
	cpl
	inc a
	add e
	ld e, a ; and 12 pixels down
	ld a, WILD_RAINDROP_TILE
	jr WildDrawParticle

.ripple
	ld a, WILD_RIPPLE_TILE
	jr WildDrawParticle

WildDrawSnowflake:
	call WildGetParticle
	ld b, a ; timer
	bit 0, c
	jr z, .slow
	add e
	ld e, a
	ld a, b
.slow
	add e
	ld e, a
	ld a, b
	rrca
	rrca
	rrca
	add c
	and %11
	cp %11
	jr nz, .got_sway
	ld a, 1
.got_sway
	add d
	ld d, a
	bit 1, c
	jr z, .no_wind
	sub b
	ld d, a
.no_wind
	ld a, WILD_SNOW_TILE
	jr WildDrawParticle

WildDrawBubble:
; Bubbles rise from the sea floor, and sway a little.
	call WildGetParticle
	ld b, a ; timer
	cpl
	inc a
	bit 0, c
	jr z, .slow
	add a
.slow
	add e
	ld e, a
	ld a, b
	rrca
	rrca
	add c
	and %11
	cp %11
	jr nz, .got_sway
	ld a, 1
.got_sway
	add d
	ld d, a
	ld a, WILD_SNOW_TILE
	jr WildDrawParticle

WildDrawSand:
	call WildGetParticle
	ld b, a
	add a
	add b
	add a
	bit 1, c
	jr z, .slow
	add b
	add b
.slow
	cpl
	inc a
	add d
	ld d, a
	ld a, b
	add e
	ld e, a
	ld a, c
	and 1
	add WILD_SAND_TILE
	; fallthrough

WildDrawParticle:
; Draw tile a at pixel d, e of the map (modulo 256), if it's on the screen.
	ld b, a
	ldh a, [hSCY]
	cpl
	inc a
	add e
	cp SCREEN_HEIGHT_PX
	ret nc
	add OAM_Y_OFS
	ld e, a
	ldh a, [hSCX]
	cpl
	inc a
	add d
	cp SCREEN_WIDTH_PX
	ret nc
	add OAM_X_OFS
	ld d, a
	ld c, PAL_OW_EMOTE
	; fallthrough

WildAddSprite:
; Add tile b with attributes c at OAM coordinates d, e.
	ldh a, [hUsedSpriteIndex]
	cp OAM_SIZE
	ret nc
	ld l, a
	ld h, HIGH(wShadowOAM)
	ld a, e
	ld [hli], a
	ld a, d
	ld [hli], a
	ld a, b
	ld [hli], a
	ld a, c
	ld [hli], a
	ld a, l
	ldh [hUsedSpriteIndex], a
	ret

WildGetParticle:
; Return the coordinates of particle c at timer 0 in d, e, and the timer in a.
	ld a, c
	add a
	add a
	add c
	ld h, HIGH(WildPermutation)
	ld l, a
	ld d, [hl]
	xor $5b
	ld l, a
	ld e, [hl]
	ld a, [wWildWeatherTimer]
	ret

WildDrawSplash:
; Water splashes to both sides when the player walks through shallow water.
	ld a, [wPlayerState]
	cp PLAYER_FLY
	ret z
	ld a, [wPlayerStepDirection]
	cp STANDING
	ret z
; The feet are in the tile the player walks to during the second half of a step.
	ld hl, wPlayerStruct + OBJECT_STEP_DURATION
	ld c, [hl]
	ld a, c
	cp 4
	ld a, [wPlayerStruct + OBJECT_TILE_COLLISION]
	jr c, .got_tile
	ld a, [wPlayerStruct + OBJECT_LAST_TILE]
.got_tile
	cp COLL_SHALLOW_WATER
	ret nz
	ld a, c
	cp 3
	jr nz, .no_sfx
	call CheckSFX
	jr c, .no_sfx
	ld de, SFX_PUDDLE
	call PlaySFX
.no_sfx
	lb de, WILD_SPLASH_X, WILD_SPLASH_Y
	ld b, 0
	ld a, [wWildWeatherTimer]
	and 2
	jr z, .got_frame
	inc b
	inc e
.got_frame
	push de
	ld a, d
	sub b
	ld d, a
	ld a, b
	ld bc, WILD_SPLASH_TILE << 8 | PAL_OW_EMOTE
	push af
	call WildAddSprite
	pop af
	pop de
	add WILD_SPLASH_WIDTH
	add d
	ld d, a
	ld c, PAL_OW_EMOTE | OAM_XFLIP
	jp WildAddSprite

WildStartBattleWeather::
; The weather goes on in battles with wild Pokemon.
	ld a, [wLinkMode]
	and a
	ret nz
	ld a, [wBattleMode]
	cp WILD_BATTLE
	ret nz
	call CheckWilds
	ret nc
	ld a, [wWildWeather]
	ld b, WEATHER_RAIN
	ld hl, BattleText_RainContinuesToFall
	cp WILD_WEATHER_RAIN
	jr z, .got_weather
	ld b, WEATHER_SUN
	ld hl, BattleText_TheSunlightIsStrong
	cp WILD_WEATHER_SUN
	jr z, .got_weather
	ld b, WEATHER_SANDSTORM
	ld hl, BattleText_TheSandstormRages
	cp WILD_WEATHER_SANDSTORM
	ret nz
.got_weather
	ld a, b
	ld [wBattleWeather], a
	ld a, 255 ; turns
	ld [wWeatherCount], a
	jp StdBattleTextbox
