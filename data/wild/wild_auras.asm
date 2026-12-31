; Pokemon that have these field moves in PokeWilds, by their wilds_data.asm files.
; (see engine/overworld/wildauras.asm)

WildHeadbuttMons:
	db SQUIRTLE
	db WARTORTLE
	db BLASTOISE
	db NIDORAN_F
	db NIDORINA
	db NIDOQUEEN
	db NIDORAN_M
	db NIDORINO
	db NIDOKING
	db SLOWPOKE
	db SLOWBRO
	db SLOWKING
	db SEEL
	db DEWGONG
	db DROWZEE
	db HYPNO
	db CUBONE
	db MAROWAK
	db KANGASKHAN
	db TAUROS
	db SNORLAX
	db HERACROSS
	db SNUBBULL
	db GRANBULL
	db TEDDIURSA
	db URSARING
	db -1 ; end

WildFlashMons:
; besides all Fire types
	db CHINCHOU
	db LANTURN
	db MAREEP
	db FLAAFFY
	db AMPHAROS
	db -1 ; end

WildCharmMons:
; It belongs to all Fairy types there. These became Fairy types in later games.
	db CLEFAIRY
	db CLEFABLE
	db JIGGLYPUFF
	db WIGGLYTUFF
	db MR__MIME
	db CLEFFA
	db IGGLYBUFF
	db TOGEPI
	db TOGETIC
	db MARILL
	db AZUMARILL
	db SNUBBULL
	db GRANBULL
	db -1 ; end

; what falls out of trees; PINECO only in the forest (see WildShakeTree)
WildTreeMons:
	table_width 1
	db LEDYBA
	db LEDYBA
	db SPEAROW
	db EXEGGCUTE
	db PINECO
	db PINECO
	db AIPOM
	db HERACROSS
	assert_table_length 8

WildNightTreeMons:
	table_width 1
	db HOOTHOOT
	db HOOTHOOT
	db SPINARAK
	db VENONAT
	db EXEGGCUTE
	db PINECO
	db AIPOM
	db HERACROSS
	assert_table_length 8

WildTreeItems:
	table_width 1
	db BERRY
	db BERRY
	db BERRY
	db PSNCUREBERRY
	db PRZCUREBERRY
	db MINT_BERRY
	db MYSTERYBERRY
	db GOLD_BERRY
	assert_table_length 8
