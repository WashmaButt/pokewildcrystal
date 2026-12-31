LoadSpecialMapPalette:
	ld a, [wMapTileset]
	cp TILESET_POKECOM_CENTER
	jr z, .pokecom_2f
	cp TILESET_BATTLE_TOWER_INSIDE
	jr z, .battle_tower_inside
	cp TILESET_ICE_PATH
	jr z, .ice_path
	cp TILESET_HOUSE
	jr z, .house
	cp TILESET_PLAYERS_HOUSE
	jr z, .players_house
	cp TILESET_RADIO_TOWER
	jr z, .radio_tower
	cp TILESET_MANSION
	jr z, .mansion_mobile
	cp TILESET_NAVEL_ROCK
	jr z, .navel_rock
	cp TILESET_WILDS
	jr z, .wilds
	cp TILESET_WILDS_SEA
	jr z, .wilds_sea
	cp TILESET_WILDS_SKY
	jp z, .wilds_sky
	cp TILESET_WILDS_PAVILION
	jp z, .wilds_pavilion
	cp TILESET_WILDS_GROTTO
	jp z, .wilds_grotto
	cp TILESET_WILDS_SKY_FOG
	jp z, .wilds_sky
	cp TILESET_WILDS_SKY_JUNGLE
	jr z, .wilds_sky_jungle
	cp TILESET_WILDS_SKY_MAGNET
	jr z, .wilds_sky_magnet
	cp TILESET_WILDS_SKY_ICE
	jr z, .wilds_sky_ice
	cp TILESET_WILDS_SKY_STORM
	jp z, .wilds_sky_storm
	cp TILESET_WILDS_SKY_FIRE
	jp z, .wilds_sky_fire
	cp TILESET_WILDS_UG_ROCK
	jp nc, .wilds_underground
	cp TILESET_WILDS_SKY_SHRINE_ICE
	jp nc, .wilds_sky_shrine
	cp TILESET_WILDS_CAVE
	jp nc, .wilds_dungeon
	jp .do_nothing

.pokecom_2f
	call LoadPokeComPalette
	scf
	ret

.battle_tower_inside
	call LoadBattleTowerInsidePalette
	scf
	ret

.ice_path
	ld a, [wEnvironment]
	and $7
	cp INDOOR ; Hall of Fame
	jp z, .do_nothing
	call LoadIcePathPalette
	scf
	ret

.house
	call LoadHousePalette
	scf
	ret

.players_house
	ld hl, PlayersHousePalette
	call LoadHousePalette.got_palette
	scf
	ret

.radio_tower
	call LoadRadioTowerPalette
	scf
	ret

.mansion_mobile
	call LoadMansionPalette
	scf
	ret

.navel_rock
	ld hl, NavelRockPalette
	call LoadWildsPalette
	scf
	ret

.wilds
	ld hl, WildsPalette
	call LoadWildsPalette
	call WildLoadVolcanoColors
	scf
	ret

.wilds_sea
	ld hl, WildsSeaPalette
	call LoadWildsPalette
	scf
	ret

.wilds_sky
	ld hl, WildsSkyPalette
	call LoadWildsPalette
	scf
	ret

.wilds_sky_jungle
	ld hl, WildsSkyJunglePalette
	call LoadWildsPalette
	scf
	ret

.wilds_sky_magnet
	ld hl, WildsSkyMagnetPalette
	call LoadWildsPalette
	scf
	ret

.wilds_sky_ice
	ld hl, WildsSkyIcePalette
	call LoadWildsPalette
	scf
	ret

.wilds_sky_storm
	ld hl, WildsSkyStormPalette
	call LoadWildsPalette
	scf
	ret

.wilds_sky_shrine
	sub TILESET_WILDS_SKY_SHRINE_ICE
	ld hl, WildsSkyShrinePalettes
	ld bc, NUM_DAYTIMES * 8 palettes
	call AddNTimes
	jr .load_wilds_sky
.wilds_sky_fire
	ld hl, WildsSkyFirePalette
.load_wilds_sky
	call LoadWildsPalette
	scf
	ret

.wilds_pavilion
	ld hl, WildsPavilionPalette
	call LoadWildsPalette
	scf
	ret

.wilds_grotto
	ld hl, WildsGrottoPalette
	call LoadWildsPalette
	scf
	ret

.wilds_underground
; It's always the same down there.
	sub TILESET_WILDS_UG_ROCK
	ld hl, WildsUndergroundPalettes
	ld bc, 8 palettes
	call AddNTimes
	ld a, BANK(wBGPals1)
	ld de, wBGPals1
	ld bc, 8 palettes
	call FarCopyWRAM
	scf
	ret

