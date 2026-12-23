; The pages of the notebook about a Pokemon of a party or a box. See engine/pokedex/notebook.asm.

	const_def
	const MONTAB_INFO
	const MONTAB_MOVES
	const MONTAB_MEMO
DEF NUM_MONTABS EQU const_value

MonNotebook::
; Show Pokemon [wCurPartyMon] of the kind [wMonType], until the player presses B.
	ld a, DEXPAGE_MON
	ld [wDexSingle], a
	xor a
	ld [wDexTab], a
	ldh a, [hInMenu]
	push af
	ld a, TRUE
	ldh [hInMenu], a
	call DexNotebook_LoadCommonGFX
	call LoadFontsBattleExtra
	call DexNotebook_LoadEntry.LoadDigits
	ld de, MonPageGFX
	ld b, BANK(MonPageGFX)
	call DexNotebook_LoadEntry.LoadPageGFX
	call MonNotebook_LoadMon
.loop
	call JoyTextDelay
	call MonNotebook_Update
	push af
	call DelayFrame
	pop af
	jr nc, .loop
	pop af
	ldh [hInMenu], a
	jp DexNotebook_Leave

MonNotebook_LoadMon:
	farcall StatsScreen_CopyToTempMon
	ld a, [wCurPartySpecies]
	ld [wTempSpecies], a
	ld [wCurSpecies], a
	call GetBaseData
	ld hl, wTempMonDVs
	predef GetUnownLetter
	ld de, vTiles2
	predef GetMonFrontpic
	xor a
	ldh [hBGMapMode], a
	call DexNotebook_LoadEntryMon.LoadPanels
	call DexNotebook_LoadEntryMon.LoadStrip
	call MonNotebook_DrawTab
	ld a, [wCurPartySpecies]
	ld [wTempSpecies], a ; also used to print numbers
	call .LoadPalettes
	call DexNotebook_LoadEntryMon.DrawSprites
	ld a, [wCurPartySpecies]
	cp EGG
	ret z
	ld a, [wTempMonHP]
	ld b, a
	ld a, [wTempMonHP + 1]
	or b
	ret z
	ld a, [wCurPartySpecies]
	jp PlayMonCry2

.LoadPalettes:
	call DexNotebook_LoadEntryMon.LoadPalettes
	ld bc, wTempMonDVs
	farcall CheckShininess
	ret nc
	ld a, [wTempSpecies]
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, PokemonPalettes + 2 * COLOR_SIZE
	add hl, de
	ldh a, [rWBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rWBK], a
	push hl
	ld de, wBGPals1 palette 1 color 1
	call DexNotebook_LoadEntryMon.CopyMonPalette
	pop hl
	ld de, wBGPals2 palette 1 color 1
	call DexNotebook_LoadEntryMon.CopyMonPalette
	pop af
	ldh [rWBK], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

MonNotebook_GetStripMon:
; Return the species at position c next to the current Pokemon in a, or 0. Preserve bc.
	ld a, c
	cp DEX_STRIP_ICONS / 2
	ld a, [wCurPartySpecies]
	ret z
	ld a, [wMonType]
	cp TEMPMON
	jr z, .box
	assert PARTYMON == 0 && OTPARTYMON == 1
	cp OTPARTYMON + 1
	jr nc, .none
	and a
	ld hl, wPartyCount
	jr z, .got_party
	ld hl, wOTPartyCount
.got_party
	ld a, [wCurPartyMon]
	add c
	sub DEX_STRIP_ICONS / 2
	jr c, .none
	cp [hl]
	jr nc, .none
	inc hl
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	ret
.none
	xor a
	ret
.box
	ld hl, wStorageBoxCount
	jr .got_party

MonNotebook_Update:
; Return carry when it's time to leave.
	ld a, [wMonType]
	cp TEMPMON
	jr nz, .not_box
	farcall StatsScreenDPad
	ld a, [wMenuJoypad]
	and PAD_DOWN | PAD_UP
	jp nz, .new_mon
.not_box
	ldh a, [hJoyPressed]
	ld b, a
	and PAD_B
	jr nz, .leave
	ld hl, wDexTab
	bit B_PAD_A, b
	jr nz, .a
	bit B_PAD_RIGHT, b
	jr nz, .right
	bit B_PAD_LEFT, b
	jr nz, .left
	ld a, [wMonType]
	cp OTPARTYMON + 1
	jr nc, .no_carry
	ldh a, [hJoyLast]
	ld b, a
	bit B_PAD_DOWN, b
	jr nz, .down
	bit B_PAD_UP, b
	jr nz, .up
