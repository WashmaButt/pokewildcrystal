; The SELECT menu, like the one for registered items in Pokemon Omega Ruby and Alpha Sapphire:
; there's a shortcut for each direction of the D-pad. It's for an item of the bag, or for a
; field move of a Pokemon in the party. SELECT again is for changing a shortcut, and so is
; choosing an empty one.
; wReadySlots has two bytes for each shortcut:
; - an item: READY_ITEM, item
; - a field move: MONMENUITEM_*, species
; - nothing: 0, 0

; The icons take the place of characters that the font doesn't have.
DEF READY_ICON_TILES_1 EQU $c6 ; two icons
DEF READY_ICON_TILES_2 EQU $d7 ; likewise
DEF READY_ICON_SIZE    EQU 4 ; tiles

; tiles of the START menu in gfx/font/font_extra.png, for the left halves of icons
DEF READY_MAP_ICON_TILE  EQU $6b
DEF READY_PACK_ICON_TILE EQU $69

SelectMenu::
	call ClearWindowData
	ld de, SFX_MENU
	call PlaySFX
	farcall ReanchorBGMap_NoOAMUpdate
	call LoadStandardMenuHeader
	call ReadyRemoveLostItems
; Only show empty boxes until the letters and icons are there.
	ld a, READY_MODE_OPENING
	ld [wReadyMode], a
	call ReadyDrawMenu
	call SafeUpdateSprites
	call HDMATransferTilemapAndAttrmap_Menu
	farcall LoadFonts_NoOAMUpdate
	xor a ; READY_MODE_USE
	ld [wReadyMode], a
	call ReadyDrawMenu
	call ReadyLoadIcons
	call HDMATransferTilemapAndAttrmap_Menu
	call UpdateTimePals

.loop
	call ReadyGetInput
	jr c, .exit
	jr z, .switch_mode
	ld [wReadySlot], a
	call PlayClickSFX
	ld a, [wReadyMode]
	and a
	jr nz, .change
	ld a, [wReadySlot]
	call ReadyGetSlot
	ld a, [hl]
	and a
	jr nz, ReadyUseSlot
.change
	call ReadyChooseShortcut
	xor a
.set_mode
	ld [wReadyMode], a
	call ReadyDrawMenu
	call SafeUpdateSprites
	call ReadyLoadIcons
	call HDMATransferTilemapAndAttrmap_Menu
	jr .loop

.switch_mode
	call PlayClickSFX
	ld a, [wReadyMode]
	xor READY_MODE_CHANGE
	jr .set_mode

.exit
	call PlayClickSFX
; B stops changing shortcuts first.
	ld a, [wReadyMode]
	and a
	ld a, READY_MODE_USE
	jr nz, .set_mode
	call ExitMenu
	call CloseText
	jp UpdateTimePals

ReadyUseSlot:
	ld a, [hli]
	ld b, a
	ld c, [hl]
	push bc
	call ExitMenu
	pop bc
	ld a, b
	cp READY_ITEM
	jr nz, .field_move
	ld a, c
	ld [wCurItem], a
	jp UseRegisteredItem

.field_move
	push bc
	call ReanchorMap
	pop bc
	call ReadyFindMon
	ld hl, ReadyNoMonText
	jr nc, .failed
	ld a, b
	ld [wMenuSelection], a
	push bc
	call ReadyCheckIfUsable
	pop bc
	ld hl, ReadyNotNowText
	jr nc, .failed
	ld a, b
	ld [wMenuSelection], a
	farcall DoFieldMoveFromSelectMenu
	jr nc, .close
	ld a, HMENURETURN_SCRIPT
	ldh [hMenuReturn], a
	ret

.failed
	call MenuTextboxBackup
.close
	jp CloseText

UseRegisteredItem:
	farcall CheckItemMenu
	ld a, [wItemAttributeValue]
	ld hl, .SwitchTo
	rst JumpTable
	ret

