; More field moves from PokeWilds, for the generated world. A Pokemon has them because of its
; species or type, whatever moves it knows.
; - HEADBUTT: shake a tree. A Pokemon or a berry may fall out, once a day for each tree.
; The others last until another field move is used, or until the same one is chosen again. The
; one that's being used is in wWildRepel:
; - REPEL: wild Pokemon stay away, if the user is strong enough (see WildIsRepelled).
; - CHARM: those of a lower level than the user don't attack or run away.
; - FLASH: the player has a light at night.

WildGetMoreFieldMoves::
; Return more field moves of species [wCurPartySpecies] in e, as a set of WILD_*_F bits.
; e has the ones from WildGetFieldMoves, which also loaded the base data.
	ld b, e
	ld e, 0
	ld a, [wMapTileset]
	cp TILESET_WILDS
	jr nz, .no_flash
	ld hl, WildHeadbuttMons
	call .IsInList
	jr nc, .no_headbutt
	set WILD_HEADBUTT_F, e
.no_headbutt
; Fire types that the player can ride glow already.
	bit WILD_RIDE_F, b
	jr nz, .no_flash
	push bc
	push de
	farcall WildCheckIfDark
	pop de
	pop bc
	jr nz, .no_flash
	ld a, FIRE
	call .IsType
	jr c, .flash
	ld hl, WildFlashMons
	call .IsInList
	jr nc, .no_flash
.flash
	set WILD_FLASH_F, e
.no_flash
	ld hl, WildCharmMons
	call .IsInList
	ret nc
	set WILD_CHARM_F, e
	ret

.IsType:
; Return carry if it has type a.
	ld hl, wBaseType1
	cp [hl]
	scf
	ret z
	inc hl
	cp [hl]
	scf
	ret z
	and a
	ret

.IsInList:
	push bc
	push de
	ld a, [wCurPartySpecies]
	ld de, 1
	call IsInArray
	pop de
	pop bc
	ret

WildAuraFunction::
; Start or stop using the WILD_USING_* in c.
	ld a, [wWildRepel]
	cp c
	jr z, .queue
	ld a, [wPlayerState]
	cp PLAYER_RIDE
	jr nc, .failed
	ld a, c
	cp WILD_USING_FLASH
	jr z, .queue
; Remember who it is, because its level matters.
	ld a, [wCurPartySpecies]
	ld [wWildCharmer], a
.queue
	ld a, c
	ld [wWildNextMount], a
	ld hl, WildAuraScript
	call QueueScript
	farcall GetPartyNickname
	ld a, TRUE
	ld [wFieldMoveSucceeded], a
	ret

.failed
	farcall WildFieldMoveFailed
	ret

WildFlashFunction::
; For the move, too. Return carry if it can be used here: at night, outside.
	call CheckWilds
	ret nc
	farcall WildCheckIfDark
	jr nz, .no
	ld c, WILD_USING_FLASH
	call WildAuraFunction
	scf
	ret

.no
	and a
	ret

WildAuraScript:
	refreshmap
	special UpdateTimePals
	callasm .Switch
	callasm WildCheckFastMoves
	iftrue .Fast
	readmem wWildRepel
	iffalse .Stopped
	writetext WildUsingText
	playsound SFX_SQUEAK
	sjump .Done
.Stopped:
	writetext WildStoppedUsingText
.Done:
	waitbutton
	closetext
	end

.Fast:
	closetext
	readmem wWildRepel
	iffalse .FastStopped
	playsound SFX_SQUEAK
.FastStopped:
	callasm WildPopUpAura
	end

.Switch:
; Set wScriptVar if it has started, and get its name.
	ld a, [wWildNextMount]
	ld b, a
	dec a
	ld hl, .Names
	push bc
	call GetNthString
	ld d, h
	ld e, l
	ld hl, wStringBuffer4
	call CopyName2
	pop bc
	ld hl, wWildRepel
	ld a, [hl]
	cp b
	ld a, b
	jr nz, .got_state
	xor a
.got_state
	ld [hl], a
	ld [wScriptVar], a
	ret

.Names:
; entries correspond to WILD_USING_* constants
	list_start
	li "REPEL"
	li "CHARM"
	li "FLASH"
	assert_list_length NUM_WILD_USING

WildUsingText:
	text_ram wStringBuffer3
	text " is"
	line "using @"
	text_ram wStringBuffer4
	text "!"
	done

WildStoppedUsingText:
	text_ram wStringBuffer3
	text " is"
	line "using @"
	text_ram wStringBuffer4
	text " no"
	cont "more."
	done

WildIsCharmed::
; Return carry if the party has a Pokemon that uses CHARM well enough for a wild one at level b.
; Preserves bc and de.
	ld a, [wWildRepel]
	cp WILD_USING_CHARM
	jr nz, .no
	ld a, [wWildCharmer]
	and a
	jr nz, .got_charmer