.no_carry
	and a
	ret

.leave
	scf
	ret

.a
	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .leave
	ld a, [hl]
	cp NUM_MONTABS - 1
	jr nc, .leave
.right
	ld a, [hl]
	cp NUM_MONTABS - 1
	jr nc, .no_carry
	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .no_carry
	inc [hl]
	jr .draw_tab

.left
	ld a, [hl]
	and a
	jr z, .no_carry
	dec [hl]
.draw_tab
	call MonNotebook_DrawTab
	call DexNotebook_LoadEntryMon.DrawSprites
	and a
	ret

.up
	ld a, [wCurPartyMon]
	and a
	jr z, .no_carry
	dec a
	jr .got_mon

.down
	ld a, [wMonType]
	and a
	ld a, [wPartyCount]
	jr z, .got_count
	ld a, [wOTPartyCount]
.got_count
	ld b, a
	ld a, [wCurPartyMon]
	inc a
	cp b
	jr nc, .no_carry
.got_mon
	ld [wCurPartyMon], a
	ld c, a
	ld b, 0
	ld a, [wMonType]
	and a
	ld hl, wOTPartySpecies
	jr nz, .got_species
	ld a, c
	inc a
	ld [wPartyMenuCursor], a
	ld hl, wPartySpecies
.got_species
	add hl, bc
	ld a, [hl]
	ld [wCurPartySpecies], a
.new_mon
	ld a, [wCurPartySpecies]
	cp EGG
	jr nz, .not_egg
	xor a
	ld [wDexTab], a
.not_egg
	call DexNotebook_UpdateEntry.HideMon
	call MonNotebook_LoadMon
	and a
	ret

MonNotebook_DrawTab:
	xor a
	ldh [hBGMapMode], a
	ld hl, MonPageTilemap
	ld de, MonPageAttrmap
	ld a, [wDexTab]
	and a
	jr nz, .got_page
	assert MONTAB_INFO == 0
	ld hl, MonInfoTilemap
	ld de, MonInfoAttrmap
.got_page
	call DexNotebook_LoadPage

	ld a, [wDexTab]
	ld hl, MonTabTilemaps
	ld bc, 2 * SCREEN_HEIGHT * 2
	call AddNTimes
	decoord 18, 0
	call DexNotebook_DrawTab.CopyTabs
	decoord 18, 0, wAttrmap
	call DexNotebook_DrawTab.CopyTabs

	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .egg
	farcall StatsScreen_GetNickname
	ld de, wStringBuffer1
	hlcoord 6, 1
	ld c, MON_NAME_LENGTH - 1
	call DexNotebook_PlaceCentered
	farcall GetGender
	jr c, .got_gender
	ld a, '♂'
	jr nz, .male
	ld a, '♀'
.male
	hlcoord 16, 1
	ld [hl], a
.got_gender
	ld a, [wDexTab]
	ld hl, .Tabs
	rst JumpTable
	jp HDMATransferTilemapAndAttrmap_Menu

.Tabs:
	table_width 2
	dw MonNotebook_DrawInfo
	dw MonNotebook_DrawMoves
	dw MonNotebook_DrawMemo
	assert_table_length NUM_MONTABS

.egg
	hlcoord 6, 1
	ld de, .Egg
	ld c, MON_NAME_LENGTH - 1
	call DexNotebook_PlaceCentered
; no stats
	hlcoord 5, 12
	lb bc, 5, 13
	call ClearBox
	hlcoord 5, 12, wAttrmap
	lb bc, 5, 13
	xor a
	call FillBoxWithByte
	ld a, [wTempMonHappiness] ; steps left
	ld de, .EggSoon
	cp 6
	jr c, .got_egg_text
	ld de, .EggClose
	cp 11
	jr c, .got_egg_text
	ld de, .EggMoreTime
	cp 41
	jr c, .got_egg_text
	ld de, .EggALotMoreTime
.got_egg_text
	hlcoord 5, 13
	call PlaceString
	jp HDMATransferTilemapAndAttrmap_Menu

.Egg:
	db "EGG@"
.EggSoon:
	db "It's making<LF>sounds in it.<LF>It's going to<LF>hatch soon!@"
.EggClose:
	db "It moves now<LF>and then. It<LF>must be close<LF>to hatching.@"
.EggMoreTime:
	db "Wonder what's<LF>inside? It<LF>needs more<LF>time, though.@"
.EggALotMoreTime:
	db "This EGG<LF>needs a lot<LF>more time to<LF>hatch.@"

