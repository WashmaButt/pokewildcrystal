; What the player can make (see engine/overworld/wildcraft.asm). The recipes are those of
; Pokemon Legends: Arceus, with the items of this game in place of the ones it doesn't have:
; - Apricorn: any of the seven colors
; - Tumblestone: HARD_STONE
; - Iron Chunk: METAL_POWDER
; - Oran, Leppa, Sitrus, Cheri, Pecha, Rawst and Aspear Berry: BERRY, MYSTERYBERRY, GOLD_BERRY,
;   PRZCUREBERRY, PSNCUREBERRY, ICE_BERRY and BURNT_BERRY
; - Medicinal Leek: STICK, which is a leek
; - Pep-Up Plant: MIRACLE_SEED
; - Vivichoke: ENERGYPOWDER
; - King's Leaf: ENERGY_ROOT
; Items that can't be made there have a recipe in the same spirit.

DEF ANY_APRICORN  EQU -1
DEF EACH_APRICORN EQU -2 ; one of each color

DEF NUM_MATERIALS EQU 4 ; at most
DEF RECIPE_LENGTH EQU 1 + 2 * NUM_MATERIALS

MACRO recipe
; item, then up to NUM_MATERIALS times: material, quantity
	db \1
	DEF recipe_materials = (_NARG - 1) / 2
	shift
	REPT recipe_materials
		db \1, \2
		shift 2
	ENDR
	ds 2 * (NUM_MATERIALS - recipe_materials), 0
ENDM

MACRO craft_page
	dw \1
	db (\1End - \1) / RECIPE_LENGTH
	assert (\1End - \1) / RECIPE_LENGTH < 16 ; wCurMartItems has room for 15 and the end
ENDM

WildCraftPages:
	table_width 3
	craft_page WildBallRecipes
	craft_page WildMedicineRecipes
	craft_page WildRemedyRecipes
	craft_page WildToolRecipes
	craft_page WildTrainingRecipes
	assert_table_length NUM_CRAFT_PAGES

WildRecipes:
WildBallRecipes:
	recipe POKE_BALL,    ANY_APRICORN, 1, HARD_STONE, 1
	recipe GREAT_BALL,   ANY_APRICORN, 1, HARD_STONE, 1, METAL_POWDER, 1
	recipe ULTRA_BALL,   ANY_APRICORN, 1, HARD_STONE, 2, METAL_POWDER, 2
; the apricorns that Kurt uses
	recipe HEAVY_BALL,   BLK_APRICORN, 1, HARD_STONE, 2
	recipe LEVEL_BALL,   RED_APRICORN, 1, HARD_STONE, 1, METAL_POWDER, 1
	recipe LURE_BALL,    BLU_APRICORN, 1, HARD_STONE, 1, METAL_POWDER, 1
	recipe MOON_BALL,    YLW_APRICORN, 1, HARD_STONE, 1, METAL_POWDER, 1
	recipe FRIEND_BALL,  GRN_APRICORN, 1, HARD_STONE, 1, METAL_POWDER, 1
	recipe FAST_BALL,    WHT_APRICORN, 1, HARD_STONE, 1, METAL_POWDER, 1
	recipe LOVE_BALL,    PNK_APRICORN, 1, HARD_STONE, 1, METAL_POWDER, 1
	recipe GS_BALL,      EACH_APRICORN, 1 ; hidden at first (see WildCanMakeGSBall)
WildBallRecipesEnd:

WildMedicineRecipes:
	recipe POTION,       BERRY, 1, STICK, 1
	recipe SUPER_POTION, POTION, 1, MIRACLE_SEED, 1
	recipe HYPER_POTION, SUPER_POTION, 1, ENERGYPOWDER, 1
	recipe MAX_POTION,   GOLD_BERRY, 1, ENERGY_ROOT, 1
	recipe FULL_RESTORE, MAX_POTION, 1, FULL_HEAL, 1
	recipe BERRY_JUICE,  BERRY, 2
	recipe REVIVE,       ENERGYPOWDER, 1, STICK, 2
	recipe MAX_REVIVE,   REVIVE, 1, ENERGY_ROOT, 2
	recipe ETHER,        MYSTERYBERRY, 1, MIRACLE_SEED, 1
	recipe MAX_ETHER,    MYSTERYBERRY, 1, MIRACLE_SEED, 2
	recipe ELIXER,       ETHER, 1, ENERGY_ROOT, 2
	recipe MAX_ELIXER,   MAX_ETHER, 1, ENERGY_ROOT, 2
	recipe RARE_CANDY,   GOLD_LEAF, 5, STARDUST, 1
