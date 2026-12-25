; Lines and gifts of the player's Pokemon (see engine/overworld/wildtalk.asm).

DEF WILD_TALK_LENGTH EQU 5

MACRO likes
	DEF x = 0
	REPT _NARG
		DEF x |= 1 << BIOME_\1
		SHIFT
	ENDR
	db LOW(x), HIGH(x) & $ff, x >> 16
ENDM

WildTypeHabitats:
; the biomes where each type feels at home; the unused types are left out
	table_width 3
	likes GRASSLAND, SAVANNA, FOREST                                   ; NORMAL
	likes HIGHLANDS, CAVE, GRASSLAND                                   ; FIGHTING
	likes GRASSLAND, FOREST, HIGHLANDS, SAVANNA, DEEP_FOREST, BEACH    ; FLYING
	likes SWAMP, FOREST, DEEP_FOREST, GRAVEYARD, CAVE                  ; POISON
	likes DESERT, CAVE, HIGHLANDS, SAVANNA, VOLCANO                    ; GROUND
	likes HIGHLANDS, CAVE, DESERT, VOLCANO, BEACH                      ; ROCK
	db 0, 0, 0 ; BIRD
	likes FOREST, DEEP_FOREST, GRASSLAND, SWAMP                        ; BUG
	likes GRAVEYARD, DEEP_FOREST, CAVE, RUINS                          ; GHOST
	likes HIGHLANDS, CAVE, VOLCANO                                     ; STEEL
	likes VOLCANO, LAVA_CAVE, DESERT, SAVANNA                          ; FIRE
	likes BEACH, SWAMP, SEA, RUINS                                     ; WATER
	likes GRASSLAND, FOREST, DEEP_FOREST, SWAMP                        ; GRASS
	likes SAVANNA, GRASSLAND, HIGHLANDS                                ; ELECTRIC
	likes DEEP_FOREST, SNOWFIELD, GRASSLAND, RUINS                     ; PSYCHIC_TYPE
	likes SNOWFIELD, ICE_CAVE                                          ; ICE
	likes HIGHLANDS, CAVE, VOLCANO, BEACH                              ; DRAGON
	likes GRAVEYARD, DEEP_FOREST, CAVE                                 ; DARK
	assert_table_length TYPES_END - (UNUSED_TYPES_END - UNUSED_TYPES)

WildTypeGifts:
; a common and a rare one for each type
	table_width 2
	db BERRY, GOLD_BERRY            ; NORMAL
	db STICK, PROTEIN               ; FIGHTING
	db BITTER_BERRY, SHARP_BEAK     ; FLYING
	db PSNCUREBERRY, POISON_BARB    ; POISON
	db SOFT_SAND, STARDUST          ; GROUND
	db HARD_STONE, EVERSTONE        ; ROCK
	db BERRY, BERRY                 ; BIRD
	db SILVERPOWDER, TINYMUSHROOM   ; BUG
	db STARDUST, SPELL_TAG          ; GHOST
	db METAL_POWDER, METAL_COAT     ; STEEL
	db BURNT_BERRY, CHARCOAL        ; FIRE
	db PEARL, MYSTIC_WATER          ; WATER
	db MIRACLE_SEED, ENERGY_ROOT    ; GRASS
	db PRZCUREBERRY, MAGNET         ; ELECTRIC
	db MINT_BERRY, TWISTEDSPOON     ; PSYCHIC_TYPE
	db ICE_BERRY, NEVERMELTICE      ; ICE
	db MYSTERYBERRY, DRAGON_SCALE   ; DRAGON
	db TINYMUSHROOM, BLACKGLASSES   ; DARK
	assert_table_length TYPES_END - (UNUSED_TYPES_END - UNUSED_TYPES)

MACRO talk_line
; condition, its parameter, emote, text
	db TALK_\1, \2, EMOTE_\3
	dw \4
ENDM