MonNotebook_DrawInfo:
; status or level, and HP
	ld a, [wMonType]
	cp BOXMON
	jr z, .level
	hlcoord 6, 11
	ld de, wTempMonStatus
	predef PlaceStatusString
	jr nz, .got_status
.level
	hlcoord 6, 11
	call PrintLevel
.got_status
	hlcoord 10, 11
	ld de, wTempMonHP
	lb bc, 2, 3
	call PrintNum
	ld a, '/'
	ld [hli], a
	ld de, wTempMonMaxHP
	lb bc, 2, 3
	call PrintNum

	ld de, wTempMonMaxHP
	hlcoord 8, 13
	call .PrintWhole
	ld de, wTempMonSpclAtk
	hlcoord 14, 13
	call .PrintWhole
	ld de, wTempMonAttack
	hlcoord 8, 14
	call .PrintSplit
	ld de, wTempMonSpclDef
	hlcoord 14, 14
	call .PrintSplit
	ld de, wTempMonDefense
	hlcoord 8, 16
	call .PrintWhole
	ld de, wTempMonSpeed
	hlcoord 14, 16
	; fallthrough

.PrintWhole:
	call .GetDigits
	ld b, DEX_DIGIT_TILES
	jp DexNotebook_DrawInfo.PlaceDigits

.PrintSplit:
	call .GetDigits
	push hl
	ld b, DEX_DIGIT_TILES + DEX_DIGITS
	call DexNotebook_DrawInfo.PlaceDigits
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	ld b, DEX_DIGIT_TILES + 2 * DEX_DIGITS
	jp DexNotebook_DrawInfo.PlaceDigits

.GetDigits:
; Write the three digits of the number at de to wStringBuffer2.
	push hl
	ld hl, wStringBuffer2
	ld a, ' '
	ld [hli], a
	ld [hld], a
	lb bc, 2, 3
	call PrintNum
	ld hl, wStringBuffer2
	ld c, 3
.digit_loop
	ld a, [hl]
	cp ' '
	ld a, DEX_BLANK_DIGIT
	jr z, .got_digit
	ld a, [hl]
	sub '0'
.got_digit
	ld [hli], a
	dec c
	jr nz, .digit_loop
	pop hl
	ret

MonNotebook_DrawMoves:
	ld hl, wTempMonMoves
	ld b, 0
.loop
	push bc
	push hl
	push hl
	ld a, b
	hlcoord 5, 3
	ld bc, 3 * SCREEN_WIDTH
	call AddNTimes
	pop de
	ld a, [de]
	and a
	ld de, .NoMove
	jr z, .no_move
	ld [wNamedObjectIndex], a
	ld b, a
	push bc
	push hl
	call GetMoveName
	pop hl
	push hl
	call PlaceString
	pop hl
	pop bc
	ld de, SCREEN_WIDTH
	add hl, de
	push hl
	predef PrintMoveType
	pop hl
	ld de, 8
	add hl, de
	pop de
	pop bc
	push bc
	push de
	push hl
; maximum PP
	ld hl, wMenuCursorY
	ld a, [hl]
	push af
	ld [hl], b
	push bc
	callfar GetMaxPPOfMove
	pop bc
	pop af
	ld [wMenuCursorY], a
	ld c, b
	ld b, 0
	ld hl, wTempMonPP
	add hl, bc
	ld a, [hl]
	and PP_MASK
	ld [wStringBuffer2], a
	pop hl
	ld de, wStringBuffer2
	lb bc, 1, 2
	call PrintNum
	ld a, '/'
	ld [hli], a
	ld de, wTempPP
	lb bc, 1, 2
	call PrintNum
	jr .next

.no_move
	call PlaceString
.next
	pop hl
	pop bc
	inc hl
	inc b
	ld a, b
	cp NUM_MOVES
	jr nz, .loop
	ret

.NoMove:
	db "-----@"

MonNotebook_DrawMemo:
	hlcoord 5, 3
	ld de, .ItemOT
	call PlaceString
	ld de, .NoItem
	ld a, [wTempMonItem]
	and a
	jr z, .got_item
	ld b, a
	farcall TimeCapsule_ReplaceTeruSama
	ld a, b
	ld [wNamedObjectIndex], a
	call GetItemName
.got_item
	hlcoord 6, 4
	call PlaceString

	farcall StatsScreen_GetOT
	ld de, wStringBuffer1
	hlcoord 8, 6
	call PlaceString
	ld a, [wTempMonCaughtGender]
	and a
	jr z, .no_gender
	cp $7f
	jr z, .no_gender
	and CAUGHT_GENDER_MASK
	ld a, '♂'
	jr z, .got_gender
	ld a, '♀'
