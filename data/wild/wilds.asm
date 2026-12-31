; Wild Pokemon of the generated world, by biome, distance from camp and time of day.
; Those from closer to camp can also appear farther away, so a world doesn't need every
; biome right next to the camp (see engine/overworld/wildencounters.asm).
; To make it worth exploring, each biome has a family of Pokemon that lives nowhere else but there, and in the
; caves in brackets, which are like it:
; - grassland: MEOWTH                       - volcano: CHARMANDER (lava and volcanic cave)
; - forest: PINECO (grassland cave)         - beach: SQUIRTLE
; - desert: SANDSHREW (sandsear cave)       - water and sea floor: HORSEA (sunken ruins)
; - snowfield: TEDDIURSA (ice and icy cave) - primeval cave: OMANYTE, KABUTO
; - highlands: MACHOP (spacious cave)       - acid cave: GRIMER
; - savanna: DODUO
; - deep forest: BULBASAUR
; - swamp: POLIWAG (swampy cave)
; - graveyard: GASTLY
; Those of the islands in the sky are in WildSkyChooseMon. Keep them out of the other lists as well: trees
; (data/wild/wild_auras.asm), guards and fossils (data/wild/wild_harvests.asm), and fishing (.Pond_* in
; data/wild/fish.asm). tools/check_exclusive_mons.py checks them all.
; Pokemon that can only swim, such as LAPRAS, are never on land: water has lists of its own.
; The chance of each slot is in WildsSlotChances. Levels depend on the distance and on the height
; (see engine/overworld/wildencounters.asm). High up in the mountains, there are other Pokemon.

WildsSlotChances:
; running total out of 100
	db 30, 58, 76, 86, 92, 97, 100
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
	db  2, CHANSEY,   4, JUMPLUFF,   4, 0         ; savanna
	db  0, 0,         0, 0,          0, 0         ; deep forest
	db  0, 0,         0, 0,          0, 0         ; swamp
	db  0, 0,         0, 0,          0, 0         ; graveyard
	db  0, 0,         0, 0,          0, 0         ; volcano
	db  9, MARILL,    9, 0,          9, 0         ; beach
	db  9, MARILL,    9, 0,          9, 0         ; water
	db  0, 0,         0, 0,          0, 0         ; sea floor
	db  0, 0,         0, 0,          0, 0         ; cave
	db  0, 0,         0, 0,          0, 0         ; ice cave
	db  0, 0,         0, 0,          0, 0         ; lava cave
	db  0, 0,         0, 0,          0, 0         ; sunken ruins
	db  0, 0,         0, 0,          0, 0         ; spacious cave
	db  0, 0,         0, 0,          0, 0         ; icy cave
	db  0, 0,         0, 0,          0, 0         ; volcanic cave
	db  0, 0,         0, 0,          0, 0         ; grassland cave
	db  0, 0,         0, 0,          0, 0         ; riverbank cave
	db  0, 0,         0, 0,          0, 0         ; sandsear cave
	db  0, 0,         0, 0,          0, 0         ; dazzling cave
	db  0, 0,         0, 0,          0, 0         ; swampy cave
	db  0, 0,         0, 0,          0, 0         ; primeval cave
	db  0, 0,         0, 0,          0, 0         ; acid cave
	db  0, 0,         0, 0,          0, 0         ; primeval lake
	assert_table_length NUM_WILDS_HABITATS

DEF NUM_WILDS_MOUNTAIN_ROWS EQU 3 * 2

WildsMons:
	table_width NUM_WILDS_SLOTS

; grassland
	db PIDGEY, RATTATA, SENTRET, HOPPIP, NIDORAN_F, NIDORAN_M, PICHU ; near, day
	db HOOTHOOT, RATTATA, MEOWTH, NIDORAN_M, NIDORAN_F, SNUBBULL, IGGLYBUFF ; near, night
	db SPEAROW, SKIPLOOM, JIGGLYPUFF, PONYTA, GIRAFARIG, FARFETCH_D, EEVEE ; mid, day
	db NOCTOWL, MEOWTH, RATICATE, DROWZEE, SMEARGLE, DITTO, TOGEPI ; mid, night
	db FEAROW, TAUROS, MILTANK, KANGASKHAN, LICKITUNG, WIGGLYTUFF, SNORLAX ; far, day
	db PERSIAN, HYPNO, GRANBULL, NIDOQUEEN, NIDOKING, PORYGON, SNORLAX ; far, night

