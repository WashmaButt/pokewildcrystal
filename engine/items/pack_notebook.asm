; The bag, as pages of the notebook with a tab for each pocket. The strip on the left shows
; the icons of the selected item and the ones before and after it.
; Page tiles and icons are in VRAM bank 1.

DEF PACK_STRIP_SLOTS      EQU 3
DEF PACK_STRIP_FIRST_TILE EQU $80 ; two sets, so the visible icons don't change while loading
DEF PACK_ICON_TILES       EQU 3 * 3
DEF PACK_PAGE_AREA        EQU 12 * SCREEN_WIDTH
DEF SHOP_PAGE             EQU NUM_POCKETS ; as wCurPocket

PackNotebook_LoadGFX::
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	ld hl, vTiles2
	ld de, PackNotebookGFX
	lb bc, BANK(PackNotebookGFX), (PackNotebookGFX.End - PackNotebookGFX) / TILE_SIZE
	call Get2bppViaHDMA
	ld hl, vTiles2 tile ' '
	ld de, PackNotebookBlankGFX
	lb bc, BANK(PackNotebookBlankGFX), 1
	call Get2bppViaHDMA
	pop af
	ldh [rVBK], a
	ret

PackNotebook_LoadPalettes::
	ld hl, PackNotebookPals
	ld de, wBGPals1
	ld bc, 8 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	; fallthrough

PackNotebook_PlaceAttributes:
	call PackNotebook_GetPocketPage
	ld bc, PACK_PAGE_AREA
	add hl, bc
	decoord 0, 0, wAttrmap
	call CopyBytes
; the textbox
	hlcoord 0, 12, wAttrmap
	ld bc, 6 * SCREEN_WIDTH
	ld a, PAL_BG_TEXT
	jp ByteFill

PackNotebook_PlacePage::
; Place the page of the current pocket.
	call PackNotebook_GetPocketPage
	decoord 0, 0
	ld bc, PACK_PAGE_AREA
	call CopyBytes
	jr PackNotebook_PlaceAttributes

PackNotebook_GetPocketPage:
	ld a, [wCurPocket]
	ld hl, PackNotebookPages
	ld bc, 2 * PACK_PAGE_AREA
	jp AddNTimes

ShopNotebook_InitPage::
	call ClearTilemap
	ld a, SHOP_PAGE
	ld [wCurPocket], a
	call PackNotebook_LoadGFX
; digits with a rule under them, for the money
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	ld hl, vTiles1 tile ('¥' - $80)
	ld de, RuledFontGFX + (1 + '¥' - $80) tiles
	lb bc, BANK(RuledFontGFX), '9' - '¥' + 1
	call Get2bppViaHDMA
	pop af
	ldh [rVBK], a
	call PackNotebook_PlacePage
	call SpeechTextbox
	call PackNotebook_PrintMoney
	call WaitBGMap
	ld b, SCGB_PACKPALS
	call GetSGBLayout
	jp SetDefaultBGPAndOBP

PackNotebook_PrintMoney:
	hlcoord 11, 1
	ld de, wMoney
	lb bc, PRINTNUM_MONEY | 3, 6
	call PrintNum
	hlcoord 11, 1, wAttrmap
	ld bc, 8
	ld a, PAL_BG_TEXT | BG_BANK1
	jp ByteFill

PackNotebook_UpdateItem::
; Function 3 of the scrolling menus of the bag.
	farcall UpdateItemDescription
; the menu cleared the title
	call PackNotebook_GetPocketPage
	ld bc, SCREEN_WIDTH + 5
	add hl, bc
	decoord 5, 1
	ld bc, 13
	call CopyBytes
	ld a, [wCurPocket]
	cp SHOP_PAGE
	call z, PackNotebook_PrintMoney
	; fallthrough

PackNotebook_UpdateStrip::
; Load the icons in the set of tiles and palettes that isn't used now.
	hlcoord 0, 5, wAttrmap
	ld a, [hl]
	and OAM_PALETTE
	cp PACK_STRIP_SLOTS
	ld e, 0
	jr nc, .got_set
	ld e, PACK_STRIP_SLOTS
.got_set
	ld d, 0
.slot
	push de
	call PackNotebook_GetSlotItem
	pop de
	push de
	call PackNotebook_PlaceIcon
	pop de
	inc e
	inc d
	ld a, d
	cp PACK_STRIP_SLOTS
	jr nz, .slot
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	call DelayFrame
	jp CGBOnly_CopyTilemapAtOnce

PackNotebook_GetSlotItem:
; Return the item in slot d (0 is before the selected one, 1 selected, 2 after) in a.
; Return nc if there is none.
	ld a, [wCurPocket]
	cp TM_HM_POCKET
	jr z, .tmhm
	ld a, [wMenuScrollPosition]
	ld hl, wMenuCursorY
	add [hl]
	dec a
	add d
	ret z ; before the first item
	dec a
	ld c, a
	ld a, [wScrollingMenuListSize]
	ld b, a
	ld a, c
	cp b
	ret nc
	ld hl, wMenuData_ItemsPointerAddr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	ld b, 0
	add hl, bc
	ld a, [wMenuData_ScrollingMenuItemFormat]
	cp SCROLLINGMENU_ITEMS_NORMAL
	jr z, .got_item
	add hl, bc
.got_item
	ld a, [hl]
	cp NUM_BAG_ICONS
	ret c
	xor a
	scf
	ret

.tmhm
; wCurItem is the selected TM or HM, or higher for CANCEL
	ld a, [wCurItem]
	cp NUM_TMS + NUM_HMS + 1
	jr c, .got_tmhm
	ld a, NUM_TMS + NUM_HMS + 1
