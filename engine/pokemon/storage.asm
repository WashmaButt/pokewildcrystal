; Pokemon Storage System, as a page of the notebook: a box and the party are shown together with
; their mini sprites, and Pokemon are picked up and put down with a cursor.
;
; Only the interface is new: the boxes and the saved game keep the format of the original games.
; A box is still a list without holes, so a Pokemon that is put in a free slot goes to the end.
; The current box is still in sBox, which is only copied to its place when the game is saved.
; Changing another box writes to its place, so it saves the game, as moving Pokemon always did.
;
; The mini sprites are background tiles in VRAM bank 1: 8 tiles (2 frames) for each slot.

; Slots: the ones of the box, then the ones of the party
DEF STORAGE_COLUMNS    EQU 4
DEF STORAGE_ROWS       EQU 5
	assert STORAGE_COLUMNS * STORAGE_ROWS == MONS_PER_BOX
DEF STORAGE_PARTY_SLOT EQU MONS_PER_BOX
DEF STORAGE_NUM_SLOTS  EQU STORAGE_PARTY_SLOT + PARTY_LENGTH
DEF STORAGE_TITLE_SLOT EQU STORAGE_NUM_SLOTS ; the name of the box

; BG palettes. Ones for the mini sprites have the numbers of DexIconColors, except these.
DEF STORAGE_PAL_YELLOW EQU 0
DEF STORAGE_PAL_PIC    EQU 6

; BG tiles in VRAM bank 1, after the mini sprites
DEF STORAGE_PAGE_TILE  EQU STORAGE_NUM_SLOTS * 8
DEF STORAGE_ARROW_TILE EQU STORAGE_PAGE_TILE + 14
DEF STORAGE_BALL_TILE  EQU STORAGE_PAGE_TILE + 15
DEF STORAGE_EMPTY_TILE EQU STORAGE_PAGE_TILE + 16 ; a quarter of it
DEF STORAGE_SHINY_TILE EQU STORAGE_PAGE_TILE + 17
DEF STORAGE_MAIL_TILE  EQU STORAGE_PAGE_TILE + 18
DEF STORAGE_ITEM_TILE  EQU STORAGE_PAGE_TILE + 19

; OBJ tiles in VRAM bank 1
DEF STORAGE_HELD_TILE   EQU 0 ; 8 tiles
DEF STORAGE_CURSOR_TILE EQU 8

DEF STORAGE_ANIM_SPEED EQU 16 ; frames
; Frames without moving the cursor before the picture is loaded: after a key press, or while a
; key is held down
DEF STORAGE_PIC_DELAY      EQU 3
DEF STORAGE_PIC_LONG_DELAY EQU 10

DEF wStorageIcon EQUS "w6_d000" ; one mini sprite

; fields of a Pokemon
	const_def
	const STORAGE_FIELD_MON
	const STORAGE_FIELD_OT
	const STORAGE_FIELD_NICKNAME

PokemonStorage:
	ld hl, wOptions
	ld a, [hl]
	push af
	set NO_TEXT_SCROLL, [hl]
	ld a, [wStateFlags]
	push af
	xor a
	ld [wStateFlags], a
	ldh a, [hInMenu]
	push af
	ld a, TRUE
	ldh [hInMenu], a
	xor a
	ldh [hMapAnims], a
	ldh [hBGMapMode], a

	ld hl, wStorageData
	ld bc, wStorageDataEnd - wStorageData
	call ByteFill
	call Storage_GetCurrentBox
	ld [wStorageView], a
	call Storage_LoadBox
	call Storage_OpenScreen
.loop
	call DelayFrame
	call Storage_Animate
	call JoyTextDelay
	ldh a, [hJoyPressed]
	and PAD_BUTTONS
	ld b, a
	ldh a, [hJoyLast]
	and PAD_CTRL_PAD
	or b
	ld hl, wStorageTappedKeys
	or [hl]
	ld [hl], 0
	ld b, a
	bit B_PAD_B, b
	jr nz, .b
	ld hl, .loop
	push hl
	bit B_PAD_A, b
	jp nz, Storage_PressedA
	bit B_PAD_SELECT, b
	jp nz, Storage_PressedSelect
	bit B_PAD_START, b
	jp nz, Storage_PressedStart
	bit B_PAD_UP, b
	jp nz, Storage_Up
	bit B_PAD_DOWN, b
	jp nz, Storage_Down
	bit B_PAD_LEFT, b
	jp nz, Storage_Left
	bit B_PAD_RIGHT, b
	jp nz, Storage_Right
	jp Storage_UpdatePic

.b
	call Storage_ClickSound
	ld a, [wStorageHeld]
	and a
	jr z, .exit
	xor a ; put the Pokemon back
	ld [wStorageHeld], a
	call Storage_Redraw
	jr .loop

.exit
	call ClearBGPalettes
	call ClearSprites
	call ClearTilemap
	pop af
	ldh [hInMenu], a
	pop af
	ld [wStateFlags], a
	pop af
	ld [wOptions], a
	ret

; ---------------------------------------------------------------------------
; cursor

Storage_Up:
	ld a, [wStorageCursor]
	cp STORAGE_TITLE_SLOT
	jr z, .title
	cp STORAGE_PARTY_SLOT
	jr nc, .party
	sub STORAGE_COLUMNS
	jp nc, Storage_SetCursor
	add STORAGE_COLUMNS
	jp Storage_GoToTitle
.party
	sub 2
	cp STORAGE_PARTY_SLOT
	jp nc, Storage_SetCursor
	xor a
	jp Storage_GoToTitle
.title
	ld a, [wStorageColumn]
	add STORAGE_COLUMNS * (STORAGE_ROWS - 1)
	jp Storage_SetCursor

Storage_Down:
	ld a, [wStorageCursor]
	cp STORAGE_TITLE_SLOT
	jr z, .title
	cp STORAGE_PARTY_SLOT
	jr nc, .party
	add STORAGE_COLUMNS
	cp MONS_PER_BOX
	jp c, Storage_SetCursor
	sub MONS_PER_BOX
	jp Storage_GoToTitle
.party
	add 2
	cp STORAGE_NUM_SLOTS
	jp c, Storage_SetCursor
	sub PARTY_LENGTH
	jp Storage_SetCursor
.title
	ld a, [wStorageColumn]
	jp Storage_SetCursor

Storage_Left:
	ld a, [wStorageCursor]
	cp STORAGE_TITLE_SLOT
	jr z, .previous_box
	ld b, STORAGE_COLUMNS - 1
	cp STORAGE_PARTY_SLOT
	jr nc, .party
	ld c, a
	and STORAGE_COLUMNS - 1
	ld a, c
	ld b, STORAGE_PARTY_SLOT + 1
	jr z, Storage_BoxToParty
	dec a
	jp Storage_SetCursor
.party
	assert STORAGE_PARTY_SLOT % 2 == 0
	bit 0, a
	jr z, Storage_PartyToBox
	dec a
	jp Storage_SetCursor
.previous_box
	ld a, [wStorageView]
	sub 1
	jr nc, Storage_ChangeView
	ld a, NUM_BOXES - 1
	jr Storage_ChangeView

Storage_Right:
	ld a, [wStorageCursor]
	cp STORAGE_TITLE_SLOT
	jr z, .next_box
	ld b, 0
	cp STORAGE_PARTY_SLOT
	jr nc, .party
	ld c, a
	and STORAGE_COLUMNS - 1
	cp STORAGE_COLUMNS - 1
	ld a, c
	ld b, STORAGE_PARTY_SLOT
	jr z, Storage_BoxToParty
	inc a
	jr Storage_SetCursor