.SwitchTo:
; entries correspond to ITEMMENU_* constants
	dw .CantUse
	dw .CantUse
	dw .CantUse
	dw .CantUse
	dw .Current
	dw .Party
	dw .Overworld

.Current:
	call OpenText
	call DoItemEffect
	jp CloseText

.Party:
	call ReanchorMap
	call FadeToMenu
	call DoItemEffect
	call CloseSubmenu
	jp CloseText

.Overworld:
	call ReanchorMap
	ld a, 1
	ld [wUsingItemWithSelect], a
	call DoItemEffect
	xor a
	ld [wUsingItemWithSelect], a
	ld a, [wItemEffectSucceeded]
	cp 1
	jr nz, ._cantuse
	ld a, HMENURETURN_SCRIPT
	ldh [hMenuReturn], a
	ret

.CantUse:
	call ReanchorMap
._cantuse
	farcall CantUseItem
	jp CloseText

ReadyRegisterItem::
; Called from the bag: let the player choose a shortcut for wCurItem. Return carry if canceled.
	call LoadStandardMenuHeader
	ld a, READY_MODE_REGISTER
	ld [wReadyMode], a
	call ReadyRemoveLostItems
	call ReadyDrawMenu
	call ReadyLoadIcons
	call HDMATransferTilemapAndAttrmap_Menu
.loop
	call ReadyGetInput
	jr c, .done
	jr z, .loop
	call ReadyGetSlot
	ld b, READY_ITEM
	ld a, [wCurItem]
	ld c, a
	call ReadySetSlot
	and a
.done
	push af
	call ExitMenu
	call HDMATransferTilemapAndAttrmap_Menu
	pop af
	ret

ReadyGiveMap::
; The map used to be in the START menu. Now it's an item that the player always has. Older saves
; get it too, with a shortcut.
	ld a, TOWN_MAP
	ld [wCurItem], a
	ld hl, wNumItems
	call CheckItem
	ret c
	ld hl, wNumPCItems
	call CheckItem
	ret c
	ld a, 1
	ld [wItemQuantityChange], a
	ld hl, wNumItems
	call ReceiveItem
	ret nc
	assert READY_UP == 0
	ld hl, wReadySlots
	ld a, [hl]
	and a
	ret nz
	lb bc, READY_ITEM, TOWN_MAP
	; fallthrough

ReadySetSlot:
; Set the shortcut at hl to bc. It isn't needed anywhere else, so clear the same one there.
	push hl
	ld hl, wReadySlots
	ld e, NUM_READY_SLOTS
.loop
	ld a, [hli]
	cp b
	jr nz, .next
	ld a, [hl]
	cp c
	jr nz, .next
	xor a
	ld [hld], a
	ld [hli], a
.next
	inc hl
	dec e
	jr nz, .loop
	pop hl
	ld a, b
	ld [hli], a
	ld [hl], c
	ret

ReadyGetSlot:
; Return the address of shortcut a in hl. Preserves the other registers.
	push af
	add a
	add LOW(wReadySlots)
	ld l, a
	adc HIGH(wReadySlots)
	sub l
	ld h, a
	pop af
	ret

ReadyRemoveLostItems:
; Clear the shortcuts for items that aren't in the bag anymore.
	ld a, [wCurItem]
	push af
	xor a
.loop
	push af
	call ReadyGetSlot
	ld a, [hli]
	cp READY_ITEM
	jr nz, .next
	ld a, [hld]
	ld [wCurItem], a
	push hl
	ld hl, wNumItems
	call CheckItem
	pop hl
	jr c, .next
	xor a
	ld [hli], a
	ld [hl], a
.next
	pop af
	inc a
	cp NUM_READY_SLOTS
	jr nz, .loop
	pop af
	ld [wCurItem], a
	ret

