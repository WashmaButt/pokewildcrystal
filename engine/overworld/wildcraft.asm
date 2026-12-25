; Crafting, like in Pokemon Legends: Arceus: the player can make items anywhere from what they
; found in the wilds. The recipes are in data/wild/wild_recipes.asm.
; The menu has the same pages as the bag (see engine/items/pack_notebook.asm).

DEF CRAFT_PAGE_AREA EQU 12 * SCREEN_WIDTH

WildCraftMenu::
	call ClearTilemap
; The strip shows the icons of items.
	ld a, ITEM_POCKET
	ld [wCurPocket], a
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	ld hl, vTiles2
	ld de, WildCraftGFX
	lb bc, BANK(WildCraftGFX), (WildCraftGFX.End - WildCraftGFX) / TILE_SIZE
	call Get2bppViaHDMA
	ld hl, vTiles2 tile ' '
	ld de, WildCraftBlankGFX
	lb bc, BANK(WildCraftBlankGFX), 1
	call Get2bppViaHDMA
	pop af
	ldh [rVBK], a
	ld b, SCGB_PACKPALS
	call GetSGBLayout
	xor a
.page
	ld [wWildCraftPage], a
	call WildInitCraftPage
	ld a, 1
	ld [wWildCraftCursor], a
	dec a
	ld [wWildCraftScroll], a
.menu
	ld hl, WildCraftMenuHeader
	call CopyMenuHeader
	ld a, [wWildCraftCursor]
	ld [wMenuCursorPosition], a
	ld a, [wWildCraftScroll]
	ld [wMenuScrollPosition], a
	call ScrollingMenu
	ld a, [wMenuScrollPosition]
	ld [wWildCraftScroll], a
	ld a, [wMenuCursorY]
	ld [wWildCraftCursor], a
	ld a, [wMenuJoypad]
	cp PAD_B
	ret z
	cp PAD_LEFT
	jr z, .left
	cp PAD_RIGHT
	jr z, .right
	call WildCraftItem
; There's only one GS BALL at a time.
	ld a, [wWildCraftedItem]
	cp GS_BALL
	jr z, .update_page
	cp SKY_MAP
	jr nz, .menu
	ld a, [wWildShrineFlags]
	bit WILD_SKY_MAP_F, a
	jr z, .menu
.update_page
	ld a, [wWildCraftPage]
	jr .page

.left
	ld b, NUM_CRAFT_PAGES - 1
	jr .turn
.right
	ld b, 1
.turn
	ld de, SFX_SWITCH_POCKETS
	call PlaySFX
	ld a, [wWildCraftPage]
	add b
	cp NUM_CRAFT_PAGES
	jr c, .page
	sub NUM_CRAFT_PAGES
	jr .page

WildInitCraftPage:
; Place page wWildCraftPage, and list what can be made there in wCurMartItems.
; Its strip is still on the screen when the page changes. Keep the attributes that tell
; PackNotebook_UpdateStrip which icons it can't replace yet.
	lda_coord 0, 5, wAttrmap
	push af
	call WildGetCraftPage
	decoord 0, 0
	ld bc, CRAFT_PAGE_AREA
	call CopyBytes
	decoord 0, 0, wAttrmap
	ld bc, CRAFT_PAGE_AREA
	call CopyBytes
	pop af
	ldcoord_a 0, 5, wAttrmap
	hlcoord 0, 12, wAttrmap
	ld bc, 6 * SCREEN_WIDTH
	ld a, PAL_BG_TEXT
	call ByteFill
	call SpeechTextbox
	ld a, [wWildCraftPage]
	ld hl, WildCraftPages
	ld bc, 3
	call AddNTimes
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld b, [hl]
; Some are hidden at times. They are the last ones.
	ld a, [wWildCraftPage]
	and a
	jr z, .balls
	cp 3 ; tools
	jr nz, .got_length
	ld a, [wWildShrineFlags]
	bit WILD_SKY_MAP_F, a
	jr z, .got_length
	jr .hide
.balls
	farcall WildCanMakeGSBall
	jr c, .got_length
.hide
	dec b