WildTalkLines:
; One of those that fit is chosen at random. The first lines about beaches and Fighting types, and
; the first one for everybody, are from follower_dialogue.txt in PokeWilds. Others are what its
; Pokemon say in i18n/strings.properties.
	talk_line LOW_HP, 0, SAD, WildTalkText1
	talk_line STATUS, 1 << PSN, SAD, WildTalkText2
	talk_line STATUS, 1 << PAR, BOLT, WildTalkText3
	talk_line STATUS, 1 << BRN, SAD, WildTalkText4
	talk_line STOP, 0, SHOCK, 0
	talk_line TYPE, FIGHTING, DOTS, WildTalkText5
	talk_line TYPE, FIGHTING, SHOCK, WildTalkText6
	talk_line BIOME, BIOME_BEACH, SHOCK, WildTalkText7
	talk_line ALWAYS, 0, DOTS, WildTalkText8
	talk_line COMFORT, WILD_COMFORT_FULL, HAPPY, WildTalkText9
	talk_line COMFORT, WILD_COMFORT_FULL, HAPPY, WildTalkText10
	talk_line COMFORT, WILD_COMFORT_FULL, HEART, WildTalkText11
	talk_line COMFORT, WILD_COMFORT_SOME, HAPPY, WildTalkText12
	talk_line COMFORT, WILD_COMFORT_SOME, DOTS, WildTalkText13
	talk_line COMFORT, WILD_COMFORT_NONE, SAD, WildTalkText14
	talk_line COMFORT, WILD_COMFORT_NONE, SAD, WildTalkText14
	talk_line COMFORT, WILD_COMFORT_NONE, SAD, WildTalkText15
	talk_line PAIR, 0, HEART, WildTalkText16
	talk_line PAIR, 0, HEART, WildTalkText16
	talk_line CAMPFIRE, 0, HAPPY, WildTalkText17
	talk_line CAMPFIRE, 0, SLEEP, WildTalkText18
	talk_line HAPPY, 220, HEART, WildTalkText19
	talk_line HAPPY, 150, HAPPY, WildTalkText20
	talk_line UNHAPPY, 50, QUESTION, WildTalkText21
	talk_line WEATHER, WILD_WEATHER_RAIN, DOTS, WildTalkText22
	talk_line WEATHER, WILD_WEATHER_SNOW, SHOCK, WildTalkText23
	talk_line WEATHER, WILD_WEATHER_SANDSTORM, SAD, WildTalkText24
	talk_line WEATHER, WILD_WEATHER_SUN, HAPPY, WildTalkText25
	talk_line TIME, NITE_F, SLEEP, WildTalkText26
	talk_line TIME, MORN_F, HAPPY, WildTalkText27
	talk_line BIOME, BIOME_GRASSLAND, HAPPY, WildTalkText28
	talk_line BIOME, BIOME_FOREST, QUESTION, WildTalkText29
	talk_line BIOME, BIOME_DEEP_FOREST, QUESTION, WildTalkText30
	talk_line BIOME, BIOME_DESERT, DOTS, WildTalkText31
	talk_line BIOME, BIOME_SNOWFIELD, SHOCK, WildTalkText32
	talk_line BIOME, BIOME_HIGHLANDS, DOTS, WildTalkText33
	talk_line BIOME, BIOME_SAVANNA, HAPPY, WildTalkText34
	talk_line BIOME, BIOME_SWAMP, SAD, WildTalkText35
	talk_line BIOME, BIOME_GRAVEYARD, SHOCK, WildTalkText36
	talk_line BIOME, BIOME_VOLCANO, SHOCK, WildTalkText37
	talk_line BIOME, BIOME_CAVE, QUESTION, WildTalkText38
	talk_line BIOME, BIOME_ICE_CAVE, SHOCK, WildTalkText39
	talk_line BIOME, BIOME_LAVA_CAVE, SHOCK, WildTalkText40
	talk_line TYPE, FIRE, HAPPY, WildTalkText41
	talk_line TYPE, WATER, HAPPY, WildTalkText42
	talk_line TYPE, GRASS, HAPPY, WildTalkText43
	talk_line TYPE, ELECTRIC, BOLT, WildTalkText44
	talk_line TYPE, FLYING, DOTS, WildTalkText45
	talk_line TYPE, GHOST, HAPPY, WildTalkText46
	talk_line TYPE, PSYCHIC_TYPE, QUESTION, WildTalkText47
	talk_line TYPE, BUG, SHOCK, WildTalkText48
	talk_line TYPE, ROCK, DOTS, WildTalkText49
	talk_line TYPE, GROUND, HAPPY, WildTalkText50
	talk_line TYPE, POISON, HAPPY, WildTalkText51
	talk_line TYPE, ICE, HAPPY, WildTalkText52
	talk_line TYPE, DRAGON, SHOCK, WildTalkText53
	talk_line TYPE, DARK, HAPPY, WildTalkText54
	talk_line TYPE, STEEL, DOTS, WildTalkText55
	talk_line TYPE, NORMAL, HAPPY, WildTalkText56
	db -1 ; end

