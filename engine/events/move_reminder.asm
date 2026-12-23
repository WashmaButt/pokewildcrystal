; Pokemon can recall and forget moves from the MOVE option of the party menu.

RecallMoveInPartyMenu:
	call GetRemindableMoves
	ld hl, .NoMovesText
	jp z, MenuTextboxBackup
	call LoadStandardMenuHeader
	call ChooseMoveToRemember
	jr c, .done
	ld a, [wPutativeTMHMMove]
	ld [wNamedObjectIndex], a
	call GetMoveName
	call CopyName1
	predef LearnMove
.done
	call ClearBGPalettes
	jp ExitMenu

.NoMovesText:
	text_far _ReminderNoMovesText
	text_end

ForgetMoveInPartyMenu:
	ld a, MON_MOVES + 1
	call GetPartyParamLocation
	ld a, [hl]
	and a
	ld hl, .OnlyOneMoveText
	jp z, MenuTextboxBackup
	call LoadStandardMenuHeader
	farcall ChooseMoveToDelete
	jr c, .done
	ld a, [wMenuCursorY]
	push af
	ld a, [wCurSpecies]
	push af
; Show the party again for the question.
	ld a, [wCurPartyMon]
	push af
	ld a, [wPartyMenuCursor]
	push af
	farcall LoadPartyMenuGFX
	farcall InitPartyMenuWithCancel
	farcall InitPartyMenuGFX
	farcall WritePartyMenuTilemap
	call WaitBGMap
	call SetDefaultBGPAndOBP
	pop af
	ld [wPartyMenuCursor], a
	pop af
	ld [wCurPartyMon], a
	pop af
	ld [wNamedObjectIndex], a
	call GetMoveName
	ld hl, .AskText
	call PrintText
	call YesNoBox
	pop bc
	jr c, .done
	farcall DeletePartyMonMove
	call WaitSFX
	ld de, SFX_MOVE_DELETED
	call PlaySFX
	call WaitSFX
	ld hl, .ForgotText
	call PrintText
.done
	call ClearBGPalettes
	jp ExitMenu

.OnlyOneMoveText:
	text_far _MoveKnowsOneText
	text_promptbutton
	text_end

.AskText:
	text_far _AskDeleteMoveText
	text_end

.ForgotText:
	text_far _DeleterForgotMoveText
	text_promptbutton
	text_end

GetRemindableMoves:
; List the level-up moves that this Pokemon has the level for and doesn't know.
; Return z if there are none.
	ld a, MON_LEVEL
	call GetPartyParamLocation
	ld a, [hl]
	ld [wCurPartyLevel], a

	xor a
	ld [wRemindableMoveCount], a
	ld de, wRemindableMoves
	dec a
	ld [de], a

	ld a, [wCurPartySpecies]
	dec a
	ld c, a
	ld b, 0
	ld hl, EvosAttacksPointers
	add hl, bc
	add hl, bc
	ld a, BANK(EvosAttacksPointers)
	call GetFarWord
.skip_evolutions
	call .GetByte
	and a
	jr nz, .skip_evolutions

.loop
	call .GetByte
	and a
	jr z, .done
	ld b, a ; level
	call .GetByte
	ld c, a ; move
	ld a, [wCurPartyLevel]
	cp b
	jr c, .loop
	call .IsListed
	jr z, .loop
	call .IsKnown
	jr z, .loop
	ld a, c
	ld [de], a
	inc de
	ld a, -1
	ld [de], a
	ld a, [wRemindableMoveCount]
	inc a
	ld [wRemindableMoveCount], a
	cp 40 - 1 ; keep room for the terminator
	jr c, .loop

.done
	ld a, [wRemindableMoveCount]
	and a
	ret

.GetByte:
	ld a, BANK("Evolutions and Attacks")
	call GetFarByte
	inc hl
	ret

.IsListed:
; Return z if move c is in the list.
	push hl
	ld hl, wRemindableMoves
.listed_loop
	ld a, [hli]
	cp c
	jr z, .found
	inc a
	jr nz, .listed_loop
	inc a ; nz
.found
	pop hl
	ret

.IsKnown:
; Return z if the Pokemon knows move c.
	push hl
	push bc
	ld a, MON_MOVES
	call GetPartyParamLocation
	pop bc
	ld b, NUM_MOVES
.known_loop
	ld a, [hli]
	cp c
	jr z, .known
	dec b
	jr nz, .known_loop
	inc b ; nz
.known
	pop hl
	ret