.got_length
	ld hl, wCurMartCount
	ld [hl], b
	inc hl
.loop
	ld a, [de]
	ld [hli], a
	ld a, e
	add RECIPE_LENGTH
	ld e, a
	adc d
	sub e
	ld d, a
	dec b
	jr nz, .loop
	ld [hl], -1
	ret

WildGetCraftPage:
	ld a, [wWildCraftPage]
	ld hl, WildCraftPageTiles
	ld bc, 2 * CRAFT_PAGE_AREA
	jp AddNTimes

WildCraftMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 5, 1, 17, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db SCROLLINGMENU_ENABLE_RIGHT | SCROLLINGMENU_ENABLE_LEFT | SCROLLINGMENU_DISPLAY_ARROWS | SCROLLINGMENU_ENABLE_FUNCTION3 ; flags
	db 5, 3 ; rows, columns
	db SCROLLINGMENU_ITEMS_NORMAL ; item format
	dbw 0, wCurMartCount
	dba PlaceMenuItemName
	dba WildPrintCraftable
	dba WildUpdateCraftItem

WildPrintCraftable:
; Under the name of an item, print how many the player can make.
	push de
	ld a, [wMenuSelection]
	call WildGetCraftable
	pop hl
	ld a, b
	and a
	ret z
	ld [wWildCraftNumber], a
	ld bc, SCREEN_WIDTH
	add hl, bc
	push hl
	ld de, .MakeString
	call PlaceString
	pop hl
	ld bc, 6
	add hl, bc
	ld de, wWildCraftNumber
	lb bc, 1, 2
	jp PrintNum

.MakeString:
	db "MAKE ×@"

WildUpdateCraftItem:
; Function 3 of the menu.
	ld a, [wMenuSelection]
	cp -1
	jr nz, .item
	call SpeechTextbox
	jr .title
.item
	ld [wCurItem], a
	ld a, 1
	ld [wItemQuantityChange], a
	call WildPrintMaterials
.title
; the menu cleared it
	call WildGetCraftPage
	ld bc, SCREEN_WIDTH + 5
	add hl, bc
	decoord 5, 1
	ld bc, 13
	call CopyBytes
	farcall PackNotebook_UpdateStrip
	ret

WildUpdateCraftQuantity:
; Called when the player changes the quantity.
	call WildPrintMaterials
	jp WaitBGMap

WildPrintMaterials:
; Print what it takes to make wItemQuantityChange of wCurItem, and what the player has.
	call SpeechTextbox
	ld a, [wCurItem]
	call WildGetRecipe
	hlcoord 1, 13
	ld b, NUM_MATERIALS
.loop
	ld a, [de]
	and a
	ret z
	push bc
	push de
	push hl
	call .Print
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop de
	inc de
	inc de
	pop bc
	dec b
	jr nz, .loop
	ret

.Print:
; Print material de at hl.
	ld a, [de]
	ld b, a
	inc de
	ld a, [de]
	ld c, a
	push bc
	ld a, b
	ld de, .AnyApricornString
	cp ANY_APRICORN
	jr z, .got_name
	ld de, .EachApricornString
	cp EACH_APRICORN
	jr z, .got_name
	ld [wNamedObjectIndex], a
	push hl
	call GetItemName
	pop hl
	ld de, wStringBuffer1
.got_name
	push hl
	call PlaceString
	pop hl
	ld bc, 13
	add hl, bc
	pop bc
	push bc
	ld a, b
	call WildCountMaterial
	ld [wWildCraftNumber], a
	ld de, wWildCraftNumber
	lb bc, 1, 2
	call PrintNum
	ld a, '/'
	ld [hli], a
	pop bc
	ld a, [wItemQuantityChange]
	ld b, a
	xor a
.multiply
	add c
	dec b
	jr nz, .multiply
	ld [wWildCraftNumber], a
	ld de, wWildCraftNumber
	lb bc, 1, 2
	jp PrintNum

.AnyApricornString:
	db "ANY APRICORN@"
.EachApricornString:
	db "EACH APRICORN@"