.party
	bit 0, a
	jr nz, Storage_PartyToBox
	inc a
	jr Storage_SetCursor
.next_box
	ld a, [wStorageView]
	inc a
	cp NUM_BOXES
	jr c, Storage_ChangeView
	xor a
	jr Storage_ChangeView

Storage_BoxToParty:
; Go from slot a of the box to the column of the party that starts with slot b.
	ld hl, .Rows
	srl a
	srl a
	assert STORAGE_COLUMNS == 4
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	add a
	add b
	jr Storage_SetCursor

.Rows:
	table_width 1
	db 0, 0, 0, 1, 2
	assert_table_length STORAGE_ROWS

Storage_PartyToBox:
; Go from slot a of the party to column b of the box.
	sub STORAGE_PARTY_SLOT
	srl a
	add STORAGE_ROWS - PARTY_LENGTH / 2
	add a
	add a
	add b
	jr Storage_SetCursor

Storage_PressedStart:
; Go to the name of the box, or back.
	ld a, [wStorageCursor]
	cp STORAGE_TITLE_SLOT
	ld a, [wStorageColumn]
	jr z, Storage_SetCursor
	xor a
	; fallthrough

Storage_GoToTitle:
; a = column to go back to
	ld [wStorageColumn], a
	ld a, STORAGE_TITLE_SLOT
	; fallthrough

Storage_SetCursor:
	ld hl, wStorageCursor
	ld b, [hl]
	ld [hl], a
	xor a
	ld [wStorageAnimFrame], a
	ld [wStorageFrameCounter], a
	ld a, b
	call Storage_DrawSlot ; back to its first frame
	call Storage_ForgetPic
	call Storage_DrawInfo
	call Storage_DrawCursor
	jp CGBOnly_CopyTilemapAtOnce

Storage_ChangeView:
; Show box a.
	ld [wStorageView], a
	call Storage_LoadBox
	call Storage_LoadBoxIcons
	jp Storage_Redraw

; ---------------------------------------------------------------------------
; actions

Storage_PressedSelect:
; Pick up a Pokemon without the menu.
	ld a, [wStorageHeld]
	and a
	jp nz, Storage_Drop
	ld a, [wStorageCursor]
	call Storage_IsSlotUsed
	ret nc
	jp Storage_PickUp

Storage_PressedA:
	ld a, [wStorageHeld]
	and a
	jp nz, Storage_Drop
	ld a, [wStorageCursor]
	cp STORAGE_TITLE_SLOT
	jr z, .title
	call Storage_IsSlotUsed
	ret nc
	cp STORAGE_PARTY_SLOT
	ld hl, .PartyMenu
	ld de, .PartyActions
	jr nc, .got_menu
; the menu goes on the other side of the Pokemon
	ld de, .BoxActions
	ld hl, .BoxMenuRight
	and STORAGE_COLUMNS - 1
	jr z, .got_menu
	ld hl, .BoxMenuLeft
	jr .got_menu

.title
	ld hl, .TitleMenu
	ld de, .TitleActions
.got_menu
	push de
	call Storage_ClickSound
	call Storage_Menu
	pop hl
	jp c, Storage_Redraw
	rst JumpTable
	ret

.BoxMenuLeft:
	db MENU_BACKUP_TILES
	menu_coords 0, 3, 10, 13
	dw .BoxMenuData
	db 1 ; default option

.BoxMenuRight:
	db MENU_BACKUP_TILES
	menu_coords 9, 3, SCREEN_WIDTH - 1, 13
	dw .BoxMenuData
	db 1 ; default option

.BoxMenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP | STATICMENU_NO_TOP_SPACING
	db 5 ; items
	db "MOVE@"
	db "WITHDRAW@"
	db "STATS@"
	db "RELEASE@"
	db "CANCEL@"

.BoxActions:
	dw Storage_PickUp
	dw Storage_Withdraw
	dw Storage_Stats
	dw Storage_Release
	dw Storage_Redraw

.PartyMenu:
	db MENU_BACKUP_TILES
	menu_coords 9, 3, SCREEN_WIDTH - 1, 13
	dw .PartyMenuData
	db 1 ; default option

.PartyMenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP | STATICMENU_NO_TOP_SPACING
	db 5 ; items
	db "MOVE@"
	db "DEPOSIT@"
	db "STATS@"
	db "RELEASE@"
	db "CANCEL@"

.PartyActions:
	dw Storage_PickUp
	dw Storage_Deposit
	dw Storage_Stats
	dw Storage_Release
	dw Storage_Redraw

.TitleMenu:
	db MENU_BACKUP_TILES
	menu_coords 9, 5, SCREEN_WIDTH - 1, 13
	dw .TitleMenuData
	db 1 ; default option

.TitleMenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP | STATICMENU_NO_TOP_SPACING
	db 4 ; items
	db "USE BOX@"
	db "NAME@"
	db "PRINT@"
	db "CANCEL@"

.TitleActions:
	dw Storage_UseBox
	dw Storage_NameBox
	dw Storage_PrintBox
	dw Storage_Redraw

Storage_ClickSound:
	ld de, SFX_READ_TEXT_2
	jp PlaySFX

Storage_Menu:
; Show menu hl. Return the option in a, from 0, or carry if it was cancelled.
	push hl
	call Storage_ForgetPic ; a menu can cover half of it
	xor a
	ld [wStoragePicTimer], a
	pop hl
	call LoadMenuHeader
	call VerticalMenu
	push af
	call CloseWindow
	pop af
	ret c
	ld a, [wMenuCursorY]
	dec a
	ret

Storage_PickUp:
	call Storage_ClickSound
	ld a, [wStorageCursor]
	inc a
	ld [wStorageHeld], a
	ld a, [wStorageView]
	ld [wStorageHeldBox], a
	ld a, [wStorageCursor]
	call Storage_LoadMon
	ld hl, wBufferMonNickname
	ld de, wStorageHeldName
	ld bc, MON_NAME_LENGTH
	call CopyBytes
; its mini sprite, for the cursor
	ld a, [wStorageCursor]
	call Storage_GetIcon
	ld de, vTiles0 tile STORAGE_HELD_TILE
	ld c, 8
	call Storage_CopyIconTiles
	ld a, [wStorageCursor]
	call Storage_GetSlotPalette
	call Storage_SetHeldPalette
	jp Storage_Redraw

Storage_Drop:
	ld a, [wStorageCursor]
	cp STORAGE_TITLE_SLOT
	ret z
	ld [wStorageDestSlot], a
	call Storage_IsHeldSlot
	jr z, .put_back
	ld a, [wStorageView]
	ld [wStorageDestBox], a
	ld a, [wStorageHeld]
	dec a
	ld [wStorageSourceSlot], a
	ld a, [wStorageHeldBox]
	ld [wStorageSourceBox], a
	call Storage_TryMove
	jp nc, Storage_Redraw
	xor a
	ld [wStorageHeld], a
; the cursor follows the Pokemon
	ld a, [wStorageDestSlot]
	ld [wStorageCursor], a
	jp Storage_Reload

.put_back
	call Storage_ClickSound
	xor a
	ld [wStorageHeld], a
	jp Storage_Redraw

Storage_Deposit:
	ld a, [wStorageBoxCount]
	cp MONS_PER_BOX
	jr c, Storage_MoveToEnd
	ld de, StorageText_BoxFull
	jp Storage_ShowError

Storage_Withdraw:
	ld a, [wPartyCount]
	cp PARTY_LENGTH
	ld de, StorageText_PartyFull
	jp nc, Storage_ShowError
	add STORAGE_PARTY_SLOT
	; fallthrough