; It was in this variable in an older version.
	ld a, [wWildMount]
	ld [wWildCharmer], a
.got_charmer
	push de
	ld a, [wPartyCount]
	ld d, a
	ld hl, wPartyMon1Species
.loop
	ld a, [wWildCharmer]
	cp [hl]
	jr nz, .next
	push hl
	push de
	ld de, MON_LEVEL
	add hl, de
	pop de
	ld a, b
	cp [hl]
	pop hl
	jr c, .done
.next
	push de
	ld de, PARTYMON_STRUCT_LENGTH
	add hl, de
	pop de
	dec d
	jr nz, .loop
	and a
.done
	pop de
	ret

.no
	and a
	ret

WildFossilScript:
; A Pokemon has come out of the ground: [wTempWildMonSpecies], at level [wCurPartyLevel].
	callasm .Calm
	iftrue .StaysCalm
	randomwildmon ; uses wTempWildMonSpecies
	startbattle
	reloadmapafterbattle
	end

.StaysCalm:
	callasm WildSetScriptVarToSlot
	cry 0
	end

.Calm:
; With CHARM, put it in front of the player instead. Set wScriptVar if that's possible.
	xor a
	ld [wScriptVar], a
	ld a, [wCurPartyLevel]
	ld b, a
	call WildIsCharmed
	ret nc
	ld c, 0
.slot_loop
	push bc
	farcall WildIsSlotReserved
	pop bc
	jr nc, .got_slot
	inc c
	ld a, c
	cp NUM_WILD_MONS
	jr nz, .slot_loop
	ret

.got_slot
	ld a, c
	ld [wWildMonSlot], a
	ld b, 0
	ld hl, wWildMonSpecies
	add hl, bc
	ld a, [hl]
	and a
	jr z, .free
	farcall WildRemoveMon
.free
	call GetFacingTileCoord
	ld a, d
	ld [wWildMonNewX], a
	ld a, e
	ld [wWildMonNewY], a
	ld a, SPRITEMOVEDATA_WILD_MON
	ld [wWildMonNewMovement], a
	farcall WildAddMon
	farcall WildRollShiny
	ld a, TRUE
	ld [wScriptVar], a
	ret

WildSetScriptVarToSlot:
	farcall WildSetScriptVarToMon
	ret

WildHeadbuttFromMenu::
; Return carry if there's a tree in front of the player.
	farcall WildFindHarvest
	ret nc
	ld a, [wWildHarvestLoot]
	cp NUM_APRICORN_LOOTS
	ret nc
	farcall WildIsStrongEnough
	jr c, .strong_enough
	farcall WildQueueTooWeakScript
	ret
.strong_enough
	ld hl, WildHeadbuttScript
	call QueueScript
	ld a, TRUE
	ld [wFieldMoveSucceeded], a
	scf
	ret

WildHeadbuttScript:
	refreshmap
	special UpdateTimePals
	callasm WildCheckFastMoves
	iftrue .Shake
	callasm .GetNickname
	writetext .UsedText
.Shake:
	closetext
	playsound SFX_HEADBUTT
	earthquake 16
	waitsfx
	callasm WildShakeTree
	ifequal WILD_TREE_MON, .Pokemon
	iffalse .Nothing
	callasm WildCheckFastMoves
	iftrue .FastItem
	opentext
	readmem wCurItem
	getitemname STRING_BUFFER_3, USE_SCRIPT_VAR
	writetext .ItemText
	playsound SFX_ITEM
	waitsfx
	waitbutton
	closetext
	end

.FastItem:
	callasm WildPopUpItem
	end

.Nothing:
	callasm WildCheckFastMoves
	iftrue .FastNothing
	opentext
	writetext .NothingText
	waitbutton
	closetext
	end

.FastNothing:
	callasm WildPopUpNothing
	end

.Pokemon:
	randomwildmon ; uses wTempWildMonSpecies
	startbattle
	reloadmapafterbattle
	end

.GetNickname:
	farcall GetPartyNickname
	ret

.UsedText:
	text_far _UseHeadbuttText
	text_end

.NothingText:
	text_far _HeadbuttNothingText
	text_end

.ItemText:
	text "A @"
	text_ram wStringBuffer3
	text ""
	line "fell from a tree!"
	done

WildShakeTree:
; Set wScriptVar to WILD_TREE_MON, to an item, or to FALSE if there's nothing left today.
	xor a
	ld [wScriptVar], a
	farcall WildGetFacingHarvest
	farcall WildGetHarvestCoords
	ld hl, wWildHarvests
	ld c, NUM_WILD_HARVESTS
.loop
	ld a, [hli]
	cp HARVEST_SHAKEN
	ld a, [hli]
	jr nz, .next
	cp d
	jr nz, .next
	ld a, [hl]
	cp e
	jr nz, .next
	push hl
	farcall WildIsHarvestHere
	pop hl
	ret z
