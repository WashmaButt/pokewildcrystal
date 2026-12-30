; What a base is good for. Pokemon of the player that live in a yard with a closed fence gather wood and
; stone there. Which of them, and how much, depends on their types. Doors are shown on the world map.

WildPenScript::
; Part of WildHomeTalkScript: the text box is open, and wStringBuffer3 has the name of the Pokemon.
	callasm WildCheckPen
	iffalse .Done
	ifequal WILD_PEN_NOTHING_YET, .NothingYet
	writetext WildPenWorkedText
	promptbutton
	ifequal WILD_PEN_WOOD, .Wood
	ifequal WILD_PEN_STONE, .Stone
	writetext WildPenBothText
	sjump .Got

.Wood:
	writetext WildPenWoodText
	sjump .Got

.Stone:
	writetext WildPenStoneText
.Got:
	playsound SFX_ITEM
	waitsfx
	promptbutton
.Done:
	end

.NothingYet:
	writetext WildPenNothingYetText
	promptbutton
	end

	const_def
	const WILD_PEN_NONE        ; 0
	const WILD_PEN_WOOD        ; 1
	const WILD_PEN_STONE       ; 2
	const WILD_PEN_BOTH        ; 3
	const WILD_PEN_NOTHING_YET ; 4

WildCheckPen:
; If the Pokemon in front of the player is in a yard, give the player what it has gathered since the last
; time, for up to MAX_WILD_PEN_DAYS days. Set wScriptVar to WILD_PEN_*, and wStringBuffer2 to how much
; wood and stone that was.
	xor a ; WILD_PEN_NONE
	ld [wScriptVar], a
	call GetFacingTileCoord
	farcall WildIsFencedIn
	ret nc

	ld a, WILD_PEN_NOTHING_YET
	ld [wScriptVar], a
	ld a, [wWildHomeDay]
	ld b, a
	ld a, [wCurDay]
	sub b
	ret z
	jr nc, .got_days
	add 20 * 7 ; wCurDay starts again
.got_days
	cp MAX_WILD_PEN_DAYS + 1
	jr c, .got_max
	ld a, MAX_WILD_PEN_DAYS
.got_max
	push af
	ld bc, 0
	ld a, [wBaseType1]
	call .AddType
	ld a, [wBaseType2]
	call .AddType
	pop af
	ld d, a
	xor a
	ld e, a
.day_loop
	add b
	push af
	ld a, e
	add c
	ld e, a
	pop af
	dec d
	jr nz, .day_loop
	ld b, a
	ld c, e

	ld hl, wStringBuffer2
	ld a, b
	ld [hli], a
	ld [hl], c
	assert WILD_PEN_BOTH == WILD_PEN_WOOD | WILD_PEN_STONE
	and a
	jr z, .no_wood
	ld a, WILD_PEN_WOOD
.no_wood
	ld d, a
	ld a, c
	and a
	jr z, .no_stone
	ld a, WILD_PEN_STONE
.no_stone
	or d
	ld [wScriptVar], a
	farcall WildAddMaterials
; wWildHomeDay stays the same, so that there can still be a gift too.
	farcall WildSetHomeDay
	ret

.AddType:
; Add what type a gathers in a day to b and c.
	cp UNUSED_TYPES
	jr c, .got_type
	sub UNUSED_TYPES_END - UNUSED_TYPES
.got_type
	ld e, a
	ld d, 0
	ld hl, WildPenMaterials
	add hl, de
	add hl, de
	ld a, [hli]
	add b
	ld b, a
	ld a, [hl]
	add c
	ld c, a
	ret

WildPenMaterials:
; wood and stone per day. Pokemon with only one type get it twice.
	table_width 2
	db 1, 1 ; NORMAL
	db 1, 2 ; FIGHTING
	db 2, 0 ; FLYING
	db 1, 1 ; POISON
	db 0, 2 ; GROUND
	db 0, 3 ; ROCK
	db 0, 0 ; BIRD
	db 2, 0 ; BUG
	db 1, 1 ; GHOST
	db 0, 3 ; STEEL
	db 0, 2 ; FIRE
	db 1, 1 ; WATER
	db 3, 0 ; GRASS
	db 1, 1 ; ELECTRIC
	db 1, 1 ; PSYCHIC_TYPE
	db 0, 2 ; ICE
	db 1, 2 ; DRAGON
	db 1, 1 ; DARK
	assert_table_length TYPES_END - (UNUSED_TYPES_END - UNUSED_TYPES)

