; The behavior and palette of visible wild Pokemon (see engine/overworld/wildmons_visible.asm).

; ALWAYS_FRIENDLY: joins the player when talked to. These are the ones whose aggression
; level is 0 in PokeWilds.
; The colors are only used from CHIKORITA on. The others have WildKantoMonColors.
; GLOWS_AT_NIGHT: lights up its surroundings (see engine/overworld/wildlight.asm).
WildMonAttributes:
	table_width 1
	db MOOD_SHY        | WILD_MON_GREEN  << 2                                    ; BULBASAUR
	db MOOD_CALM       | WILD_MON_GREEN  << 2                                    ; IVYSAUR
	db MOOD_CALM       | WILD_MON_GREEN  << 2                                    ; VENUSAUR
	db MOOD_SHY        | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; CHARMANDER
	db MOOD_CALM       | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; CHARMELEON
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; CHARIZARD
	db MOOD_SHY        | WILD_MON_BLUE   << 2                                    ; SQUIRTLE
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; WARTORTLE
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; BLASTOISE
	db MOOD_SHY        | WILD_MON_GREEN  << 2                                    ; CATERPIE
	db MOOD_SHY        | WILD_MON_GREEN  << 2                                    ; METAPOD
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; BUTTERFREE
	db MOOD_SHY        | WILD_MON_RED    << 2                                    ; WEEDLE
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; KAKUNA
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                                    ; BEEDRILL
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; PIDGEY
	db MOOD_CALM       | WILD_MON_BROWN  << 2                                    ; PIDGEOTTO
	db MOOD_CALM       | WILD_MON_BROWN  << 2                                    ; PIDGEOT
	db MOOD_SHY        | WILD_MON_PINK   << 2                                    ; RATTATA
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; RATICATE
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; SPEAROW
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; FEAROW
	db MOOD_AGGRESSIVE | WILD_MON_PINK   << 2                                    ; EKANS
	db MOOD_AGGRESSIVE | WILD_MON_PINK   << 2                                    ; ARBOK
	db MOOD_SHY        | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; PIKACHU
	db MOOD_CALM       | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; RAICHU
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; SANDSHREW
	db MOOD_CALM       | WILD_MON_BROWN  << 2                                    ; SANDSLASH
	db MOOD_SHY        | WILD_MON_BLUE   << 2                                    ; NIDORAN_F
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; NIDORINA
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; NIDOQUEEN
	db MOOD_SHY        | WILD_MON_PINK   << 2                                    ; NIDORAN_M
	db MOOD_AGGRESSIVE | WILD_MON_PINK   << 2                                    ; NIDORINO
	db MOOD_AGGRESSIVE | WILD_MON_PINK   << 2                                    ; NIDOKING
	db MOOD_SHY        | WILD_MON_RED    << 2                                    ; CLEFAIRY
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; CLEFABLE
	db MOOD_SHY        | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; VULPIX
	db MOOD_CALM       | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; NINETALES
	db MOOD_SHY        | WILD_MON_BLUE   << 2                                    ; JIGGLYPUFF
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; WIGGLYTUFF
	db MOOD_SHY        | WILD_MON_BLUE   << 2                                    ; ZUBAT
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; GOLBAT
	db MOOD_SHY        | WILD_MON_GREEN  << 2                                    ; ODDISH
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; GLOOM
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; VILEPLUME
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; PARAS
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                                    ; PARASECT
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; VENONAT
	db MOOD_AGGRESSIVE | WILD_MON_PINK   << 2                                    ; VENOMOTH
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; DIGLETT
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; DUGTRIO
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; MEOWTH
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                                    ; PERSIAN
	db MOOD_SHY        | WILD_MON_RED    << 2                                    ; PSYDUCK
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; GOLDUCK
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; MANKEY
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; PRIMEAPE
	db MOOD_CALM       | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; GROWLITHE
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; ARCANINE
	db MOOD_SHY        | WILD_MON_RED    << 2                                    ; POLIWAG
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; POLIWHIRL
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; POLIWRATH
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; ABRA
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; KADABRA
	db MOOD_CALM       | WILD_MON_BROWN  << 2                                    ; ALAKAZAM
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; MACHOP
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; MACHOKE
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; MACHAMP
	db MOOD_CALM       | WILD_MON_GREEN  << 2                                    ; BELLSPROUT
	db MOOD_CALM       | WILD_MON_GREEN  << 2                                    ; WEEPINBELL
	db MOOD_AGGRESSIVE | WILD_MON_GREEN  << 2                                    ; VICTREEBEL
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; TENTACOOL
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; TENTACRUEL
	db MOOD_CALM       | WILD_MON_GRAY   << 2                                    ; GEODUDE
	db MOOD_AGGRESSIVE | WILD_MON_GRAY   << 2                                    ; GRAVELER
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; GOLEM
	db MOOD_SHY        | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; PONYTA
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; RAPIDASH
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; SLOWPOKE
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; SLOWBRO
	db MOOD_SHY        | WILD_MON_BLUE   << 2                                    ; MAGNEMITE
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; MAGNETON
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; FARFETCH_D
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; DODUO
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; DODRIO
	db MOOD_CALM       | WILD_MON_BROWN  << 2                                    ; SEEL
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; DEWGONG
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; GRIMER
	db MOOD_AGGRESSIVE | WILD_MON_PINK   << 2                                    ; MUK
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; SHELLDER
	db MOOD_AGGRESSIVE | WILD_MON_PURPLE << 2                                    ; CLOYSTER
	db MOOD_SHY        | WILD_MON_PINK   << 2                   | GLOWS_AT_NIGHT ; GASTLY
	db MOOD_AGGRESSIVE | WILD_MON_GRAY   << 2                   | GLOWS_AT_NIGHT ; HAUNTER
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; GENGAR
	db MOOD_AGGRESSIVE | WILD_MON_GRAY   << 2                                    ; ONIX
	db MOOD_CALM       | WILD_MON_BROWN  << 2                                    ; DROWZEE
	db MOOD_CALM       | WILD_MON_BROWN  << 2                                    ; HYPNO
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; KRABBY
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                                    ; KINGLER
	db MOOD_CALM       | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; VOLTORB
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; ELECTRODE
	db MOOD_SHY        | WILD_MON_PINK   << 2                                    ; EXEGGCUTE
	db MOOD_AGGRESSIVE | WILD_MON_GREEN  << 2                                    ; EXEGGUTOR
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; CUBONE
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; MAROWAK
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; HITMONLEE
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                                    ; HITMONCHAN
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; LICKITUNG
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; KOFFING
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; WEEZING
	db MOOD_AGGRESSIVE | WILD_MON_GRAY   << 2                                    ; RHYHORN
	db MOOD_AGGRESSIVE | WILD_MON_GRAY   << 2                                    ; RHYDON
	db MOOD_SHY        | WILD_MON_PINK   << 2 | ALWAYS_FRIENDLY                  ; CHANSEY
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; TANGELA
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; KANGASKHAN
	db MOOD_SHY        | WILD_MON_BLUE   << 2                                    ; HORSEA
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; SEADRA
	db MOOD_SHY        | WILD_MON_RED    << 2                                    ; GOLDEEN
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                                    ; SEAKING
	db MOOD_SHY        | WILD_MON_RED    << 2                                    ; STARYU
	db MOOD_CALM       | WILD_MON_PURPLE << 2                                    ; STARMIE
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; MR__MIME
	db MOOD_AGGRESSIVE | WILD_MON_GREEN  << 2                                    ; SCYTHER
	db MOOD_AGGRESSIVE | WILD_MON_PINK   << 2                                    ; JYNX
	db MOOD_AGGRESSIVE | WILD_MON_GRAY   << 2                                    ; ELECTABUZZ
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; MAGMAR
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; PINSIR
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; TAUROS
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; MAGIKARP
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; GYARADOS
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; LAPRAS
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; DITTO
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; EEVEE
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; VAPOREON
	db MOOD_CALM       | WILD_MON_YELLOW << 2                   | GLOWS_AT_NIGHT ; JOLTEON
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; FLAREON
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; PORYGON
	db MOOD_SHY        | WILD_MON_BLUE   << 2                                    ; OMANYTE
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; OMASTAR
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; KABUTO
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; KABUTOPS
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; AERODACTYL
	db MOOD_CALM       | WILD_MON_GRAY   << 2                                    ; SNORLAX
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; ARTICUNO
	db MOOD_CALM       | WILD_MON_YELLOW << 2                                    ; ZAPDOS
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; MOLTRES
	db MOOD_SHY        | WILD_MON_BLUE   << 2                                    ; DRATINI
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; DRAGONAIR
	db MOOD_AGGRESSIVE | WILD_MON_GRAY   << 2                                    ; DRAGONITE
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; MEWTWO
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; MEW
	db MOOD_SHY        | WILD_MON_GREEN  << 2                                    ; CHIKORITA
	db MOOD_CALM       | WILD_MON_GREEN  << 2                                    ; BAYLEEF
	db MOOD_CALM       | WILD_MON_GREEN  << 2                                    ; MEGANIUM
	db MOOD_SHY        | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; CYNDAQUIL
	db MOOD_CALM       | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; QUILAVA
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; TYPHLOSION
	db MOOD_SHY        | WILD_MON_BLUE   << 2                                    ; TOTODILE
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; CROCONAW
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; FERALIGATR
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; SENTRET
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; FURRET
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; HOOTHOOT
	db MOOD_CALM       | WILD_MON_BROWN  << 2                                    ; NOCTOWL
	db MOOD_SHY        | WILD_MON_RED    << 2                                    ; LEDYBA
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; LEDIAN
	db MOOD_CALM       | WILD_MON_GREEN  << 2                                    ; SPINARAK
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                                    ; ARIADOS
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; CROBAT
	db MOOD_CALM       | WILD_MON_BLUE   << 2                   | GLOWS_AT_NIGHT ; CHINCHOU
	db MOOD_CALM       | WILD_MON_BLUE   << 2                   | GLOWS_AT_NIGHT ; LANTURN
	db MOOD_SHY        | WILD_MON_RED    << 2                                    ; PICHU
	db MOOD_SHY        | WILD_MON_RED    << 2                                    ; CLEFFA
	db MOOD_SHY        | WILD_MON_RED    << 2                                    ; IGGLYBUFF
	db MOOD_SHY        | WILD_MON_RED    << 2                                    ; TOGEPI
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; TOGETIC
	db MOOD_SHY        | WILD_MON_GREEN  << 2                                    ; NATU
	db MOOD_CALM       | WILD_MON_GREEN  << 2                                    ; XATU
	db MOOD_SHY        | WILD_MON_BLUE   << 2                   | GLOWS_AT_NIGHT ; MAREEP
	db MOOD_CALM       | WILD_MON_PINK   << 2                   | GLOWS_AT_NIGHT ; FLAAFFY
	db MOOD_CALM       | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; AMPHAROS
	db MOOD_CALM       | WILD_MON_GREEN  << 2 | ALWAYS_FRIENDLY                  ; BELLOSSOM
	db MOOD_SHY        | WILD_MON_BLUE   << 2 | ALWAYS_FRIENDLY                  ; MARILL
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; AZUMARILL
	db MOOD_SHY        | WILD_MON_GREEN  << 2                                    ; SUDOWOODO
	db MOOD_CALM       | WILD_MON_GREEN  << 2                                    ; POLITOED
	db MOOD_SHY        | WILD_MON_RED    << 2                                    ; HOPPIP
	db MOOD_SHY        | WILD_MON_GREEN  << 2                                    ; SKIPLOOM
	db MOOD_SHY        | WILD_MON_BLUE   << 2 | ALWAYS_FRIENDLY                  ; JUMPLUFF
	db MOOD_SHY        | WILD_MON_PINK   << 2                                    ; AIPOM
	db MOOD_SHY        | WILD_MON_GREEN  << 2                                    ; SUNKERN
	db MOOD_CALM       | WILD_MON_GREEN  << 2                                    ; SUNFLORA
	db MOOD_SHY        | WILD_MON_RED    << 2                                    ; YANMA
	db MOOD_SHY        | WILD_MON_BLUE   << 2                                    ; WOOPER
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; QUAGSIRE
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; ESPEON
	db MOOD_CALM       | WILD_MON_GRAY   << 2                                    ; UMBREON
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; MURKROW
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; SLOWKING
	db MOOD_SHY        | WILD_MON_GRAY   << 2                   | GLOWS_AT_NIGHT ; MISDREAVUS
	db MOOD_CALM       | WILD_MON_GRAY   << 2                                    ; UNOWN
	db MOOD_SHY        | WILD_MON_BLUE   << 2                                    ; WOBBUFFET
	db MOOD_SHY        | WILD_MON_PURPLE << 2                                    ; GIRAFARIG
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; PINECO
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                                    ; FORRETRESS
	db MOOD_SHY        | WILD_MON_BLUE   << 2                                    ; DUNSPARCE
	db MOOD_AGGRESSIVE | WILD_MON_PINK   << 2                                    ; GLIGAR
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; STEELIX
	db MOOD_SHY        | WILD_MON_PINK   << 2                                    ; SNUBBULL
	db MOOD_AGGRESSIVE | WILD_MON_PINK   << 2                                    ; GRANBULL
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; QWILFISH
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                                    ; SCIZOR
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; SHUCKLE
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; HERACROSS
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; SNEASEL
	db MOOD_CALM       | WILD_MON_BROWN  << 2                                    ; TEDDIURSA
	db MOOD_AGGRESSIVE | WILD_MON_BROWN  << 2                                    ; URSARING
	db MOOD_CALM       | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; SLUGMA
	db MOOD_CALM       | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; MAGCARGO
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; SWINUB
	db MOOD_CALM       | WILD_MON_BROWN  << 2                                    ; PILOSWINE
	db MOOD_SHY        | WILD_MON_PINK   << 2                                    ; CORSOLA
	db MOOD_SHY        | WILD_MON_BLUE   << 2                                    ; REMORAID
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                                    ; OCTILLERY
	db MOOD_SHY        | WILD_MON_RED    << 2                                    ; DELIBIRD
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; MANTINE
	db MOOD_AGGRESSIVE | WILD_MON_RED    << 2                                    ; SKARMORY
	db MOOD_AGGRESSIVE | WILD_MON_GRAY   << 2                   | GLOWS_AT_NIGHT ; HOUNDOUR
	db MOOD_AGGRESSIVE | WILD_MON_GRAY   << 2                   | GLOWS_AT_NIGHT ; HOUNDOOM
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; KINGDRA
	db MOOD_SHY        | WILD_MON_BLUE   << 2                                    ; PHANPY
	db MOOD_AGGRESSIVE | WILD_MON_GRAY   << 2                                    ; DONPHAN
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; PORYGON2
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; STANTLER
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; SMEARGLE
	db MOOD_SHY        | WILD_MON_PINK   << 2                                    ; TYROGUE
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; HITMONTOP
	db MOOD_SHY        | WILD_MON_PINK   << 2                                    ; SMOOCHUM
	db MOOD_SHY        | WILD_MON_GRAY   << 2                                    ; ELEKID
	db MOOD_SHY        | WILD_MON_RED    << 2                   | GLOWS_AT_NIGHT ; MAGBY
	db MOOD_CALM       | WILD_MON_PINK   << 2                                    ; MILTANK
	db MOOD_SHY        | WILD_MON_PINK   << 2 | ALWAYS_FRIENDLY                  ; BLISSEY
	db MOOD_SHY        | WILD_MON_BROWN  << 2                                    ; RAIKOU
	db MOOD_SHY        | WILD_MON_RED    << 2                                    ; ENTEI
	db MOOD_SHY        | WILD_MON_BLUE   << 2                                    ; SUICUNE
	db MOOD_SHY        | WILD_MON_GREEN  << 2                                    ; LARVITAR
	db MOOD_AGGRESSIVE | WILD_MON_BLUE   << 2                                    ; PUPITAR
	db MOOD_AGGRESSIVE | WILD_MON_GREEN  << 2                                    ; TYRANITAR
	db MOOD_CALM       | WILD_MON_BLUE   << 2                                    ; LUGIA
	db MOOD_CALM       | WILD_MON_RED    << 2                                    ; HO_OH
	db MOOD_CALM       | WILD_MON_GREEN  << 2                                    ; CELEBI
	assert_table_length NUM_POKEMON
	db 0 ; unused
	db MOOD_CALM       | WILD_MON_BROWN  << 2                                    ; EGG
	assert @ - WildMonAttributes == EGG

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