ReadyGetInput:
; Return carry for B or START, z for SELECT, or a READY_* direction in a.
.loop
	call DelayFrame
	call GetJoypad
	ldh a, [hJoyPressed]
	bit B_PAD_B, a
	jr nz, .exit
	bit B_PAD_START, a
	jr nz, .exit
	bit B_PAD_SELECT, a
	jr nz, .select
	ld c, READY_UP
	bit B_PAD_UP, a
	jr nz, .direction
	ld c, READY_LEFT
	bit B_PAD_LEFT, a
	jr nz, .direction
	ld c, READY_RIGHT
	bit B_PAD_RIGHT, a
	jr nz, .direction
	ld c, READY_DOWN
	bit B_PAD_DOWN, a
	jr z, .loop
.direction
	ld a, c
	cp NUM_READY_SLOTS + 1 ; nz
	ccf
	ret

.select
	xor a
	ret

.exit
	scf
	ret

ReadyDrawMenu:
	xor a
	ldh [hBGMapMode], a
.slot_loop
	push af
	call ReadyDrawSlot
	pop af
	inc a
	cp NUM_READY_SLOTS
	jr nz, .slot_loop
	hlcoord 0, 15
	lb bc, 1, SCREEN_WIDTH - 2
	call Textbox
	ld a, [wReadyMode]
	cp READY_MODE_OPENING
	ret z
	ld hl, .Hints
	call GetNthString
	ld d, h
	ld e, l
	hlcoord 1, 16
	jp PlaceString

.Hints:
; entries correspond to READY_MODE_* constants
	db " SELECT: CHANGE@"
	db " CHANGE WHICH ONE?@"
	db " PUT IT WHERE?@"

ReadyDrawSlot:
	ld [wReadyDrawnSlot], a
	ld c, a
	ld b, 0
	ld hl, .Coords
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push hl
	lb bc, 3, 8
	call Textbox
	pop hl
	ld a, [wReadyMode]
	cp READY_MODE_OPENING
	ret z

; an arrow
	ld bc, SCREEN_WIDTH + 1
	add hl, bc
	push hl
	ld a, [wReadyDrawnSlot]
	ld c, a
	ld b, 0
	ld hl, .Arrows
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld b, a
	ld c, [hl]
	pop hl
	ld [hl], b
	push hl
	ld de, wAttrmap - wTilemap
	add hl, de
	ld [hl], c
	pop hl

	push hl
	ld a, [wReadyDrawnSlot]
	call ReadyGetSlot
	ld a, [hli]
	ld b, a
	ld c, [hl]
	pop hl
	ld a, b
	and a
	ld de, .EmptyString
	jr z, .print
	push hl
	push bc
	call .PlaceIcon
	pop bc
	call ReadyGetName
	pop hl

.print
; Center it.
	ld bc, 2 * SCREEN_WIDTH
	add hl, bc
	push hl
	ld h, d
	ld l, e
	ld c, 8 + 1
.length_loop
	dec c
	jr z, .cut
	ld a, [hli]
	cp '@'
	jr nz, .length_loop
	inc c
	srl c
	jr .got_column
.cut
	ld c, 0
.got_column
	pop hl
	ld b, 0
	add hl, bc
	ld c, 8
.print_loop
	ld a, [de]
	inc de
	cp '@'
	ret z
	ld [hli], a
	dec c
	jr nz, .print_loop
	ret

.PlaceIcon:
; Items have symmetric icons.
	ld de, 3
	add hl, de
	ld a, b
	push af
	ld a, [wReadyDrawnSlot]
	call ReadyGetIconTile
	pop af
	ld b, c
	cp READY_ITEM
	jr z, .item_icon
	ld a, b
	ld [hli], a
	inc a
	ld [hl], a
	inc a
	ld bc, SCREEN_WIDTH - 1
	add hl, bc
	ld [hli], a
	inc a
	ld [hl], a
	ret

.item_icon
	ld a, b
	ld [hli], a
	ld [hl], a
	inc a
	ld bc, SCREEN_WIDTH
	add hl, bc
	ld [hld], a
	ld [hl], a
	ld bc, wAttrmap - wTilemap + 1
	add hl, bc
	ld a, PAL_BG_TEXT | BG_XFLIP
	ld [hl], a
	ld bc, -SCREEN_WIDTH
	add hl, bc
	ld [hl], a
	ret