WildMedicineRecipesEnd:

WildRemedyRecipes:
	recipe ANTIDOTE,     PSNCUREBERRY, 1, STICK, 1
	recipe PARLYZ_HEAL,  PRZCUREBERRY, 1, STICK, 1
	recipe BURN_HEAL,    ICE_BERRY, 1, STICK, 1
	recipe ICE_HEAL,     BURNT_BERRY, 1, STICK, 1
	recipe AWAKENING,    MINT_BERRY, 1, STICK, 1
	recipe FULL_HEAL,    PRZCUREBERRY, 1, PSNCUREBERRY, 1, ICE_BERRY, 1, BURNT_BERRY, 1
; with what grows above the clouds
	recipe FULL_RESTORE, SILVER_LEAF, 1, MIRACLEBERRY, 1
WildRemedyRecipesEnd:

WildToolRecipes:
	recipe REPEL,        BITTER_BERRY, 1, TINYMUSHROOM, 1
	recipe SUPER_REPEL,  REPEL, 1, TINYMUSHROOM, 1
	recipe MAX_REPEL,    SUPER_REPEL, 1, POISON_BARB, 1
	recipe ESCAPE_ROPE,  STICK, 2, SILVERPOWDER, 1
	recipe SMOKE_BALL,   SOFT_SAND, 2, TINYMUSHROOM, 1
	recipe POKE_DOLL,    STICK, 3
	recipe X_ATTACK,     TINYMUSHROOM, 2, MIRACLE_SEED, 1
	recipe X_DEFEND,     HARD_STONE, 2, MIRACLE_SEED, 1
	recipe X_SPEED,      SILVERPOWDER, 2, MIRACLE_SEED, 1
	recipe X_SPECIAL,    NEVERMELTICE, 1, MIRACLE_SEED, 1
	recipe X_ACCURACY,   SOFT_SAND, 2, MIRACLE_SEED, 1
	recipe GUARD_SPEC,   EVERSTONE, 1, MIRACLE_SEED, 1
	recipe DIRE_HIT,     TINYMUSHROOM, 2, POISON_BARB, 1
	recipe STAR_PIECE,   STARDUST, 5
	recipe SKY_MAP,      SILVER_LEAF, 1, GOLD_LEAF, 1, STAR_PIECE, 1 ; hidden once it's made
WildToolRecipesEnd:

WildTrainingRecipes:
	recipe EXP_SHARE,    METAL_POWDER, 5, STARDUST, 3, SILVER_LEAF, 3
	recipe LEFTOVERS,    MIRACLEBERRY, 3, GOLD_BERRY, 5, BERRY_JUICE, 3
	recipe QUICK_CLAW,   SHARP_BEAK, 1, HARD_STONE, 5
	recipe SCOPE_LENS,   PEARL, 3, METAL_POWDER, 5
	recipe BRIGHTPOWDER, SILVERPOWDER, 5, STARDUST, 3
	recipe HP_UP,        GOLD_BERRY, 3, ENERGY_ROOT, 2
	recipe IRON,         PSNCUREBERRY, 3, ENERGY_ROOT, 2
	recipe CARBOS,       PRZCUREBERRY, 3, ENERGY_ROOT, 2
	recipe CALCIUM,      ICE_BERRY, 3, ENERGY_ROOT, 2
	recipe PP_UP,        MYSTERYBERRY, 5, GOLD_LEAF, 3
	recipe SHINY_CHARM,  STAR_PIECE, 5, NUGGET, 3, BIG_PEARL, 3, SUN_STONE, 1 ; hidden once it's made
WildTrainingRecipesEnd:
