; Wild Pokemon of the generated world, by biome, distance from camp and time of day.
; The chance of each slot is in WildsSlotChances. Levels depend on distance alone
; (see ChooseWildsEncounter in engine/overworld/wildgen.asm).

WildsSlotChances:
; running total out of 100
	db 30, 60, 80, 90, 95, 99, 100
	assert @ - WildsSlotChances == NUM_WILDS_SLOTS

WildsFriendlyMons:
; Friendly Pokemon are as common as in PokeWilds, whatever the distance and time of day.
; Its wilds_data.asm files list each Pokemon once or more per biome: Chansey is 1 of 49 in
; the savanna, and Marill 1 of 11 on the beach. Jumpluff and Bellossom have no biomes of
; their own, so they get those of Hoppip and Oddish: 1 of 49 in the savanna, and 1 of 18
; in the forest.
	table_width NUM_WILDS_FRIENDLY_SLOTS * 2
	; running total out of 100, species
	db  2, CHANSEY,   4, JUMPLUFF,   6, BELLOSSOM ; grassland
	db  6, JUMPLUFF, 12, BELLOSSOM, 12, 0         ; forest
	db  0, 0,         0, 0,          0, 0         ; desert
	db  0, 0,         0, 0,          0, 0         ; snowfield
	db  0, 0,         0, 0,          0, 0         ; highlands
	db  9, MARILL,    9, 0,          9, 0         ; beach
	db  9, MARILL,    9, 0,          9, 0         ; water
	db  0, 0,         0, 0,          0, 0         ; sea floor
	assert_table_length NUM_WILDS_HABITATS

WildsMons:
	table_width NUM_WILDS_SLOTS

; grassland
	db PIDGEY, RATTATA, SENTRET, HOPPIP, NIDORAN_F, NIDORAN_M, PICHU ; near, day
	db HOOTHOOT, RATTATA, MEOWTH, NIDORAN_M, NIDORAN_F, SNUBBULL, IGGLYBUFF ; near, night
	db SPEAROW, MAREEP, DODUO, PONYTA, GIRAFARIG, FARFETCH_D, EEVEE ; mid, day
	db NOCTOWL, MEOWTH, MAREEP, DROWZEE, SMEARGLE, DITTO, TOGEPI ; mid, night
	db DODRIO, TAUROS, MILTANK, KANGASKHAN, LICKITUNG, WIGGLYTUFF, SNORLAX ; far, day
	db PERSIAN, HYPNO, GRANBULL, NIDOQUEEN, NIDOKING, PORYGON, SNORLAX ; far, night

; forest
	db CATERPIE, WEEDLE, LEDYBA, BELLSPROUT, PARAS, PINECO, BULBASAUR ; near, day
	db SPINARAK, ODDISH, VENONAT, PARAS, HOOTHOOT, PINECO, CHIKORITA ; near, night
	db BUTTERFREE, EXEGGCUTE, AIPOM, YANMA, STANTLER, SCYTHER, PINSIR ; mid, day
	db ARIADOS, GLOOM, GASTLY, MURKROW, STANTLER, HERACROSS, PIKACHU ; mid, night
	db PIDGEOT, TANGELA, VICTREEBEL, VILEPLUME, EXEGGUTOR, RAICHU, SCIZOR ; far, day
	db HAUNTER, VENOMOTH, VILEPLUME, MISDREAVUS, GENGAR, ESPEON, ALAKAZAM ; far, night

; desert
	db SANDSHREW, DIGLETT, EKANS, SUNKERN, NATU, PHANPY, CHARMANDER ; near, day
	db SANDSHREW, ZUBAT, EKANS, CUBONE, DUNSPARCE, DIGLETT, CYNDAQUIL ; near, night
	db NATU, GROWLITHE, VULPIX, PHANPY, SUDOWOODO, VOLTORB, MAGBY ; mid, day
	db HOUNDOUR, CUBONE, GRIMER, KOFFING, GLIGAR, WOBBUFFET, ELEKID ; mid, night
	db SANDSLASH, DONPHAN, SUNFLORA, ARCANINE, NINETALES, FLAREON, JOLTEON ; far, day
	db HOUNDOOM, MUK, MAROWAK, WEEZING, ELECTRODE, PORYGON2, KABUTO ; far, night