Storage_MoveToEnd:
; Move the Pokemon under the cursor to slot a, after the last one of the box or the party.
	ld [wStorageDestSlot], a
	ld a, [wStorageCursor]
	ld [wStorageSourceSlot], a
	ld a, [wStorageView]
	ld [wStorageSourceBox], a
	ld [wStorageDestBox], a
	call Storage_TryMove
	jp nc, Storage_Redraw
	jp Storage_Reload

StorageText_BoxFull:
	db "The BOX is full!@"
StorageText_PartyFull:
	db "The party's full!@"

Storage_Stats:
	ld a, [wStorageCursor]
	call Storage_LoadMon
	call Storage_CalcMon
	ld a, [wStorageCursor]
	ld b, TEMPMON
	cp STORAGE_PARTY_SLOT
	jr c, .got_type
	ld b, PARTYMON
	sub STORAGE_PARTY_SLOT
.got_type
	ld [wCurPartyMon], a
	ld a, b
	ld [wMonType], a
	push af
	call LowVolume
	predef StatsScreenInit
	call MaxVolume
	pop af
	assert PARTYMON == 0
	and a
	jr nz, .box ; StatsScreenDPad moved the cursor
	ld a, [wCurPartyMon]
	add STORAGE_PARTY_SLOT
	ld [wStorageCursor], a
.box
	jp Storage_OpenScreen

StatsScreenDPad:
; Show the previous or next Pokemon of the box. Return the button in wMenuJoypad.
	ldh a, [hJoyPressed]
	ld b, a
	ld hl, wStorageCursor
	ld a, [hl]
	bit B_PAD_DOWN, b
	jr nz, .down
	bit B_PAD_UP, b
	jr z, .none
	sub 1
	jr nc, .got_slot
	jr .none
.down
	inc a
	cp STORAGE_PARTY_SLOT
	jr nc, .none
	call Storage_IsSlotUsed
	jr nc, .none
.got_slot
	ld [hl], a
	ld [wCurPartyMon], a
	ld a, b
	ld [wMenuJoypad], a
	ld a, [hl]
	call Storage_LoadMon
	jp Storage_CalcMon

.none
	ld a, b
	and ~(PAD_UP | PAD_DOWN)
	ld [wMenuJoypad], a
	ret

Storage_Release:
	ld a, [wStorageCursor]
	call Storage_LoadMon
	ld a, [wCurPartySpecies]
	cp EGG
	ld de, .NoEggs
	jp z, Storage_ShowError
	ld a, [wStorageCursor]
	cp STORAGE_PARTY_SLOT
	jr c, .can_leave
	ld c, 0 ; nothing replaces it
	call Storage_CheckCanLeaveParty
	jp nc, Storage_Redraw
.can_leave
	ld a, [wStorageCursor]
	call Storage_LoadMon
	hlcoord 1, 15
	ld de, .ReleaseText
	call Storage_PlaceQuestion
	ld h, b
	ld l, c
	ld de, wBufferMonNickname
	call PlaceString
	ld a, '?'
	ld [bc], a
	call Storage_AskNo
	jp c, Storage_Redraw
	xor a
	ld [wStorageDirty], a
	ld a, [wStorageCursor]
	cp STORAGE_PARTY_SLOT
	ld a, [wStorageView]
	call c, Storage_AskToSave
	jp c, Storage_Redraw

	ld a, [wStorageCursor]
	call Storage_LoadMon
	ld hl, wBufferMonNickname
	ld de, wStorageHeldName
	ld bc, MON_NAME_LENGTH
	call CopyBytes
	ld a, [wCurPartySpecies]
	push af
	ld a, [wStorageCursor]
	call Storage_RemoveMon
	call Storage_FinishMove
	pop af
	call PlayMonCry
	call Storage_ClearInfo
	hlcoord 1, 15
	ld de, .ByeText
	call PlaceString
	ld h, b
	ld l, c
	ld de, wStorageHeldName
	call PlaceString
	ld a, '!'
	ld [bc], a
	call Storage_WaitMessage
	jp Storage_Reload

.NoEggs:
	db "Can't release an<LF>EGG!@"
.ReleaseText:
	db "Release<LF>@"
.ByeText:
	db "Bye, @"

Storage_UseBox:
; Send caught Pokemon to the box on the screen.
	call Storage_GetCurrentBox
	ld b, a
	ld a, [wStorageView]
	cp b
	ld de, .AlreadyUsed
	jp z, Storage_ShowError
	hlcoord 1, 15
	ld de, .UseText
	call Storage_PlaceQuestion
	call Storage_AskYes
	jp c, Storage_Redraw
	farcall AskOverwriteSaveFile
	jp c, Storage_OpenScreen
	ld a, TRUE
	ld [wStorageCanSave], a
	call Storage_PrintSaving
	ld a, [wStorageView]
	ld e, a
	farcall ChangeBoxSaveGame
	ld de, SFX_SAVE
	call PlaySFX
	ld a, [wStorageView]
	call Storage_LoadBox
	jp Storage_OpenScreen

.AlreadyUsed:
	db "It's already the<LF>BOX in use.@"
.UseText:
	db "Catch here? It<LF>saves the game.@"

Storage_NameBox:
	call Storage_KeepPlace
	ld b, NAME_BOX
	ld de, wBoxNameBuffer
	farcall NamingScreen
	call Storage_RestorePlace
	call Storage_GetViewName
	push de
	ld hl, wBoxNameBuffer
	ld c, BOX_NAME_LENGTH - 1
	call InitString
	pop hl
	ld de, wBoxNameBuffer
	call CopyName2
	jp Storage_OpenScreen

Storage_PrintBox:
	ld a, [wStorageBoxCount]
	and a
	ld de, .Empty
	jp z, Storage_ShowError
	call Storage_KeepPlace
	call ClearBGPalettes
	call ClearTilemap
	call ClearSprites
	call LoadStandardFont
	call LoadFontsExtra
	ld b, SCGB_DIPLOMA
	call GetSGBLayout
	call WaitBGMap2
	call SetDefaultBGPAndOBP
	call Storage_GetBoxAddress
	ld d, h
	ld e, l
	ld b, a
	ld a, [wStorageView]
	ld c, a
	farcall PrintPCBox
	call Storage_RestorePlace
	jp Storage_OpenScreen

.Empty:
	db "The BOX is empty!@"

Storage_KeepPlace:
; Other screens can use the memory of this one: keep the box in the stack.
	ld a, [wStorageView]
	ld d, a
	ld a, [wStorageCanSave]
	ld e, a
	pop hl
	push de
	jp hl

Storage_RestorePlace:
	pop hl
	pop de
	push hl
	push de
	xor a
	ld hl, wStorageData
	ld bc, wStorageDataEnd - wStorageData
	call ByteFill
	pop de
	ld a, e
	ld [wStorageCanSave], a
	ld a, STORAGE_TITLE_SLOT
	ld [wStorageCursor], a
	ld a, d
	ld [wStorageView], a
	jp Storage_LoadBox

; ---------------------------------------------------------------------------
; moving Pokemon

Storage_TryMove:
; Move the Pokemon of wStorageSource* to wStorageDest*. If there is a Pokemon there, they are
; swapped, or else it goes to the end of the list. wStorageDestBox must be the one on the screen.
; Return carry if it was done. Then wStorageDestSlot is where the Pokemon is now.
	xor a
	ld [wStorageDirty], a
	ld a, [wStorageSourceSlot]
	cp STORAGE_PARTY_SLOT
	jr c, .from_box
	ld a, [wStorageDestSlot]
	cp STORAGE_PARTY_SLOT
	jp nc, .in_party

; from the party to the box
	call .GetSpeciesOrNone
	ld a, [wStorageSourceSlot]
	call Storage_CheckCanLeaveParty
	ret nc
	jr .ask

