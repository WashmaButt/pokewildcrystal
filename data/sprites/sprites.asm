MACRO overworld_sprite
; pointer, length, type, palette
	dw \1
	db \2 tiles, BANK(\1), \3, \4
ENDM

OverworldSprites:
; entries correspond to SPRITE_* constants
	table_width NUM_SPRITEDATA_FIELDS
	overworld_sprite ChrisSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED
	overworld_sprite ChrisBikeSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_GREEN ; removed: GameboyKid
	overworld_sprite RivalSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BROWN ; removed: Oak
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED ; removed: Red
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED ; removed: Blue
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED ; removed: Bill
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BROWN ; removed: Elder
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED ; removed: Janine
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BROWN ; removed: Kurt
	overworld_sprite MomSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BROWN ; removed: Blaine
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED ; removed: RedsMom
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE ; removed: Daisy
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BROWN ; removed: Elm
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED ; removed: Will
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE ; removed: Falkner
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED ; removed: Whitney
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_GREEN ; removed: Bugsy
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BROWN ; removed: Morty
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED ; removed: Chuck
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_GREEN ; removed: Jasmine
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BROWN ; removed: Pryce
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED ; removed: Clair
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BROWN ; removed: Brock
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE ; removed: Karen
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED ; removed: Bruno
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE ; removed: Misty
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED ; removed: Lance
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_GREEN ; removed: Surge
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_GREEN ; removed: Erika
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BROWN ; removed: Koga
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED ; removed: Sabrina
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE ; removed: CooltrainerM
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE ; removed: CooltrainerF
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE ; removed: BugCatcher
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED ; removed: Twin
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE ; removed: Youngster
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED ; removed: Lass
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED ; removed: Teacher
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE ; removed: Beauty
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE ; removed: SuperNerd
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_GREEN ; removed: Rocker
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BROWN ; removed: PokefanM
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BROWN ; removed: PokefanF
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BROWN ; removed: Gramps
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BROWN ; removed: Granny
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE ; removed: SwimmerGuy
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE ; removed: SwimmerGirl
	overworld_sprite BigSnorlaxSpriteGFX, 12, STANDING_SPRITE, PAL_OW_BLUE
	overworld_sprite SurfingPikachuSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BROWN ; removed: Rocket
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BROWN ; removed: RocketGirl
	overworld_sprite NurseSpriteGFX, 12, STANDING_SPRITE, PAL_OW_RED
	overworld_sprite LinkReceptionistSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_GREEN
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE ; removed: Fisher
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE ; removed: FishingGuru
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE ; removed: Scientist
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED ; removed: KimonoGirl
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BROWN ; removed: Sage
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED ; removed: UnusedGuy
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE ; removed: Gentleman
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BROWN ; removed: BlackBelt
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE ; removed: Receptionist
	overworld_sprite OfficerSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BROWN ; removed: Cal
	overworld_sprite SlowpokeSpriteGFX, 4, STILL_SPRITE, PAL_OW_RED
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BROWN ; removed: Captain
	overworld_sprite BigLaprasSpriteGFX, 12, STANDING_SPRITE, PAL_OW_BLUE
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE ; removed: GymGuide
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE ; removed: Sailor
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BROWN ; removed: Biker
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE ; removed: Pharmacist
	overworld_sprite MonsterSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED ; removed: Fairy
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED ; removed: Bird
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED ; removed: Dragon
	overworld_sprite BigOnixSpriteGFX, 12, STANDING_SPRITE, PAL_OW_BROWN
	overworld_sprite N64SpriteGFX, 4, STILL_SPRITE, PAL_OW_BROWN
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_GREEN ; removed: Sudowoodo
	overworld_sprite SurfSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE
	overworld_sprite PokeBallSpriteGFX, 4, STILL_SPRITE, PAL_OW_RED
	overworld_sprite PokedexSpriteGFX, 4, STILL_SPRITE, PAL_OW_BROWN
	overworld_sprite PaperSpriteGFX, 4, STILL_SPRITE, PAL_OW_BLUE
	overworld_sprite VirtualBoySpriteGFX, 4, STILL_SPRITE, PAL_OW_RED
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED ; removed: OldLinkReceptionist
	overworld_sprite RockSpriteGFX, 4, STILL_SPRITE, PAL_OW_ROCK
	overworld_sprite BoulderSpriteGFX, 4, STILL_SPRITE, PAL_OW_ROCK
	overworld_sprite SnesSpriteGFX, 4, STILL_SPRITE, PAL_OW_BLUE
	overworld_sprite FamicomSpriteGFX, 4, STILL_SPRITE, PAL_OW_RED
	overworld_sprite FruitTreeSpriteGFX, 4, STILL_SPRITE, PAL_OW_TREE
	overworld_sprite GoldTrophySpriteGFX, 4, STILL_SPRITE, PAL_OW_BROWN
	overworld_sprite SilverTrophySpriteGFX, 4, STILL_SPRITE, PAL_OW_EMOTE
	overworld_sprite KrisSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE
	overworld_sprite KrisBikeSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BROWN ; removed: KurtOutside
	overworld_sprite SuicuneSpriteGFX, 4, STILL_SPRITE, PAL_OW_BLUE
	overworld_sprite EnteiSpriteGFX, 4, STILL_SPRITE, PAL_OW_RED
	overworld_sprite RaikouSpriteGFX, 4, STILL_SPRITE, PAL_OW_RED
	overworld_sprite ClerkSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE ; removed: StandingYoungster
	overworld_sprite ChrisRunSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED
	overworld_sprite KrisRunSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE
	overworld_sprite ChrisSurfSpriteGFX, 12, WALKING_SPRITE, PAL_OW_RED
	overworld_sprite KrisSurfSpriteGFX, 12, WALKING_SPRITE, PAL_OW_BLUE
	overworld_sprite HoOhWildSprite, 12, WALKING_SPRITE, PAL_OW_RED
	assert_table_length NUM_OVERWORLD_SPRITES