; snowfield
	db SWINUB, SENTRET, PIDGEY, TEDDIURSA, SMOOCHUM, SPEAROW, SQUIRTLE ; near, day
	db SWINUB, HOOTHOOT, RATTATA, TEDDIURSA, SMOOCHUM, CLEFFA, TOTODILE ; near, night
	db SWINUB, DELIBIRD, FURRET, TEDDIURSA, GIRAFARIG, MR__MIME, EEVEE ; mid, day
	db SNEASEL, RATICATE, GOLBAT, SWINUB, CLEFAIRY, MR__MIME, ABRA ; mid, night
	db URSARING, SKARMORY, JYNX, DELIBIRD, SLOWKING, STEELIX, LAPRAS ; far, day
	db SNEASEL, URSARING, JYNX, NOCTOWL, CLEFABLE, UMBREON, ALAKAZAM ; far, night

; highlands
	db GEODUDE, SPEAROW, MANKEY, MACHOP, DIGLETT, TYROGUE, RHYHORN ; near, day
	db GEODUDE, ZUBAT, MACHOP, CLEFFA, DIGLETT, TYROGUE, ABRA ; near, night
	db GEODUDE, MACHOP, ONIX, MAGNEMITE, SLUGMA, RHYHORN, SHUCKLE ; mid, day
	db GOLBAT, GEODUDE, ONIX, MAGNEMITE, SLUGMA, ABRA, LARVITAR ; mid, night
	db GRAVELER, FEAROW, PRIMEAPE, MACHOKE, MAGNETON, MACHAMP, AERODACTYL ; far, day
	db GOLBAT, GRAVELER, RHYHORN, MACHOKE, STEELIX, GOLEM, LARVITAR ; far, night

; beach
	db KRABBY, WOOPER, PSYDUCK, SHELLDER, SLOWPOKE, STARYU, SQUIRTLE ; near, day
	db KRABBY, WOOPER, SLOWPOKE, STARYU, PSYDUCK, SHELLDER, TOTODILE ; near, night
	db KRABBY, PSYDUCK, SLOWPOKE, STARYU, AZUMARILL, CORSOLA, SQUIRTLE ; mid, day
	db KRABBY, SLOWPOKE, SHELLDER, QUAGSIRE, STARYU, CORSOLA, TOTODILE ; mid, night
	db KINGLER, GOLDUCK, SLOWBRO, AZUMARILL, OCTILLERY, WARTORTLE, BLASTOISE ; far, day
	db KINGLER, QUAGSIRE, SLOWBRO, STARMIE, OCTILLERY, CROCONAW, FERALIGATR ; far, night

; water
	db MAGIKARP, POLIWAG, GOLDEEN, PSYDUCK, KRABBY, WOOPER, HORSEA ; near, day
	db MAGIKARP, POLIWAG, WOOPER, SLOWPOKE, KRABBY, REMORAID, DRATINI ; near, night
	db TENTACOOL, PSYDUCK, SEEL, SHELLDER, STARYU, CORSOLA, OMANYTE ; mid, day
	db TENTACOOL, CHINCHOU, KRABBY, STARYU, QWILFISH, SHELLDER, KABUTO ; mid, night
	db TENTACRUEL, GOLDUCK, SEADRA, MANTINE, POLITOED, KINGDRA, VAPOREON ; far, day
	db LANTURN, QUAGSIRE, CLOYSTER, STARMIE, POLIWRATH, DRAGONAIR, LAPRAS ; far, night

; sea floor
	db HORSEA, SHELLDER, STARYU, CHINCHOU, REMORAID, QWILFISH, CORSOLA ; near, day
	db CHINCHOU, STARYU, TENTACOOL, SHELLDER, KRABBY, HORSEA, OMANYTE ; near, night
	db HORSEA, CORSOLA, SEEL, SEAKING, STARYU, MANTINE, OMANYTE ; mid, day
	db CHINCHOU, SHELLDER, QWILFISH, KINGLER, REMORAID, STARMIE, KABUTO ; mid, night
	db SEADRA, MANTINE, OCTILLERY, DEWGONG, CORSOLA, GYARADOS, OMASTAR ; far, day
	db LANTURN, CLOYSTER, STARMIE, TENTACRUEL, KINGLER, KINGDRA, KABUTOPS ; far, night
	assert_table_length NUM_WILDS_HABITATS * NUM_WILDS_RINGS * 2
