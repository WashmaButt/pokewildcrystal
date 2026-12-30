; Gardens: the player can plant a berry on each. It's ripe after a few days, and stays like that until
; it's picked.
;
; A garden is a piece in sWildBuilds. What grows there is in sWildCrops, which is a working copy like
; that one, and in the same bank.

WildOpenCrops:
	push af
	ld a, BANK(sWildCrops)
	call OpenSRAM
	pop af
	ret

WildSaveCrops::
	call WildGetCropsCheck
	call WildOpenCrops
	ld a, c
	ld [sSavedWildCropsCheck], a
	ld a, b
	ld [sSavedWildCropsCheck + 1], a
	ld hl, sWildCrops
	ld de, sSavedWildCrops
.copy
	ld bc, NUM_WILD_CROPS * WILD_CROP_LENGTH
	call CopyBytes
	jp CloseSRAM

WildLoadCrops::
; Called by WildLoadBuilds, which has cleared them. Saves from older versions don't have any.
	call WildGetCropsCheck
	call WildOpenCrops
	ld a, [sSavedWildCropsCheck]
	cp c
	jp nz, CloseSRAM
	ld a, [sSavedWildCropsCheck + 1]
	cp b
	jp nz, CloseSRAM
	ld hl, sSavedWildCrops
	ld de, sWildCrops
	jr WildSaveCrops.copy

WildGetCropsCheck:
; Return in bc what should be in sSavedWildCropsCheck. It depends on the player, like the one for builds.
	ld a, [wPlayerID]
	xor LOW(WILD_CROPS_CHECK_VALUE)
	ld c, a
	ld a, [wPlayerID + 1]
	xor HIGH(WILD_CROPS_CHECK_VALUE)
	ld b, a
	ret

WildFindCrop:
; Return carry if something grows in cell c (bits 0 and 1) of block d, e, with its address in hl. SRAM
; has to be open. Preserves bc and de.
	call WildGetCropCell
	push bc
	ld c, a
	ld b, NUM_WILD_CROPS
	ld hl, sWildCrops
.loop
	ld a, [hl]
	cp c
	jr nz, .next
	inc hl
	ld a, [hli]
	cp d
	jr nz, .not_x
	ld a, [hl]
	cp e
	jr z, .found
.not_x
	dec hl
	dec hl
.next
	ld a, l
	add WILD_CROP_LENGTH
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	dec b
	jr nz, .loop
	pop bc
	and a
	ret

.found
	dec hl
	dec hl
	pop bc
	scf
	ret

WildGetCropCell:
; Return WILD_CROP_CELL for cell c (bits 0 and 1) of block d, e in a. Preserves the other registers.
	push bc
	call WildGetBlockPage
	add a
	add a
	ld b, a
	ld a, c
	and %11
	or b
	or 1 << 7
	pop bc
	ret

WildIsCropRipe:
; Return carry if the crop at hl is ripe. Preserves the other registers.
	push hl
	push bc
	ld bc, WILD_CROP_DAY
	add hl, bc
	ld a, [hl]
	cp WILD_CROP_RIPE
	scf
	jr z, .done
	ld b, a
	ld a, [wCurDay]
	sub b
	jr nc, .got_days
	add 20 * 7 ; wCurDay starts again
.got_days
	cp WILD_CROP_DAYS
	ccf
	jr nc, .done
; Don't let it start again as well.
	ld [hl], WILD_CROP_RIPE
.done
	pop bc
	pop hl
	ret

WildGetCropLook::
; Return in c what the garden in cell c (bits 0 and 1) of block d, e looks like, as BUILD_*. SRAM is
; open. Preserves b.
	call WildFindCrop
	ld c, BUILD_GARDEN
	ret nc
	call WildIsCropRipe
	ld c, BUILD_SPROUTS
	ret nc
	call WildAddRipeCrop
	ld c, BUILD_BERRY_BUSH
	assert BANK(sWildCrops) == BANK(sWildBuilds)
	ret

WildReturnCrop::
; The garden in cell c (bits 0 and 1) of block d, e was removed. Give back what was planted there.
	call WildOpenCrops
	call WildFindCrop
	jp nc, CloseSRAM
	ld [hl], 0
	inc hl
	inc hl
	inc hl
	ld a, [hl] ; WILD_CROP_ITEM
	call CloseSRAM
	ld [wCurItem], a
	ld a, 1
	ld [wItemQuantityChange], a
	jp ReceiveItem

WildFindFacingCrop:
; Like WildFindCrop, for the place in front of the player. This opens SRAM.
	farcall WildGetFacingCell
	call WildOpenCrops
	jp WildFindCrop

WildGardenScript::
	opentext
	callasm .Check
	ifequal BUILD_SPROUTS, .Growing
	ifequal BUILD_BERRY_BUSH, .Ripe
	writetext .PlantText
	yesorno
	iffalse .Done
	callasm WildChooseCrop
	iffalse .NoBerries
	ifequal -1, .Done
	callasm WildPlantCrop
	iffalse .NoRoom
	closetext
	playsound SFX_PLACE_PUZZLE_PIECE_DOWN
	callasm .Redraw
	opentext
	writetext .PlantedText
	waitbutton
.Done:
	closetext
	end

.NoBerries:
	writetext .NoBerriesText
	waitbutton
	closetext
	end

.NoRoom:
	writetext .NoRoomText
	waitbutton
	closetext
	end

.Growing:
	writetext .GrowingText
	waitbutton
	closetext
	end

.Ripe:
	callasm WildPickCrop
	iffalse .PackIsFull
	writetext .HarvestText
	playsound SFX_ITEM
	waitsfx
	waitbutton
	closetext
	callasm .Redraw
	end

.PackIsFull:
	writetext .PackIsFullText
	waitbutton
	closetext
	end