.Coords:
; entries correspond to READY_* constants
	table_width 2
	dwcoord  5,  0
	dwcoord  0,  5
	dwcoord 10,  5
	dwcoord  5, 10
	assert_table_length NUM_READY_SLOTS

.Arrows:
; entries correspond to READY_* constants
	table_width 2
	db '▼', PAL_BG_TEXT | BG_YFLIP
	db '▶', PAL_BG_TEXT | BG_XFLIP
	db '▶', PAL_BG_TEXT
	db '▼', PAL_BG_TEXT
	assert_table_length NUM_READY_SLOTS

.EmptyString:
	db "----@"

ReadyGetIconTile:
; Return the first tile of the icon of shortcut a in c. Preserves the others.
	push hl
	ld c, a
	ld b, 0
	ld hl, .Tiles
	add hl, bc
	ld c, [hl]
	pop hl
	ret

.Tiles:
	db READY_ICON_TILES_1, READY_ICON_TILES_1 + READY_ICON_SIZE
	db READY_ICON_TILES_2, READY_ICON_TILES_2 + READY_ICON_SIZE

ReadyLoadIcons:
	xor a
.loop
	push af
	call .Load
	pop af
	inc a
	cp NUM_READY_SLOTS
	jr nz, .loop
	ret

.Load:
	call ReadyGetIconTile
	call ReadyGetSlot
; VRAM address of the tile
	push hl
	ld l, c
	ld h, 0
rept 4
	add hl, hl
endr
	ld bc, vTiles1 - $80 tiles
	add hl, bc
	ld d, h
	ld e, l
	pop hl

	ld a, [hli]
	and a
	ret z
	ld c, [hl]
	push de
	cp READY_ITEM
	jr z, .item
	ld a, c
	ld [wReadyIconSpecies], a
	farcall GetReadyMonIcon
	pop hl
	ld c, READY_ICON_SIZE
	jp Get2bppViaHDMA

.item
	ld a, c
	cp TOWN_MAP
	ld de, FontExtra + (READY_MAP_ICON_TILE - $60) tiles
	jr z, .got_item_icon
	ld de, FontExtra + (READY_PACK_ICON_TILE - $60) tiles
.got_item_icon
	pop hl
	lb bc, BANK(FontExtra), 2
	jp Get2bppViaHDMA

ReadyGetName:
; Return the name of shortcut b, c in de.
	ld a, b
	cp READY_ITEM
	ld a, c
	jp z, ReadyGetItemName
	ld a, b
	; fallthrough

ReadyGetFieldMoveName:
; Return the name of MONMENUITEM_* a in de.
	dec a
	ld hl, .Names
	call GetNthString
	ld d, h
	ld e, l
	ret

.Names:
; entries correspond to MONMENUITEM_* constants; no more than 8 characters
	list_start 8
	li "CUT"
	li "FLY"
	li "SURF"
	li "STRENGTH"
	li "W.FALL"
	li "FLASH"
	li "W.POOL"
	li "DIG"
	li "TELEPORT"
	li "" ; SOFTBOILED
	li "HEADBUTT"
	li "SMASH"
	li "" ; MILK DRINK
	li "SCENT"
	li "" ; STATS
	li "" ; SWITCH
	li "" ; ITEM
	li "" ; CANCEL
	li "" ; MOVE
	li "" ; MAIL
	li "" ; ERROR
	li "RIDE"
	li "FLY"
	li "REPEL"
	li "DIVE"
	li "CAMPFIRE"
	li "FOLLOW"
	li "CHARM"
	assert_list_length NUM_MONMENUITEMS

ReadyGetItemName:
	ld [wNamedObjectIndex], a
	call GetItemName
	ld de, wStringBuffer1
	ret