WildTalkText1:
	text_ram wStringBuffer3
	text " looks"
	line "worn out."

	para "It needs a POTION."
	done

WildTalkText2:
	text_ram wStringBuffer3
	text " looks"
	line "sick."

	para "It's poisoned!"
	done

WildTalkText3:
	text_ram wStringBuffer3
	text " is"
	line "twitching."
	done

WildTalkText4:
	text_ram wStringBuffer3
	text "'s burn"
	line "seems to hurt."
	done

WildTalkText5:
	text_ram wStringBuffer3
	text " is"
	line "stretching."
	done

WildTalkText6:
	text_ram wStringBuffer3
	text " looks"
	line "like it wants to"
	cont "spar."
	done

WildTalkText7:
	text_ram wStringBuffer3
	text ""
	line "notices the"
	cont "crashing waves."
	done

WildTalkText8:
	text_ram wStringBuffer3
	text " is"
	line "carefully eyeing"
	cont "you."
	done

WildTalkText9:
	text_ram wStringBuffer3
	text " seems"
	line "happy."
	done

WildTalkText10:
	text_ram wStringBuffer3
	text " is"
	line "enjoying itself."
	done

WildTalkText11:
	text_ram wStringBuffer3
	text " seems"
	line "right at home"
	cont "here."
	done

WildTalkText12:
	text_ram wStringBuffer3
	text " seems"
	line "friendly."
	done

WildTalkText13:
	text_ram wStringBuffer3
	text " is"
	line "looking around."
	done

WildTalkText14:
	text_ram wStringBuffer3
	text " seems"
	line "uncomfortable in"
	cont "this environment."
	done

WildTalkText15:
	text_ram wStringBuffer3
	text " wants"
	line "to go somewhere"
	cont "else."
	done

WildTalkText16:
	text_ram wStringBuffer3
	text " seems"
	line "interested in"
	cont "@"
	text_ram wStringBuffer4
	text "."
	done

WildTalkText17:
	text_ram wStringBuffer3
	text " seems"
	line "interested in the"
	cont "campfire."
	done

WildTalkText18:
	text_ram wStringBuffer3
	text " is"
	line "getting drowsy by"
	cont "the fire."
	done

WildTalkText19:
	text_ram wStringBuffer3
	text " is"
	line "very attached to"
	cont "you."
	done

WildTalkText20:
	text_ram wStringBuffer3
	text " rubs"
	line "against your leg."
	done

WildTalkText21:
	text_ram wStringBuffer3
	text " isn't"
	line "used to you yet."
	done

WildTalkText22:
	text_ram wStringBuffer3
	text " is"
	line "listening to the"
	cont "rain."
	done

WildTalkText23:
	text_ram wStringBuffer3
	text " tries"
	line "to catch the"
	cont "snowflakes."
	done

