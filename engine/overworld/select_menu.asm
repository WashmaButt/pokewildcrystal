; The SELECT menu, like the one for registered items in Pokemon Omega Ruby and Alpha Sapphire:
; there's a shortcut for each direction of the D-pad. It's for an item of the bag, or for a
; field move of a Pokemon in the party. SELECT again is for changing a shortcut, and so is
; choosing an empty one.
; wReadySlots has two bytes for each shortcut:
; - an item: READY_ITEM, item
; - a field move: MONMENUITEM_*, species
; - nothing: 0, 0

; The shortcuts are shown as bubbles around the player, with the small sprite of the Pokemon and a
; symbol for its field move. They take the place of the small letters in the font, so there can only
; be capital letters at the same time.

DEF READY_BUBBLE_TILES  EQU $a0
DEF READY_BUBBLE_WIDTH  EQU 4 ; tiles
DEF READY_BUBBLE_HEIGHT EQU 3
DEF READY_BUBBLE_SIZE   EQU READY_BUBBLE_WIDTH * READY_BUBBLE_HEIGHT

; tiles of the START menu in gfx/font/font_extra.png, for the left halves of icons
DEF READY_MAP_ICON_TILE  EQU $6b
DEF READY_PACK_ICON_TILE EQU $69

SelectMenu::
	call ClearWindowData
	ld de, SFX_MENU
	call PlaySFX
	farcall ReanchorBGMap_NoOAMUpdate
	call HDMATransferTilemapAndAttrmap_Menu
	farcall LoadFonts_NoOAMUpdate
	call LoadStandardMenuHeader
	call ReadyRemoveLostItems
	xor a ; READY_MODE_USE
	ld [wReadyMode], a
	call ReadyShowMenu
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
	call ReadyShowMenuAgain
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
; Hide the bag, because its small letters are about to change.
	xor a
	ldh [hBGMapMode], a
	call ReadyDrawPage
	call HDMATransferTilemapAndAttrmap_Menu
	call ReadyShowMenu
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
	call ReadyDrawPage
	call HDMATransferTilemapAndAttrmap_Menu
	call LoadStandardFont
	call ExitMenu
	call HDMATransferTilemapAndAttrmap_Menu
	pop af
	ret

ReadyDrawPage:
	hlcoord 0, 0
	lb bc, SCREEN_HEIGHT - 2, SCREEN_WIDTH - 2
	jp Textbox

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

ReadyShowMenuAgain:
; Remove the old menu first.
	xor a
	ldh [hBGMapMode], a
	call ExitMenu
	call LoadStandardMenuHeader
	; fallthrough

ReadyShowMenu:
	xor a
	ldh [hBGMapMode], a
	call ReadyLoadBubbles
	call ReadyDrawBubbles
	ld a, [wReadyMode]
	and a
	jr z, .no_hint
	dec a
	push af
	hlcoord 0, 15
	lb bc, 1, SCREEN_WIDTH - 2
	call Textbox
	pop af
	ld hl, .Hints
	call GetNthString
	ld d, h
	ld e, l
	hlcoord 1, 16
	call PlaceString
.no_hint
	call SafeUpdateSprites
	jp HDMATransferTilemapAndAttrmap_Menu

.Hints:
; entries correspond to READY_MODE_* constants, without READY_MODE_USE; no small letters
	db " CHANGE WHICH ONE?@"
	db " PUT IT WHERE?@"

ReadyDrawBubbles:
	ld de, .Coords
	ld a, READY_BUBBLE_TILES
.bubble_loop
	push af
	ld a, [de]
	inc de
	ld l, a
	ld a, [de]
	inc de
	ld h, a
	pop af
	ld b, READY_BUBBLE_HEIGHT
.row_loop
	ld c, READY_BUBBLE_WIDTH