ReadyFindMon:
; Find a Pokemon with field move b in the party, and prefer species c. Return carry and set
; wCurPartyMon and wCurPartySpecies if there is one.
	call .Find
	ret c
	ld c, 0 ; any species
	; fallthrough

.Find:
	ld hl, wPartySpecies
	ld e, 0
.loop
	ld a, [hli]
	cp -1
	jr z, .no
	cp EGG
	jr z, .next
	ld d, a
	ld a, c
	and a
	jr z, .check
	cp d
	jr nz, .next
.check
	ld a, d
	ld [wCurPartySpecies], a
	ld a, e
	ld [wCurPartyMon], a
	push hl
	push de
	push bc
	call ReadyMonHasFieldMove
	pop bc
	pop de
	pop hl
	ret c
.next
	inc e
	jr .loop
.no
	and a
	ret

ReadyMonHasFieldMove:
; Return carry if the current party Pokemon has field move b, wherever it can be used.
	ld a, b
	cp MONMENUITEM_FOLLOW
	jr z, .yes
	push bc
	call ReadyMonKnowsFieldMove
	pop bc
	ret c

	push bc
	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a
	call GetBaseData
	pop bc
	ld hl, .Table
.loop
	ld a, [hli]
	cp -1
	jr z, .no
	cp b
	jr z, .found
	ld de, READY_FIELD_MOVE_LENGTH - 1
	add hl, de
	jr .loop

.found
	ld a, [hli] ; type
	ld c, a
	ld a, [wBaseType1]
	cp c
	jr z, .has_type
	ld a, [wBaseType2]
	cp c
	jr nz, .check_list
.has_type
; The ones that the player can ride glow already.
	ld a, b
	cp MONMENUITEM_FLASH
	jr nz, .yes
	ld de, WildRideMons
	ld c, BANK(WildRideMons)
	call .IsInList
	ccf
	ret

.check_list
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld d, [hl]
	ld e, a
.IsInList:
; Return carry if the species is in the list at c:de.
	ld h, d
	ld l, e
.list_loop
	ld a, c
	call GetFarByte
	inc hl
	cp -1
	jr z, .no
	ld e, a
	ld a, [wCurPartySpecies]
	cp e
	jr nz, .list_loop
.yes
	scf
	ret

.no
	and a
	ret

DEF READY_FIELD_MOVE_LENGTH EQU 5

; MONMENUITEM_*, type that has it, other species that have it; the same as in WildGetFieldMoves
; and WildGetMoreFieldMoves
.Table:
	db MONMENUITEM_RIDE, -1
	dba WildRideMons
	db MONMENUITEM_WILD_FLY, -1
	dba WildFlyMons
	db MONMENUITEM_DIVE, -1
	dba WildDiveMons
	db MONMENUITEM_HEADBUTT, -1
	dba WildHeadbuttMons
	db MONMENUITEM_FLASH, FIRE
	dba WildFlashMons
	db MONMENUITEM_CHARM, -1
	dba WildCharmMons
	db MONMENUITEM_CAMPFIRE, FIRE
	dba .None
	db MONMENUITEM_REPEL, POISON
	dba .None
	db -1 ; end

.None:
	db -1 ; end

ReadyMonKnowsFieldMove:
; Return carry if the current party Pokemon knows the move of MONMENUITEM_* b.
	ld hl, ReadyMoves
.loop
	ld a, [hli]
	cp -1
	jr z, .no
	cp b
	ld a, [hli]
	jr nz, .loop
	ld b, a
	ld a, MON_MOVES
	call GetPartyParamLocation
	ld c, NUM_MOVES
.move_loop
	ld a, [hli]
	cp b
	scf
	ret z
	dec c
	jr nz, .move_loop
.no
	and a
	ret