WildTalkText24:
	text_ram wStringBuffer3
	text " has"
	line "sand in its eyes."
	done

WildTalkText25:
	text_ram wStringBuffer3
	text " is"
	line "basking in the"
	cont "sun."
	done

WildTalkText26:
	text_ram wStringBuffer3
	text " is"
	line "trying not to"
	cont "yawn."
	done

WildTalkText27:
	text_ram wStringBuffer3
	text " is"
	line "wide awake."
	done

WildTalkText28:
	text_ram wStringBuffer3
	text " is"
	line "rolling in the"
	cont "grass."
	done

WildTalkText29:
	text_ram wStringBuffer3
	text " heard"
	line "something in the"
	cont "trees."
	done

WildTalkText30:
	text_ram wStringBuffer3
	text " stays"
	line "close to you among"
	cont "the big trees."
	done

WildTalkText31:
	text_ram wStringBuffer3
	text " is"
	line "following its own"
	cont "footprints."
	done

WildTalkText32:
	text_ram wStringBuffer3
	text " is"
	line "leaving tracks in"
	cont "the snow."
	done

WildTalkText33:
	text_ram wStringBuffer3
	text " is"
	line "gazing into the"
	cont "distance."
	done

WildTalkText34:
	text_ram wStringBuffer3
	text " wants"
	line "to run!"
	done

WildTalkText35:
	text_ram wStringBuffer3
	text " has"
	line "mud all over."
	done

WildTalkText36:
	text_ram wStringBuffer3
	text " senses"
	line "that someone is"
	cont "watching."
	done

WildTalkText37:
	text_ram wStringBuffer3
	text " feels"
	line "the ground rumble."
	done

WildTalkText38:
	text_ram wStringBuffer3
	text " is"
	line "listening to its"
	cont "own echo."
	done

WildTalkText39:
	text_ram wStringBuffer3
	text " almost"
	line "slipped on the"
	cont "ice."
	done

WildTalkText40:
	text_ram wStringBuffer3
	text " keeps"
	line "away from the"
	cont "lava."
	done

WildTalkText41:
	text_ram wStringBuffer3
	text " lets"
	line "you warm your"
	cont "hands."
	done

WildTalkText42:
	text_ram wStringBuffer3
	text ""
	line "splashes you!"
	done

WildTalkText43:
	text_ram wStringBuffer3
	text " smells"
	line "like flowers."
	done

WildTalkText44:
	text_ram wStringBuffer3
	text "'s"
	line "sparks tickle!"
	done

WildTalkText45:
	text_ram wStringBuffer3
	text " is"
	line "watching the"
	cont "clouds."
	done

WildTalkText46:
	text_ram wStringBuffer3
	text " tried"
	line "to scare you!"
	done

WildTalkText47:
	text_ram wStringBuffer3
	text " seems"
	line "to know what you"
	cont "are thinking."
	done

WildTalkText48:
	text_ram wStringBuffer3
	text " found"
	line "a tasty leaf."
	done

WildTalkText49:
	text_ram wStringBuffer3
	text " is"
	line "standing as still"
	cont "as a stone."
	done

WildTalkText50:
	text_ram wStringBuffer3
	text " is"
	line "digging a small"
	cont "hole."
	done

WildTalkText51:
	text_ram wStringBuffer3
	text " wants"
	line "a hug. Careful!"
	done

WildTalkText52:
	text_ram wStringBuffer3
	text "'s"
	line "breath is chilly."
	done

WildTalkText53:
	text_ram wStringBuffer3
	text " lets"
	line "out a proud roar."
	done

WildTalkText54:
	text_ram wStringBuffer3
	text " hid"
	line "your hat!"
	done

WildTalkText55:
	text_ram wStringBuffer3
	text " is"
	line "shining in the"
	cont "light."
	done

WildTalkText56:
	text_ram wStringBuffer3
	text " is"
	line "chasing its tail."
	done