WildPenWorkedText:
	text_ram wStringBuffer3
	text " worked"
	line "in its pen!"
	done

WildPenWoodText:
	text "You got @"
	text_decimal wStringBuffer2, 1, 2
	text " WOOD!"
	done

WildPenStoneText:
	text "You got @"
	text_decimal wStringBuffer2 + 1, 1, 2
	text " STONE!"
	done

WildPenBothText:
	text "You got @"
	text_decimal wStringBuffer2, 1, 2
	text " WOOD"
	line "and @"
	text_decimal wStringBuffer2 + 1, 1, 2
	text " STONE!"
	done

WildPenNothingYetText:
	text_ram wStringBuffer3
	text " gathers"
	line "things in its pen."

	para "Come back"
	line "tomorrow!"
	done

WildNextDoorOnMap::
; Look for the next door in sWildBuilds that the world map can show. bc is how many pieces to skip.
; Return carry, its block in e, d and the next bc if there is one. The upper two bits of b are the page
; of the block.
	ld a, [wWildSky]
	and a
	ret nz
	ld a, [wMapTileset]
	cp TILESET_WILDS_UG_ROCK
	ccf
	jp c, .underground
	ld a, BANK(sWildBuilds)
	call OpenSRAM
	ld hl, sWildBuilds
	add hl, bc
	add hl, bc
	add hl, bc
.loop
	ld a, b
	cp HIGH(NUM_WILD_BUILDS)
	jr nz, .not_last
	ld a, c
	cp LOW(NUM_WILD_BUILDS)
	jr z, .none
.not_last
	inc bc
	ld a, [hli] ; WILD_BUILD_KIND
	ld e, [hl] ; WILD_BUILD_X
	inc hl
	ld d, [hl] ; WILD_BUILD_Y
	inc hl
	srl a
	srl a
	sub BUILD_DOOR
	jr c, .loop
	and NUM_HOUSE_PARTS - 1
	jr nz, .loop
	call .GetPage
	ld a, [wWildMapWorldView]
	and a
	jr nz, .found
; Houses that are too far away aren't shown at the edge. Only the camp is.
	ld a, [wWildMapPlayerX]
	cpl
	inc a
	add e
	add 60
	cp 60 + 52
	jr nc, .loop
	ld a, [wWildMapPlayerY]
	cpl
	inc a
	add d
	add 60
	cp 60 + 52
	jr nc, .loop
; Are they on the right page for that?
	push bc
	ld a, [wWildMapPlayerY]
	ld b, a
	ld a, d
	sub b
	call .IsPastEdge
	add a
	ld c, a
	ld a, [wWildMapPlayerX]
	ld b, a
	ld a, e
	sub b
	call .IsPastEdge
	or c
	ld b, a
	ld a, [wWildMapPlayerPage]
	xor b
	ld b, a
	ldh a, [hMathBuffer]
	cp b
	pop bc
	jr nz, .loop
.found
	call CloseSRAM
	ldh a, [hMathBuffer]
	rrca
	rrca
	or b
	ld b, a
	scf
	ret

.IsPastEdge:
; like in WildGetBlockPage
	rla
	adc 0
	and 1
	ret

.GetPage:
; Set hMathBuffer to the page of piece bc - 1. Preserves the other registers but a.
	push hl
	push bc
	ld a, LOW(NUM_WILD_BUILDS + 1)
	sub c
	ld c, a
	ld a, HIGH(NUM_WILD_BUILDS + 1)
	sbc b
	ld b, a
	ld hl, sWildBuildPages
	call WildGetEntryPage
	ldh [hMathBuffer], a
	pop bc
	pop hl
	ret

.none
	call CloseSRAM
.underground
	and a
	ret
