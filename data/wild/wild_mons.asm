; The behavior and palette of visible wild Pokemon (see engine/overworld/wildmons_visible.asm).

; ALWAYS_FRIENDLY: joins the player when talked to. These are the ones whose aggression
; level is 0 in PokeWilds.
; CAN_BE_STARTER: not evolved, and knows a damaging move at level 5.
; GLOWS_AT_NIGHT: lights up its surroundings (see engine/overworld/wildlight.asm).
WildMonAttributes:
	table_width 1
	db MOOD_SHY        | WILD_MON_GREEN  << 2 | CAN_BE_STARTER                   ; BULBASAUR
	db MOOD_CALM       | WILD_MON_GREEN  << 2                                    ; IVYSAUR
	db MOOD_CALM       | WILD_MON_GREEN  << 2                                    ; VENUSAUR
	db MOOD_SHY        | WILD_MON_RED    << 2 | CAN_BE_STARTER | GLOWS_AT_NIGHT  ; CHARMANDER
	db MOOD_CALM       | WILD_MON_RED    << 2 | GLOWS_AT_NIGHT                   ; CHARMELEON
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2 | GLOWS_AT_NIGHT                   ; CHARIZARD
	db MOOD_SHY        | WILD_MON_BLUE   << 2 | CAN_BE_STARTER                   ; SQUIRTLE
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; WARTORTLE
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; BLASTOISE
	db MOOD_SHY        | WILD_MON_GREEN  << 2 | CAN_BE_STARTER                   ; CATERPIE
	db MOOD_SHY        | WILD_MON_GREEN  << 2                                    ; METAPOD
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; BUTTERFREE
	db MOOD_SHY        | WILD_MON_RED    << 2                                    ; WEEDLE
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; KAKUNA
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                                    ; BEEDRILL
	db MOOD_SHY        | WILD_MON_BROWN  << 2 | CAN_BE_STARTER                   ; PIDGEY
	db MOOD_CALM       | WILD_MON_BROWN  << 2                                    ; PIDGEOTTO
	db MOOD_CALM       | WILD_MON_BROWN  << 2                                    ; PIDGEOT
	db MOOD_SHY        | WILD_MON_PINK   << 2 | CAN_BE_STARTER                   ; RATTATA
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; RATICATE
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2 | CAN_BE_STARTER                   ; SPEAROW
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; FEAROW
	db MOOD_AGGRESSIVE | WILD_MON_PINK   << 2                                    ; EKANS
	db MOOD_AGGRESSIVE | WILD_MON_PINK   << 2                                    ; ARBOK
	db MOOD_SHY        | WILD_MON_RED    << 2 | GLOWS_AT_NIGHT                   ; PIKACHU
	db MOOD_CALM       | WILD_MON_RED    << 2 | GLOWS_AT_NIGHT                   ; RAICHU
	db MOOD_SHY        | WILD_MON_BROWN  << 2 | CAN_BE_STARTER                   ; SANDSHREW
	db MOOD_CALM       | WILD_MON_BROWN  << 2                                    ; SANDSLASH
	db MOOD_SHY        | WILD_MON_BLUE   << 2 | CAN_BE_STARTER                   ; NIDORAN_F
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; NIDORINA
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; NIDOQUEEN
	db MOOD_SHY        | WILD_MON_PINK   << 2 | CAN_BE_STARTER                   ; NIDORAN_M
	db MOOD_AGGRESSIVE | WILD_MON_PINK   << 2                                    ; NIDORINO
	db MOOD_AGGRESSIVE | WILD_MON_PINK   << 2                                    ; NIDOKING
	db MOOD_SHY        | WILD_MON_RED    << 2                                    ; CLEFAIRY
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; CLEFABLE
	db MOOD_SHY        | WILD_MON_RED    << 2 | CAN_BE_STARTER | GLOWS_AT_NIGHT  ; VULPIX
	db MOOD_CALM       | WILD_MON_RED    << 2 | GLOWS_AT_NIGHT                   ; NINETALES
	db MOOD_SHY        | WILD_MON_BLUE   << 2                                    ; JIGGLYPUFF
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; WIGGLYTUFF
	db MOOD_SHY        | WILD_MON_BLUE   << 2 | CAN_BE_STARTER                   ; ZUBAT
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; GOLBAT
	db MOOD_SHY        | WILD_MON_GREEN  << 2 | CAN_BE_STARTER                   ; ODDISH
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; GLOOM
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; VILEPLUME
	db MOOD_CALM       | WILD_MON_RED    << 2 | CAN_BE_STARTER                   ; PARAS
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                                    ; PARASECT
	db MOOD_CALM       | WILD_MON_PINK   << 2 | CAN_BE_STARTER                   ; VENONAT
	db MOOD_AGGRESSIVE | WILD_MON_PINK   << 2                                    ; VENOMOTH
	db MOOD_SHY        | WILD_MON_BROWN  << 2 | CAN_BE_STARTER                   ; DIGLETT
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; DUGTRIO
	db MOOD_SHY        | WILD_MON_BROWN  << 2 | CAN_BE_STARTER                   ; MEOWTH
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                                    ; PERSIAN
	db MOOD_SHY        | WILD_MON_RED    << 2 | CAN_BE_STARTER                   ; PSYDUCK
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; GOLDUCK
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2 | CAN_BE_STARTER                   ; MANKEY
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; PRIMEAPE
	db MOOD_CALM       | WILD_MON_RED    << 2 | CAN_BE_STARTER | GLOWS_AT_NIGHT  ; GROWLITHE
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2 | GLOWS_AT_NIGHT                   ; ARCANINE
	db MOOD_SHY        | WILD_MON_RED    << 2 | CAN_BE_STARTER                   ; POLIWAG
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; POLIWHIRL
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; POLIWRATH
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; ABRA
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; KADABRA
	db MOOD_CALM       | WILD_MON_BROWN  << 2                                    ; ALAKAZAM
	db MOOD_CALM       | WILD_MON_BLUE   << 2 | CAN_BE_STARTER                   ; MACHOP
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; MACHOKE
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; MACHAMP
	db MOOD_CALM       | WILD_MON_GREEN  << 2 | CAN_BE_STARTER                   ; BELLSPROUT
	db MOOD_CALM       | WILD_MON_GREEN  << 2                                    ; WEEPINBELL
	db MOOD_AGGRESSIVE | WILD_MON_GREEN  << 2                                    ; VICTREEBEL
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; TENTACOOL
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; TENTACRUEL
	db MOOD_CALM       | WILD_MON_GRAY   << 2 | CAN_BE_STARTER                   ; GEODUDE
	db MOOD_AGGRESSIVE | WILD_MON_GRAY   << 2                                    ; GRAVELER
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; GOLEM
	db MOOD_SHY        | WILD_MON_RED    << 2 | CAN_BE_STARTER | GLOWS_AT_NIGHT  ; PONYTA
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2 | GLOWS_AT_NIGHT                   ; RAPIDASH
	db MOOD_CALM       | WILD_MON_PINK   << 2 | CAN_BE_STARTER                   ; SLOWPOKE
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; SLOWBRO
	db MOOD_SHY        | WILD_MON_BLUE   << 2 | CAN_BE_STARTER                   ; MAGNEMITE
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; MAGNETON
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2 | CAN_BE_STARTER                   ; FARFETCH_D
	db MOOD_SHY        | WILD_MON_BROWN  << 2 | CAN_BE_STARTER                   ; DODUO
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; DODRIO
	db MOOD_CALM       | WILD_MON_BROWN  << 2 | CAN_BE_STARTER                   ; SEEL
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; DEWGONG
	db MOOD_CALM       | WILD_MON_PINK   << 2 | CAN_BE_STARTER                   ; GRIMER
	db MOOD_AGGRESSIVE | WILD_MON_PINK   << 2                                    ; MUK
	db MOOD_CALM       | WILD_MON_BLUE   << 2 | CAN_BE_STARTER                   ; SHELLDER
	db MOOD_AGGRESSIVE | WILD_MON_PURPLE << 2                                    ; CLOYSTER
	db MOOD_SHY        | WILD_MON_PINK   << 2 | CAN_BE_STARTER | GLOWS_AT_NIGHT  ; GASTLY
	db MOOD_AGGRESSIVE | WILD_MON_GRAY   << 2 | GLOWS_AT_NIGHT                   ; HAUNTER
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2 | GLOWS_AT_NIGHT                   ; GENGAR
	db MOOD_AGGRESSIVE | WILD_MON_GRAY   << 2 | CAN_BE_STARTER                   ; ONIX
	db MOOD_CALM       | WILD_MON_BROWN  << 2 | CAN_BE_STARTER                   ; DROWZEE
	db MOOD_CALM       | WILD_MON_BROWN  << 2                                    ; HYPNO
	db MOOD_CALM       | WILD_MON_RED    << 2 | CAN_BE_STARTER                   ; KRABBY
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                                    ; KINGLER
	db MOOD_CALM       | WILD_MON_RED    << 2 | CAN_BE_STARTER | GLOWS_AT_NIGHT  ; VOLTORB
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2 | GLOWS_AT_NIGHT                   ; ELECTRODE
	db MOOD_SHY        | WILD_MON_PINK   << 2                                    ; EXEGGCUTE
	db MOOD_AGGRESSIVE | WILD_MON_GREEN  << 2                                    ; EXEGGUTOR
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; CUBONE
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; MAROWAK
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; HITMONLEE
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                                    ; HITMONCHAN
	db MOOD_CALM       | WILD_MON_PINK   << 2 | CAN_BE_STARTER                   ; LICKITUNG
	db MOOD_CALM       | WILD_MON_BLUE   << 2 | CAN_BE_STARTER                   ; KOFFING
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; WEEZING
	db MOOD_AGGRESSIVE | WILD_MON_GRAY   << 2 | CAN_BE_STARTER                   ; RHYHORN
	db MOOD_AGGRESSIVE | WILD_MON_GRAY   << 2                                    ; RHYDON
	db MOOD_SHY        | WILD_MON_PINK   << 2 | ALWAYS_FRIENDLY | CAN_BE_STARTER ; CHANSEY
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; TANGELA
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; KANGASKHAN
	db MOOD_SHY        | WILD_MON_BLUE   << 2 | CAN_BE_STARTER                   ; HORSEA
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; SEADRA
	db MOOD_SHY        | WILD_MON_RED    << 2 | CAN_BE_STARTER                   ; GOLDEEN
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                                    ; SEAKING
	db MOOD_SHY        | WILD_MON_RED    << 2 | CAN_BE_STARTER                   ; STARYU
	db MOOD_CALM       | WILD_MON_PURPLE << 2                                    ; STARMIE
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; MR__MIME
	db MOOD_AGGRESSIVE | WILD_MON_GREEN  << 2 | CAN_BE_STARTER                   ; SCYTHER
	db MOOD_AGGRESSIVE | WILD_MON_PINK   << 2                                    ; JYNX
	db MOOD_AGGRESSIVE | WILD_MON_GRAY   << 2                                    ; ELECTABUZZ
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2 | GLOWS_AT_NIGHT                   ; MAGMAR
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2 | CAN_BE_STARTER                   ; PINSIR
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2 | CAN_BE_STARTER                   ; TAUROS
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; MAGIKARP
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; GYARADOS
	db MOOD_CALM       | WILD_MON_BLUE   << 2 | CAN_BE_STARTER                   ; LAPRAS
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; DITTO
	db MOOD_SHY        | WILD_MON_BROWN  << 2 | CAN_BE_STARTER                   ; EEVEE
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; VAPOREON
	db MOOD_CALM       | WILD_MON_YELLOW << 2 | GLOWS_AT_NIGHT                   ; JOLTEON
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2 | GLOWS_AT_NIGHT                   ; FLAREON
	db MOOD_CALM       | WILD_MON_PINK   << 2 | CAN_BE_STARTER                   ; PORYGON
	db MOOD_SHY        | WILD_MON_BLUE   << 2                                    ; OMANYTE
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; OMASTAR
	db MOOD_SHY        | WILD_MON_BROWN  << 2 | CAN_BE_STARTER                   ; KABUTO
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; KABUTOPS
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2 | CAN_BE_STARTER                   ; AERODACTYL
	db MOOD_CALM       | WILD_MON_GRAY   << 2 | CAN_BE_STARTER                   ; SNORLAX
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; ARTICUNO
	db MOOD_CALM       | WILD_MON_GRAY   << 2                                    ; ZAPDOS
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; MOLTRES
	db MOOD_SHY        | WILD_MON_BLUE   << 2                                    ; DRATINI
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; DRAGONAIR
	db MOOD_AGGRESSIVE | WILD_MON_GRAY   << 2                                    ; DRAGONITE
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; MEWTWO
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; MEW
	db MOOD_SHY        | WILD_MON_GREEN  << 2 | CAN_BE_STARTER                   ; CHIKORITA
	db MOOD_CALM       | WILD_MON_GREEN  << 2                                    ; BAYLEEF
	db MOOD_CALM       | WILD_MON_GREEN  << 2                                    ; MEGANIUM
	db MOOD_SHY        | WILD_MON_RED    << 2 | CAN_BE_STARTER | GLOWS_AT_NIGHT  ; CYNDAQUIL
	db MOOD_CALM       | WILD_MON_RED    << 2 | GLOWS_AT_NIGHT                   ; QUILAVA
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2 | GLOWS_AT_NIGHT                   ; TYPHLOSION
	db MOOD_SHY        | WILD_MON_BLUE   << 2 | CAN_BE_STARTER                   ; TOTODILE
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; CROCONAW
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; FERALIGATR
	db MOOD_SHY        | WILD_MON_BROWN  << 2 | CAN_BE_STARTER                   ; SENTRET
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; FURRET
	db MOOD_SHY        | WILD_MON_BROWN  << 2 | CAN_BE_STARTER                   ; HOOTHOOT
	db MOOD_CALM       | WILD_MON_BROWN  << 2                                    ; NOCTOWL
	db MOOD_SHY        | WILD_MON_RED    << 2 | CAN_BE_STARTER                   ; LEDYBA
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; LEDIAN
	db MOOD_CALM       | WILD_MON_GREEN  << 2                                    ; SPINARAK
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                                    ; ARIADOS
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; CROBAT
	db MOOD_CALM       | WILD_MON_BLUE   << 2 | CAN_BE_STARTER | GLOWS_AT_NIGHT  ; CHINCHOU
	db MOOD_CALM       | WILD_MON_BLUE   << 2 | GLOWS_AT_NIGHT                   ; LANTURN
	db MOOD_SHY        | WILD_MON_RED    << 2 | CAN_BE_STARTER                   ; PICHU
	db MOOD_SHY        | WILD_MON_RED    << 2 | CAN_BE_STARTER                   ; CLEFFA
	db MOOD_SHY        | WILD_MON_RED    << 2                                    ; IGGLYBUFF
	db MOOD_SHY        | WILD_MON_RED    << 2                                    ; TOGEPI
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; TOGETIC
	db MOOD_SHY        | WILD_MON_GREEN  << 2 | CAN_BE_STARTER                   ; NATU
	db MOOD_CALM       | WILD_MON_GREEN  << 2                                    ; XATU
	db MOOD_SHY        | WILD_MON_BLUE   << 2 | CAN_BE_STARTER | GLOWS_AT_NIGHT  ; MAREEP
	db MOOD_CALM       | WILD_MON_PINK   << 2 | GLOWS_AT_NIGHT                   ; FLAAFFY
	db MOOD_CALM       | WILD_MON_RED    << 2 | GLOWS_AT_NIGHT                   ; AMPHAROS
	db MOOD_CALM       | WILD_MON_GREEN  << 2 | ALWAYS_FRIENDLY                  ; BELLOSSOM
	db MOOD_SHY        | WILD_MON_BLUE   << 2 | ALWAYS_FRIENDLY | CAN_BE_STARTER ; MARILL
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; AZUMARILL
	db MOOD_SHY        | WILD_MON_GREEN  << 2 | CAN_BE_STARTER                   ; SUDOWOODO
	db MOOD_CALM       | WILD_MON_GREEN  << 2                                    ; POLITOED
	db MOOD_SHY        | WILD_MON_RED    << 2                                    ; HOPPIP
	db MOOD_SHY        | WILD_MON_GREEN  << 2                                    ; SKIPLOOM
	db MOOD_SHY        | WILD_MON_BLUE   << 2 | ALWAYS_FRIENDLY                  ; JUMPLUFF
	db MOOD_SHY        | WILD_MON_PINK   << 2 | CAN_BE_STARTER                   ; AIPOM
	db MOOD_SHY        | WILD_MON_GREEN  << 2 | CAN_BE_STARTER                   ; SUNKERN
	db MOOD_CALM       | WILD_MON_GREEN  << 2                                    ; SUNFLORA
	db MOOD_SHY        | WILD_MON_RED    << 2 | CAN_BE_STARTER                   ; YANMA
	db MOOD_SHY        | WILD_MON_BLUE   << 2 | CAN_BE_STARTER                   ; WOOPER
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; QUAGSIRE
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; ESPEON
	db MOOD_CALM       | WILD_MON_GRAY   << 2                                    ; UMBREON
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2 | CAN_BE_STARTER                   ; MURKROW
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; SLOWKING
	db MOOD_SHY        | WILD_MON_GRAY   << 2 | GLOWS_AT_NIGHT                   ; MISDREAVUS
	db MOOD_CALM       | WILD_MON_GRAY   << 2                                    ; UNOWN
	db MOOD_SHY        | WILD_MON_BLUE   << 2                                    ; WOBBUFFET
	db MOOD_SHY        | WILD_MON_PURPLE << 2 | CAN_BE_STARTER                   ; GIRAFARIG
	db MOOD_CALM       | WILD_MON_BLUE   << 2 | CAN_BE_STARTER                   ; PINECO
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                                    ; FORRETRESS
	db MOOD_SHY        | WILD_MON_BLUE   << 2 | CAN_BE_STARTER                   ; DUNSPARCE
	db MOOD_AGGRESSIVE | WILD_MON_PINK   << 2                                    ; GLIGAR
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; STEELIX
	db MOOD_SHY        | WILD_MON_PINK   << 2 | CAN_BE_STARTER                   ; SNUBBULL
	db MOOD_AGGRESSIVE | WILD_MON_PINK   << 2                                    ; GRANBULL
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2 | CAN_BE_STARTER                   ; QWILFISH
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                                    ; SCIZOR
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; SHUCKLE
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2 | CAN_BE_STARTER                   ; HERACROSS
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2 | CAN_BE_STARTER                   ; SNEASEL
	db MOOD_CALM       | WILD_MON_BROWN  << 2 | CAN_BE_STARTER                   ; TEDDIURSA
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; URSARING
	db MOOD_CALM       | WILD_MON_RED    << 2 | CAN_BE_STARTER | GLOWS_AT_NIGHT  ; SLUGMA
	db MOOD_CALM       | WILD_MON_RED    << 2 | GLOWS_AT_NIGHT                   ; MAGCARGO
	db MOOD_SHY        | WILD_MON_BROWN  << 2 | CAN_BE_STARTER                   ; SWINUB
	db MOOD_CALM       | WILD_MON_BROWN  << 2                                    ; PILOSWINE
	db MOOD_SHY        | WILD_MON_PINK   << 2 | CAN_BE_STARTER                   ; CORSOLA
	db MOOD_SHY        | WILD_MON_BLUE   << 2 | CAN_BE_STARTER                   ; REMORAID
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                                    ; OCTILLERY
	db MOOD_SHY        | WILD_MON_RED    << 2                                    ; DELIBIRD
	db MOOD_CALM       | WILD_MON_BLUE   << 2 | CAN_BE_STARTER                   ; MANTINE
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2 | CAN_BE_STARTER                   ; SKARMORY
	db MOOD_AGGRESSIVE | WILD_MON_GRAY   << 2 | CAN_BE_STARTER | GLOWS_AT_NIGHT  ; HOUNDOUR
	db MOOD_AGGRESSIVE | WILD_MON_GRAY   << 2 | GLOWS_AT_NIGHT                   ; HOUNDOOM
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; KINGDRA
	db MOOD_SHY        | WILD_MON_BLUE   << 2 | CAN_BE_STARTER                   ; PHANPY
	db MOOD_AGGRESSIVE | WILD_MON_GRAY   << 2                                    ; DONPHAN
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; PORYGON2
	db MOOD_SHY        | WILD_MON_BROWN  << 2 | CAN_BE_STARTER                   ; STANTLER
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; SMEARGLE
	db MOOD_SHY        | WILD_MON_PINK   << 2 | CAN_BE_STARTER                   ; TYROGUE
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; HITMONTOP
	db MOOD_SHY        | WILD_MON_PINK   << 2 | CAN_BE_STARTER                   ; SMOOCHUM
	db MOOD_SHY        | WILD_MON_GRAY   << 2 | CAN_BE_STARTER                   ; ELEKID
	db MOOD_SHY        | WILD_MON_RED    << 2 | CAN_BE_STARTER | GLOWS_AT_NIGHT  ; MAGBY
	db MOOD_CALM       | WILD_MON_PINK   << 2 | CAN_BE_STARTER                   ; MILTANK
	db MOOD_SHY        | WILD_MON_PINK   << 2 | ALWAYS_FRIENDLY                  ; BLISSEY
	db MOOD_CALM       | WILD_MON_BROWN  << 2                                    ; RAIKOU
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; ENTEI
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; SUICUNE
	db MOOD_SHY        | WILD_MON_GREEN  << 2 | CAN_BE_STARTER                   ; LARVITAR
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; PUPITAR
	db MOOD_AGGRESSIVE | WILD_MON_GREEN  << 2                                    ; TYRANITAR
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; LUGIA
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; HO_OH
	db MOOD_CALM       | WILD_MON_GREEN  << 2                                    ; CELEBI
	assert_table_length NUM_POKEMON

; The other colors are the same as for people.
WildMonColors:
	table_width COLOR_SIZE
	RGB 31, 07, 01 ; red
	RGB 10, 09, 31 ; blue
	RGB 07, 23, 03 ; green
	RGB 15, 10, 03 ; brown
	RGB 29, 02, 20 ; pink
	RGB 06, 07, 05 ; gray
	RGB 15, 03, 12 ; purple
	RGB 31, 28, 00 ; yellow
	assert_table_length NUM_WILD_MON_PALS