ReadyMoves:
; Not all of them: the player has to choose a Pokemon or a place for the others.
	db MONMENUITEM_CUT,        CUT
	db MONMENUITEM_SURF,       SURF
	db MONMENUITEM_STRENGTH,   STRENGTH
	db MONMENUITEM_WATERFALL,  WATERFALL
	db MONMENUITEM_FLASH,      FLASH
	db MONMENUITEM_WHIRLPOOL,  WHIRLPOOL
	db MONMENUITEM_DIG,        DIG
	db MONMENUITEM_TELEPORT,   TELEPORT
	db MONMENUITEM_HEADBUTT,   HEADBUTT
	db MONMENUITEM_ROCKSMASH,  ROCK_SMASH
	db MONMENUITEM_SWEETSCENT, SWEET_SCENT
	db -1 ; end

ReadyCheckIfUsable:
; Return carry if the current party Pokemon can use field move b here, as in the party menu.
	push bc
	call ReadyMonKnowsFieldMove
	pop bc
	ret c
	push bc
	farcall GetMonSubmenuItems
	pop bc
	ld a, b
	ld hl, wMonSubmenuItems
	ld de, 1
	jp IsInArray

ReadyChooseShortcut:
; Let the player choose something for shortcut [wReadySlot]: an item, or a Pokemon and then one of
; its field moves.
	call LoadStandardMenuHeader
.items_and_mons
	call ReadyListItemsAndMons
	ld de, .WhatText
	ld hl, .ItemsAndMonsMenuHeader
	call .Menu
	jr c, .done
	ld a, [wMenuSelectionQuantity]
	cp READY_LIST_NOTHING
	jr z, .nothing
	cp READY_LIST_ITEM
	jr z, .item

	ld a, [wMenuSelection]
	dec a
	ld [wCurPartyMon], a
	ld c, a
	ld b, 0
	ld hl, wPartySpecies
	add hl, bc
	ld a, [hl]
	ld [wCurPartySpecies], a
	call ReadyListFieldMoves
	ld de, .WhichText
	ld hl, .FieldMovesMenuHeader
	call .Menu
	jr c, .items_and_mons
	ld a, [wMenuSelection]
	ld b, a
	ld a, [wCurPartySpecies]
	ld c, a
	jr .set

.item
	ld a, [wMenuSelection]
	ld c, a
	ld b, READY_ITEM
.set
	ld a, [wReadySlot]
	call ReadyGetSlot
	call ReadySetSlot
	jr .done

.nothing
	ld a, [wReadySlot]
	call ReadyGetSlot
	xor a
	ld [hli], a
	ld [hl], a
.done
	jp ExitMenu

.Menu:
; Show the menu at hl, and text de below it. Return carry if canceled.
	push de
	call CopyMenuHeader
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 0
	lb bc, 11, SCREEN_WIDTH - 2
	call Textbox
	hlcoord 0, 13
	lb bc, 3, SCREEN_WIDTH - 2
	call Textbox
	pop de
	hlcoord 1, 15
	call PlaceString
	call SafeUpdateSprites
	ld a, 1
	ld [wMenuCursorPosition], a
	xor a
	ld [wMenuScrollPosition], a
	ld [wSwitchItem], a
	call ScrollingMenu
	ld a, [wMenuJoypad]
	cp PAD_B
	scf
	ret z
	and a
	ret

.WhatText:
	db "What goes here?@"
.WhichText:
	db "Which ability?@"

.ItemsAndMonsMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 1, 1, SCREEN_WIDTH - 2, 10
	dw .ItemsAndMonsMenuData
	db 1 ; default option

.ItemsAndMonsMenuData:
	db SCROLLINGMENU_DISPLAY_ARROWS ; flags
	db 5, 0 ; rows, columns
	db SCROLLINGMENU_ITEMS_QUANTITY ; item format
	dbw 0, wReadyListCount
	dba ReadyPrintItemOrMon
	dba NULL
	dba NULL

.FieldMovesMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 1, 1, SCREEN_WIDTH - 2, 10
	dw .FieldMovesMenuData
	db 1 ; default option

