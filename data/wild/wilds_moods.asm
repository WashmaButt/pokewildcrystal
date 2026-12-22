; How visible wild Pokemon behave (see engine/overworld/wildmons_visible.asm).
; SWAP_COLORS is for those whose main color is the smaller one in their icon.

WildMonMoods:
	table_width 1
	db MOOD_SHY | SWAP_COLORS        ; BULBASAUR
	db MOOD_CALM | SWAP_COLORS       ; IVYSAUR
	db MOOD_CALM | SWAP_COLORS       ; VENUSAUR
	db MOOD_SHY | SWAP_COLORS        ; CHARMANDER
	db MOOD_CALM                     ; CHARMELEON
	db MOOD_AGGRESSIVE | SWAP_COLORS ; CHARIZARD
	db MOOD_SHY                      ; SQUIRTLE
	db MOOD_CALM                     ; WARTORTLE
	db MOOD_CALM                     ; BLASTOISE
	db MOOD_SHY | SWAP_COLORS        ; CATERPIE
	db MOOD_SHY                      ; METAPOD
	db MOOD_CALM                     ; BUTTERFREE
	db MOOD_SHY | SWAP_COLORS        ; WEEDLE
	db MOOD_SHY | SWAP_COLORS        ; KAKUNA
	db MOOD_AGGRESSIVE               ; BEEDRILL
	db MOOD_SHY | SWAP_COLORS        ; PIDGEY
	db MOOD_CALM | SWAP_COLORS       ; PIDGEOTTO
	db MOOD_CALM                     ; PIDGEOT
	db MOOD_SHY                      ; RATTATA
	db MOOD_AGGRESSIVE               ; RATICATE
	db MOOD_AGGRESSIVE               ; SPEAROW
	db MOOD_AGGRESSIVE               ; FEAROW
	db MOOD_AGGRESSIVE | SWAP_COLORS ; EKANS
	db MOOD_AGGRESSIVE | SWAP_COLORS ; ARBOK
	db MOOD_SHY                      ; PIKACHU
	db MOOD_CALM | SWAP_COLORS       ; RAICHU
	db MOOD_SHY | SWAP_COLORS        ; SANDSHREW
	db MOOD_CALM | SWAP_COLORS       ; SANDSLASH
	db MOOD_SHY                      ; NIDORAN_F
	db MOOD_CALM                     ; NIDORINA
	db MOOD_AGGRESSIVE               ; NIDOQUEEN
	db MOOD_SHY                      ; NIDORAN_M
	db MOOD_AGGRESSIVE               ; NIDORINO
	db MOOD_AGGRESSIVE               ; NIDOKING
	db MOOD_SHY                      ; CLEFAIRY
	db MOOD_CALM                     ; CLEFABLE
	db MOOD_SHY                      ; VULPIX
	db MOOD_CALM                     ; NINETALES
	db MOOD_SHY                      ; JIGGLYPUFF
	db MOOD_CALM                     ; WIGGLYTUFF
	db MOOD_SHY                      ; ZUBAT
	db MOOD_AGGRESSIVE | SWAP_COLORS ; GOLBAT
	db MOOD_SHY | SWAP_COLORS        ; ODDISH
	db MOOD_CALM | SWAP_COLORS       ; GLOOM
	db MOOD_CALM | SWAP_COLORS       ; VILEPLUME
	db MOOD_CALM | SWAP_COLORS       ; PARAS
	db MOOD_AGGRESSIVE | SWAP_COLORS ; PARASECT
	db MOOD_CALM                     ; VENONAT
	db MOOD_AGGRESSIVE               ; VENOMOTH
	db MOOD_SHY | SWAP_COLORS        ; DIGLETT
	db MOOD_SHY | SWAP_COLORS        ; DUGTRIO
	db MOOD_SHY                      ; MEOWTH
	db MOOD_AGGRESSIVE               ; PERSIAN
	db MOOD_SHY | SWAP_COLORS        ; PSYDUCK
	db MOOD_CALM                     ; GOLDUCK
	db MOOD_AGGRESSIVE | SWAP_COLORS ; MANKEY
	db MOOD_AGGRESSIVE               ; PRIMEAPE
	db MOOD_CALM | SWAP_COLORS       ; GROWLITHE
	db MOOD_AGGRESSIVE               ; ARCANINE
	db MOOD_SHY | SWAP_COLORS        ; POLIWAG
	db MOOD_CALM                     ; POLIWHIRL
	db MOOD_CALM | SWAP_COLORS       ; POLIWRATH
	db MOOD_SHY                      ; ABRA
	db MOOD_SHY                      ; KADABRA
	db MOOD_CALM                     ; ALAKAZAM
	db MOOD_CALM | SWAP_COLORS       ; MACHOP
	db MOOD_AGGRESSIVE | SWAP_COLORS ; MACHOKE
	db MOOD_AGGRESSIVE | SWAP_COLORS ; MACHAMP
	db MOOD_CALM | SWAP_COLORS       ; BELLSPROUT
	db MOOD_CALM | SWAP_COLORS       ; WEEPINBELL
	db MOOD_AGGRESSIVE | SWAP_COLORS ; VICTREEBEL
	db MOOD_CALM                     ; TENTACOOL
	db MOOD_AGGRESSIVE               ; TENTACRUEL
	db MOOD_CALM                     ; GEODUDE
	db MOOD_AGGRESSIVE               ; GRAVELER
	db MOOD_AGGRESSIVE               ; GOLEM
	db MOOD_SHY                      ; PONYTA
	db MOOD_AGGRESSIVE | SWAP_COLORS ; RAPIDASH
	db MOOD_CALM | SWAP_COLORS       ; SLOWPOKE
	db MOOD_CALM | SWAP_COLORS       ; SLOWBRO
	db MOOD_SHY | SWAP_COLORS        ; MAGNEMITE
	db MOOD_CALM | SWAP_COLORS       ; MAGNETON
	db MOOD_AGGRESSIVE               ; FARFETCH_D
	db MOOD_SHY                      ; DODUO
	db MOOD_AGGRESSIVE | SWAP_COLORS ; DODRIO
	db MOOD_CALM | SWAP_COLORS       ; SEEL
	db MOOD_CALM | SWAP_COLORS       ; DEWGONG
	db MOOD_CALM                     ; GRIMER
	db MOOD_AGGRESSIVE | SWAP_COLORS ; MUK
	db MOOD_CALM                     ; SHELLDER
	db MOOD_AGGRESSIVE               ; CLOYSTER
	db MOOD_SHY                      ; GASTLY
	db MOOD_AGGRESSIVE | SWAP_COLORS ; HAUNTER
	db MOOD_AGGRESSIVE | SWAP_COLORS ; GENGAR
	db MOOD_AGGRESSIVE               ; ONIX
	db MOOD_CALM                     ; DROWZEE
	db MOOD_CALM                     ; HYPNO
	db MOOD_CALM | SWAP_COLORS       ; KRABBY
	db MOOD_AGGRESSIVE | SWAP_COLORS ; KINGLER
	db MOOD_CALM | SWAP_COLORS       ; VOLTORB
	db MOOD_AGGRESSIVE               ; ELECTRODE
	db MOOD_SHY | SWAP_COLORS        ; EXEGGCUTE
	db MOOD_AGGRESSIVE | SWAP_COLORS ; EXEGGUTOR
	db MOOD_SHY                      ; CUBONE
	db MOOD_AGGRESSIVE               ; MAROWAK
	db MOOD_AGGRESSIVE | SWAP_COLORS ; HITMONLEE
	db MOOD_AGGRESSIVE | SWAP_COLORS ; HITMONCHAN
	db MOOD_CALM | SWAP_COLORS       ; LICKITUNG
	db MOOD_CALM                     ; KOFFING
	db MOOD_AGGRESSIVE               ; WEEZING
	db MOOD_AGGRESSIVE               ; RHYHORN
	db MOOD_AGGRESSIVE | SWAP_COLORS ; RHYDON
	db MOOD_SHY                      ; CHANSEY
	db MOOD_CALM | SWAP_COLORS       ; TANGELA
	db MOOD_AGGRESSIVE | SWAP_COLORS ; KANGASKHAN
	db MOOD_SHY                      ; HORSEA
	db MOOD_CALM                     ; SEADRA
	db MOOD_SHY | SWAP_COLORS        ; GOLDEEN
	db MOOD_AGGRESSIVE | SWAP_COLORS ; SEAKING
	db MOOD_SHY | SWAP_COLORS        ; STARYU
	db MOOD_CALM                     ; STARMIE
	db MOOD_CALM                     ; MR__MIME
	db MOOD_AGGRESSIVE               ; SCYTHER
	db MOOD_AGGRESSIVE | SWAP_COLORS ; JYNX
	db MOOD_AGGRESSIVE | SWAP_COLORS ; ELECTABUZZ
	db MOOD_AGGRESSIVE | SWAP_COLORS ; MAGMAR
	db MOOD_AGGRESSIVE | SWAP_COLORS ; PINSIR
	db MOOD_AGGRESSIVE               ; TAUROS
	db MOOD_CALM | SWAP_COLORS       ; MAGIKARP
	db MOOD_AGGRESSIVE               ; GYARADOS
	db MOOD_CALM                     ; LAPRAS
	db MOOD_CALM | SWAP_COLORS       ; DITTO
	db MOOD_SHY                      ; EEVEE
	db MOOD_CALM | SWAP_COLORS       ; VAPOREON
	db MOOD_CALM                     ; JOLTEON
	db MOOD_AGGRESSIVE               ; FLAREON
	db MOOD_CALM                     ; PORYGON
	db MOOD_SHY | SWAP_COLORS        ; OMANYTE
	db MOOD_CALM | SWAP_COLORS       ; OMASTAR
	db MOOD_SHY | SWAP_COLORS        ; KABUTO
	db MOOD_AGGRESSIVE               ; KABUTOPS
	db MOOD_AGGRESSIVE | SWAP_COLORS ; AERODACTYL
	db MOOD_CALM                     ; SNORLAX
	db MOOD_CALM                     ; ARTICUNO
	db MOOD_CALM                     ; ZAPDOS
	db MOOD_CALM                     ; MOLTRES
	db MOOD_SHY                      ; DRATINI
	db MOOD_CALM                     ; DRAGONAIR
	db MOOD_AGGRESSIVE | SWAP_COLORS ; DRAGONITE
	db MOOD_CALM                     ; MEWTWO
	db MOOD_CALM                     ; MEW
	db MOOD_SHY | SWAP_COLORS        ; CHIKORITA
	db MOOD_CALM | SWAP_COLORS       ; BAYLEEF
	db MOOD_CALM | SWAP_COLORS       ; MEGANIUM
	db MOOD_SHY                      ; CYNDAQUIL
	db MOOD_CALM                     ; QUILAVA
	db MOOD_AGGRESSIVE               ; TYPHLOSION
	db MOOD_SHY | SWAP_COLORS        ; TOTODILE
	db MOOD_CALM | SWAP_COLORS       ; CROCONAW
	db MOOD_AGGRESSIVE | SWAP_COLORS ; FERALIGATR
	db MOOD_SHY                      ; SENTRET
	db MOOD_SHY                      ; FURRET
	db MOOD_SHY                      ; HOOTHOOT
	db MOOD_CALM                     ; NOCTOWL
	db MOOD_SHY                      ; LEDYBA
	db MOOD_CALM | SWAP_COLORS       ; LEDIAN
	db MOOD_CALM | SWAP_COLORS       ; SPINARAK
	db MOOD_AGGRESSIVE               ; ARIADOS
	db MOOD_AGGRESSIVE | SWAP_COLORS ; CROBAT
	db MOOD_CALM                     ; CHINCHOU
	db MOOD_CALM                     ; LANTURN
	db MOOD_SHY                      ; PICHU
	db MOOD_SHY                      ; CLEFFA
	db MOOD_SHY                      ; IGGLYBUFF
	db MOOD_SHY                      ; TOGEPI
	db MOOD_CALM                     ; TOGETIC
	db MOOD_SHY                      ; NATU
	db MOOD_CALM                     ; XATU
	db MOOD_SHY                      ; MAREEP
	db MOOD_CALM | SWAP_COLORS       ; FLAAFFY
	db MOOD_CALM | SWAP_COLORS       ; AMPHAROS
	db MOOD_CALM | SWAP_COLORS       ; BELLOSSOM
	db MOOD_SHY                      ; MARILL
	db MOOD_CALM                     ; AZUMARILL
	db MOOD_SHY                      ; SUDOWOODO
	db MOOD_CALM | SWAP_COLORS       ; POLITOED
	db MOOD_SHY                      ; HOPPIP
	db MOOD_SHY                      ; SKIPLOOM
	db MOOD_SHY                      ; JUMPLUFF
	db MOOD_SHY                      ; AIPOM
	db MOOD_SHY | SWAP_COLORS        ; SUNKERN
	db MOOD_CALM | SWAP_COLORS       ; SUNFLORA
	db MOOD_SHY | SWAP_COLORS        ; YANMA
	db MOOD_SHY | SWAP_COLORS        ; WOOPER
	db MOOD_CALM | SWAP_COLORS       ; QUAGSIRE
	db MOOD_CALM                     ; ESPEON
	db MOOD_CALM | SWAP_COLORS       ; UMBREON
	db MOOD_AGGRESSIVE | SWAP_COLORS ; MURKROW
	db MOOD_CALM | SWAP_COLORS       ; SLOWKING
	db MOOD_SHY | SWAP_COLORS        ; MISDREAVUS
	db MOOD_CALM | SWAP_COLORS       ; UNOWN
	db MOOD_SHY                      ; WOBBUFFET
	db MOOD_SHY | SWAP_COLORS        ; GIRAFARIG
	db MOOD_CALM | SWAP_COLORS       ; PINECO
	db MOOD_AGGRESSIVE               ; FORRETRESS
	db MOOD_SHY | SWAP_COLORS        ; DUNSPARCE
	db MOOD_AGGRESSIVE               ; GLIGAR
	db MOOD_AGGRESSIVE | SWAP_COLORS ; STEELIX
	db MOOD_SHY | SWAP_COLORS        ; SNUBBULL
	db MOOD_AGGRESSIVE | SWAP_COLORS ; GRANBULL
	db MOOD_AGGRESSIVE | SWAP_COLORS ; QWILFISH
	db MOOD_AGGRESSIVE               ; SCIZOR
	db MOOD_CALM                     ; SHUCKLE
	db MOOD_AGGRESSIVE | SWAP_COLORS ; HERACROSS
	db MOOD_AGGRESSIVE | SWAP_COLORS ; SNEASEL
	db MOOD_CALM | SWAP_COLORS       ; TEDDIURSA
	db MOOD_AGGRESSIVE               ; URSARING
	db MOOD_CALM                     ; SLUGMA
	db MOOD_CALM | SWAP_COLORS       ; MAGCARGO
	db MOOD_SHY | SWAP_COLORS        ; SWINUB
	db MOOD_CALM | SWAP_COLORS       ; PILOSWINE
	db MOOD_SHY                      ; CORSOLA
	db MOOD_SHY | SWAP_COLORS        ; REMORAID
	db MOOD_AGGRESSIVE               ; OCTILLERY
	db MOOD_SHY                      ; DELIBIRD
	db MOOD_CALM | SWAP_COLORS       ; MANTINE
	db MOOD_AGGRESSIVE               ; SKARMORY
	db MOOD_AGGRESSIVE               ; HOUNDOUR
	db MOOD_AGGRESSIVE | SWAP_COLORS ; HOUNDOOM
	db MOOD_CALM                     ; KINGDRA
	db MOOD_SHY | SWAP_COLORS        ; PHANPY
	db MOOD_AGGRESSIVE               ; DONPHAN
	db MOOD_CALM                     ; PORYGON2
	db MOOD_SHY | SWAP_COLORS        ; STANTLER
	db MOOD_SHY | SWAP_COLORS        ; SMEARGLE
	db MOOD_SHY | SWAP_COLORS        ; TYROGUE
	db MOOD_AGGRESSIVE | SWAP_COLORS ; HITMONTOP
	db MOOD_SHY                      ; SMOOCHUM
	db MOOD_SHY                      ; ELEKID
	db MOOD_SHY | SWAP_COLORS        ; MAGBY
	db MOOD_CALM | SWAP_COLORS       ; MILTANK
	db MOOD_SHY                      ; BLISSEY
	db MOOD_CALM                     ; RAIKOU
	db MOOD_CALM                     ; ENTEI
	db MOOD_CALM                     ; SUICUNE
	db MOOD_SHY | SWAP_COLORS        ; LARVITAR
	db MOOD_AGGRESSIVE | SWAP_COLORS ; PUPITAR
	db MOOD_AGGRESSIVE | SWAP_COLORS ; TYRANITAR
	db MOOD_CALM                     ; LUGIA
	db MOOD_CALM | SWAP_COLORS       ; HO_OH
	db MOOD_CALM                     ; CELEBI
	assert_table_length NUM_POKEMON