ChooseMoveToRemember:
; Return the move in [wPutativeTMHMMove], or carry if the player gives up.
	farcall FadeOutToWhite
	farcall BlankScreen
	ld hl, .MenuHeader
	call CopyMenuHeader
	xor a
	ld [wMenuCursorPosition], a
	ld [wMenuScrollPosition], a

	hlcoord 0, 1
	lb bc, 8, SCREEN_WIDTH - 2
	call Textbox
; The level symbol takes the place of a tile that this menu doesn't need.
	ld de, FontBattleExtra tile 14
	ld hl, vTiles2 tile $6e
	lb bc, BANK(FontBattleExtra), 1
	call Get2bppViaHDMA

; The Pokemon's name and level
	xor a
	ld [wMonType], a
	farcall CopyMonToTempMon
	ld a, [wCurPartySpecies]
	ld [wNamedObjectIndex], a
	call GetPokemonName
	hlcoord 5, 1
	call PlaceString
	ld h, b
	ld l, c
	call PrintLevel

	call ScrollingMenu
	ld a, [wMenuJoypad]
	cp PAD_B
	scf
	ret z
	ld a, [wMenuSelection]
	ld [wPutativeTMHMMove], a
	and a
	ret

.MenuHeader:
	db MENU_BACKUP_TILES
	menu_coords 1, 2, SCREEN_WIDTH - 2, 9
	dw .MenuData
	db 1

.MenuData:
	db SCROLLINGMENU_DISPLAY_ARROWS | SCROLLINGMENU_ENABLE_FUNCTION3
	db 4, SCREEN_WIDTH + 2
	db SCROLLINGMENU_ITEMS_NORMAL
	dbw 0, wRemindableMoveCount
	dba .PrintMoveName
	dba .PrintPP
	dba .PrintMoveDetails

.PrintMoveName:
	push de
	ld a, [wMenuSelection]
	ld [wNamedObjectIndex], a
	call GetMoveName
	pop hl
	jp PlaceString

.PrintPP:
	ld a, [wMenuSelection]
	cp -1
	ret z
	ld h, d
	ld l, e
	ld bc, 9
	add hl, bc
	ld a, 'P'
	ld [hli], a
	ld [hli], a
	inc hl
	push hl
	ld a, MOVE_PP
	call .GetMoveAttribute
	pop hl
	ld de, wStringBuffer1
	lb bc, 1, 2
	jp PrintNum

.PrintMoveDetails:
	hlcoord 0, 11
	lb bc, 5, SCREEN_WIDTH - 2
	call Textbox
	ld a, [wMenuSelection]
	cp -1
	ret z
	ld [wCurSpecies], a
	hlcoord 1, 14
	predef PrintMoveDescription
	ld a, [wCurSpecies]
	ld b, a
	hlcoord 1, 12
	predef PrintMoveType
	hlcoord 11, 12
	ld de, .PowerString
	call PlaceString
	ld a, MOVE_POWER
	call .GetMoveAttribute
	hlcoord 16, 12
	cp 2
	jr c, .no_power
	ld de, wStringBuffer1
	lb bc, 1, 3
	jp PrintNum

.no_power
	ld de, .NoPowerString
	jp PlaceString

.GetMoveAttribute:
; Return attribute a of move [wMenuSelection] in a and [wStringBuffer1].
	ld c, a
	ld b, 0
	ld hl, Moves - MOVE_LENGTH
	add hl, bc
	ld a, [wMenuSelection]
	ld bc, MOVE_LENGTH
	call AddNTimes
	ld a, BANK(Moves)
	call GetFarByte
	ld [wStringBuffer1], a
	ret

.PowerString:
	db "ATK/@"

.NoPowerString:
	db "---@"

RemoveMoveItems::
; Moves used to be recalled and forgotten with two key items. Take them out of older saves.
	ld hl, wKeyItems
	ld d, h
	ld e, l
	ld c, 0
	ld b, MAX_KEY_ITEMS
.loop
	ld a, [hli]
	cp -1
	jr z, .done
	cp ITEM_19
	jr z, .next
	cp ITEM_2D
	jr z, .next
	ld [de], a
	inc de
	inc c
.next
	dec b
	jr nz, .loop
.done
	ld a, -1
	ld [de], a
	ld a, c
	ld [wNumKeyItems], a

	ld a, [wRegisteredItem]
	cp ITEM_19
	jr z, .registered
	cp ITEM_2D
	ret nz
.registered
	xor a
	ld [wWhichRegisteredItem], a
	ld [wRegisteredItem], a
	ret