WildCraftItem:
; Let the player choose how many of wCurItem to make.
	ld a, [wCurItem]
	ld [wWildCraftedItem], a
	call WildGetCraftable
	ld a, b
	and a
	ld hl, WildNotEnoughMaterialsText
	jr z, .print
	ld [wItemQuantity], a
	ld hl, .QuantityMenuHeader
	call LoadMenuHeader
	farcall Toss_Sell_Loop
	call ExitMenu
	ret c ; canceled

	ld a, [wItemQuantityChange]
	ld [wWildCraftNumber], a
	ld hl, wNumItems
	ld de, wWildCraftOldItems
	ld bc, wWildCraftOldItemsEnd - wWildCraftOldItems
	call CopyBytes
	call WildUseMaterials
	ld a, [wWildCraftedItem]
	ld [wCurItem], a
	ld a, [wWildCraftNumber]
	ld [wItemQuantityChange], a
	ld a, [wWildCraftedItem]
	cp SKY_MAP
	jr z, .sky_map
	ld hl, wNumItems
	call ReceiveItem
	jr c, .made
; Give the materials back.
	ld hl, wWildCraftOldItems
	ld de, wNumItems
	ld bc, wWildCraftOldItemsEnd - wWildCraftOldItems
	call CopyBytes
	ld hl, WildNoRoomForCraftText
.print
	call .Print
	jp JoyWaitAorB

.sky_map
	ld hl, wWildShrineFlags
	set WILD_SKY_MAP_F, [hl]
	call .made
	ld hl, WildMadeSkyMapText
	jr .print

.made
	ld a, [wWildCraftedItem]
	ld [wNamedObjectIndex], a
	call GetItemName
	ld hl, wStringBuffer3
	ld de, wWildCraftNumber
	lb bc, PRINTNUM_LEFTALIGN | 1, 2
	call PrintNum
	ld [hl], '@'
	call WaitSFX
	ld de, SFX_ITEM
	call PlaySFX
	ld hl, WildMadeItemText
	call .Print
	farcall WildCraftEffect
	call WaitSFX
	jp JoyWaitAorB

.Print:
	push hl
	call SpeechTextbox
	pop hl
	jp PrintText

.QuantityMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 15, 9, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw WildUpdateCraftQuantity
	db 0 ; default option

WildGetRecipe:
; Point de to the materials for item a on the current page: there can be another recipe elsewhere.
	push af
	ld a, [wWildCraftPage]
	ld hl, WildCraftPages
	ld bc, 3
	call AddNTimes
	ld a, [hli]
	ld d, [hl]
	ld e, a
	pop bc
.loop
	ld a, [de]
	inc de
	cp b
	ret z
	ld a, e
	add RECIPE_LENGTH - 1
	ld e, a
	adc d
	sub e
	ld d, a
	jr .loop

WildGetCraftable:
; Return in b how many of item a the player has the materials for. A number of materials always
; has two digits.
	push af
	call WildGetRecipe
	pop af
	lb bc, MAX_ITEM_STACK, NUM_MATERIALS
	cp SKY_MAP
	jr nz, .loop
	ld b, 1
.loop
	ld a, [de]
	and a
	ret z
	push bc
	call WildCountMaterial
	pop bc
	ld h, a
	inc de
	ld a, [de]
	ld l, a
	inc de
; divide
	ld a, h
	ld h, 0
.divide
	sub l
	jr c, .got_quotient
	inc h
	jr .divide
.got_quotient
	ld a, h
	cp b
	jr nc, .next
	ld b, a
.next
	dec c
	jr nz, .loop
	ret

WildCountMaterial:
; Return in a how many of material a the player has, at most MAX_ITEM_STACK.
; Preserves de and hl.
	cp EACH_APRICORN
	jr nz, .Count
; the lowest number of the seven, but no more than one, for the only GS BALL
	push hl
	ld hl, WildApricorns
.each_loop
	ld a, [hli]
	and a
	jr z, .all
	call .Count
	and a
	jr nz, .each_loop
	pop hl
	ret
.all
	pop hl
	ld a, 1
	ret

.Count:
	push de
	push hl
	ld c, a
	ld d, 0
	ld hl, wItems