.Check:
; Set wScriptVar to what the garden looks like, and wStringBuffer1 to the name of what grows there.
	call WildFindFacingCrop
	ld a, BUILD_GARDEN
	jr nc, .got_look
	push hl
	ld bc, WILD_CROP_ITEM
	add hl, bc
	ld a, [hl]
	pop hl
	ld [wNamedObjectIndex], a
	call WildIsCropRipe
	ld a, BUILD_SPROUTS
	jr nc, .got_look
	ld a, BUILD_BERRY_BUSH
.got_look
	call CloseSRAM ; preserves af
	ld [wScriptVar], a
	cp BUILD_GARDEN
	ret z
	jp GetItemName

.Redraw:
	farcall WildGenerateMap
	farcall WildRedrawBuilds
	ret

.PlantText:
	text "The soil is soft."
	line "Plant a BERRY?"
	done

.PlantedText:
	text "<PLAYER> planted"
	line "@"
	text_ram wStringBuffer1
	text "."
	done

.NoBerriesText:
	text "You don't have"
	line "any BERRIES."
	done

.NoRoomText:
	text "Too much grows in"
	line "your gardens."
	done

.GrowingText:
	text_ram wStringBuffer1
	text_start
	line "is growing here."
	done

.HarvestText:
	text "<PLAYER> picked"
	line "@"
	text_decimal wItemQuantityChange, 1, 1
	text " @"
	text_ram wStringBuffer1
	text "!"
	done

.PackIsFullText:
	text "It's ripe, but the"
	line "PACK is full."
	done

WildChooseCrop:
; Let the player choose one of their berries. Set wScriptVar to that item, FALSE if there are none, or
; -1 if they changed their mind.
	ld hl, wCurMartCount + 1
	ld de, .Berries
	ld c, 0
.loop
	ld a, [de]
	inc de
	cp -1
	jr z, .got_list
	ld [wCurItem], a
	push hl
	push bc
	farcall GetBagQuantity ; preserves de
	pop bc
	pop hl
	ld a, [wItemQuantity]
	and a
	jr z, .loop
	ld a, [wCurItem]
	ld [hli], a
	inc c
	jr .loop

.got_list
	ld [hl], a ; -1
	ld a, c
	ld [wCurMartCount], a
	ld [wScriptVar], a
	and a
	ret z
	hlcoord 0, 0
	lb bc, 10, 18
	call Textbox
	ld hl, .MenuHeader
	call CopyMenuHeader
	ld a, 1
	ld [wMenuCursorPosition], a
	xor a
	ld [wMenuScrollPosition], a
	call UpdateSprites ; hides them behind the text
	call ScrollingMenu
	ld a, [wMenuJoypad]
	cp PAD_A
	ld a, [wMenuSelection]
	jr z, .chosen
	ld a, -1
.chosen
	ld [wScriptVar], a
	ret

.Berries:
	db BERRY, GOLD_BERRY, PSNCUREBERRY, PRZCUREBERRY, BITTER_BERRY, MINT_BERRY
	db ICE_BERRY, BURNT_BERRY, MYSTERYBERRY, MIRACLEBERRY
	db -1

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 1, 1, 18, TEXTBOX_Y - 2
	dw .MenuData
	db 1 ; default option

.MenuData:
	db SCROLLINGMENU_DISPLAY_ARROWS ; flags
	db 5, 0 ; rows, columns
	db SCROLLINGMENU_ITEMS_NORMAL ; item format
	dbw 0, wCurMartCount
	dba .PrintName
	dba .Nothing
	dba .Nothing

.PrintName:
	push de
	ld a, [wMenuSelection]
	ld [wNamedObjectIndex], a
	ld [wCurItem], a
	call GetItemName
	pop hl
	push hl
	call PlaceString
	farcall GetBagQuantity
	pop hl
	ld bc, 12
	add hl, bc
	ld [hl], '×'
	inc hl
	ld de, wItemQuantity
	lb bc, 1, 3
	jp PrintNum

.Nothing:
	ret

WildPlantCrop:
; Plant item [wScriptVar] in front of the player. Set wScriptVar to FALSE if there are too many.
	farcall WildGetFacingCell
	call WildOpenCrops
	ld hl, sWildCrops
	ld b, NUM_WILD_CROPS
.loop
	bit 7, [hl]
	jr z, .found
	ld a, l
	add WILD_CROP_LENGTH
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	dec b
	jr nz, .loop
	call CloseSRAM
	xor a
	ld [wScriptVar], a
	ret

.found
	call WildGetCropCell
	ld [hli], a
	ld a, d
	ld [hli], a
	ld a, e
	ld [hli], a
	ld a, [wScriptVar]
	ld [wCurItem], a
	ld [hli], a
	ld a, [wCurDay]
	ld [hl], a
	call CloseSRAM
	ld a, 1
	ld [wItemQuantityChange], a
	call TossItem
	ld a, [wCurItem]
	ld [wNamedObjectIndex], a
	jp GetItemName

WildPickCrop:
; Give the player what's ripe in front of them. Set wScriptVar to FALSE if there's no room.
	xor a
	ld [wScriptVar], a
	call WildFindFacingCrop
	jp nc, CloseSRAM
	ld bc, WILD_CROP_ITEM
	add hl, bc
	ld a, [hl]
	call CloseSRAM
	ld [wCurItem], a
	call Random
	and %11
	add WILD_CROP_MIN_HARVEST
	ld [wItemQuantityChange], a
	call ReceiveItem
	ret nc
	call WildFindFacingCrop
	ld [hl], 0
	call CloseSRAM
	ld a, TRUE
	ld [wScriptVar], a
	ld a, [wCurItem]
	ld [wNamedObjectIndex], a
	jp GetItemName
