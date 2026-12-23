MoveReminderFunction:
; Use the key item from the pack, or with SELECT.
	ld hl, .Script
	ld de, .Script_Register
	jr UseMoveItem

.Script:
	refreshmap
	special UpdateTimePals
.Script_Register:
	opentext
	special MoveReminder
	waitbutton
	closetext
	end

MoveDeleterFunction:
	ld hl, .Script
	ld de, .Script_Register
	jr UseMoveItem

.Script:
	refreshmap
	special UpdateTimePals
.Script_Register:
	opentext
	special MoveDeletion
	waitbutton
	closetext
	end

UseMoveItem:
	ld a, [wUsingItemWithSelect]
	and a
	jr z, .from_pack
	ld h, d
	ld l, e
.from_pack
	call QueueScript
	ld a, TRUE
	ld [wFieldMoveSucceeded], a
	ret

MoveReminder:
	ld hl, .WhichMonText
	call PrintText
	farcall SelectMonFromParty
	jr c, .cancel
	ld a, [wCurPartySpecies]
	cp EGG
	ld hl, .EggText
	jr z, .print
	call GetRemindableMoves
	ld hl, .NoMovesText
	jr z, .print
	ld hl, .WhichMoveText
	call PrintText
	call ChooseMoveToRemember
	jr c, .exit_menu
	ld a, [wPutativeTMHMMove]
	ld [wNamedObjectIndex], a
	call GetMoveName
	call CopyName1
	predef LearnMove
	ld a, b
	and a
	jr z, .exit_menu
	call ReturnToMapWithSpeechTextbox
	ld hl, .RememberedText
	jr .print

.exit_menu
	call ReturnToMapWithSpeechTextbox
.cancel
	ld hl, .CancelText
.print
	jp PrintText

.WhichMonText:
	text_far _ReminderWhichMonText
	text_end

.WhichMoveText:
	text_far _ReminderWhichMoveText
	text_end

.CancelText:
	text_far _ReminderCancelText
	text_end

.EggText:
	text_far _DeleterEggText
	text_end

.NoMovesText:
	text_far _ReminderNoMovesText
	text_end

.RememberedText:
	text_far _ReminderRememberedText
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
	call LoadStandardMenuHeader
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
