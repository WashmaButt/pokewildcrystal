; The behavior of visible wild Pokemon (see engine/overworld/wildmons_visible.asm).

; ALWAYS_FRIENDLY: joins the player when talked to. These are the ones whose aggression
; level is 0 in PokeWilds.
; GLOWS_AT_NIGHT: lights up its surroundings (see engine/overworld/wildlight.asm).
WildMonAttributes:
	table_width 1
	db MOOD_SHY                                           ; BULBASAUR
	db MOOD_CALM                                          ; IVYSAUR
	db MOOD_CALM                                          ; VENUSAUR
	db MOOD_SHY                          | GLOWS_AT_NIGHT ; CHARMANDER
	db MOOD_CALM                         | GLOWS_AT_NIGHT ; CHARMELEON
	db MOOD_AGGRESSIVE                   | GLOWS_AT_NIGHT ; CHARIZARD
	db MOOD_SHY                                           ; SQUIRTLE
	db MOOD_CALM                                          ; WARTORTLE
	db MOOD_CALM                                          ; BLASTOISE
	db MOOD_SHY                                           ; CATERPIE
	db MOOD_SHY                                           ; METAPOD
	db MOOD_CALM                                          ; BUTTERFREE
	db MOOD_SHY                                           ; WEEDLE
	db MOOD_SHY                                           ; KAKUNA
	db MOOD_AGGRESSIVE                                    ; BEEDRILL
	db MOOD_SHY                                           ; PIDGEY
	db MOOD_CALM                                          ; PIDGEOTTO
	db MOOD_CALM                                          ; PIDGEOT
	db MOOD_SHY                                           ; RATTATA
	db MOOD_AGGRESSIVE                                    ; RATICATE
	db MOOD_AGGRESSIVE                                    ; SPEAROW
	db MOOD_AGGRESSIVE                                    ; FEAROW
	db MOOD_AGGRESSIVE                                    ; EKANS
	db MOOD_AGGRESSIVE                                    ; ARBOK
	db MOOD_SHY                          | GLOWS_AT_NIGHT ; PIKACHU
	db MOOD_CALM                         | GLOWS_AT_NIGHT ; RAICHU
	db MOOD_SHY                                           ; SANDSHREW
	db MOOD_CALM                                          ; SANDSLASH
	db MOOD_SHY                                           ; NIDORAN_F
	db MOOD_CALM                                          ; NIDORINA
	db MOOD_AGGRESSIVE                                    ; NIDOQUEEN
	db MOOD_SHY                                           ; NIDORAN_M
	db MOOD_AGGRESSIVE                                    ; NIDORINO
	db MOOD_AGGRESSIVE                                    ; NIDOKING
	db MOOD_SHY                                           ; CLEFAIRY
	db MOOD_CALM                                          ; CLEFABLE
	db MOOD_SHY                          | GLOWS_AT_NIGHT ; VULPIX
	db MOOD_CALM                         | GLOWS_AT_NIGHT ; NINETALES
	db MOOD_SHY                                           ; JIGGLYPUFF
	db MOOD_CALM                                          ; WIGGLYTUFF
	db MOOD_SHY                                           ; ZUBAT
	db MOOD_AGGRESSIVE                                    ; GOLBAT
	db MOOD_SHY                                           ; ODDISH
	db MOOD_CALM                                          ; GLOOM
	db MOOD_CALM                                          ; VILEPLUME
	db MOOD_CALM                                          ; PARAS
	db MOOD_AGGRESSIVE                                    ; PARASECT
	db MOOD_CALM                                          ; VENONAT
	db MOOD_AGGRESSIVE                                    ; VENOMOTH
	db MOOD_SHY                                           ; DIGLETT
	db MOOD_SHY                                           ; DUGTRIO
	db MOOD_SHY                                           ; MEOWTH
	db MOOD_AGGRESSIVE                                    ; PERSIAN
	db MOOD_SHY                                           ; PSYDUCK
	db MOOD_CALM                                          ; GOLDUCK
	db MOOD_AGGRESSIVE                                    ; MANKEY
	db MOOD_AGGRESSIVE                                    ; PRIMEAPE
	db MOOD_CALM                         | GLOWS_AT_NIGHT ; GROWLITHE
	db MOOD_AGGRESSIVE                   | GLOWS_AT_NIGHT ; ARCANINE
	db MOOD_SHY                                           ; POLIWAG
	db MOOD_CALM                                          ; POLIWHIRL
	db MOOD_CALM                                          ; POLIWRATH
	db MOOD_SHY                                           ; ABRA
	db MOOD_SHY                                           ; KADABRA
	db MOOD_CALM                                          ; ALAKAZAM
	db MOOD_CALM                                          ; MACHOP
	db MOOD_AGGRESSIVE                                    ; MACHOKE
	db MOOD_AGGRESSIVE                                    ; MACHAMP
	db MOOD_CALM                                          ; BELLSPROUT
	db MOOD_CALM                                          ; WEEPINBELL
	db MOOD_AGGRESSIVE                                    ; VICTREEBEL
	db MOOD_CALM                                          ; TENTACOOL
	db MOOD_AGGRESSIVE                                    ; TENTACRUEL
	db MOOD_CALM                                          ; GEODUDE
	db MOOD_AGGRESSIVE                                    ; GRAVELER
	db MOOD_AGGRESSIVE                                    ; GOLEM
	db MOOD_SHY                          | GLOWS_AT_NIGHT ; PONYTA
	db MOOD_AGGRESSIVE                   | GLOWS_AT_NIGHT ; RAPIDASH
	db MOOD_CALM                                          ; SLOWPOKE
	db MOOD_CALM                                          ; SLOWBRO
	db MOOD_SHY                                           ; MAGNEMITE
	db MOOD_CALM                                          ; MAGNETON
	db MOOD_AGGRESSIVE                                    ; FARFETCH_D
	db MOOD_SHY                                           ; DODUO
	db MOOD_AGGRESSIVE                                    ; DODRIO
	db MOOD_CALM                                          ; SEEL
	db MOOD_CALM                                          ; DEWGONG
	db MOOD_CALM                                          ; GRIMER
	db MOOD_AGGRESSIVE                                    ; MUK
	db MOOD_CALM                                          ; SHELLDER
	db MOOD_AGGRESSIVE                                    ; CLOYSTER
	db MOOD_SHY                          | GLOWS_AT_NIGHT ; GASTLY
	db MOOD_AGGRESSIVE                   | GLOWS_AT_NIGHT ; HAUNTER
	db MOOD_AGGRESSIVE                   | GLOWS_AT_NIGHT ; GENGAR
	db MOOD_AGGRESSIVE                                    ; ONIX
	db MOOD_CALM                                          ; DROWZEE
	db MOOD_CALM                                          ; HYPNO
	db MOOD_CALM                                          ; KRABBY
	db MOOD_AGGRESSIVE                                    ; KINGLER
	db MOOD_CALM                         | GLOWS_AT_NIGHT ; VOLTORB
	db MOOD_AGGRESSIVE                   | GLOWS_AT_NIGHT ; ELECTRODE
	db MOOD_SHY                                           ; EXEGGCUTE
	db MOOD_AGGRESSIVE                                    ; EXEGGUTOR
	db MOOD_SHY                                           ; CUBONE
	db MOOD_AGGRESSIVE                                    ; MAROWAK
	db MOOD_AGGRESSIVE                                    ; HITMONLEE
	db MOOD_AGGRESSIVE                                    ; HITMONCHAN
	db MOOD_CALM                                          ; LICKITUNG
	db MOOD_CALM                                          ; KOFFING
	db MOOD_AGGRESSIVE                                    ; WEEZING
	db MOOD_AGGRESSIVE                                    ; RHYHORN
	db MOOD_AGGRESSIVE                                    ; RHYDON
	db MOOD_SHY        | ALWAYS_FRIENDLY                  ; CHANSEY
	db MOOD_CALM                                          ; TANGELA
	db MOOD_AGGRESSIVE                                    ; KANGASKHAN
	db MOOD_SHY                                           ; HORSEA
	db MOOD_CALM                                          ; SEADRA
	db MOOD_SHY                                           ; GOLDEEN
	db MOOD_AGGRESSIVE                                    ; SEAKING
	db MOOD_SHY                                           ; STARYU
	db MOOD_CALM                                          ; STARMIE
	db MOOD_CALM                                          ; MR__MIME
	db MOOD_AGGRESSIVE                                    ; SCYTHER
	db MOOD_AGGRESSIVE                                    ; JYNX
	db MOOD_AGGRESSIVE                                    ; ELECTABUZZ
	db MOOD_AGGRESSIVE                   | GLOWS_AT_NIGHT ; MAGMAR
	db MOOD_AGGRESSIVE                                    ; PINSIR
	db MOOD_AGGRESSIVE                                    ; TAUROS
	db MOOD_CALM                                          ; MAGIKARP
	db MOOD_AGGRESSIVE                                    ; GYARADOS
	db MOOD_CALM                                          ; LAPRAS
	db MOOD_CALM                                          ; DITTO
	db MOOD_SHY                                           ; EEVEE
	db MOOD_CALM                                          ; VAPOREON
	db MOOD_CALM                         | GLOWS_AT_NIGHT ; JOLTEON
	db MOOD_AGGRESSIVE                   | GLOWS_AT_NIGHT ; FLAREON
	db MOOD_CALM                                          ; PORYGON
	db MOOD_SHY                                           ; OMANYTE
	db MOOD_CALM                                          ; OMASTAR
	db MOOD_SHY                                           ; KABUTO
	db MOOD_AGGRESSIVE                                    ; KABUTOPS
	db MOOD_AGGRESSIVE                                    ; AERODACTYL
	db MOOD_CALM                                          ; SNORLAX
	db MOOD_CALM                                          ; ARTICUNO
	db MOOD_CALM                                          ; ZAPDOS
	db MOOD_CALM                                          ; MOLTRES
	db MOOD_SHY                                           ; DRATINI
	db MOOD_CALM                                          ; DRAGONAIR
	db MOOD_AGGRESSIVE                                    ; DRAGONITE
	db MOOD_CALM                                          ; MEWTWO
	db MOOD_CALM                                          ; MEW
	db MOOD_SHY                                           ; CHIKORITA
	db MOOD_CALM                                          ; BAYLEEF
	db MOOD_CALM                                          ; MEGANIUM
	db MOOD_SHY                          | GLOWS_AT_NIGHT ; CYNDAQUIL
	db MOOD_CALM                         | GLOWS_AT_NIGHT ; QUILAVA
	db MOOD_AGGRESSIVE                   | GLOWS_AT_NIGHT ; TYPHLOSION
	db MOOD_SHY                                           ; TOTODILE
	db MOOD_CALM                                          ; CROCONAW
	db MOOD_AGGRESSIVE                                    ; FERALIGATR
	db MOOD_SHY                                           ; SENTRET
	db MOOD_SHY                                           ; FURRET
	db MOOD_SHY                                           ; HOOTHOOT
	db MOOD_CALM                                          ; NOCTOWL
	db MOOD_SHY                                           ; LEDYBA
	db MOOD_CALM                                          ; LEDIAN
	db MOOD_CALM                                          ; SPINARAK
	db MOOD_AGGRESSIVE                                    ; ARIADOS
	db MOOD_AGGRESSIVE                                    ; CROBAT
	db MOOD_CALM                         | GLOWS_AT_NIGHT ; CHINCHOU
	db MOOD_CALM                         | GLOWS_AT_NIGHT ; LANTURN
	db MOOD_SHY                                           ; PICHU
	db MOOD_SHY                                           ; CLEFFA
	db MOOD_SHY                                           ; IGGLYBUFF
	db MOOD_SHY                                           ; TOGEPI
	db MOOD_CALM                                          ; TOGETIC
	db MOOD_SHY                                           ; NATU
	db MOOD_CALM                                          ; XATU
	db MOOD_SHY                          | GLOWS_AT_NIGHT ; MAREEP
	db MOOD_CALM                         | GLOWS_AT_NIGHT ; FLAAFFY
	db MOOD_CALM                         | GLOWS_AT_NIGHT ; AMPHAROS
	db MOOD_CALM       | ALWAYS_FRIENDLY                  ; BELLOSSOM
	db MOOD_SHY        | ALWAYS_FRIENDLY                  ; MARILL
	db MOOD_CALM                                          ; AZUMARILL
	db MOOD_SHY                                           ; SUDOWOODO
	db MOOD_CALM                                          ; POLITOED
	db MOOD_SHY                                           ; HOPPIP
	db MOOD_SHY                                           ; SKIPLOOM
	db MOOD_SHY        | ALWAYS_FRIENDLY                  ; JUMPLUFF
	db MOOD_SHY                                           ; AIPOM
	db MOOD_SHY                                           ; SUNKERN
	db MOOD_CALM                                          ; SUNFLORA
	db MOOD_SHY                                           ; YANMA
	db MOOD_SHY                                           ; WOOPER
	db MOOD_CALM                                          ; QUAGSIRE
	db MOOD_CALM                                          ; ESPEON
	db MOOD_CALM                                          ; UMBREON
	db MOOD_AGGRESSIVE                                    ; MURKROW
	db MOOD_CALM                                          ; SLOWKING
	db MOOD_SHY                          | GLOWS_AT_NIGHT ; MISDREAVUS
	db MOOD_CALM                                          ; UNOWN
	db MOOD_SHY                                           ; WOBBUFFET
	db MOOD_SHY                                           ; GIRAFARIG
	db MOOD_CALM                                          ; PINECO
	db MOOD_AGGRESSIVE                                    ; FORRETRESS
	db MOOD_SHY                                           ; DUNSPARCE
	db MOOD_AGGRESSIVE                                    ; GLIGAR
	db MOOD_AGGRESSIVE                                    ; STEELIX
	db MOOD_SHY                                           ; SNUBBULL
	db MOOD_AGGRESSIVE                                    ; GRANBULL
	db MOOD_AGGRESSIVE                                    ; QWILFISH
	db MOOD_AGGRESSIVE                                    ; SCIZOR
	db MOOD_CALM                                          ; SHUCKLE
	db MOOD_AGGRESSIVE                                    ; HERACROSS
	db MOOD_AGGRESSIVE                                    ; SNEASEL
	db MOOD_CALM                                          ; TEDDIURSA
	db MOOD_AGGRESSIVE                                    ; URSARING
	db MOOD_CALM                         | GLOWS_AT_NIGHT ; SLUGMA
	db MOOD_CALM                         | GLOWS_AT_NIGHT ; MAGCARGO
	db MOOD_SHY                                           ; SWINUB
	db MOOD_CALM                                          ; PILOSWINE
	db MOOD_SHY                                           ; CORSOLA
	db MOOD_SHY                                           ; REMORAID
	db MOOD_AGGRESSIVE                                    ; OCTILLERY
	db MOOD_SHY                                           ; DELIBIRD
	db MOOD_CALM                                          ; MANTINE
	db MOOD_AGGRESSIVE                                    ; SKARMORY
	db MOOD_AGGRESSIVE                   | GLOWS_AT_NIGHT ; HOUNDOUR
	db MOOD_AGGRESSIVE                   | GLOWS_AT_NIGHT ; HOUNDOOM
	db MOOD_CALM                                          ; KINGDRA
	db MOOD_SHY                                           ; PHANPY
	db MOOD_AGGRESSIVE                                    ; DONPHAN
	db MOOD_CALM                                          ; PORYGON2
	db MOOD_SHY                                           ; STANTLER
	db MOOD_SHY                                           ; SMEARGLE
	db MOOD_SHY                                           ; TYROGUE
	db MOOD_AGGRESSIVE                                    ; HITMONTOP
	db MOOD_SHY                                           ; SMOOCHUM
	db MOOD_SHY                                           ; ELEKID
	db MOOD_SHY                          | GLOWS_AT_NIGHT ; MAGBY
	db MOOD_CALM                                          ; MILTANK
	db MOOD_SHY        | ALWAYS_FRIENDLY                  ; BLISSEY
	db MOOD_SHY                                           ; RAIKOU
	db MOOD_SHY                                           ; ENTEI
	db MOOD_SHY                                           ; SUICUNE
	db MOOD_SHY                                           ; LARVITAR
	db MOOD_AGGRESSIVE                                    ; PUPITAR
	db MOOD_AGGRESSIVE                                    ; TYRANITAR
	db MOOD_CALM                                          ; LUGIA
	db MOOD_CALM                                          ; HO_OH
	db MOOD_CALM                                          ; CELEBI
	assert_table_length NUM_POKEMON
	db 0 ; unused
	db MOOD_CALM                                          ; EGG
	assert @ - WildMonAttributes == EGG