.wilds_dungeon
	assert TILESET_WILDS_CAVE + NUM_DUNGEON_TYPES == TILESET_WILDS_SKY
	sub TILESET_WILDS_CAVE
	ld hl, WildsDungeonPalettes
	ld bc, NUM_DAYTIMES * 8 palettes
	call AddNTimes
	call LoadWildsPalette
	scf
	ret

.do_nothing
	and a
	ret

WildsUndergroundPalettes:
	table_width 8 palettes
INCLUDE "gfx/tilesets/wilds_ug_rock.pal"
INCLUDE "gfx/tilesets/wilds_ug_ice.pal"
INCLUDE "gfx/tilesets/wilds_ug_lava.pal"
INCLUDE "gfx/tilesets/wilds_ug_jungle.pal"
INCLUDE "gfx/tilesets/wilds_ug_spring.pal"
INCLUDE "gfx/tilesets/wilds_ug_desert.pal"
INCLUDE "gfx/tilesets/wilds_ug_crystal.pal"
INCLUDE "gfx/tilesets/wilds_ug_swamp.pal"
INCLUDE "gfx/tilesets/wilds_ug_primal.pal"
INCLUDE "gfx/tilesets/wilds_ug_acid.pal"
	assert_table_length NUM_UNDERGROUND_BIOMES

LoadPokeComPalette:
	ld a, BANK(wBGPals1)
	ld de, wBGPals1
	ld hl, PokeComPalette
	ld bc, 8 palettes
	call FarCopyWRAM
	ret

PokeComPalette:
INCLUDE "gfx/tilesets/pokecom_center.pal"

LoadBattleTowerInsidePalette:
	ld a, BANK(wBGPals1)
	ld de, wBGPals1
	ld hl, BattleTowerInsidePalette
	ld bc, 8 palettes
	call FarCopyWRAM
	ret

BattleTowerInsidePalette:
INCLUDE "gfx/tilesets/battle_tower_inside.pal"

LoadIcePathPalette:
	ld a, BANK(wBGPals1)
	ld de, wBGPals1
	ld hl, IcePathPalette
	ld bc, 8 palettes
	call FarCopyWRAM
	ret

IcePathPalette:
INCLUDE "gfx/tilesets/ice_path.pal"

LoadHousePalette:
	ld hl, HousePalette
.got_palette
	ld a, BANK(wBGPals1)
	ld de, wBGPals1
	ld bc, 8 palettes
	call FarCopyWRAM
	ret

HousePalette:
INCLUDE "gfx/tilesets/house.pal"

PlayersHousePalette:
INCLUDE "gfx/tilesets/players_house.pal"

LoadRadioTowerPalette:
	ld a, BANK(wBGPals1)
	ld de, wBGPals1
	ld hl, RadioTowerPalette
	ld bc, 8 palettes
	call FarCopyWRAM
	ret

RadioTowerPalette:
INCLUDE "gfx/tilesets/radio_tower.pal"

MansionPalette1:
INCLUDE "gfx/tilesets/mansion_1.pal"

LoadMansionPalette:
	ld a, BANK(wBGPals1)
	ld de, wBGPals1
	ld hl, MansionPalette1
	ld bc, 8 palettes
	call FarCopyWRAM
	ld a, BANK(wBGPals1)
	ld de, wBGPals1 palette PAL_BG_YELLOW
	ld hl, MansionPalette2
	ld bc, 1 palettes
	call FarCopyWRAM
	ld a, BANK(wBGPals1)
	ld de, wBGPals1 palette PAL_BG_WATER
	ld hl, MansionPalette1 palette 6
	ld bc, 1 palettes
	call FarCopyWRAM
	ld a, BANK(wBGPals1)
	ld de, wBGPals1 palette PAL_BG_ROOF
	ld hl, MansionPalette1 palette 8
	ld bc, 1 palettes
	call FarCopyWRAM
	ret

MansionPalette2:
INCLUDE "gfx/tilesets/mansion_2.pal"

LoadWildsPalette:
; Load the palettes for the time of day from the table at hl.
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	ld bc, 8 palettes
	call AddNTimes
	ld a, BANK(wBGPals1)
	ld de, wBGPals1
	ld bc, 8 palettes
	call FarCopyWRAM
	ret

NavelRockPalette:
; from Polished Crystal, like its tiles and blocks
	table_width 8 palettes
INCLUDE "gfx/tilesets/navel_rock.pal"
	assert_table_length NUM_DAYTIMES