.next
	inc hl
	dec c
	jr nz, .loop
	ld b, HARVEST_SHAKEN
	farcall WildRememberHarvest.got_coords

	call Random
	cp WILD_TREE_MON_CHANCE
	jr c, .pokemon
	cp WILD_TREE_MON_CHANCE + WILD_TREE_ITEM_CHANCE
	ret nc
	ld hl, WildTreeItems
	call .Choose
	ld [wCurItem], a
	ld a, 1
	ld [wItemQuantityChange], a
	call ReceiveItem
	ret nc
	ld a, [wCurItem]
	ld [wScriptVar], a
	ret

.pokemon
	farcall ChooseWildsEncounter ; for the level
	ld hl, WildTreeMons
	ld a, [wTimeOfDay]
	cp NITE_F
	jr nz, .got_mons
	ld hl, WildNightTreeMons
.got_mons
	call .Choose
	cp PINECO
	jr nz, .got_mon
; It lives only in the forest (see data/wild/wilds.asm).
	ld a, [wWildBiome]
	cp BIOME_FOREST
	ld a, PINECO
	jr z, .got_mon
	ld a, AIPOM
.got_mon
	ld [wTempWildMonSpecies], a
	ld a, BATTLETYPE_TREE
	ld [wBattleType], a
	ld a, WILD_TREE_MON
	ld [wScriptVar], a
	ret

.Choose:
	call Random
	and %111
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]
	ret

WildRollShiny::
; Decide if the new wild Pokemon in slot [wWildMonSlot] is shiny, with the same odds as in a
; battle. If so, it has other colors, and the player hears it.
	ld a, [wWildMonSlot]
	ld c, a
	ld b, 0
	ld hl, wWildMonSpecies
	add hl, bc
	ld a, [hl]
	cp UNOWN ; the shape may not be possible yet
	ret z
	call WildGetShinyTries
.try
	push bc
	call WildDrawDVs
	call WildAreDVsShiny
	pop bc
	jr z, .shiny
	dec e
	jr nz, .try
	ret

.shiny
	ld hl, WildShinyBits
	add hl, bc
	ld a, [wWildMonAlert]
	or [hl]
	ld [wWildMonAlert], a
	ld de, SFX_SHINE
	call PlaySFX
	farcall WildLoadMonPals
	farcall ApplyWildMonPals
	ret

WildShinyBits:
	db 1 << 4, 1 << 5, 1 << 6, 1 << 7

WildPrepareMon::
; Remember what's special about the visible Pokemon in slot c, before it's battled or joins the
; player.
	ld d, 1 << WILD_BATTLE_FIXED_F
	ld a, c
	ld hl, WildShinyBits
	add l
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	ld a, [wWildMonAlert]
	and [hl]
	jr z, .not_shiny
	set WILD_BATTLE_SHINY_F, d
.not_shiny
	ld hl, wWildMonFriendly
	ld a, [hl]
	and WILD_MON_BITS
	or d
	ld [hl], a
	ret

WildAdjustDVs::
; Change the random DVs in bc if they're for a visible Pokemon, to make it shiny only if it was.
; For another one, the SHINY_CHARM gives them more chances.
	ld hl, wWildMonFriendly
	bit WILD_BATTLE_FIXED_F, [hl]
	jr z, .not_visible
	bit WILD_BATTLE_SHINY_F, [hl]
	jr z, .not_shiny
	ld a, b
	and ~WILD_SHINY_MASK
	or WILD_SHINY_DVS
	ld b, a
	ld c, SPDSPCDV_SHINY
	ret

.not_shiny
	call WildAreDVsShiny
	ret nz
	inc c
	ret

.not_visible
	call WildGetShinyTries
.try
	dec e
	ret z
	call WildAreDVsShiny
	ret z
	call WildDrawDVs
	jr .try

WildGetShinyTries::
; Return in e how many times the DVs of a new Pokemon can be drawn until they're shiny: more than
; once if the player has the SHINY_CHARM. Nothing else makes a Pokemon shiny, so it's also shiny in
; the original games after a trade.
	ld e, 1
	ld a, [wBagQuantities + SHINY_CHARM - 1]
	and a
	ret z
	ld e, 1 + SHINY_CHARM_REROLLS
	ret

WildDrawDVs:
; Return random DVs in bc.
	call Random
	ld b, a
	call Random
	ld c, a
	ret

WildAreDVsShiny::
; Return z if the DVs in bc are those of a shiny Pokemon (see CheckShininess).
	ld a, c
	cp SPDSPCDV_SHINY
	ret nz
	ld a, b
	and WILD_SHINY_MASK
	cp WILD_SHINY_DVS
	ret

INCLUDE "data/wild/wild_auras.asm"