.from_box
	ld a, [wStorageDestSlot]
	cp STORAGE_PARTY_SLOT
	jr c, .ask
	call Storage_IsSlotUsed
	jr nc, .ask
; swapped with one of the party
	ld a, [wStorageSourceBox]
	call Storage_LoadBox
	ld a, [wStorageSourceSlot]
	call .GetSpeciesOrNone
	ld a, [wStorageDestSlot]
	call Storage_CheckCanLeaveParty
	push af
	ld a, [wStorageView]
	call Storage_LoadBox
	pop af
	ret nc

.ask
	ld a, [wStorageSourceSlot]
	cp STORAGE_PARTY_SLOT
	ld a, [wStorageSourceBox]
	call c, Storage_AskToSave
	jr c, .cancel
	ld a, [wStorageDestSlot]
	cp STORAGE_PARTY_SLOT
	ld a, [wStorageDestBox]
	call c, Storage_AskToSave
	jr c, .cancel

	call .LoadSourceBox
	ld a, [wStorageSourceSlot]
	ld de, wStorageMonA
	call Storage_ReadMon
	call .LoadDestBox
	ld a, [wStorageDestSlot]
	call Storage_IsSlotUsed
	jr nc, .append

; swap
	ld de, wStorageMonB
	call Storage_ReadMon
	ld a, [wStorageDestSlot]
	ld hl, wStorageMonA
	call Storage_WriteMon
	call .LoadSourceBox
	ld a, [wStorageSourceSlot]
	ld hl, wStorageMonB
	call Storage_WriteMon
	jr .done

.append
	call Storage_AddSlot
	ld [wStorageDestSlot], a
	ld hl, wStorageMonA
	call Storage_WriteMon
	call .LoadSourceBox
	ld a, [wStorageSourceSlot]
	call Storage_RemoveMon
; was it before the new slot in the same list?
	ld a, [wStorageSourceSlot]
	cp STORAGE_PARTY_SLOT
	jr nc, .done
	ld a, [wStorageDestSlot]
	cp STORAGE_PARTY_SLOT
	jr nc, .done
	ld a, [wStorageSourceBox]
	ld hl, wStorageDestBox
	cp [hl]
	jr nz, .done
	ld hl, wStorageDestSlot
	dec [hl]
.done
	call Storage_FinishMove
.moved
	ld de, SFX_SWITCH_POKEMON
	call PlaySFX
	scf
	ret

.cancel
	and a
	ret

.in_party
; _SwitchPartyMons also swaps the mail that they hold.
	call Storage_IsSlotUsed
	jr nc, .to_end
	sub STORAGE_PARTY_SLOT
	ld [wSwitchMonTo], a
	ld a, [wStorageSourceSlot]
	sub STORAGE_PARTY_SLOT
	ld [wSwitchMonFrom], a
	farcall _SwitchPartyMons.SwapMonAndMail
	jr .moved

.to_end
	ld a, [wStorageSourceSlot]
	sub STORAGE_PARTY_SLOT
.to_end_loop
	ld [wSwitchMonFrom], a
	inc a
	ld hl, wPartyCount
	cp [hl]
	jr z, .at_end
	ld [wSwitchMonTo], a
	push af
	farcall _SwitchPartyMons.SwapMonAndMail
	pop af
	jr .to_end_loop
.at_end
	add STORAGE_PARTY_SLOT - 1
	ld [wStorageDestSlot], a
	jr .moved

.GetSpeciesOrNone:
; Return the species in slot a in c, or 0.
	ld c, 0
	call Storage_IsSlotUsed
	ret nc
	call Storage_GetSlotSpecies
	ld c, a
	ret

.LoadSourceBox:
	ld a, [wStorageSourceSlot]
	cp STORAGE_PARTY_SLOT
	ret nc
	ld a, [wStorageSourceBox]
	jp Storage_LoadBox

.LoadDestBox:
	ld a, [wStorageDestSlot]
	cp STORAGE_PARTY_SLOT
	ret nc
	ld a, [wStorageDestBox]
	jp Storage_LoadBox

Storage_CheckCanLeaveParty:
; Return carry if the Pokemon in slot a can leave the party, with species c (0: none) in its
; place. Otherwise tell why.
	sub STORAGE_PARTY_SLOT
	ld [wCurPartyMon], a
	push bc
	ld hl, wPartyMon1Item
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	ld d, [hl]
	farcall ItemIsMail
	pop bc
	ld de, .RemoveMail
	jr c, .no
	ld a, c
	and a
	jr z, .alone
	cp EGG
	jr nz, .yes
.alone
	push bc
	farcall CheckCurPartyMonFainted
	pop bc
	jr nc, .yes
	ld a, [wPartyCount]
	dec a
	ld de, .LastMon
	jr z, .no
	ld de, .NoMoreUsable
.no
	call Storage_Error
	and a
	ret
.yes
	scf
	ret

.RemoveMail:
	db "Remove its MAIL<LF>first!@"
.LastMon:
	db "It's your last<LF>#MON!@"
.NoMoreUsable:
	db "No more usable<LF>#MON!@"

Storage_FinishMove:
; Save the game if another box than the current one changed, and load the one on the screen.
	ld a, [wStorageDirty]
	and a
	jr z, .saved
	ld a, TRUE
	ld [wGameLogicPaused], a
	farcall SaveGameData
	xor a
	ld [wGameLogicPaused], a
	ld de, SFX_SAVE
	call PlaySFX
	call WaitSFX
.saved
	ld a, [wStorageView]
	jp Storage_LoadBox

Storage_AskToSave:
; Changing box a saves the game if it isn't the current one: ask the player, once.
; Return carry if it's refused.
	ld b, a
	call Storage_GetCurrentBox
	cp b
	ret z
	ld a, [wStorageCanSave]
	and a
	jr nz, .yes
	hlcoord 1, 15
	ld de, .SaveText
	call Storage_PlaceQuestion
	call Storage_AskYes
	ret c
	farcall AskOverwriteSaveFile
	push af
	call Storage_LoadPalettes ; it can change them
	pop af
	ret c
	ld a, TRUE
	ld [wStorageCanSave], a
.yes
	ld a, TRUE
	ld [wStorageDirty], a
	call Storage_PrintSaving
	and a
	ret

.SaveText:
	db "This will save<LF>the game. OK?@"

Storage_GetCurrentBox:
	ld a, [wCurBox]
	and $f
	ret

Storage_GetBoxAddress:
; Return the address of the loaded box in a:hl. Preserve bc and de.
	push de
	call Storage_GetCurrentBox
	ld hl, wStorageLoadedBox
	cp [hl]
	jr z, .current
	ld a, [hl]
	ld e, a
	ld d, 0
	ld hl, .Boxes
	add hl, de
	add hl, de
	add hl, de
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, d
	pop de
	ret

.current
	ld a, BANK(sBox)
	ld hl, sBox
	pop de
	ret

.Boxes:
	table_width 3
for n, 1, NUM_BOXES + 1
	dba sBox{d:n}
endr
	assert_table_length NUM_BOXES

Storage_OpenBox:
	call Storage_GetBoxAddress
	jp OpenSRAM

Storage_LoadBox:
; Use box a in the slots before STORAGE_PARTY_SLOT.
	ld [wStorageLoadedBox], a
	call Storage_OpenBox
	ld de, wStorageBoxCount
	ld bc, 1 + MONS_PER_BOX + 1
	call CopyBytes
	call CloseSRAM
	ld a, [wStorageBoxCount]
	cp MONS_PER_BOX + 1
	jr nc, .empty