WildLoadVolcanoColors::
; Replace the palettes in wBGPals1 that volcanoes use.
	ldh a, [rWBK]
	push af
	ld a, BANK(wTimeOfDayPal)
	ldh [rWBK], a
	ld a, [wWildVolcanoColors]
	ld b, a
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	ld c, a
	ld a, BANK(wBGPals1)
	ldh [rWBK], a
	bit WILD_VOLCANO_LAVA_F, b
	jr nz, .lava
	push bc
	ld a, b
	and WILD_FENCE_GROUND_MASK
	call nz, .LoadFenceGround
	pop bc
	jr .done
.lava
	call .Load
.done
	farcall WildLoadSwampPalette
	pop af
	ldh [rWBK], a
	ret

.LoadFenceGround:
; Fences are red, with the ground of grassland or forest behind them.
	ld hl, wBGPals1
	ld de, wBGPals1 palette PAL_BG_RED color 0
	jp WildGetFenceGroundColor

.Load:
	ld a, c
	swap a
	assert 2 palettes == 1 << 4
	add LOW(WildsVolcanoPalettes)
	ld l, a
	adc HIGH(WildsVolcanoPalettes)
	sub l
	ld h, a
	ld de, wBGPals1 palette PAL_BG_GRAY
	assert PAL_BG_RED == PAL_BG_GRAY + 1
	bit WILD_VOLCANO_GROUND_F, b
	ld bc, 2 palettes
	jp nz, CopyBytes
	ld c, 1 palettes
	add hl, bc
	ld de, wBGPals1 palette PAL_BG_RED
	call CopyBytes
; The ground at the shores has to look like the rest.
	ld hl, wBGPals1 palette PAL_BG_GRAY color 0
	ld de, wBGPals1 palette PAL_BG_RED color 0
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	ret

WildsVolcanoPalettes:
	table_width 2 palettes
INCLUDE "gfx/tilesets/wilds_volcano.pal"
	assert_table_length NUM_DAYTIMES

WildsPalette:
	table_width 8 palettes
INCLUDE "gfx/tilesets/wilds.pal"
	assert_table_length NUM_DAYTIMES

WildsSeaPalette:
	table_width 8 palettes
INCLUDE "gfx/tilesets/wilds_sea.pal"
	assert_table_length NUM_DAYTIMES

WildsSkyPalette:
	table_width 8 palettes
INCLUDE "gfx/tilesets/wilds_sky.pal"
	assert_table_length NUM_DAYTIMES

WildsSkyJunglePalette:
	table_width 8 palettes
INCLUDE "gfx/tilesets/wilds_sky_jungle.pal"
	assert_table_length NUM_DAYTIMES

WildsSkyMagnetPalette:
	table_width 8 palettes
INCLUDE "gfx/tilesets/wilds_sky_magnet.pal"
	assert_table_length NUM_DAYTIMES

WildsSkyIcePalette:
	table_width 8 palettes
INCLUDE "gfx/tilesets/wilds_sky_ice.pal"
	assert_table_length NUM_DAYTIMES

WildsSkyStormPalette:
	table_width 8 palettes
INCLUDE "gfx/tilesets/wilds_sky_storm.pal"
	assert_table_length NUM_DAYTIMES

WildsSkyShrinePalettes:
	table_width NUM_DAYTIMES * 8 palettes
INCLUDE "gfx/tilesets/wilds_sky_shrine_ice.pal"
INCLUDE "gfx/tilesets/wilds_sky_shrine_storm.pal"
INCLUDE "gfx/tilesets/wilds_sky_shrine_fire.pal"
	assert_table_length NUM_WILD_SKY_SHRINES

WildsSkyFirePalette:
	table_width 8 palettes
INCLUDE "gfx/tilesets/wilds_sky_fire.pal"
	assert_table_length NUM_DAYTIMES

WildsGrottoPalette:
	table_width 1 palettes
INCLUDE "gfx/tilesets/wilds_grotto.pal"
	assert_table_length NUM_DAYTIMES * 8

WildsPavilionPalette:
	table_width 8 palettes
INCLUDE "gfx/tilesets/wilds_pavilion.pal"
	assert_table_length NUM_DAYTIMES

WildsDungeonPalettes:
	table_width NUM_DAYTIMES * 8 palettes
INCLUDE "gfx/tilesets/wilds_cave.pal"
INCLUDE "gfx/tilesets/wilds_ice_cave.pal"
INCLUDE "gfx/tilesets/wilds_lava_cave.pal"
INCLUDE "gfx/tilesets/wilds_ruins.pal"
	assert_table_length NUM_DUNGEON_TYPES