; forest
	db CATERPIE, WEEDLE, PINECO, LEDYBA, BELLSPROUT, PARAS, PIKACHU ; near, day
	db SPINARAK, ODDISH, PINECO, VENONAT, PARAS, HOOTHOOT, AIPOM ; near, night
	db BUTTERFREE, EXEGGCUTE, AIPOM, YANMA, STANTLER, SCYTHER, PINSIR ; mid, day
	db ARIADOS, GLOOM, VENOMOTH, MURKROW, STANTLER, HERACROSS, PIKACHU ; mid, night
	db PIDGEOT, TANGELA, FORRETRESS, VILEPLUME, EXEGGUTOR, RAICHU, SCIZOR ; far, day
	db NOCTOWL, VENOMOTH, FORRETRESS, VILEPLUME, MISDREAVUS, ESPEON, ALAKAZAM ; far, night

; desert
	db SANDSHREW, DIGLETT, EKANS, SUNKERN, NATU, PHANPY, DUNSPARCE ; near, day
	db SANDSHREW, ZUBAT, EKANS, CUBONE, DUNSPARCE, DIGLETT, NATU ; near, night
	db NATU, GROWLITHE, VULPIX, PHANPY, SUDOWOODO, VOLTORB, MAGBY ; mid, day
	db HOUNDOUR, CUBONE, SANDSHREW, KOFFING, GLIGAR, WOBBUFFET, ELEKID ; mid, night
	db SANDSLASH, DONPHAN, SUNFLORA, ARCANINE, NINETALES, FLAREON, JOLTEON ; far, day
	db HOUNDOOM, SANDSLASH, MAROWAK, WEEZING, ELECTRODE, PORYGON2, PUPITAR ; far, night

; snowfield
	db SWINUB, TEDDIURSA, SENTRET, PIDGEY, DELIBIRD, SPEAROW, SEEL ; near, day
	db SWINUB, TEDDIURSA, HOOTHOOT, RATTATA, SNEASEL, CLEFFA, TOTODILE ; near, night
	db SWINUB, DELIBIRD, FURRET, TEDDIURSA, GIRAFARIG, MR__MIME, EEVEE ; mid, day
	db SNEASEL, RATICATE, GOLBAT, SWINUB, CLEFAIRY, MR__MIME, ABRA ; mid, night
	db URSARING, PILOSWINE, SNEASEL, DELIBIRD, SLOWKING, STEELIX, DEWGONG ; far, day
	db SNEASEL, URSARING, PILOSWINE, NOCTOWL, CLEFABLE, LARVITAR, ALAKAZAM ; far, night

; highlands
	db GEODUDE, SPEAROW, MACHOP, MANKEY, DIGLETT, TYROGUE, RHYHORN ; near, day
	db GEODUDE, ZUBAT, MACHOP, CLEFFA, DIGLETT, TYROGUE, ABRA ; near, night
	db GEODUDE, MACHOP, ONIX, GRAVELER, SLUGMA, RHYHORN, SHUCKLE ; mid, day
	db GOLBAT, GEODUDE, ONIX, MACHOP, SLUGMA, ABRA, LARVITAR ; mid, night
	db GRAVELER, FEAROW, SKARMORY, MACHOKE, ONIX, MACHAMP, PUPITAR ; far, day
	db GOLBAT, GRAVELER, RHYDON, MACHOKE, STEELIX, GOLEM, LARVITAR ; far, night

; savanna
	db DODUO, SENTRET, PONYTA, SPEAROW, HOPPIP, PHANPY, EEVEE ; near, day
	db RATTATA, DROWZEE, DODUO, EKANS, MANKEY, ODDISH, EEVEE ; near, night
	db DODUO, PONYTA, GIRAFARIG, MILTANK, TAUROS, SCYTHER, KANGASKHAN ; mid, day
	db DROWZEE, AIPOM, RHYHORN, YANMA, GIRAFARIG, PINSIR, KANGASKHAN ; mid, night
	db TAUROS, MILTANK, DODRIO, RAPIDASH, GIRAFARIG, RHYDON, KANGASKHAN ; far, day
	db HYPNO, ARBOK, PRIMEAPE, RHYDON, PINSIR, DONPHAN, UMBREON ; far, night