.got_gender
	hlcoord 17, 6
	ld [hl], a
.no_gender
	hlcoord 8, 7
	ld de, wTempMonID
	lb bc, PRINTNUM_LEADINGZEROS | 2, 5
	call PrintNum

	call .PlaceCaughtData

	hlcoord 5, 13
	ld de, .Level
	call PlaceString
	hlcoord 15, 13
	ld de, wTempMonLevel
	lb bc, 1, 3
	call PrintNum
	hlcoord 11, 14
	ld de, wTempMonExp
	lb bc, 3, 7
	call PrintNum
	farcall StatsScreen_CalcExpToNextLevel
	hlcoord 11, 15
	ld de, wExpToNextLevel
	lb bc, 3, 7
	call PrintNum
	ld a, [wTempMonPokerusStatus]
	and $f
	ret z
	hlcoord 5, 16
	ld de, .Pokerus
	jp PlaceString

.PlaceCaughtData:
; Only Crystal, and so this game, writes it.
	ld a, [wTempMonCaughtLocation]
	and CAUGHT_LOCATION_MASK
	ret z
	ld e, a
	hlcoord 5, 9
	push de
	ld de, .Met
	ld a, [wTempMonCaughtLevel]
	and CAUGHT_LEVEL_MASK
	jr z, .got_met
	cp CAUGHT_EGG_LEVEL
	ld de, .Hatched
	jr z, .got_met
	ld [wStringBuffer2], a
	ld de, .MetLevel
	call PlaceString
	hlcoord 13, 9
	ld de, wStringBuffer2
	lb bc, PRINTNUM_LEFTALIGN | 1, 3
	call PrintNum
	jr .placed_met
.got_met
	call PlaceString
.placed_met
	pop de
	hlcoord 6, 10
; One of the player's was caught in a biome. Others can come from official games.
	ld a, [wPlayerID]
	ld b, a
	ld a, [wTempMonID]
	cp b
	jr nz, .landmark
	ld a, [wPlayerID + 1]
	ld b, a
	ld a, [wTempMonID + 1]
	cp b
	jr nz, .landmark
	push hl
	farcall GetWildsLandmarkBiome
	pop hl
	jr nc, .landmark
	push hl
	ld a, c
	ld hl, DexHabitatNames
	call GetNthString
	ld d, h
	ld e, l
	pop hl
	jp PlaceString

.landmark
	push hl
	farcall GetLandmarkName
	pop hl
; It can have two lines.
	ld de, wStringBuffer1
	ld c, 12
.landmark_loop
	ld a, [de]
	inc de
	cp '@'
	ret z
	cp '<BSP>'
	jr z, .second_line
	ld [hli], a
	dec c
	jr nz, .landmark_loop
	ret
.second_line
	hlcoord 6, 11
	ld c, 12
	jr .landmark_loop

.ItemOT:
	db "ITEM<LF><LF><LF>OT<LF>ID@"
.NoItem:
	db "-----@"
.Met:
	db "MET AT@"
.MetLevel:
	db "MET AT <LV>@"
.Hatched:
	db "HATCHED AT@"
.Level:
	db "LEVEL<LF>EXP<LF>NEXT@"
.Pokerus:
	db "#RUS@"

MonInfoTilemap: INCBIN "gfx/notebook/mon_info.tilemap"
MonInfoAttrmap: INCBIN "gfx/notebook/mon_info.attrmap"
MonPageTilemap: INCBIN "gfx/notebook/mon_page.tilemap"
MonPageAttrmap: INCBIN "gfx/notebook/mon_page.attrmap"

MonTabTilemaps:
	table_width 2 * SCREEN_HEIGHT * 2
	INCBIN "gfx/notebook/mon_tabs1.tilemap"
	INCBIN "gfx/notebook/mon_tabs1.attrmap"
	INCBIN "gfx/notebook/mon_tabs2.tilemap"
	INCBIN "gfx/notebook/mon_tabs2.attrmap"
	INCBIN "gfx/notebook/mon_tabs3.tilemap"
	INCBIN "gfx/notebook/mon_tabs3.attrmap"
	assert_table_length NUM_MONTABS


SECTION "Mon Notebook Tiles", ROMX

MonPageGFX:
INCBIN "gfx/notebook/mon.2bpp"
.End
	assert MonPageGFX.End - MonPageGFX == DEX_ENTRY_TILES * TILE_SIZE