; the other ones aren't valid before the first save
	call Storage_GetCurrentBox
	ld hl, wStorageLoadedBox
	cp [hl]
	ret z
	ld a, [wSavedAtLeastOnce]
	and a
	ret nz
.empty
	xor a
	ld [wStorageBoxCount], a
	ret

Storage_IsSlotUsed:
; Return carry if there is a Pokemon in slot a. Preserve a, bc, de and hl.
	push hl
	cp STORAGE_PARTY_SLOT
	jr nc, .party
	ld hl, wStorageBoxCount
	cp [hl]
	pop hl
	ret

.party
	push bc
	ld b, a
	sub STORAGE_PARTY_SLOT
	ld hl, wPartyCount
	cp [hl]
	ld a, b
	pop bc
	pop hl
	ret

Storage_GetSlotSpecies:
; Return the species in slot a, which can be EGG.
	ld hl, wStorageBoxSpecies
	cp STORAGE_PARTY_SLOT
	jr c, .got_list
	sub STORAGE_PARTY_SLOT
	ld hl, wPartySpecies
.got_list
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	ret

Storage_GetField:
; Return the address of field c of the Pokemon in slot a in hl, and its length in bc.
; For a Pokemon of the box, open SRAM.
	push af
	ld b, 0
	ld hl, .BoxFields
	cp STORAGE_PARTY_SLOT
	jr c, .got_fields
	ld hl, .PartyFields
.got_fields
rept 3
	add hl, bc
endr
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld c, [hl]
	pop af
	ld h, d
	ld l, e
	cp STORAGE_PARTY_SLOT
	jr nc, .party
	push af
	push hl
	call Storage_OpenBox
	pop de
	add hl, de
	pop af
	jp AddNTimes
.party
	sub STORAGE_PARTY_SLOT
	jp AddNTimes

MACRO storage_field
	dw \1
	db \2
ENDM

.PartyFields:
; entries correspond to STORAGE_FIELD_* constants
	storage_field wPartyMons,         PARTYMON_STRUCT_LENGTH
	storage_field wPartyMonOTs,       NAME_LENGTH
	storage_field wPartyMonNicknames, MON_NAME_LENGTH

.BoxFields:
	storage_field sBoxMons - sBox,         BOXMON_STRUCT_LENGTH
	storage_field sBoxMonOTs - sBox,       NAME_LENGTH
	storage_field sBoxMonNicknames - sBox, MON_NAME_LENGTH

Storage_LoadMon:
; Copy the Pokemon in slot a to wBufferMon, wBufferMonOT, wBufferMonNickname and
; wCurPartySpecies, and get the base data of its species.
	ld [wStorageSlot], a
	call Storage_GetSlotSpecies
	ld [wCurPartySpecies], a
	ld c, STORAGE_FIELD_MON
	ld de, wBufferMon
	call .CopyField
	ld c, STORAGE_FIELD_OT
	ld de, wBufferMonOT
	call .CopyField
	ld c, STORAGE_FIELD_NICKNAME
	ld de, wBufferMonNickname
	call .CopyField
	ld a, [wBufferMonSpecies]
	ld [wCurSpecies], a
	jp GetBaseData

.CopyField:
	push de
	ld a, [wStorageSlot]
	call Storage_GetField
	pop de
	call CopyBytes
	jp CloseSRAM

Storage_CalcMon:
; Pokemon in a box don't have stats: calculate them for the one that was just loaded.
	ld a, [wStorageSlot]
	cp STORAGE_PARTY_SLOT
	ret nc
	farcall CalcBufferMonStats
	ret

Storage_ReadMon:
; Copy the Pokemon in slot a to de: its species in the list, then everything from
; wBufferMonNickname, with stats.
	push de
	call Storage_LoadMon
	call Storage_CalcMon
	pop de
	ld a, [wCurPartySpecies]
	ld [de], a
	inc de
	ld hl, wBufferMonNickname
	ld bc, STORAGE_MON_LENGTH - 1
	jp CopyBytes

Storage_WriteMon:
; Copy the Pokemon at hl (see Storage_ReadMon) to slot a, which must exist.
	ld [wStorageSlot], a
	ld a, [hli]
	push af
	ld de, wBufferMonNickname
	ld bc, STORAGE_MON_LENGTH - 1
	call CopyBytes
	pop af
	call .WriteSpecies
	ld a, [wStorageSlot]
	cp STORAGE_PARTY_SLOT
	call c, .RestorePP
	ld c, STORAGE_FIELD_MON
	ld de, wBufferMon
	call .CopyField
	ld c, STORAGE_FIELD_OT
	ld de, wBufferMonOT
	call .CopyField
	ld c, STORAGE_FIELD_NICKNAME
	ld de, wBufferMonNickname
	; fallthrough

.CopyField:
	push de
	ld a, [wStorageSlot]
	call Storage_GetField
	ld d, h
	ld e, l
	pop hl
	call CopyBytes
	jp CloseSRAM

.WriteSpecies:
; Write species a in the list.
	ld b, a
	ld a, [wStorageSlot]
	call Storage_GetSlotSpecies
	ld [hl], b
	ld a, [wStorageSlot]
	cp STORAGE_PARTY_SLOT
	ret nc
	call Storage_OpenBox
	inc hl
	add hl, de
	ld [hl], b
	jp CloseSRAM

.RestorePP:
; Boxes restore PP. Preserve the PP Ups.
	ld hl, wBufferMonMoves
	ld de, wTempMonMoves
	ld bc, NUM_MOVES
	call CopyBytes
	ld hl, wBufferMonPP
	ld de, wTempMonPP
	ld bc, NUM_MOVES
	call CopyBytes
	ld a, TEMPMON
	ld [wMonType], a
	xor a
.move
	ld [wMenuCursorY], a
	ld c, a
	ld b, 0
	ld hl, wBufferMonMoves
	add hl, bc
	ld a, [hl]
	and a
	ret z
	push bc
	farcall GetMaxPPOfMove
	pop bc
	ld hl, wBufferMonPP
	add hl, bc
	ld a, [wTempPP]
	ld b, a
	ld a, [hl]
	and PP_UP_MASK
	or b
	ld [hl], a
	ld a, c
	inc a
	cp NUM_MOVES
	jr nz, .move
	ret

Storage_AddSlot:
; Add a slot at the end of the list of slot a. Return it in a.
	cp STORAGE_PARTY_SLOT
	jr nc, .party
	call Storage_OpenBox
	call .Add
	call CloseSRAM
	ld hl, wStorageBoxCount
	jr .Add

.party
	ld hl, wPartyCount
	call .Add
	add STORAGE_PARTY_SLOT
	ret

.Add:
	ld a, [hl]
	inc [hl]
	inc hl
	ld e, a
	ld d, 0
	add hl, de
	inc hl
	ld [hl], -1
	ret

Storage_RemoveMon:
	cp STORAGE_PARTY_SLOT
	jr nc, .party
	ld [wStorageSlot], a
	call Storage_OpenBox
	dec [hl]
	inc hl
	ld a, [wStorageSlot]
	ld e, a
	ld d, 0
	add hl, de
.species
	inc hl
	ld a, [hld]
	ld [hli], a
	inc a
	jr nz, .species
	ld a, [wStorageSlot]
	cp MONS_PER_BOX - 1
	jr z, .removed
	ld c, STORAGE_FIELD_MON
	call .RemoveField
	ld c, STORAGE_FIELD_OT
	call .RemoveField
	ld c, STORAGE_FIELD_NICKNAME
	call .RemoveField
.removed
	call CloseSRAM
	ld a, [wStorageLoadedBox]
	jp Storage_LoadBox