; deep forest
	db NIDORAN_F, NIDORAN_M, BULBASAUR, VULPIX, GROWLITHE, PARAS, EXEGGCUTE ; near, day
	db ZUBAT, MURKROW, BULBASAUR, HOUNDOUR, NIDORAN_F, NIDORAN_M, SCYTHER ; near, night
	db NIDORINA, NIDORINO, VULPIX, IVYSAUR, GROWLITHE, TANGELA, SCYTHER ; mid, day
	db GOLBAT, MURKROW, HOUNDOUR, IVYSAUR, NIDORINA, NIDORINO, HERACROSS ; mid, night
	db NIDOQUEEN, NIDOKING, PINSIR, NINETALES, ARCANINE, VILEPLUME, VENUSAUR ; far, day
	db GOLBAT, MURKROW, HOUNDOOM, NOCTOWL, NIDOQUEEN, NIDOKING, VENUSAUR ; far, night

; swamp
	db WOOPER, POLIWAG, PARAS, EKANS, LEDYBA, SLOWPOKE, YANMA ; near, day
	db WOOPER, ZUBAT, POLIWAG, ODDISH, SPINARAK, PARAS, PICHU ; near, night
	db POLIWAG, SLOWPOKE, YANMA, FARFETCH_D, EXEGGCUTE, QUAGSIRE, PIKACHU ; mid, day
	db WOOPER, MURKROW, GLOOM, ARIADOS, POLIWAG, QUAGSIRE, POLIWHIRL ; mid, night
	db POLIWHIRL, PARASECT, ARBOK, SLOWBRO, YANMA, POLITOED, RAICHU ; far, day
	db QUAGSIRE, MURKROW, NOCTOWL, ARIADOS, ARBOK, POLIWRATH, SLOWKING ; far, night

; graveyard
	db CUBONE, GASTLY, ZUBAT, HOOTHOOT, SPINARAK, HOUNDOUR, MISDREAVUS ; near, day
	db GASTLY, CUBONE, HOOTHOOT, ZUBAT, MURKROW, HOUNDOUR, MISDREAVUS ; near, night
	db CUBONE, GASTLY, SPINARAK, HOUNDOUR, GOLBAT, MISDREAVUS, HAUNTER ; mid, day
	db GASTLY, MURKROW, CUBONE, MISDREAVUS, NOCTOWL, HAUNTER, SNEASEL ; mid, night
	db MAROWAK, HAUNTER, ARIADOS, HOUNDOOM, GOLBAT, MISDREAVUS, GENGAR ; far, day
	db HAUNTER, MISDREAVUS, MURKROW, MAROWAK, NOCTOWL, HOUNDOOM, GENGAR ; far, night

; volcano
	db SLUGMA, GEODUDE, CHARMANDER, DIGLETT, KOFFING, CUBONE, MAGBY ; near, day
	db SLUGMA, KOFFING, CHARMANDER, GEODUDE, CUBONE, DIGLETT, MAGBY ; near, night
	db SLUGMA, GEODUDE, KOFFING, MAGMAR, GROWLITHE, ONIX, CHARMELEON ; mid, day
	db KOFFING, SLUGMA, CUBONE, HOUNDOUR, MAGMAR, GRAVELER, CHARMELEON ; mid, night
	db MAGCARGO, GRAVELER, MAGMAR, WEEZING, ARCANINE, FLAREON, CHARIZARD ; far, day
	db MAGCARGO, WEEZING, MAROWAK, HOUNDOOM, GOLEM, MAGMAR, CHARIZARD ; far, night

