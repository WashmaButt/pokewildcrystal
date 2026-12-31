MACRO tileset
	dba \1GFX, \1Meta, \1Coll
	dw \1Anim
	dw NULL
	dw \1PalMap
ENDM

; Associated data:
; - The *GFX, *Meta, and *Coll are defined in gfx/tilesets.asm
; - The *PalMap are defined in gfx/tileset_palette_maps.asm
; - The *Anim are defined in data/tileset_anims.asm

Tilesets::
; entries correspond to TILESET_* constants (see constants/tileset_constants.asm)
	table_width TILESET_LENGTH
	tileset TilesetPokecenter ; removed: 0
	tileset TilesetPokecenter ; removed: Johto
	tileset TilesetPokecenter ; removed: JohtoModern
	tileset TilesetPokecenter ; removed: Kanto
	tileset TilesetPokecenter ; removed: BattleTowerOutside
	tileset TilesetPokecenter ; removed: House
; its blocks are in WRAM (see engine/overworld/wildhouse.asm)
	dba TilesetPlayersHouseGFX, wHouseMetatiles, wHouseCollision
	dw TilesetPokecenterAnim
	dw NULL
	dw TilesetPlayersHousePalMap
	tileset TilesetPokecenter
	tileset TilesetGate
	tileset TilesetPokecenter ; removed: Port
	tileset TilesetPokecenter ; removed: Lab
	tileset TilesetPokecenter ; removed: Facility
	tileset TilesetPokecenter ; removed: Mart
	tileset TilesetPokecenter ; removed: Mansion
	tileset TilesetPokecenter ; removed: GameCorner
	tileset TilesetPokecenter ; removed: EliteFourRoom
	tileset TilesetPokecenter ; removed: TraditionalHouse
	tileset TilesetPokecenter ; removed: TrainStation
	tileset TilesetPokecenter ; removed: ChampionsRoom
	tileset TilesetPokecenter ; removed: Lighthouse
	tileset TilesetPokecenter ; removed: PlayersRoom
	tileset TilesetPokecenter ; removed: PokeComCenter
	tileset TilesetPokecenter ; removed: BattleTowerInside
	tileset TilesetPokecenter ; removed: Tower
	tileset TilesetPokecenter ; removed: Cave
	tileset TilesetPokecenter ; removed: Park
	tileset TilesetPokecenter ; removed: RuinsOfAlph
	tileset TilesetPokecenter ; removed: RadioTower
	tileset TilesetPokecenter ; removed: Underground
	tileset TilesetPokecenter ; removed: IcePath
	tileset TilesetPokecenter ; removed: DarkCave
	tileset TilesetPokecenter ; removed: Forest
	tileset TilesetPokecenter ; removed: BetaWordRoom
	tileset TilesetPokecenter ; removed: HoOhWordRoom
	tileset TilesetPokecenter ; removed: KabutoWordRoom
	tileset TilesetPokecenter ; removed: OmanyteWordRoom
	tileset TilesetPokecenter ; removed: AerodactylWordRoom
	tileset TilesetNavelRock
	tileset TilesetWilds
	tileset TilesetWildsSea
	tileset TilesetWildsCave
	tileset TilesetWildsIceCave
	tileset TilesetWildsLavaCave
	tileset TilesetWildsRuins
	tileset TilesetWildsSky
	tileset TilesetWildsPavilion
	tileset TilesetWildsGrotto
	tileset TilesetWildsSkyJungle
	tileset TilesetWildsSkyMagnet
	tileset TilesetWildsSkyIce
	tileset TilesetWildsSkyStorm
	tileset TilesetWildsSkyFire
	tileset TilesetWildsSkyShrineIce
	tileset TilesetWildsSkyShrineStorm
	tileset TilesetWildsSkyShrineFire
	tileset TilesetWildsSkyFog
	tileset TilesetWildsUgRock
	tileset TilesetWildsUgIce
	tileset TilesetWildsUgLava
	tileset TilesetWildsUgJungle
	tileset TilesetWildsUgSpring
	tileset TilesetWildsUgDesert
	tileset TilesetWildsUgCrystal
	tileset TilesetWildsUgSwamp
	tileset TilesetWildsUgPrimal
	tileset TilesetWildsUgAcid
	assert_table_length NUM_TILESETS + 1
