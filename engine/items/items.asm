; The bag has room for every item: wBagQuantities has how many of each the player has. TMs and HMs
; follow in wTMsHMs. engine/items/bag.asm lists the items of a pocket.

_ReceiveItem::
; Add [wItemQuantityChange] of item [wCurItem] to the bag. Return carry if there was room.
	call GetBagItem
	ret nc
	call CheckItemPocket
	ld a, [wItemAttributeValue]
	cp KEY_ITEM
	jr nz, .not_key_item
	ld [hl], 1
	scf
	ret
.not_key_item
	ld a, [wItemQuantityChange]
	add [hl]
	jr c, .full
	cp MAX_ITEM_STACK + 1
	ret nc
	ld [hl], a
	ret ; carry
.full
	and a
	ret

_TossItem::
; Remove [wItemQuantityChange] of item [wCurItem] from the bag, and return how many are left in
; [wItemQuantity]. Return carry if there were enough.
	call GetBagItem
	ret nc
	call CheckItemPocket
	ld a, [wItemAttributeValue]
	cp KEY_ITEM
	ld b, 1
	jr z, .got_quantity
	ld a, [wItemQuantityChange]
	ld b, a
.got_quantity
	ld a, [hl]
	sub b
	jr c, .not_enough
	ld [hl], a
	ld [wItemQuantity], a
	scf
	ret
.not_enough
	and a
	ret

_CheckItem::
; Return carry if item [wCurItem] is in the bag.
	call GetBagQuantity
	and a
	ret z
	scf
	ret

GetBagQuantity:
; Return in a, b and [wItemQuantity] how many of item [wCurItem] are in the bag. Preserves de.
	call GetBagItem
	ld a, 0
	jr nc, .got_quantity
	ld a, [hl]
.got_quantity
	ld b, a
	ld [wItemQuantity], a
	ret

GetBagItem:
; Point hl to the quantity of item [wCurItem]. Return carry if there is such an item.
; Preserves de.
	ld a, [wCurItem]
	and a
	ret z
	cp TM01
	jr c, .got_number
	ld c, a
	call GetTMHMNumber
	ld a, c
	cp NUM_TMS + NUM_HMS + 1
	ret nc
	assert wTMsHMs == wBagQuantities + NUM_ITEMS
	add NUM_ITEMS
.got_number
	dec a
	ld c, a
	ld b, 0
	ld hl, wBagQuantities
	add hl, bc
	scf
	ret

GetTMHMNumber::
; Return the number of a TM/HM by item id c.
	ld a, c
; Skip any dummy items.
	cp ITEM_C3 ; TM04-05
	jr c, .done
	cp ITEM_DC ; TM28-29
	jr c, .skip
	dec a
.skip
	dec a
.done
	sub TM01
	inc a
	ld c, a
	ret

_CheckTossableItem::
; Return 1 in wItemAttributeValue and carry if wCurItem can't be removed from the bag.
	ld a, ITEMATTR_PERMISSIONS
	call GetItemAttr
	bit CANT_TOSS_F, a
	jr nz, ItemAttr_ReturnCarry
	and a
	ret

CheckSelectableItem:
; Return 1 in wItemAttributeValue and carry if wCurItem can't be selected.
	ld a, ITEMATTR_PERMISSIONS
	call GetItemAttr
	bit CANT_SELECT_F, a
	jr nz, ItemAttr_ReturnCarry
	and a
	ret

CheckItemPocket::
; Return the pocket for wCurItem in wItemAttributeValue.
	ld a, ITEMATTR_POCKET
	call GetItemAttr
	and $f
	ld [wItemAttributeValue], a
	ret

CheckItemContext:
; Return the context for wCurItem in wItemAttributeValue.
	ld a, ITEMATTR_HELP
	call GetItemAttr
	and $f
	ld [wItemAttributeValue], a
	ret

CheckItemMenu:
; Return the menu for wCurItem in wItemAttributeValue.
	ld a, ITEMATTR_HELP
	call GetItemAttr
	swap a
	and $f
	ld [wItemAttributeValue], a
	ret

GetItemAttr:
; Get attribute a of wCurItem.

	push hl
	push bc

	ld hl, ItemAttributes
	ld c, a
	ld b, 0
	add hl, bc

	xor a
	ld [wItemAttributeValue], a

	ld a, [wCurItem]
	dec a
	ld c, a
	ld a, ITEMATTR_STRUCT_LENGTH
	call AddNTimes
	ld a, BANK(ItemAttributes)
	call GetFarByte

	pop bc
	pop hl
	ret

ItemAttr_ReturnCarry:
	ld a, 1
	ld [wItemAttributeValue], a
	scf
	ret

GetItemPrice:
; Return the price of wCurItem in de.
	push hl
	push bc
	ld a, ITEMATTR_PRICE_LO
	call GetItemAttr
	ld e, a
	ld a, ITEMATTR_PRICE_HI
	call GetItemAttr
	ld d, a
	pop bc
	pop hl
	ret