; beach
	db KRABBY, WOOPER, SQUIRTLE, PSYDUCK, SHELLDER, SLOWPOKE, STARYU ; near, day
	db KRABBY, WOOPER, SQUIRTLE, SLOWPOKE, STARYU, PSYDUCK, TOTODILE ; near, night
	db KRABBY, PSYDUCK, SLOWPOKE, STARYU, AZUMARILL, CORSOLA, SQUIRTLE ; mid, day
	db KRABBY, SLOWPOKE, SHELLDER, QUAGSIRE, STARYU, CORSOLA, TOTODILE ; mid, night
	db KINGLER, GOLDUCK, SLOWBRO, AZUMARILL, OCTILLERY, WARTORTLE, BLASTOISE ; far, day
	db KINGLER, QUAGSIRE, SLOWBRO, STARMIE, OCTILLERY, CROCONAW, FERALIGATR ; far, night

; water
	db MAGIKARP, GOLDEEN, HORSEA, PSYDUCK, KRABBY, WOOPER, REMORAID ; near, day
	db MAGIKARP, GOLDEEN, HORSEA, WOOPER, SLOWPOKE, KRABBY, CHINCHOU ; near, night
	db TENTACOOL, PSYDUCK, SEEL, SHELLDER, STARYU, CORSOLA, HORSEA ; mid, day
	db TENTACOOL, CHINCHOU, KRABBY, STARYU, QWILFISH, SHELLDER, REMORAID ; mid, night
	db TENTACRUEL, GOLDUCK, SEADRA, MANTINE, LAPRAS, KINGDRA, VAPOREON ; far, day
	db LANTURN, QUAGSIRE, CLOYSTER, STARMIE, SEADRA, GYARADOS, LAPRAS ; far, night

; sea floor
	db HORSEA, SHELLDER, STARYU, CHINCHOU, REMORAID, QWILFISH, CORSOLA ; near, day
	db CHINCHOU, STARYU, TENTACOOL, SHELLDER, KRABBY, HORSEA, QWILFISH ; near, night
	db HORSEA, CORSOLA, SEEL, SEAKING, STARYU, MANTINE, REMORAID ; mid, day
	db CHINCHOU, SHELLDER, QWILFISH, KINGLER, REMORAID, STARMIE, OCTILLERY ; mid, night
	db SEADRA, MANTINE, OCTILLERY, DEWGONG, CORSOLA, GYARADOS, LAPRAS ; far, day
	db LANTURN, CLOYSTER, STARMIE, TENTACRUEL, KINGLER, KINGDRA, LAPRAS ; far, night

; Dungeons have floors instead of distances. The rarest Pokemon are at the bottom.

; cave
	db ZUBAT, GEODUDE, ONIX, DIGLETT, RHYHORN, DUNSPARCE, CLEFAIRY ; floor 1, day
	db ZUBAT, GEODUDE, DIGLETT, PARAS, CUBONE, DUNSPARCE, CLEFAIRY ; floor 1, night
	ds NUM_WILDS_SLOTS * 2 ; the underground is there
	db GRAVELER, GOLBAT, ONIX, RHYDON, STEELIX, PUPITAR, CLEFABLE ; floor 3, day
	db GRAVELER, GOLBAT, ONIX, WOBBUFFET, STEELIX, PUPITAR, CLEFABLE ; floor 3, night

; ice cave
	db SWINUB, ZUBAT, TEDDIURSA, SEEL, DELIBIRD, GEODUDE, SHELLDER ; floor 1, day
	db SWINUB, ZUBAT, TEDDIURSA, SNEASEL, SEEL, GEODUDE, SHELLDER ; floor 1, night
	ds NUM_WILDS_SLOTS * 2 ; the underground is there
	db PILOSWINE, URSARING, GOLBAT, DEWGONG, SNEASEL, CLOYSTER, STEELIX ; floor 3, day
	db PILOSWINE, SNEASEL, GOLBAT, URSARING, DEWGONG, CLOYSTER, STEELIX ; floor 3, night

; lava cave
	db SLUGMA, GEODUDE, KOFFING, DIGLETT, VULPIX, MAGBY, CHARMANDER ; floor 1, day
	db SLUGMA, ZUBAT, KOFFING, HOUNDOUR, CUBONE, MAGBY, CHARMANDER ; floor 1, night
	ds NUM_WILDS_SLOTS * 2 ; the underground is there
	db MAGCARGO, WEEZING, MAGMAR, GRAVELER, RHYDON, RAPIDASH, CHARIZARD ; floor 3, day
	db MAGCARGO, WEEZING, MAGMAR, HOUNDOOM, MAROWAK, GOLEM, CHARIZARD ; floor 3, night