.tile_loop
	ld [hl], a
	push hl
	push bc
	ld bc, wAttrmap - wTilemap
	add hl, bc
	ld [hl], PAL_BG_TEXT
	pop bc
	pop hl
	inc hl
	inc a
	dec c
	jr nz, .tile_loop
	push bc
	ld bc, SCREEN_WIDTH - READY_BUBBLE_WIDTH
	add hl, bc
	pop bc
	dec b
	jr nz, .row_loop
	cp READY_BUBBLE_TILES + NUM_READY_SLOTS * READY_BUBBLE_SIZE
	jr nz, .bubble_loop
	ret

.Coords:
; entries correspond to READY_* constants
	table_width 2
	dwcoord  7,  3
	dwcoord  3,  7
	dwcoord 11,  7
	dwcoord  7, 11
	assert_table_length NUM_READY_SLOTS

ReadyLoadBubbles:
	xor a
	ld hl, vTiles1 tile (READY_BUBBLE_TILES - $80)
.loop
	push af
	push hl
	call ReadyMakeBubble
	pop hl
	push hl
	ld de, wReadyBubble
	lb bc, BANK(@), READY_BUBBLE_SIZE ; any bank
	call Get2bppViaHDMA
	pop hl
	ld bc, READY_BUBBLE_SIZE tiles
	add hl, bc
	pop af
	inc a
	cp NUM_READY_SLOTS
	jr nz, .loop
	ret

ReadyMakeBubble:
; Draw the bubble of shortcut a in wReadyBubble.
	call ReadyGetSlot
	ld a, [hli]
	ld c, [hl]
	ld b, a
	and a
	ld hl, ReadyBubbleGFX.Empty
	jr z, .copy
	ld hl, ReadyBubbleGFX
.copy
	push bc
	ld de, wReadyBubble
	ld bc, READY_BUBBLE_SIZE tiles
	call CopyBytes
	pop bc
	ld a, b
	and a
	ret z
	cp READY_ITEM
	jr z, .item

	push bc
	ld a, c
	ld [wReadyIconSpecies], a
	farcall GetReadyMonIcon
	ld h, d
	ld l, e
	ld a, b
	ld de, wReadyIcon
	ld bc, 4 tiles
	call FarCopyBytes
	call .PlaceIcon
	pop bc

; the symbol, on the right
	ld hl, .Symbols - 1
	ld c, b
	ld b, 0
	add hl, bc
	ld a, [hl]
	ld hl, ReadySymbolsGFX
	ld c, a
rept TILE_1BPP_SIZE
	add hl, bc
endr
	ld de, wReadyBubble tile (READY_BUBBLE_WIDTH * 2 - 1)
	ld b, TILE_1BPP_SIZE
.symbol_loop
	ld a, [hli]
	ld c, a
rept 2
	ld a, [de]
	or c
	ld [de], a
	inc de
endr
	dec b
	jr nz, .symbol_loop
	ret

.item
; There's only the left half of the icon.
	ld a, c
	cp TOWN_MAP
	ld hl, FontExtra tile (READY_MAP_ICON_TILE - $60)
	jr z, .got_icon
	ld hl, FontExtra tile (READY_PACK_ICON_TILE - $60)
.got_icon
	ld de, wReadyIcon
	call .CopyHalf
	ld de, wReadyIcon tile 2
	call .CopyHalf
	; fallthrough

.PlaceIcon:
; Put wReadyIcon in the middle, half a tile lower than the bubble's tiles.
	ld hl, wReadyIcon
	ld de, wReadyBubble tile 1 + TILE_SIZE / 2
	call .PlaceColumn
	ld hl, wReadyIcon tile 1
	ld de, wReadyBubble tile 2 + TILE_SIZE / 2
.PlaceColumn:
	ld c, 0
.row_loop
rept 2
	ld a, [de]
	or [hl]
	ld [de], a
	inc hl
	inc de
