; Icons and colors of the items in the bag, from Polished Crystal
; (https://github.com/Rangi42/polishedcrystal). The one of the SHINY_CHARM is from pokered-custom.

MACRO item_icon
	db \1
	RGB \2, \3, \4
	RGB \5, \6, \7
ENDM

DEF ITEM_ICONS_PER_SECTION EQU 66
DEF ITEM_ICON_TMHM         EQU 130
DEF ITEM_ICON_LENGTH       EQU 1 + 2 * COLOR_SIZE

; Each icon has 9 tiles in gfx/notebook/items_*.png.
ItemIcons:
	table_width ITEM_ICON_LENGTH
	item_icon   0, 18,18,18, 10,10,10 ; NO_ITEM
	item_icon   1, 12,08,18, 28,02,16 ; MASTER_BALL
	item_icon   2, 31,26,07, 07,07,08 ; ULTRA_BALL
	item_icon   3, 21,28,21, 09,14,09 ; BRIGHTPOWDER
	item_icon   4, 00,17,25, 30,10,06 ; GREAT_BALL
	item_icon   5, 31,31,31, 30,10,06 ; POKE_BALL
	item_icon   6, 27,23,17, 22,18,13 ; TOWN_MAP
	item_icon   7, 22,12,12, 12,12,12 ; BICYCLE
	item_icon   8, 21,24,22, 13,16,14 ; MOON_STONE
	item_icon   9, 31,29,12, 31,22,05 ; ANTIDOTE
	item_icon   9, 17,30,17, 13,26,13 ; BURN_HEAL
	item_icon   9, 31,23,22, 30,17,17 ; ICE_HEAL
	item_icon   9, 16,29,31, 11,24,26 ; AWAKENING
	item_icon   9, 31,31,18, 27,27,11 ; PARLYZ_HEAL
	item_icon  10, 22,22,16, 15,24,04 ; FULL_RESTORE
	item_icon  10, 22,22,24, 08,19,28 ; MAX_POTION
	item_icon  11, 24,27,29, 31,12,21 ; HYPER_POTION
	item_icon  11, 28,23,13, 24,12,11 ; SUPER_POTION
	item_icon  11, 20,25,23, 16,12,21 ; POTION
	item_icon  12, 27,24,14, 18,15,05 ; ESCAPE_ROPE
	item_icon  13, 10,22,10, 23,06,02 ; REPEL
	item_icon  14, 26,26,11, 14,24,24 ; MAX_ELIXER
	item_icon  15, 27,25,02, 30,18,06 ; FIRE_STONE
	item_icon  16, 26,29,15, 09,18,09 ; THUNDERSTONE
	item_icon  17, 18,22,27, 12,10,25 ; WATER_STONE
	item_icon   0, 18,18,18, 10,10,10 ; ITEM_19
	item_icon  18, 13,20,29, 18,11,07 ; HP_UP
	item_icon  19, 30,20,00, 18,11,07 ; PROTEIN
	item_icon  19, 06,20,00, 18,11,07 ; IRON
	item_icon  19, 05,20,30, 18,11,07 ; CARBOS
	item_icon  20, 27,14,07, 17,17,17 ; LUCKY_PUNCH
	item_icon  19, 30,08,00, 18,11,07 ; CALCIUM
	item_icon  21, 15,18,29, 10,12,24 ; RARE_CANDY
	item_icon  22, 25,14,23, 20,10,18 ; X_ACCURACY
	item_icon  23, 15,20,15, 11,13,07 ; LEAF_STONE
	item_icon   3, 25,18,26, 19,19,19 ; METAL_POWDER
	item_icon  24, 31,25,09, 19,14,02 ; NUGGET
	item_icon  25, 30,22,26, 26,18,22 ; POKE_DOLL
	item_icon  26, 27,29,00, 21,23,00 ; FULL_HEAL
	item_icon  27, 28,28,15, 20,20,07 ; REVIVE
	item_icon  28, 28,28,15, 20,20,07 ; MAX_REVIVE
	item_icon  22, 13,26,14, 09,20,09 ; GUARD_SPEC
	item_icon  13, 18,18,21, 17,10,10 ; SUPER_REPEL
	item_icon  13, 23,21,13, 17,14,10 ; MAX_REPEL
	item_icon  22, 28,23,11, 22,16,06 ; DIRE_HIT
	item_icon   0, 18,18,18, 10,10,10 ; ITEM_2D
	item_icon  29, 18,20,27, 08,16,06 ; FRESH_WATER
	item_icon  30, 13,23,28, 07,16,22 ; SODA_POP
	item_icon  31, 31,24,19, 24,24,16 ; LEMONADE
	item_icon  22, 28,16,15, 20,09,09 ; X_ATTACK
	item_icon   6, 19,27,31, 28,18,26 ; ITEM_32 (SKY_MAP)
	item_icon  22, 15,16,28, 09,09,20 ; X_DEFEND
	item_icon  22, 13,25,25, 09,19,19 ; X_SPEED
	item_icon  22, 25,25,13, 19,19,09 ; X_SPECIAL
	item_icon  32, 24,21,07, 21,07,07 ; COIN_CASE
	item_icon  33, 08,17,25, 26,12,12 ; ITEMFINDER
	item_icon   0, 18,18,18, 10,10,10 ; POKE_FLUTE
	item_icon  34, 21,23,21, 13,15,13 ; EXP_SHARE
	item_icon  35, 24,19,08, 19,13,01 ; OLD_ROD
	item_icon  36, 22,25,08, 25,11,07 ; GOOD_ROD
	item_icon  37, 19,24,22, 12,16,15 ; SILVER_LEAF
	item_icon  38, 18,16,16, 10,10,17 ; SUPER_ROD
	item_icon  39, 23,11,23, 18,11,07 ; PP_UP
	item_icon  14, 20,24,24, 19,13,20 ; ETHER
	item_icon  14, 25,25,27, 16,24,14 ; MAX_ETHER
	item_icon  14, 25,25,16, 24,16,14 ; ELIXER
	item_icon  40, 31,18,18, 29,07,07 ; RED_SCALE
	item_icon  41, 23,13,04, 28,27,02 ; SECRETPOTION
	item_icon  42, 12,22,29, 06,13,17 ; S_S_TICKET
	item_icon  43, 29,26,18, 08,19,11 ; MYSTERY_EGG
	item_icon  44, 06,22,24, 04,15,17 ; CLEAR_BELL
	item_icon  45, 21,24,30, 16,19,24 ; SILVER_WING
	item_icon  46, 28,28,22, 22,13,22 ; MOOMOO_MILK
	item_icon  47, 27,24,13, 25,19,10 ; QUICK_CLAW
	item_icon  48, 31,24,19, 29,18,14 ; PSNCUREBERRY
	item_icon  37, 31,25,08, 27,18,01 ; GOLD_LEAF
	item_icon   3, 25,21,14, 19,12,19 ; SOFT_SAND
	item_icon  49, 30,27,11, 17,12,04 ; SHARP_BEAK
	item_icon  50, 29,12,10, 15,23,09 ; PRZCUREBERRY
	item_icon  51, 30,28,10, 25,22,09 ; BURNT_BERRY
	item_icon  52, 18,26,26, 16,18,21 ; ICE_BERRY
	item_icon  53, 26,26,26, 24,18,24 ; POISON_BARB
	item_icon  54, 28,26,11, 20,18,04 ; KINGS_ROCK
	item_icon  55, 31,25,19, 28,19,14 ; BITTER_BERRY
	item_icon  56, 18,14,28, 21,21,13 ; MINT_BERRY
	item_icon  57, 31,08,06, 21,12,05 ; RED_APRICORN
	item_icon  58, 31,14,11, 26,07,04 ; TINYMUSHROOM
	item_icon  59, 31,14,11, 26,07,04 ; BIG_MUSHROOM
	item_icon  60, 24,24,24, 13,23,13 ; SILVERPOWDER
	item_icon  57, 06,15,30, 21,12,05 ; BLU_APRICORN
	item_icon   0, 18,18,18, 10,10,10 ; ITEM_5A
	item_icon  61, 31,30,06, 30,22,06 ; AMULET_COIN
	item_icon  57, 30,26,06, 21,12,05 ; YLW_APRICORN
	item_icon  57, 07,24,12, 21,12,05 ; GRN_APRICORN
	item_icon  62, 23,10,10, 18,18,18 ; CLEANSE_TAG
	item_icon  63, 19,27,31, 11,11,26 ; MYSTIC_WATER
	item_icon  64, 19,21,21, 13,16,16 ; TWISTEDSPOON
	item_icon  57, 23,25,27, 21,12,05 ; WHT_APRICORN
	item_icon  65, 12,11,12, 09,08,09 ; BLACKBELT_I
	item_icon  57, 09,09,09, 21,12,05 ; BLK_APRICORN
	item_icon 131, 11,26,31, 10,15,28 ; SHINY_CHARM
	item_icon  57, 31,18,23, 21,12,05 ; PNK_APRICORN
	item_icon  66, 12,11,12, 09,08,09 ; BLACKGLASSES
	item_icon  67, 31,23,24, 28,14,16 ; SLOWPOKETAIL
	item_icon  68, 31,20,26, 29,08,17 ; PINK_BOW
	item_icon  69, 22,22,17, 15,23,01 ; STICK
	item_icon  70, 24,18,26, 18,12,20 ; SMOKE_BALL
	item_icon  71, 20,26,28, 14,20,24 ; NEVERMELTICE
	item_icon  72, 18,20,18, 27,07,07 ; MAGNET
	item_icon  73, 18,27,09, 10,20,09 ; MIRACLEBERRY
	item_icon  74, 19,25,24, 15,17,17 ; PEARL
	item_icon  75, 19,25,24, 15,17,17 ; BIG_PEARL
	item_icon  76, 22,25,26, 13,17,19 ; EVERSTONE
	item_icon  77, 18,18,18, 31,16,16 ; SPELL_TAG
	item_icon  78, 13,19,08, 20,08,06 ; RAGECANDYBAR
	item_icon  79, 28,19,05, 15,14,16 ; GS_BALL
	item_icon  80, 15,22,31, 07,13,31 ; BLUE_CARD
	item_icon  81, 29,29,11, 24,24,06 ; MIRACLE_SEED
	item_icon  82, 26,26,21, 19,19,16 ; THICK_CLUB
	item_icon  83, 23,10,10, 28,21,06 ; FOCUS_BAND
	item_icon   0, 18,18,18, 10,10,10 ; ITEM_78
	item_icon  60, 27,27,19, 24,14,14 ; ENERGYPOWDER
	item_icon  84, 28,25,16, 25,19,10 ; ENERGY_ROOT
	item_icon  60, 11,21,11, 29,29,12 ; HEAL_POWDER
	item_icon  85, 22,28,14, 14,20,10 ; REVIVAL_HERB
	item_icon  86, 22,21,21, 10,09,09 ; HARD_STONE
	item_icon  87, 27,29,30, 20,21,22 ; LUCKY_EGG
	item_icon  88, 31,14,00, 04,15,29 ; CARD_KEY
	item_icon  89, 19,19,21, 13,13,16 ; MACHINE_PART
	item_icon  90, 28,20,27, 17,09,21 ; EGG_TICKET
	item_icon  91, 31,20,25, 28,15,23 ; LOST_ITEM
	item_icon   3, 27,14,14, 12,19,26 ; STARDUST
	item_icon  92, 30,20,20, 27,14,14 ; STAR_PIECE
	item_icon  93, 20,21,23, 11,12,16 ; BASEMENT_KEY
	item_icon  94, 13,23,00, 26,13,12 ; PASS
	item_icon   0, 18,18,18, 10,10,10 ; ITEM_87
	item_icon   0, 18,18,18, 10,10,10 ; ITEM_88
	item_icon  95, 27,20,11, 17,09,03 ; WOOD
	item_icon  95, 17,17,17, 08,08,08 ; CHARCOAL
	item_icon  96, 21,23,12, 11,13,02 ; BERRY_JUICE
	item_icon  97, 18,20,22, 29,24,09 ; SCOPE_LENS
	item_icon   0, 18,18,18, 10,10,10 ; ITEM_8D
	item_icon   0, 18,18,18, 10,10,10 ; ITEM_8E
	item_icon  98, 22,24,24, 13,16,16 ; METAL_COAT
	item_icon  99, 23,20,19, 16,13,12 ; DRAGON_FANG
	item_icon   0, 18,18,18, 10,10,10 ; ITEM_91
	item_icon 100, 28,10,10, 15,18,04 ; LEFTOVERS
	item_icon   0, 18,18,18, 10,10,10 ; ITEM_93
	item_icon   0, 18,18,18, 10,10,10 ; ITEM_94
	item_icon   0, 18,18,18, 10,10,10 ; ITEM_95
	item_icon 101, 31,18,06, 25,09,06 ; MYSTERYBERRY
	item_icon 102, 19,27,31, 13,21,25 ; DRAGON_SCALE
	item_icon 103, 31,22,16, 17,14,18 ; BERSERK_GENE
	item_icon   0, 18,18,18, 10,10,10 ; ITEM_99
	item_icon   0, 18,18,18, 10,10,10 ; ITEM_9A
	item_icon   0, 18,18,18, 10,10,10 ; ITEM_9B
	item_icon   3, 19,19,19, 21,21,05 ; SACRED_ASH
	item_icon 104, 07,07,08, 00,15,21 ; HEAVY_BALL
	item_icon 105, 20,31,11, 31,19,00 ; FLOWER_MAIL
	item_icon 106, 31,27,04, 30,10,06 ; LEVEL_BALL
	item_icon 107, 00,19,21, 30,10,06 ; LURE_BALL
	item_icon 108, 31,25,08, 31,15,00 ; FAST_BALL
	item_icon   0, 18,18,18, 10,10,10 ; ITEM_A2
	item_icon 109, 28,27,05, 20,20,02 ; LIGHT_BALL
	item_icon 110, 07,20,00, 30,10,06 ; FRIEND_BALL
	item_icon 111, 30,24,08, 00,21,23 ; MOON_BALL
	item_icon 112, 31,25,26, 31,16,19 ; LOVE_BALL
	item_icon 113, 31,21,08, 25,14,02 ; NORMAL_BOX
	item_icon 113, 31,21,08, 25,14,02 ; GORGEOUS_BOX
	item_icon 114, 30,16,09, 24,12,05 ; SUN_STONE
	item_icon  68, 31,20,26, 29,08,17 ; POLKADOT_BOW
	item_icon   0, 18,18,18, 10,10,10 ; ITEM_AB
	item_icon 115, 20,26,20, 31,27,00 ; UP_GRADE
	item_icon 116, 10,20,30, 13,13,23 ; BERRY
	item_icon 117, 31,29,13, 28,22,08 ; GOLD_BERRY
	item_icon 118, 10,15,31, 22,18,08 ; SQUIRTBOTTLE
	item_icon   0, 18,18,18, 10,10,10 ; ITEM_B0
	item_icon 119, 00,10,10, 14,20,05 ; PARK_BALL
	item_icon 120, 29,09,08, 17,24,13 ; RAINBOW_WING
	item_icon   0, 18,18,18, 10,10,10 ; ITEM_B3
	item_icon 121, 31,22,10, 25,12,02 ; BRICK_PIECE
	item_icon 122, 15,20,31, 31,12,00 ; SURF_MAIL
	item_icon 122, 24,17,31, 08,11,31 ; LITEBLUEMAIL
	item_icon 123, 31,25,17, 28,12,05 ; PORTRAITMAIL
	item_icon 124, 19,26,31, 31,09,31 ; LOVELY_MAIL
	item_icon 125, 31,19,28, 12,22,00 ; EON_MAIL
	item_icon 126, 19,17,23, 31,12,00 ; MORPH_MAIL
	item_icon 127, 07,26,31, 31,11,11 ; BLUESKY_MAIL
	item_icon 128, 21,31,21, 31,12,00 ; MUSIC_MAIL
	item_icon 129, 07,26,31, 00,21,00 ; MIRAGE_MAIL
	item_icon   0, 18,18,18, 10,10,10 ; ITEM_BE
DEF NUM_BAG_ICONS EQU 191
	assert_table_length NUM_BAG_ICONS

; Colors of the TMs and HMs, by type of the move
TMHMIconPals:
	table_width 2 * COLOR_SIZE
	RGB 28,28,29, 24,24,23 ; NORMAL
	RGB 30,24,18, 31,13,00 ; FIGHTING
	RGB 21,29,31, 24,24,23 ; FLYING
	RGB 31,25,20, 24,11,26 ; POISON
	RGB 31,31,18, 28,24,08 ; GROUND
	RGB 30,27,20, 27,21,08 ; ROCK
	RGB 28,28,29, 24,24,23 ; BIRD
	RGB 27,30,24, 17,29,13 ; BUG
	RGB 29,25,30, 24,11,26 ; GHOST
	RGB 26,26,25, 05,19,19 ; STEEL
	RGB 28,28,29, 24,24,23 ; unused
	RGB 28,28,29, 24,24,23 ; unused
	RGB 28,28,29, 24,24,23 ; unused
	RGB 28,28,29, 24,24,23 ; unused
	RGB 28,28,29, 24,24,23 ; unused
	RGB 28,28,29, 24,24,23 ; unused
	RGB 28,28,29, 24,24,23 ; unused
	RGB 28,28,29, 24,24,23 ; unused
	RGB 28,28,29, 24,24,23 ; unused
	RGB 28,28,29, 24,24,23 ; CURSE_TYPE
	RGB 31,27,18, 31,20,03 ; FIRE
	RGB 21,26,30, 00,20,29 ; WATER
	RGB 22,30,26, 00,29,20 ; GRASS
	RGB 31,28,14, 31,24,00 ; ELECTRIC
	RGB 31,26,24, 31,20,18 ; PSYCHIC_TYPE
	RGB 22,30,31, 11,26,29 ; ICE
	RGB 17,24,31, 31,21,14 ; DRAGON
	RGB 22,26,25, 05,19,19 ; DARK
	assert_table_length TYPES_END