.RemoveField:
; Move the ones after it.
	ld a, [wStorageSlot]
	call Storage_GetField
	push hl
	add hl, bc
	push hl
	ld a, [wStorageSlot]
	ld d, a
	ld a, MONS_PER_BOX - 1
	sub d
	ld hl, 0
	call AddNTimes
	ld b, h
	ld c, l
	pop hl
	pop de
	jp CopyBytes

.party
	sub STORAGE_PARTY_SLOT
	ld [wCurPartyMon], a
	xor a ; REMOVE_PARTY
	ld [wPokemonWithdrawDepositParameter], a
	farcall RemoveMonFromPartyOrBox
	ret

; ---------------------------------------------------------------------------
; messages

Storage_ClearInfo:
	hlcoord 0, 14
	lb bc, 2, SCREEN_WIDTH - 2
	jp Textbox

Storage_ShowError:
; Show text de, then the page again.
	call Storage_Error
	jp Storage_Redraw

Storage_Error:
	push de
	call ClearSprites
	call Storage_ClearInfo
	pop de
	hlcoord 1, 15
	call PlaceString
	ld de, SFX_WRONG
	call PlaySFX
Storage_WaitMessage:
	hlcoord 18, 17
	ld [hl], '▼'
	call CGBOnly_CopyTilemapAtOnce
	ld a, 1
	ldh [hBGMapMode], a ; for the blinking cursor
	call WaitPressAorB_BlinkCursor
	xor a
	ldh [hBGMapMode], a
	ret

Storage_PlaceQuestion:
; Place text de at hl.
	push hl
	push de
	call ClearSprites
	call Storage_ClearInfo
	pop de
	pop hl
	jp PlaceString

Storage_AskYes:
; Return carry for "no".
	ld hl, StorageYesNoMenu
	jr Storage_Ask

Storage_AskNo:
; The same, with the cursor on "no" first.
	ld hl, StorageNoYesMenu
	; fallthrough

Storage_Ask:
	call Storage_Menu
	ret c
	cp 1
	ccf
	ret

StorageYesNoMenu:
	db MENU_BACKUP_TILES
	menu_coords 14, 9, SCREEN_WIDTH - 1, 13
	dw StorageYesNoMenuData
	db 1 ; default option

StorageNoYesMenu:
	db MENU_BACKUP_TILES
	menu_coords 14, 9, SCREEN_WIDTH - 1, 13
	dw StorageYesNoMenuData
	db 2 ; default option

StorageYesNoMenuData:
	db STATICMENU_CURSOR | STATICMENU_NO_TOP_SPACING
	db 2 ; items
	db "YES@"
	db "NO@"

Storage_PrintSaving:
	hlcoord 1, 15
	ld de, .Saving
	call Storage_PlaceQuestion
	jp CGBOnly_CopyTilemapAtOnce

.Saving:
	db "Saving…<LF>Leave ON!@"

; ---------------------------------------------------------------------------
; screen

Storage_OpenScreen:
; Load all the graphics and show the page.
	call ClearBGPalettes
	call ClearSprites
	xor a
	ldh [hBGMapMode], a
	call LoadStandardFont
	call LoadFontsBattleExtra
	ld a, 1
	ldh [rVBK], a
	ld hl, vTiles1 tile (STORAGE_PAGE_TILE - $80)
	ld de, StoragePageGFX
	lb bc, BANK(StoragePageGFX), (StoragePageGFX.End - StoragePageGFX) / TILE_SIZE
	call Get2bppViaHDMA
	ld hl, vTiles0 tile STORAGE_CURSOR_TILE
	ld de, StorageCursorGFX
	lb bc, BANK(StorageCursorGFX), 1
	call Get2bppViaHDMA
	xor a
	ldh [rVBK], a
	call Storage_LoadBoxIcons
	call Storage_LoadPartyIcons
	call Storage_Redraw
	; fallthrough

Storage_LoadPalettes:
	ld hl, StorageBGPals
	ld de, wBGPals1
	call .Copy
	ld hl, StorageBGPals
	ld de, wBGPals2
	call .Copy
	ld hl, StorageOBPals
	ld de, wOBPals1
	call .Copy
	ld hl, StorageOBPals
	ld de, wOBPals2
	call .Copy
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ld a, [wStorageHeld]
	and a
	ret z
	ld a, [wStorageHeldPalette]
	jp Storage_SetHeldPalette

.Copy:
	ld bc, 8 palettes
	ld a, BANK(wBGPals1)
	jp FarCopyWRAM

Storage_Reload:
; Load the mini sprites again and draw the page.
	call Storage_LoadBoxIcons
	call Storage_LoadPartyIcons
	; fallthrough

Storage_Redraw:
	xor a
	ldh [hBGMapMode], a
	ld [wStorageAnimFrame], a
	ld [wStorageFrameCounter], a
	ld hl, StoragePageTilemap
	decoord 0, 0
	ld bc, 14 * SCREEN_WIDTH
	call CopyBytes
	ld hl, StoragePageAttrmap
	decoord 0, 0, wAttrmap
	ld bc, 14 * SCREEN_WIDTH
	call CopyBytes
; the name of the box
	call Storage_GetViewName
	hlcoord 9, 1
	call PlaceString
	ld b, PAL_BG_TEXT | BG_BANK1
	hlcoord 8, 1
	ld a, STORAGE_ARROW_TILE
	call Storage_PlaceTile
	call Storage_GetCurrentBox
	ld hl, wStorageView
	cp [hl]
	jr nz, .not_current
	hlcoord 17, 1
	ld a, STORAGE_BALL_TILE
	call Storage_PlaceTile
.not_current
	ld b, PAL_BG_TEXT | BG_BANK1 | BG_XFLIP
	hlcoord 18, 1
	ld a, STORAGE_ARROW_TILE
	call Storage_PlaceTile

	xor a
.slot_loop
	push af
	call Storage_DrawSlot
	pop af
	inc a
	cp STORAGE_NUM_SLOTS
	jr nz, .slot_loop
	call Storage_ForgetPic
	call Storage_DrawInfo
	call Storage_DrawCursor
	jp CGBOnly_CopyTilemapAtOnce

Storage_GetViewName:
	ld a, [wStorageView]
	ld hl, wBoxNames
	ld bc, BOX_NAME_LENGTH
	call AddNTimes
	ld d, h
	ld e, l
	ret

Storage_PlaceTile:
; Place tile a with attributes b at hl. Preserve all but de.
	ld [hl], a
	push hl
	ld de, wAttrmap - wTilemap
	add hl, de
	ld [hl], b
	pop hl
	ret

Storage_DrawInfo:
; Write what is under the cursor at the bottom of the screen.
	call Storage_ClearInfo
	ld a, [wStorageHeld]
	and a
	jp nz, .held
	ld a, [wStorageCursor]
	cp STORAGE_TITLE_SLOT
	jp z, .title
	call Storage_IsSlotUsed
	ret nc
	call Storage_LoadMon
	hlcoord 1, 15
	ld de, wBufferMonNickname
	call PlaceString
	ld a, [wCurPartySpecies]
	cp EGG
	ret z

	ld hl, wBufferMonDVs
	ld a, [hli]
	ld [wTempMonDVs], a
	ld a, [hl]
	ld [wTempMonDVs + 1], a
	ld a, TEMPMON
	ld [wMonType], a
	farcall GetGender
	jr c, .got_gender
	ld a, '♂'
	jr nz, .male
	ld a, '♀'
.male
	hlcoord 12, 15
	ld [hl], a
.got_gender
	ld bc, wBufferMonDVs
	farcall CheckShininess
	ld b, PAL_BG_TEXT | BG_BANK1
	jr nc, .not_shiny
	hlcoord 13, 15
	ld a, STORAGE_SHINY_TILE
	call Storage_PlaceTile