endr
	inc c
	ld a, c
	and %111
	cp 4
	jr nz, .same_bubble_tile
	ld a, e
	add LOW((READY_BUBBLE_WIDTH - 1) tiles)
	ld e, a
	adc d
	sub e
	ld d, a
.same_bubble_tile
	ld a, c
	cp 8
	jr nz, .same_icon_tile
	push bc
	ld bc, 1 tiles
	add hl, bc
	pop bc
.same_icon_tile
	cp 16
	jr nz, .row_loop
	ret

.CopyHalf:
; Copy a tile from hl in the font to de, and its mirror image after it.
	push de
	ld bc, 1 tiles
	ld a, BANK(FontExtra)
	call FarCopyBytes
	pop de
	push hl
	ld hl, 1 tiles
	add hl, de
	ld c, TILE_SIZE
.mirror_loop
	push bc
	ld a, [de]
	inc de
	ld c, a
	ld b, 8
.bit_loop
	rr c
	rla
	dec b
	jr nz, .bit_loop
	ld [hli], a
	pop bc
	dec c
	jr nz, .mirror_loop
	pop hl
	ret

.Symbols:
; entries correspond to MONMENUITEM_* constants; tiles of gfx/overworld/select_symbols.png
	table_width 1
	db 10 ; CUT
	db 0  ; FLY
	db 9  ; SURF
	db 12 ; STRENGTH
	db 9  ; WATERFALL
	db 7  ; FLASH
	db 9  ; WHIRLPOOL
	db 11 ; DIG
	db 13 ; TELEPORT
	db 13 ; SOFTBOILED
	db 8  ; HEADBUTT
	db 12 ; ROCKSMASH
	db 13 ; MILKDRINK
	db 13 ; SWEETSCENT
	db 13 ; STATS
	db 13 ; SWITCH
	db 13 ; ITEM
	db 13 ; CANCEL
	db 13 ; MOVE
	db 13 ; MAIL
	db 13 ; ERROR
	db 1  ; RIDE
	db 0  ; WILD_FLY
	db 6  ; REPEL
	db 2  ; DIVE
	db 3  ; CAMPFIRE
	db 4  ; FOLLOW
	db 5  ; CHARM
	assert_table_length NUM_MONMENUITEMS

ReadyBubbleGFX:
INCBIN "gfx/overworld/select_bubbles.2bpp", 0, READY_BUBBLE_SIZE tiles
.Empty:
INCBIN "gfx/overworld/select_bubbles.2bpp", READY_BUBBLE_SIZE tiles

ReadySymbolsGFX:
INCBIN "gfx/overworld/select_symbols.1bpp"

ReadyGetFieldMoveName:
; Return the name of MONMENUITEM_* a in de.
	dec a
	ld hl, .Names
	call GetNthString
	ld d, h
	ld e, l
	ret

.Names:
; entries correspond to MONMENUITEM_* constants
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
; Remove the bubbles, and get the small letters back before there's any text.
	xor a
	ldh [hBGMapMode], a
	call ExitMenu
	call LoadStandardMenuHeader
	call .DrawBoxes
	call SafeUpdateSprites
	call HDMATransferTilemapAndAttrmap_Menu
	call LoadStandardFont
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
; The menu is shown again after this. Remove the text first.
	xor a
	ldh [hBGMapMode], a
	call ExitMenu
	call LoadStandardMenuHeader
	jp HDMATransferTilemapAndAttrmap_Menu

.DrawBoxes:
	hlcoord 0, 0
	lb bc, 11, SCREEN_WIDTH - 2
	call Textbox
	hlcoord 0, 13
	lb bc, 3, SCREEN_WIDTH - 2
	jp Textbox

.Menu:
; Show the menu at hl, and text de below it. Return carry if canceled.
	push de
	call CopyMenuHeader
	xor a
	ldh [hBGMapMode], a
	call .DrawBoxes
	pop de
	hlcoord 1, 15
	call PlaceString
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