.FieldMovesMenuData:
	db SCROLLINGMENU_DISPLAY_ARROWS ; flags
	db 5, 0 ; rows, columns
	db SCROLLINGMENU_ITEMS_NORMAL ; item format
	dbw 0, wReadyListCount
	dba ReadyPrintFieldMove
	dba NULL
	dba NULL

ReadyPrintItemOrMon:
	push de
	ld a, [wMenuSelectionQuantity]
	ld de, .NothingString
	cp READY_LIST_NOTHING
	jr z, .print
	cp READY_LIST_ITEM
	ld a, [wMenuSelection]
	jr nz, .mon
	call ReadyGetItemName
	jr .print
.mon
	dec a
	ld hl, wPartyMonNicknames
	call GetNickname
	ld de, wStringBuffer1
.print
	pop hl
	jp PlaceString

.NothingString:
	db "NOTHING@"

ReadyPrintFieldMove:
	push de
	ld a, [wMenuSelection]
	call ReadyGetFieldMoveName
	pop hl
	jp PlaceString

ReadyListItemsAndMons:
; List the Pokemon, the items that can be registered, and "nothing" if there's something now.
	ld hl, wReadyListCount
	xor a
	ld [hli], a
	ld de, wPartySpecies
	ld c, 1
.mon_loop
	ld a, [de]
	inc de
	cp -1
	jr z, .items
	cp EGG
	jr z, .next_mon
	ld a, c
	ld b, READY_LIST_MON
	call .Add
.next_mon
	inc c
	jr .mon_loop

.items
	ld de, wKeyItems
.item_loop
	ld a, [de]
	inc de
	cp -1
	jr z, .nothing
	ld [wCurItem], a
	push hl
	push de
	farcall CheckSelectableItem
	ld a, [wItemAttributeValue]
	and a
	pop de
	pop hl
	jr nz, .item_loop
	ld a, [wCurItem]
	ld b, READY_LIST_ITEM
	call .Add
	jr .item_loop

.nothing
	push hl
	ld a, [wReadySlot]
	call ReadyGetSlot
	ld a, [hl]
	and a
	pop hl
	jr z, .end
	ld a, 1
	ld b, READY_LIST_NOTHING
	call .Add
.end
	ld [hl], -1
	ret

.Add:
	ld [hli], a
	ld a, b
	ld [hli], a
	ld a, [wReadyListCount]
	inc a
	ld [wReadyListCount], a
	ret

ReadyListFieldMoves:
; List the field moves of the current party Pokemon.
	ld hl, wReadyListCount
	xor a
	ld [hli], a
	ld de, .Order
.loop
	ld a, [de]
	inc de
	cp -1
	jr z, .end
	ld b, a
	push hl
	push de
	push bc
	call ReadyMonHasFieldMove
	pop bc
	pop de
	pop hl
	jr nc, .loop
	ld [hl], b
	inc hl
	ld a, [wReadyListCount]
	inc a
	ld [wReadyListCount], a
	jr .loop
.end
	ld [hl], a
	ret

.Order:
	db MONMENUITEM_RIDE
	db MONMENUITEM_WILD_FLY
	db MONMENUITEM_DIVE
	db MONMENUITEM_SURF
	db MONMENUITEM_CAMPFIRE
	db MONMENUITEM_REPEL
	db MONMENUITEM_CHARM
	db MONMENUITEM_FLASH
	db MONMENUITEM_HEADBUTT
	db MONMENUITEM_CUT
	db MONMENUITEM_ROCKSMASH
	db MONMENUITEM_DIG
	db MONMENUITEM_SWEETSCENT
	db MONMENUITEM_TELEPORT
	db MONMENUITEM_STRENGTH
	db MONMENUITEM_WHIRLPOOL
	db MONMENUITEM_WATERFALL
	db MONMENUITEM_FOLLOW
	db -1 ; end

ReadyNoMonText:
	text "No #MON in your"
	line "party can do that."
	prompt

ReadyNotNowText:
	text "It can't do that"
	line "here right now."
	prompt