.not_shiny
	ld a, [wBufferMonLevel]
	ld [wTempMonLevel], a
	hlcoord 15, 15
	call PrintLevel

	ld a, [wBufferMonItem]
	and a
	jr z, .no_item
	ld d, a
	farcall ItemIsMail
	ld a, STORAGE_MAIL_TILE
	jr c, .got_item
	ld a, STORAGE_ITEM_TILE
.got_item
	ld b, PAL_BG_TEXT | BG_BANK1
	hlcoord 18, 16
	call Storage_PlaceTile
.no_item

	hlcoord 1, 16
	ld a, [wBaseType1]
	push af
	call .PlaceType
	pop af
	ld hl, wBaseType2
	cp [hl]
	ret z
	ld a, '/'
	ld [bc], a
	inc bc
	ld a, [hl]
	ld h, b
	ld l, c
.PlaceType:
	push hl
	ld [wNamedObjectIndex], a
	predef GetTypeName
	pop hl
	ld de, wStringBuffer1
	jp PlaceString

.held
	hlcoord 1, 15
	ld de, wStorageHeldName
	call PlaceString
	hlcoord 1, 16
	ld de, .HeldText
	jp PlaceString

.title
	call Storage_GetViewName
	hlcoord 1, 15
	call PlaceString
	hlcoord 14, 15
	ld de, wStorageBoxCount
	lb bc, 1, 2
	call PrintNum
	ld de, .MaxText
	call PlaceString
	call Storage_GetCurrentBox
	ld hl, wStorageView
	cp [hl]
	ld de, .CurrentText
	jr z, .got_text
	ld de, .OtherText
.got_text
	hlcoord 1, 16
	jp PlaceString

.HeldText:
	db "A:PUT   B:CANCEL@"
.MaxText:
	db "/{d:MONS_PER_BOX}@"
.CurrentText:
	db "Catches go here.@"
.OtherText:
	db "A:OPTIONS@"

Storage_DrawSlot:
; Draw slot a: its mini sprite, or an empty slot.
	cp STORAGE_NUM_SLOTS
	ret nc
	ld [wStorageSlot], a
	call Storage_IsSlotUsed
	jr nc, .empty
	call Storage_IsHeldSlot
	jr z, .empty
	ld a, [wStorageSlot]
	call Storage_GetSlotPalette
	or BG_BANK1
	ld b, a
	ld a, [wStorageSlot]
	ld c, a
	ld a, [wStorageCursor]
	cp c
	ld a, 0
	jr nz, .got_frame
	ld a, [wStorageAnimFrame]
.got_frame
	add c
	add c
	add a
	add a
	ld c, a
	call .GetPosition
	ld a, c
	call Storage_PlaceTile
	inc a
	inc hl
	call Storage_PlaceTile
	inc a
	ld de, SCREEN_WIDTH - 1
	add hl, de
	call Storage_PlaceTile
	inc a
	inc hl
	jp Storage_PlaceTile

.empty
	call .GetPosition
	ld a, STORAGE_EMPTY_TILE
	ld b, PAL_BG_TEXT | BG_BANK1
	call Storage_PlaceTile
	inc hl
	ld b, PAL_BG_TEXT | BG_BANK1 | BG_XFLIP
	call Storage_PlaceTile
	ld de, SCREEN_WIDTH - 1
	add hl, de
	ld b, PAL_BG_TEXT | BG_BANK1 | BG_YFLIP
	call Storage_PlaceTile
	inc hl
	ld b, PAL_BG_TEXT | BG_BANK1 | BG_XFLIP | BG_YFLIP
	jp Storage_PlaceTile

.GetPosition:
; Return the position of slot [wStorageSlot] in wTilemap in hl. Preserve bc.
	push bc
	ld a, [wStorageSlot]
	call Storage_GetSlotCoords
	ld c, a
	ld b, 0
	hlcoord 0, 0
	add hl, bc
	ld a, d
	ld bc, SCREEN_WIDTH
	call AddNTimes
	pop bc
	ret

Storage_GetSlotCoords:
; Return the coordinates of slot a in tiles: x = a, y = d
	ld hl, .Coords
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ret

.Coords:
	table_width 2
for n, MONS_PER_BOX
	db 8 + (n % STORAGE_COLUMNS) * 3, 3 + (n / STORAGE_COLUMNS) * 2
endr
for n, PARTY_LENGTH
	db 2 + (n % 2) * 3, 8 + (n / 2) * 2
endr
	db 8, 1 ; STORAGE_TITLE_SLOT
	assert_table_length STORAGE_TITLE_SLOT + 1

Storage_IsHeldSlot:
; Return z if the Pokemon of slot a is being moved.
	ld b, a
	ld a, [wStorageHeld]
	dec a
	cp b
	ret nz
	cp STORAGE_PARTY_SLOT
	jr nc, .party
	ld a, [wStorageHeldBox]
	ld b, a
	ld a, [wStorageView]
	cp b
	ret
.party
	xor a
	ret

Storage_Animate:
; Move the mini sprite under the cursor. Called each frame.
	ld hl, wStorageFrameCounter
	inc [hl]
	ld a, [hl]
	cp STORAGE_ANIM_SPEED
	ret c
	ld [hl], 0
	ld hl, wStorageAnimFrame
	ld a, [hl]
	xor 1
	ld [hl], a
	ld a, [wStorageCursor]
	call Storage_DrawSlot
	call Storage_DrawCursor
	jp CGBOnly_CopyTilemapAtOnce

Storage_DrawCursor:
; Draw the sprites: the four corners of the cursor, and the Pokemon being moved.
	call ClearSprites
	ld a, [wStorageCursor]
	call Storage_GetSlotCoords
	add a
	add a
	add a
	add OAM_X_OFS
	ld c, a
	ld a, d
	add a
	add a
	add a
	add OAM_Y_OFS
	ld b, a
; b, c = y, x of the slot; d, e = its height, width - 8
	ld a, [wStorageCursor]
	cp STORAGE_TITLE_SLOT
	lb de, 8, 8
	jr nz, .got_size
	lb de, 0, 80 ; the name of the box and its arrows
.got_size
	ld hl, wShadowOAMSprite00
	ld a, [wStorageHeld]
	and a
	call nz, .DrawHeldMon
; the corners move with the animation
	ld a, [wStorageAnimFrame]
	add 2
	push de
	ld d, a
	ld a, b
	sub d
	ld b, a
	ld a, c
	sub d
	ld c, a
	ld a, d
	add a
	pop de
	push af
	add d
	ld d, a
	pop af
	add e
	ld e, a
	xor a
	call .DrawCorner
	ld a, c
	add e
	ld c, a
	ld a, OAM_XFLIP
	call .DrawCorner
	ld a, b
	add d
	ld b, a
	ld a, OAM_XFLIP | OAM_YFLIP
	call .DrawCorner
	ld a, c
	sub e
	ld c, a
	ld a, OAM_YFLIP
	; fallthrough

.DrawCorner:
	push af
	ld a, b
	ld [hli], a
	ld a, c
	ld [hli], a
	ld a, STORAGE_CURSOR_TILE
	ld [hli], a
	pop af
	or OAM_BANK1
	ld [hli], a
	ret

.DrawHeldMon:
; It floats above the slot.
	push de
	push bc
	ld a, b
	sub 5
	ld b, a
	ld a, [wStorageAnimFrame]
	add a
	add a
	add STORAGE_HELD_TILE
	call .DrawHeldTiles
	ld d, a
	ld a, b
	add TILE_WIDTH
	ld b, a
	ld a, d
	call .DrawHeldTiles
	pop bc
	pop de
	ret