.loop
	ld a, [hli]
	cp -1
	jr z, .done
	call WildIsMaterial
	ld a, [hli]
	jr nz, .loop
	add d
	ld d, a
	cp MAX_ITEM_STACK
	jr c, .loop
	ld d, MAX_ITEM_STACK
.done
	ld a, d
	pop hl
	pop de
	ret

WildIsMaterial:
; Return z if item a can be used as material c. Preserves all but a.
	cp c
	ret z
	inc c
	assert ANY_APRICORN == -1
	jr z, .any
	dec c
	cp c
	ret

.any
	dec c
	cp RED_APRICORN
	ret z
	cp BLU_APRICORN
	ret z
	cp YLW_APRICORN
	ret z
	cp GRN_APRICORN
	ret z
	cp WHT_APRICORN
	ret z
	cp BLK_APRICORN
	ret z
	cp PNK_APRICORN
	ret

WildUseMaterials:
; Remove the materials for wWildCraftNumber of wWildCraftedItem.
	ld a, [wWildCraftedItem]
	call WildGetRecipe
	ld b, NUM_MATERIALS
.material
	ld a, [de]
	and a
	ret z
	ld c, a
	inc de
	push bc
	ld a, [de]
	inc de
	ld b, a
.unit
	push bc
	ld a, [wWildCraftNumber]
	ld b, a
.item
	push bc
	push de
	call .UseOne
	pop de
	pop bc
	dec b
	jr nz, .item
	pop bc
	dec b
	jr nz, .unit
	pop bc
	dec b
	jr nz, .material
	ret

.UseOne:
	ld a, c
	cp EACH_APRICORN
	jr nz, .UseMaterial
	ld hl, WildApricorns
.each_loop
	ld a, [hli]
	and a
	ret z
	ld c, a
	push hl
	call .UseMaterial
	pop hl
	jr .each_loop

.UseMaterial:
; Take from the largest stack, so that apricorns of a rare color are left for last.
	ld hl, wItems
	lb de, 0, 0 ; quantity, index
	ld b, 0
.loop
	ld a, [hli]
	cp -1
	jr z, .found
	call WildIsMaterial
	jr nz, .next
	ld a, d
	cp [hl]
	jr nc, .next
	ld d, [hl]
	ld a, b
	ld [wCurItemQuantity], a
	dec hl
	ld a, [hli]
	ld [wCurItem], a
.next
	inc hl
	inc b
	jr .loop

.found
	ld a, 1
	ld [wItemQuantityChange], a
	ld hl, wNumItems
	jp TossItem

WildApricorns:
	db RED_APRICORN
	db BLU_APRICORN
	db YLW_APRICORN
	db GRN_APRICORN
	db WHT_APRICORN
	db BLK_APRICORN
	db PNK_APRICORN
	db 0 ; end

WildNotEnoughMaterialsText:
	text "You don't have"
	line "enough materials."
	done

WildNoRoomForCraftText:
	text "The PACK is full…"
	done

WildMadeItemText:
	text "<PLAYER> made"
	line "@"
	text_ram wStringBuffer3
	text " @"
	text_ram wStringBuffer1
	text "!"
	done

WildMadeSkyMapText:
	text "It shows an island"
	line "above the clouds."

	para "Its place is now"
	line "on the MAP!"
	done

INCLUDE "data/wild/wild_recipes.asm"

WildCraftPageTiles:
INCBIN "gfx/notebook/craft_1.tilemap"
INCBIN "gfx/notebook/craft_1.attrmap"
INCBIN "gfx/notebook/craft_2.tilemap"
INCBIN "gfx/notebook/craft_2.attrmap"
INCBIN "gfx/notebook/craft_3.tilemap"
INCBIN "gfx/notebook/craft_3.attrmap"
INCBIN "gfx/notebook/craft_4.tilemap"
INCBIN "gfx/notebook/craft_4.attrmap"
INCBIN "gfx/notebook/craft_5.tilemap"
INCBIN "gfx/notebook/craft_5.attrmap"

WildCraftBlankGFX:
	ds 1 tiles, 0

WildCraftGFX:
INCBIN "gfx/notebook/craft.2bpp"
.End