; sunken ruins
	db CHINCHOU, STARYU, HORSEA, SHELLDER, REMORAID, CORSOLA, SEEL ; floor 1, day
	db CHINCHOU, STARYU, TENTACOOL, SHELLDER, QWILFISH, CORSOLA, KRABBY ; floor 1, night
	db CHINCHOU, QWILFISH, SEADRA, TENTACRUEL, OCTILLERY, SEAKING, STARMIE ; floor 2, day
	db CHINCHOU, STARMIE, QWILFISH, TENTACRUEL, OCTILLERY, MANTINE, SEADRA ; floor 2, night
	db LANTURN, SEADRA, STARMIE, MANTINE, GYARADOS, LAPRAS, KINGDRA ; floor 3, day
	db LANTURN, TENTACRUEL, STARMIE, CLOYSTER, GYARADOS, LAPRAS, KINGDRA ; floor 3, night

; The rooms of the underground have distances again, but the last one is for giant caverns. These
; are mostly the Pokemon of the hideaways in Pokemon Brilliant Diamond and Shining Pearl.

; spacious cave (UNDERGROUND_ROCK)
	db ZUBAT, GEODUDE, MACHOP, SENTRET, ONIX, VOLTORB, TYROGUE ; near, day
	db ZUBAT, GEODUDE, VENONAT, HOOTHOOT, MACHOP, VOLTORB, LICKITUNG ; near, night
	db GRAVELER, MACHOKE, GOLBAT, RHYHORN, ONIX, MILTANK, TYROGUE ; far, day
	db GOLBAT, GRAVELER, VENOMOTH, MACHOKE, MURKROW, RHYHORN, LICKITUNG ; far, night
	db GRAVELER, MACHOKE, RHYDON, ONIX, MACHAMP, STEELIX, SNORLAX ; cavern, day
	db GOLBAT, GRAVELER, RHYDON, ELECTRODE, MACHAMP, STEELIX, SNORLAX ; cavern, night

; icy cave (UNDERGROUND_ICE)
	db SWINUB, SEEL, DELIBIRD, SNEASEL, TEDDIURSA, SHELLDER, ELEKID ; near, day
	db SWINUB, SEEL, SNEASEL, TEDDIURSA, STARYU, SHELLDER, ELEKID ; near, night
	db SWINUB, SEEL, DELIBIRD, TEDDIURSA, MR__MIME, DEWGONG, PILOSWINE ; far, day
	db SWINUB, SNEASEL, SEEL, TEDDIURSA, DEWGONG, MR__MIME, PILOSWINE ; far, night
	db PILOSWINE, DEWGONG, DELIBIRD, SNEASEL, ELECTABUZZ, CLOYSTER, URSARING ; cavern, day
	db PILOSWINE, SNEASEL, DELIBIRD, DEWGONG, CLOYSTER, ELECTABUZZ, URSARING ; cavern, night

; volcanic cave (UNDERGROUND_LAVA)
	db SLUGMA, GEODUDE, PONYTA, GROWLITHE, VULPIX, MAGBY, CHARMANDER ; near, day
	db SLUGMA, GEODUDE, HOUNDOUR, KOFFING, VULPIX, MAGBY, CHARMANDER ; near, night
	db SLUGMA, GRAVELER, PONYTA, GROWLITHE, MAGMAR, ONIX, CHARMELEON ; far, day
	db SLUGMA, HOUNDOUR, GRAVELER, KOFFING, MAGMAR, MAROWAK, CHARMELEON ; far, night
	db MAGCARGO, GRAVELER, RAPIDASH, MAGMAR, ARCANINE, NINETALES, CHARIZARD ; cavern, day
	db MAGCARGO, HOUNDOOM, MAGMAR, WEEZING, MAROWAK, GOLEM, CHARIZARD ; cavern, night