.DrawHeldTiles:
; Draw tiles a and a + 1 at b, c. Return a + 2.
	call .DrawHeldTile
	ld d, a
	ld a, c
	add TILE_WIDTH
	ld c, a
	ld a, d
	call .DrawHeldTile
	ld d, a
	ld a, c
	sub TILE_WIDTH
	ld c, a
	ld a, d
	ret

.DrawHeldTile:
	ld [hl], b
	inc hl
	ld [hl], c
	inc hl
	ld [hli], a
	ld [hl], 1 | OAM_BANK1
	inc hl
	inc a
	ret

; ---------------------------------------------------------------------------
; graphics

Storage_ForgetPic:
; Remove the picture. The one of the Pokemon under the cursor will be loaded if the cursor stays
; there, except while a Pokemon is being moved.
	hlcoord 0, 1
	lb bc, 7, 7
	call ClearBox
	xor a
	ld [wStoragePicTimer], a
	ld a, [wStorageHeld]
	and a
	ret nz
	ld a, [wStorageCursor]
	cp STORAGE_TITLE_SLOT
	ret z
	call Storage_IsSlotUsed
	ret nc
	ldh a, [hJoyPressed]
	and a
	ld a, STORAGE_PIC_LONG_DELAY
	jr z, .got_delay
	ld a, STORAGE_PIC_DELAY
.got_delay
	ld [wStoragePicTimer], a
	ret

Storage_UpdatePic:
; Called each frame without a key press.
	ld hl, wStoragePicTimer
	ld a, [hl]
	and a
	ret z
	dec [hl]
	ret nz
	xor a
	ldh [hJoypadSum], a
; Storage_DrawInfo loaded the Pokemon
	farcall LoadStoragePicPalette
	ld hl, wBufferMonDVs
	predef GetUnownLetter
	ld de, vTiles2
	predef GetMonFrontpic
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 1
	ld c, 7
.column
	push hl
	ld b, 7
	ld de, SCREEN_WIDTH
.row
	ld [hl], a
	inc a
	add hl, de
	dec b
	jr nz, .row
	pop hl
	inc hl
	dec c
	jr nz, .column
	call CGBOnly_CopyTilemapAtOnce
; It takes some frames: use the keys pressed and released meanwhile. JoyTextDelay will see the
; ones that are still down.
	ldh a, [hJoypadDown]
	cpl
	ld b, a
	ldh a, [hJoypadSum]
	and b
	ld [wStorageTappedKeys], a
	ret

Storage_GetSlotPalette:
; Return the BG palette of the mini sprite in slot a.
	call Storage_GetSlotSpecies
	cp NUM_POKEMON + 1
	ld b, a
	ld a, STORAGE_PAL_YELLOW
	ret nc ; egg
	ld a, b
	push bc
	ld hl, .BlueMons
	ld de, 1
	call IsInArray
	pop bc
	ld a, DEX_ICON_BLUE
	ret c
	ld c, b
	ld b, 0
	ld hl, DexIconColors - 1
	add hl, bc
	ld a, BANK(DexIconColors)
	call GetFarByte
	cp DEX_ICON_YELLOW
	jr z, .yellow
	cp DEX_ICON_GRAY
	ret nz
	ld a, DEX_ICON_BROWN
	ret
.yellow
	ld a, STORAGE_PAL_YELLOW
	ret

.BlueMons:
; There isn't a palette for the gray ones. The other ones are brown.
	db MACHOP
	db MACHOKE
	db MACHAMP
	db MAGNEMITE
	db MAGNETON
	db SNORLAX
	db PINECO
	db STEELIX
	db SKARMORY
	db -1

Storage_SetHeldPalette:
; Copy BG palette a to the sprite of the Pokemon being moved.
	ld [wStorageHeldPalette], a
	ld hl, StorageBGPals
	ld bc, 1 palettes
	call AddNTimes
	push hl
	ld de, wOBPals1 palette 1
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
	pop hl
	ld de, wOBPals2 palette 1
	ld bc, 1 palettes
	ld a, BANK(wOBPals2)
	call FarCopyWRAM
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

Storage_LoadBoxIcons:
	xor a
	ld b, MONS_PER_BOX
	jr Storage_LoadIcons

Storage_LoadPartyIcons:
	ld a, STORAGE_PARTY_SLOT
	ld b, PARTY_LENGTH
	; fallthrough

Storage_LoadIcons:
; Load the mini sprites of b slots from slot a.
.loop
	push af
	push bc
	call Storage_IsSlotUsed
	jr nc, .next
	push af
	call Storage_GetIcon
	pop af
; tiles $00 to $7f are in vTiles2, and the next ones in vTiles1
	ld hl, vTiles2
	cp $80 / 8
	jr c, .got_tiles
	ld hl, vTiles0
.got_tiles
	ld bc, 8 tiles
	call AddNTimes
	ld d, h
	ld e, l
	ld c, 8
	call Storage_CopyIconTiles
.next
	pop bc
	pop af
	inc a
	dec b
	jr nz, .loop
	ret

Storage_GetIcon:
; Copy the mini sprite of the Pokemon in slot a to wStorageIcon.
	push af
	call Storage_GetSlotSpecies
	ld b, a
	pop af
	push bc
	ld c, a
	ld a, b
	cp UNOWN
	jr nz, .got_letter
	ld a, c
	ld c, STORAGE_FIELD_MON
	call Storage_GetField
	ld bc, MON_DVS
	add hl, bc
	predef GetUnownLetter
	call CloseSRAM
.got_letter
	pop af
	ld e, a
	farcall LoadOverworldMonIcon
	ldh a, [rWBK]
	push af
	ld a, BANK(wStorageIcon)
	ldh [rWBK], a
	ld h, d
	ld l, e
	ld a, b
	ld de, wStorageIcon
	ld bc, 8 tiles
	call FarCopyBytes
	pop af
	ldh [rWBK], a
	ret

Storage_CopyIconTiles:
; Copy c tiles from wStorageIcon to de in VRAM bank 1. It takes a line per tile, and VBlank
; stays on time.
	ldh a, [rWBK]
	push af
	ld a, SCREEN_HEIGHT_PX - 6
	sub c
	ld b, a
.wait_line
	ldh a, [rLY]
	cp b
	jr nc, .wait_line
	di
	ld a, BANK(wStorageIcon)
	ldh [rWBK], a
	ld a, 1
	ldh [rVBK], a
	ld a, HIGH(wStorageIcon)
	ldh [rVDMA_SRC_HIGH], a
	ld a, LOW(wStorageIcon)
	ldh [rVDMA_SRC_LOW], a
	ld a, d
	ldh [rVDMA_DEST_HIGH], a
	ld a, e
	ldh [rVDMA_DEST_LOW], a
.wait_draw
	ldh a, [rSTAT]
	and STAT_MODE
	jr z, .wait_draw
	ld a, c
	dec a
	or VDMA_LEN_MODE_HBLANK
	ldh [rVDMA_LEN], a
.wait_copy
	ldh a, [rVDMA_LEN]
	inc a ; $ff when it's done
	jr nz, .wait_copy
	ldh [rVBK], a
	pop af
	ldh [rWBK], a
	ei
	ret

StoragePageTilemap:
INCBIN "gfx/notebook/pc.tilemap"

StoragePageAttrmap:
INCBIN "gfx/notebook/pc.attrmap"

StorageBGPals:
INCLUDE "gfx/notebook/pc.pal"

StorageOBPals:
INCLUDE "gfx/notebook/pc_cursor.pal"

StoragePageGFX:
INCBIN "gfx/notebook/pc.2bpp"
.End

StorageCursorGFX:
INCBIN "gfx/notebook/pc_cursor.2bpp"
