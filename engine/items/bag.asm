; The pockets of the bag. Their lists are made from wBagQuantities each time they're shown, so
; items are always in the order of data/items/pockets.asm.

BagLoadList::
; List the items that the player has in pocket [wCurPocket] in wBagList.
	call BagGetPocket
	ld hl, wBagList
	ld c, 0 ; count
.item
	ld a, [de]
	inc de
	cp -1
	jr z, .end_of_pocket
	ld b, a
	push hl
	ld hl, wBagQuantities - 1
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	pop hl
	and a
	jr z, .item
	ld a, b
	ld [hli], a
	inc c
	jr .item

.end_of_pocket
	ld a, [wCurPocket]
	cp KEY_ITEM_POCKET
	jr nz, .done
	ld de, wTMsHMs
	ld b, TM01
.tmhm
	ld a, b
	cp ITEM_C3
	jr z, .next_tmhm ; not a TM
	cp ITEM_DC
	jr z, .next_tmhm ; likewise
	ld a, [de]
	inc de
	and a
	jr z, .next_tmhm
	ld a, c
	cp MAX_POCKET_ITEMS
	jr z, .done
	ld a, b
	ld [hli], a
	inc c
.next_tmhm
	inc b
	ld a, b
	cp HM01 + NUM_HMS
	jr nz, .tmhm
.done
	ld [hl], -1
	ld a, c
	ld [wBagListCount], a
	ret

BagGetPocket:
; Point de to the items of pocket [wCurPocket].
	ld a, [wCurPocket]
	add a
	ld e, a
	ld d, 0
	ld hl, BagPockets
	add hl, de
	ld e, [hl]
	inc hl
	ld d, [hl]
	ret

BagGetItemPocketName::
; Copy the name of the pocket for item [wCurItem] to wStringBuffer3.
	ld a, [wCurPocket]
	push af
	xor a
.pocket
	ld [wCurPocket], a
	cp KEY_ITEM_POCKET ; the last one, with the TMs
	jr z, .got_pocket
	call BagGetPocket
	ld a, [wCurItem]
	ld b, a
.item
	ld a, [de]
	inc de
	cp b
	jr z, .got_pocket
	cp -1
	jr nz, .item
	ld a, [wCurPocket]
	inc a
	jr .pocket
.got_pocket
	ld a, [wCurPocket]
	ld hl, BagPocketNames
	call GetNthString
	ld d, h
	ld e, l
	ld hl, wStringBuffer3
	call CopyName2
	pop af
	ld [wCurPocket], a
	ret

BagPlaceItemName::
; Function 1 of the menus of the bag. For a TM or HM, also place its number under the move's name.
	push de
	ld a, [wMenuSelection]
	ld [wNamedObjectIndex], a
	cp TM01
	jr c, .item
	ld [wCurItem], a
	farcall GetTMHMItemMove
	ld a, [wTempTMHM]
	ld [wNamedObjectIndex], a
	call GetMoveName
	pop hl
	push hl
	ld de, wStringBuffer1
	call PlaceString
	ld a, [wMenuSelection]
	ld [wNamedObjectIndex], a
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	push hl
.item
	call GetItemName
	pop hl
	jp PlaceString

BagPlaceItemQuantity::
; Function 2 of the menus of the bag.
	ld a, [wMenuSelection]
	ld [wCurItem], a
	farcall GetBagQuantity
	ld a, b
	ld [wMenuSelectionQuantity], a
	farcall PlaceMenuItemQuantity
	ret

BagUpdateOldSave::
; The bag used to have a few slots for items, balls and key items, and the PC had some too. Give
; the player all of that in the new one.
	ld a, [wBagVersion]
	and a
	ret nz
	ld a, BAG_VERSION
	ld [wBagVersion], a
; The map isn't loaded yet.
	assert OLD_BAG_LENGTH <= wOverworldMapBlocksEnd - wOverworldMapBlocks
DEF wOldBag EQUS "wOverworldMapBlocks"
	ld hl, wBagQuantities
	ld de, wOldBag
	ld bc, OLD_BAG_LENGTH
	call CopyBytes
	ld hl, wBagQuantities
	ld bc, OLD_BAG_LENGTH
	xor a
	call ByteFill
	ld hl, wOldBag
	ld de, wTMsHMs
	ld bc, NUM_TMS + NUM_HMS
	call CopyBytes
DEF OLD_BAG_OFFSET = NUM_TMS + NUM_HMS + 1
	ld hl, wOldBag + OLD_BAG_OFFSET
	ld b, OLD_MAX_ITEMS
	call .AddPocket
DEF OLD_BAG_OFFSET += 1 + OLD_MAX_ITEMS * 2 + 1
	ld hl, wOldBag + OLD_BAG_OFFSET
	ld b, OLD_MAX_KEY_ITEMS
.key_item
	ld a, [hli]
	cp -1
	jr z, .no_key_item
	ld c, 1
	call .Add
	dec b
	jr nz, .key_item
.no_key_item
DEF OLD_BAG_OFFSET += 1 + OLD_MAX_KEY_ITEMS + 1
	ld hl, wOldBag + OLD_BAG_OFFSET
	ld b, OLD_MAX_BALLS
	call .AddPocket
DEF OLD_BAG_OFFSET += 1 + OLD_MAX_BALLS * 2 + 1
	ld hl, wOldBag + OLD_BAG_OFFSET
	ld b, OLD_MAX_PC_ITEMS
	call .AddPocket
	assert OLD_BAG_OFFSET + OLD_MAX_PC_ITEMS * 2 + 1 == OLD_BAG_LENGTH
; Moves used to be recalled and forgotten with these.
	xor a
	ld [wBagQuantities + ITEM_19 - 1], a
	ld [wBagQuantities + ITEM_2D - 1], a
	ret

.AddPocket:
; Add the items at hl, at most b different ones.
	ld a, [hli]
	cp -1
	ret z
	ld c, [hl]
	inc hl
	call .Add
	dec b
	jr nz, .AddPocket
	ret

.Add:
; Add c of item a. Preserves bc and hl.
	dec a
	cp NUM_ITEMS
	ret nc
	push hl
	ld hl, wBagQuantities
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	add c
	jr c, .max
	cp MAX_ITEM_STACK + 1
	jr c, .got_quantity
.max
	ld a, MAX_ITEM_STACK
.got_quantity
	ld [hl], a
	pop hl
	ret

INCLUDE "data/items/pockets.asm"
INCLUDE "data/items/pocket_names.asm"