; grassland cave (UNDERGROUND_JUNGLE)
	db CATERPIE, WEEDLE, HOPPIP, BELLSPROUT, PARAS, PINECO, LEDYBA ; near, day
	db ODDISH, VENONAT, SPINARAK, ZUBAT, PARAS, PINECO, YANMA ; near, night
	db SKIPLOOM, WEEPINBELL, NIDORINA, NIDORINO, TANGELA, SCYTHER, PINSIR ; far, day
	db GLOOM, VENOMOTH, ARIADOS, MURKROW, PARASECT, PINECO, SCYTHER ; far, night
	db VICTREEBEL, BUTTERFREE, FORRETRESS, TAUROS, SCYTHER, PINSIR, EXEGGUTOR ; cavern, day
	db VILEPLUME, VENOMOTH, ARIADOS, PARASECT, FORRETRESS, HERACROSS, EXEGGUTOR ; cavern, night

; riverbank cave (UNDERGROUND_SPRING)
	db PSYDUCK, SHELLDER, WOOPER, KRABBY, SLOWPOKE, CORSOLA, STARYU ; near, day
	db WOOPER, PSYDUCK, SLOWPOKE, KRABBY, STARYU, SHELLDER, TOTODILE ; near, night
	db GOLDUCK, PSYDUCK, SLOWPOKE, STARYU, CORSOLA, FARFETCH_D, AZUMARILL ; far, day
	db QUAGSIRE, GOLDUCK, SLOWPOKE, STARYU, LEDIAN, TOGEPI, SLOWKING ; far, night
	db GOLDUCK, QUAGSIRE, SLOWBRO, STARMIE, AZUMARILL, VAPOREON, FERALIGATR ; cavern, day
	db QUAGSIRE, SLOWBRO, STARMIE, OCTILLERY, GOLDUCK, VAPOREON, FERALIGATR ; cavern, night

; sandsear cave (UNDERGROUND_DESERT)
	db SANDSHREW, GEODUDE, PHANPY, CUBONE, RHYHORN, SHUCKLE, LARVITAR ; near, day
	db SANDSHREW, CUBONE, GEODUDE, GLIGAR, ONIX, DIGLETT, LARVITAR ; near, night
	db SANDSLASH, ONIX, GRAVELER, PHANPY, GLIGAR, SHUCKLE, LARVITAR ; far, day
	db SANDSLASH, CUBONE, ONIX, GLIGAR, DUGTRIO, SHUCKLE, LARVITAR ; far, night
	db DONPHAN, RHYDON, SANDSLASH, GOLEM, STEELIX, TAUROS, PUPITAR ; cavern, day
	db MAROWAK, SANDSLASH, GLIGAR, RHYDON, DUGTRIO, STEELIX, PUPITAR ; cavern, night

; dazzling cave (UNDERGROUND_CRYSTAL)
	db NATU, DROWZEE, SLOWPOKE, CLEFAIRY, DITTO, SNUBBULL, TOGEPI ; near, day
	db CLEFAIRY, DROWZEE, MISDREAVUS, NATU, DITTO, SNUBBULL, ELEKID ; near, night
	db DROWZEE, GIRAFARIG, WOBBUFFET, NATU, DITTO, MR__MIME, TOGEPI ; far, day
	db DROWZEE, MISDREAVUS, WOBBUFFET, KADABRA, DITTO, MR__MIME, CLEFAIRY ; far, night
	db XATU, HYPNO, GIRAFARIG, KADABRA, DITTO, GRANBULL, TOGETIC ; cavern, day
	db XATU, MISDREAVUS, KADABRA, HYPNO, DITTO, HOUNDOOM, ALAKAZAM ; cavern, night

; swampy cave (UNDERGROUND_SWAMP)
	db WOOPER, PARAS, EKANS, BELLSPROUT, TANGELA, POLIWAG, YANMA ; near, day
	db ZUBAT, WOOPER, ODDISH, VENONAT, POLIWAG, KOFFING, SPINARAK ; near, night
	db QUAGSIRE, PARASECT, TANGELA, POLIWHIRL, EXEGGCUTE, ARBOK, LICKITUNG ; far, day
	db QUAGSIRE, GOLBAT, GLOOM, POLIWHIRL, WEEZING, GLIGAR, LICKITUNG ; far, night
	db TANGELA, ARBOK, PARASECT, VICTREEBEL, POLITOED, EXEGGUTOR, NIDOQUEEN ; cavern, day
	db QUAGSIRE, WEEZING, GOLBAT, VILEPLUME, ARIADOS, CROBAT, NIDOKING ; cavern, night