.got_tmhm
	ld c, a
	dec d
	jr z, .selected
	bit 7, d
	jr z, .next
.previous
	dec c
	ret z
	call .CheckTMHM
	jr z, .previous
	jr .found

.next
	inc c
	ld a, c
	cp NUM_TMS + NUM_HMS + 1
	ret nc
	call .CheckTMHM
	jr z, .next
.found
	ld a, c
	scf
	ret

.selected
	ld a, c
	cp NUM_TMS + NUM_HMS + 1
	ret

.CheckTMHM:
	ld hl, wTMsHMs - 1
	ld b, 0
	add hl, bc
	ld a, [hl]
	and a
	ret

PackNotebook_PlaceIcon:
; Load item or TM a in slot d, with set and palette e. Place blank tiles if nc.
	push de
	jr c, .load
	ld b, ' '
	jr .place

.load
	push af
	ld a, e
	ld bc, PACK_ICON_TILES tiles
	ld hl, vTiles1 tile (PACK_STRIP_FIRST_TILE - $80)
	call AddNTimes
	pop af
	push hl
	call PackNotebook_GetIcon ; a = icon, hl = colors
	push af
	call .LoadPalette
	pop af
	pop hl
; bank of the icon
	ld b, BANK(ItemIconsGFX1)
	ld de, ItemIconsGFX1
	cp ITEM_ICONS_PER_SECTION
	jr c, .got_section
	sub ITEM_ICONS_PER_SECTION
	ld b, BANK(ItemIconsGFX2)
	ld de, ItemIconsGFX2
.got_section
	push hl
	push bc
	ld h, d
	ld l, e
	ld bc, PACK_ICON_TILES tiles
	call AddNTimes
	ld d, h
	ld e, l
	pop bc
	pop hl
	ld c, PACK_ICON_TILES
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	call Get2bppViaHDMA
	pop af
	ldh [rVBK], a
	pop de
	push de
	ld a, e
	ld b, PACK_STRIP_FIRST_TILE - PACK_ICON_TILES
	inc a
.tile
	push af
	ld a, b
	add PACK_ICON_TILES
	ld b, a
	pop af
	dec a
	jr nz, .tile
.place
	pop de
; the slots begin at rows 1, 5 and 9
	push bc
	ld a, d
	hlcoord 0, 1
	ld bc, 4 * SCREEN_WIDTH
	call AddNTimes
	pop bc
	ld a, e
	or 1 << 3 ; VRAM bank
	ld e, a
	ld c, 3
.row
	push bc
	push hl
	ld c, 3
.col
	ld [hl], b
	push hl
	push bc
	ld bc, wAttrmap - wTilemap
	add hl, bc
	ld [hl], e
	pop bc
	pop hl
	inc hl
	ld a, b
	cp ' '
	jr z, .blank
	inc b
.blank
	dec c
	jr nz, .col
	pop hl
	ld a, b
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop bc
	ld b, a
	dec c
	jr nz, .row
	ret

.LoadPalette:
; Colors 2 and 3 of palette e. The others are white and black.
	push hl
	ld a, e
	ld hl, wBGPals1 + 1 * COLOR_SIZE
	ld bc, 1 palettes
	call AddNTimes
	ld d, h
	ld e, l
	pop hl
	push hl
	push de
	ld bc, 2 * COLOR_SIZE
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	pop hl
	ld bc, wBGPals2 - wBGPals1
	add hl, bc
	ld d, h
	ld e, l
	pop hl
	ld bc, 2 * COLOR_SIZE
	ld a, BANK(wBGPals2)
	jp FarCopyWRAM

PackNotebook_GetIcon:
; Return the icon of item or TM a in a, and its colors in hl.
	push de
	ld c, a
	ld a, [wCurPocket]
	cp TM_HM_POCKET
	ld a, c
	jr z, .tmhm
	ld hl, ItemIcons
	ld bc, ITEM_ICON_LENGTH
	call AddNTimes
	ld a, [hli]
	pop de
	ret

.tmhm
	ld [wTempTMHM], a
	predef GetTMHMMove
	ld a, [wTempTMHM]
	dec a
	ld hl, Moves + MOVE_TYPE
	ld bc, MOVE_LENGTH
	call AddNTimes
	ld a, BANK(Moves)
	call GetFarByte
	ld hl, TMHMIconPals
	ld bc, 2 * COLOR_SIZE
	call AddNTimes
	ld a, ITEM_ICON_TMHM
	pop de
	ret

INCLUDE "data/items/icons.asm"

PackNotebookPages:
INCBIN "gfx/notebook/bag_1.tilemap"
INCBIN "gfx/notebook/bag_1.attrmap"
INCBIN "gfx/notebook/bag_2.tilemap"
INCBIN "gfx/notebook/bag_2.attrmap"
INCBIN "gfx/notebook/bag_3.tilemap"
INCBIN "gfx/notebook/bag_3.attrmap"
INCBIN "gfx/notebook/bag_4.tilemap"
INCBIN "gfx/notebook/bag_4.attrmap"
INCBIN "gfx/notebook/bag_5.tilemap" ; shop
INCBIN "gfx/notebook/bag_5.attrmap"

PackNotebookPals:
INCLUDE "gfx/notebook/bag.pal"

PackNotebookBlankGFX:
	ds 1 tiles, 0

PackNotebookGFX:
INCBIN "gfx/notebook/bag.2bpp"
.End


; Item icons from Polished Crystal (https://github.com/Rangi42/polishedcrystal)

SECTION "Item Icons 1", ROMX

ItemIconsGFX1:
INCBIN "gfx/notebook/items_1.2bpp"


SECTION "Item Icons 2", ROMX

ItemIconsGFX2:
INCBIN "gfx/notebook/items_2.2bpp"