; primeval cave (UNDERGROUND_PRIMAL): fossil Pokemon that never died out. They aren't anywhere
; else. All of it is a cavern.
	ds 4 * NUM_WILDS_SLOTS ; near and far
	db OMANYTE, KABUTO, YANMA, TANGELA, AERODACTYL, KABUTOPS, OMASTAR ; day
	db KABUTO, OMANYTE, EXEGGCUTE, TANGELA, KABUTOPS, AERODACTYL, OMASTAR ; night

; acid cave (UNDERGROUND_ACID)
	db GRIMER, EKANS, NIDORAN_M, NIDORAN_F, KOFFING, SLUGMA, VOLTORB ; near, day
	db GRIMER, ZUBAT, KOFFING, VENONAT, SPINARAK, EKANS, VOLTORB ; near, night
	db GRIMER, KOFFING, NIDORINO, NIDORINA, ARBOK, ELECTRODE, SHUCKLE ; far, day
	db KOFFING, GOLBAT, GRIMER, VENOMOTH, WEEZING, ARBOK, GLIGAR ; far, night
	db MUK, WEEZING, ARBOK, NIDOKING, NIDOQUEEN, ELECTRODE, SHUCKLE ; cavern, day
	db WEEZING, MUK, GOLBAT, ARBOK, VENOMOTH, CROBAT, ELECTRODE ; cavern, night

; the lakes of the primeval cave (BIOME_PRIMAL_WATER)
	ds 4 * NUM_WILDS_SLOTS ; near and far
	db OMANYTE, KABUTO, MAGIKARP, OMASTAR, KABUTOPS, GYARADOS, LAPRAS ; day
	db KABUTO, OMANYTE, MAGIKARP, KABUTOPS, OMASTAR, GYARADOS, LAPRAS ; night

; The mountains. These rows come after those of the habitats.
; snowfield, and the summits of the highlands
	db SWINUB, DELIBIRD, TEDDIURSA, FEAROW, SNEASEL, PILOSWINE, SKARMORY ; middle, day
	db SWINUB, SNEASEL, TEDDIURSA, GOLBAT, CLEFAIRY, PILOSWINE, LARVITAR ; middle, night
	db SKARMORY, PILOSWINE, DELIBIRD, SNEASEL, URSARING, LARVITAR, STEELIX ; high, day
	db SNEASEL, PILOSWINE, CLEFAIRY, URSARING, LARVITAR, CLEFABLE, PUPITAR ; high, night
; highlands
	db GEODUDE, SPEAROW, GLIGAR, MACHOP, ONIX, SKARMORY, LARVITAR ; middle, day
	db GEODUDE, ZUBAT, GLIGAR, CLEFAIRY, ONIX, LARVITAR, SNEASEL ; middle, night
	db SKARMORY, FEAROW, GRAVELER, GLIGAR, LARVITAR, STEELIX, PUPITAR ; high, day
	db GLIGAR, GRAVELER, GOLBAT, CLEFAIRY, LARVITAR, STEELIX, PUPITAR ; high, night
; volcano
	db SLUGMA, GROWLITHE, KOFFING, GEODUDE, MAGMAR, PONYTA, CHARMELEON ; middle, day
	db SLUGMA, HOUNDOUR, KOFFING, GEODUDE, MAGMAR, CUBONE, CHARMELEON ; middle, night
	db MAGCARGO, MAGMAR, RAPIDASH, GRAVELER, SKARMORY, LARVITAR, CHARIZARD ; high, day
	db MAGCARGO, HOUNDOOM, MAGMAR, WEEZING, LARVITAR, PUPITAR, CHARIZARD ; high, night
	assert_table_length (NUM_WILDS_HABITATS * NUM_WILDS_RINGS + NUM_WILDS_MOUNTAIN_ROWS) * 2

WildsMountainRows:
; the rows for each kind of mountain: middle, high
for n, NUM_WILDS_MOUNTAIN_ROWS
	db NUM_WILDS_HABITATS * NUM_WILDS_RINGS + n
endr
