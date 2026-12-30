; With fast field moves on in the options, what the player finds is shown at the top right of the
; screen for a moment, like in PokeWilds, instead of in a text box. The player can move meanwhile.
;
; It's in the window, which has the letters of LoadOverworldFont, and PAL_BG_TEXT with the colors
; of the item's icon. LCD hides the window below it.

DEF POPUP_ICON_TILE  EQU $c6 ; there are no letters there
DEF POPUP_FRAME_TILE EQU $ba ; likewise
DEF POPUP_HEIGHT     EQU 4 ; tiles, but only half of the last row is shown (WILD_POPUP_LINES)

; how long it's shown, in overworld updates
DEF POPUP_TIME       EQU 70
DEF POPUP_SHORT_TIME EQU 35 ; when there's something else to show

WildCheckFastMoves::
; Set wScriptVar if field moves are fast.
	ld a, [wOptions2]
	and 1 << FAST_FIELD_MOVES
	ld [wScriptVar], a
	ret

WildPopUpLoot::
; Tell about what the player harvested.
	ld a, [wWildHarvestItem]
	ld b, a
	ld a, [wWildHarvestQuantity]
	ld c, a
	ld a, b
	and a
	call nz, WildAddPopUp
	ld a, [wWildHarvestOtherItem]
	ld b, a
	ld c, 1
	and a
	jr nz, WildAddPopUp
	ld a, [wWildHarvestItem]
	and a
	ret nz
	; fallthrough

WildPopUpNothing::
	lb bc, 0, POPUP_NOTHING
	jr WildAddPopUp

WildPopUpMaterials::
; Tell about the WOOD or STONE from WildGiveMaterials, if there was any.
	ld a, [wScriptVar]
	and a
	ret z
	add POPUP_WOOD - 1
	ld c, a
	ld b, 0
	jr WildAddPopUp

WildPopUpNoneLeft::
	lb bc, 0, POPUP_NONE_LEFT
	jr WildAddPopUp

WildPopUpAura::
; Tell about WILD_USING_* [wWildNextMount]: wScriptVar is FALSE if it has stopped.
	ld a, [wWildNextMount]
	dec a
	add a
	add POPUP_AURAS
	ld c, a
	ld a, [wScriptVar]
	and a
	jr nz, .started
	inc c
.started
	ld b, 0
	jr WildAddPopUp

WildPopUpNoRoom::
; There's no room for more of item [wCurItem].
	ld de, SFX_WRONG
	call PlaySFX
	ld c, 0
	jr WildPopUpItem.got_quantity

WildPopUpItem::
; Tell about [wItemQuantityChange] of item [wCurItem].
	ld a, [wItemQuantityChange]
	ld c, a
.got_quantity
	ld a, [wCurItem]
	ld b, a
	; fallthrough

WildAddPopUp:
; Show c of item b (c is 0 if there's no room for it), or POPUP_* string c if b is 0, after those
; that are waiting already. If there are too many, forget the first one. A script calls this, so
; none is on the screen.
	ld hl, wWildPopUpCount
	ld a, [hl]
	cp NUM_WILD_POPUPS
	jr c, .got_count
	push bc
	ld hl, wWildPopUps + 2
	ld de, wWildPopUps
	ld bc, (NUM_WILD_POPUPS - 1) * 2
	call CopyBytes
	pop bc
	ld a, NUM_WILD_POPUPS - 1
.got_count
	ld e, a
	inc a
	ld [wWildPopUpCount], a
	ld d, 0
	ld hl, wWildPopUps
	add hl, de
	add hl, de
	ld a, b
	ld [hli], a
	ld [hl], c
	ret

WildUpdateCropCard:
; While the player stands in front of a plant in a garden, there's a card about it.
	ld a, [wWildPopUpTimer]
	and a
	jr z, .none
	ld a, [wWildPopUps + 1]
	bit WILD_POPUP_CROP_F, a
	ret z ; something else is on the screen
; Is it still the right one? If not, or if something else is waiting, it disappears in this update.
	ld hl, wWildPopUpTimer
	ld a, [wWildPopUpCount]
	cp 2
	jr nc, .remove
	call .Check
	jr nz, .remove
	ld [hl], POPUP_TIME
	call .IsTime
	ret nz
	farcall WildGetFacingCropCard
	ld hl, wWildPopUpTimer
	jr nc, .remove
	ld a, [wWildPopUps]
	cp b
	jr nz, .remove
	ld a, [wWildPopUps + 1]
	cp c
	ret z
.remove
	ld [hl], 1
	ret

.none
	ld a, [wWildPopUpCount]
	and a
	ret nz
	call .IsTime
	ret nz
	call .Check
	ret nz
	farcall WildGetFacingCropCard
	ret nc
	ld hl, wWildPopUpCount
	ld [hl], 1
	inc hl
	assert wWildPopUpCount + 1 == wWildPopUps
	ld a, b
	ld [hli], a
	ld [hl], c
	ret

.IsTime:
; It doesn't have to look for the plant in every update.
	ldh a, [hVBlankCounter]
	and %110
	ret

.Check:
; Return z if the player stands still and nothing else happens. Preserves hl.
	ld a, [wScriptRunning]
	and a
	ret nz
	ld a, [wPlayerStepFlags]
	and a
	ret nz
	ld a, [wStateFlags]
	bit TEXT_STATE_F, a
	ret

WildUpdatePopUp::
; Called on every overworld update. Return carry if there's something on the screen.
	call WildTakeTextPalette
	call WildUpdateCropCard
	ld hl, wWildPopUpTimer
	ld a, [hl]
	and a
	jr nz, .shown
	ld a, [wWildPopUpCount]
	and a
	ret z ; carry isn't set
	ld a, [wScriptRunning]
	and a
	ret nz
	ld a, [wStateFlags]
	bit TEXT_STATE_F, a
	ret nz ; the letters aren't there
	call WildLoadPopUp
	ld hl, wWildPopUpTimer
	ld [hl], POPUP_TIME
.shown
	dec [hl]
	jr z, .hide
; the next one doesn't wait for long
	ld a, [wWildPopUpCount]
	cp 2
	jr c, .show
	ld a, [hl]
	cp POPUP_SHORT_TIME
	jr c, .show
	ld [hl], POPUP_SHORT_TIME
.show
	xor a
	ldh [hWY], a
	ld a, [wWildPopUpX]
	ldh [hWX], a
	ld a, LCD_HIDE_POPUP
	ldh [hLCDCPointer], a
	scf
	ret

.hide
; The rest of this frame still needs LCD.
	call WildRemovePopUp
	scf
	ret

WildTakeTextPalette:
; After text, the plants of swamps get its palette back.
	ld hl, wWildVolcanoColors
	bit WILD_SWAMP_TEXT_F, [hl]
	ret z
	ld a, [wScriptRunning]
	and a
	ret nz
	ld a, [wStateFlags]
	bit TEXT_STATE_F, a
	ret nz
	ld a, [wPlayerStepFlags]
	and a
	ret nz
	res WILD_SWAMP_TEXT_F, [hl]
	ld a, [wMapTileset]
	cp TILESET_WILDS
	ret nz
; For a moment, two palettes have their colors, so that nothing flashes.
	farcall WildLoadSwampPalette
	ldh a, [rWBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rWBK], a
	ld hl, wBGPals1 palette PAL_BG_TEXT
	ld de, wBGPals2 palette PAL_BG_TEXT
	ld bc, 1 palettes
	call CopyBytes
	pop af
	ldh [rWBK], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	call DelayFrame
	call WildRedrawMap
	farcall WildReloadPals
	ret

WildHidePopUp::
; Something else happens. The ones that are waiting can still be shown after it.
	ld hl, wWildPopUpTimer
	ld a, [hl]
	and a
	ret z
	ld [hl], 0
	call WildRemovePopUp
	call DelayFrame
	xor a
	ldh [hLCDCPointer], a
	ret

WildRemovePopUp:
; Hide the first popup, and remove it from the list.
	ld hl, wWildPopUps + 2
	ld de, wWildPopUps
	ld bc, (NUM_WILD_POPUPS - 1) * 2
	call CopyBytes
	ld hl, wWildPopUpCount
	dec [hl]
	ld a, SCREEN_HEIGHT_PX
	ldh [hWY], a
	ld a, WX_OFS
	ldh [hWX], a
	ret

WildLoadPopUp:
; Draw the first popup in the window.
	ld hl, wWildPopUps
	ld a, [hli]
	ld b, a
	ld c, [hl]
	push bc
	ldh a, [rVBK]
	ld b, a
	xor a
	ldh [rVBK], a
	ld a, b
	pop bc
	push af
	call .Draw
	pop af
	ldh [rVBK], a
	ret

.Draw:
	push bc
	ld hl, vTiles1 tile (POPUP_FRAME_TILE - $80)
	ld de, WildPopUpFrameGFX
	ld c, 3 * TILE_SIZE / 2
.frame_loop
	push bc
	ld a, [de]
	inc de
	ld b, a
	ld a, [de]
	inc de
	ld c, a
	call WildWritePopUpBytes
	pop bc
	dec c
	jr nz, .frame_loop
	pop bc

	ld a, b
	and a
	jr z, .string

	push bc
	call WildLoadPopUpIcon
	pop bc
	push bc
	ld a, b
	ld [wNamedObjectIndex], a
	call GetItemName ; to wStringBuffer1
	pop bc
	ld de, wStringBuffer1
	call .GetLength
	bit WILD_POPUP_CROP_F, c
	jr z, .got_length
	cp STRLEN("2 DAYS")
	jr nc, .got_length
	ld a, STRLEN("2 DAYS")
.got_length
	add 4 ; frame and icon
	call .Prepare
; the first row
	call .PlaceEdge
	ld b, POPUP_ICON_TILE
	call .PlaceIconRow
	call .FinishRow
; the name
	call .PlaceEdge
	call .PlaceIconRow
	ld de, wStringBuffer1
	call .PlaceString
	call .FinishRow
; how many
	call .PlaceEdge
	call .PlaceIconRow
	ld a, c
	and a
	ld de, .FullString
	jr z, .full
	bit WILD_POPUP_CROP_F, a
	jr nz, .crop
	ld a, '×'
	call WildPlacePopUpTile
; it's never more than 9
	ld a, c
	add '0'
	call WildPlacePopUpTile
	jr .last_row
.crop
	and ~WILD_POPUP_CROP
	ld de, .RipeString
	jr z, .full
	cp 2
	ld de, .DaysString
	jr nc, .got_days
	ld de, .DayString
.got_days
	add '0'
	call WildPlacePopUpTile
.full
	call .PlaceString
.last_row
	call .FinishRow
	jr .PlaceBottom

.string
	push bc
	ld hl, wBGPals1 palette PAL_BG_TEXT ; any color
	call WildLoadPopUpPalette
	pop bc
	ld a, c
	ld hl, WildPopUpStrings
	call GetNthString
	ld d, h
	ld e, l
	call .GetLength
	inc a
	push de
	call .Prepare
	call .PlaceEdge
	call .FinishRow
	call .PlaceEdge
	pop de
	call .PlaceString
	call .FinishRow
	call .PlaceEdge
	call .FinishRow
	; fallthrough

.PlaceBottom:
	ld a, POPUP_FRAME_TILE + 1
	call WildPlacePopUpTile
.bottom_loop
	ld a, POPUP_FRAME_TILE + 2
	call WildPlacePopUpTile
	ld a, l
	and TILEMAP_WIDTH - 1
	ld b, a
	ld a, [wWildPopUpWidth]
	cp b
	jr nz, .bottom_loop
	ret

.Prepare:
; Set the width to a, and point hl to the window.
	ld [wWildPopUpWidth], a
	add a
	add a
	add a
	ld b, a
	ld a, WX_OFS + SCREEN_WIDTH_PX
	sub b
	ld [wWildPopUpX], a
	ld hl, vTilemap1
	ret

.GetLength:
; Return the length of string de in a. Preserves bc and de.
	push de
	ld h, 0
.length_loop
	ld a, [de]
	inc de
	inc h
	cp '@'
	jr nz, .length_loop
	ld a, h
	dec a
	pop de
	ret

.PlaceEdge:
	ld a, POPUP_FRAME_TILE
	jr WildPlacePopUpTile

.PlaceIconRow:
; Place 3 tiles from b on.
rept 3
	ld a, b
	inc b
	call WildPlacePopUpTile
endr
	ret

.PlaceString:
	ld a, [de]
	inc de
	cp '@'
	ret z
	call WildPlacePopUpTile
	jr .PlaceString

.FinishRow:
; Fill the rest of the row, and point hl to the next one.
	ld a, l
	and TILEMAP_WIDTH - 1
	ld e, a
	ld a, [wWildPopUpWidth]
	cp e
	jr z, .next_row
	ld a, ' '
	call WildPlacePopUpTile
	jr .FinishRow
.next_row
	ld a, l
	and -TILEMAP_WIDTH & $ff
	add TILEMAP_WIDTH
	ld l, a
	ret

.FullString:
	db "FULL@"
.RipeString:
	db "RIPE!@"
.DaysString:
	db " DAYS@"
.DayString:
	db " DAY@"

WildPlacePopUpTile:
; Place tile a at hl in the window, over any sprites. Preserves bc and de.
	push bc
	ld b, a
	di
.wait
	ldh a, [rSTAT]
	and STAT_BUSY
	jr nz, .wait
	ld [hl], b
	inc a ; 1
	ldh [rVBK], a
	ld a, [wWildVolcanoColors]
	bit WILD_SWAMP_PLANTS_F, a
	ld a, PAL_BG_TEXT | BG_PRIO
	call nz, WildGetOtherPopUpPalette
	ld [hl], a
	ld a, 1
	dec a
	ldh [rVBK], a
	ei
	inc hl
	pop bc
	ret

WildWritePopUpBytes:
; Write b and c to hl.
	di
.wait
	ldh a, [rSTAT]
	and STAT_BUSY
	jr nz, .wait
	ld a, b
	ld [hli], a
	ld [hl], c
	ei
	inc hl
	ret

WildLoadPopUpIcon:
; Load the icon of item b, and its colors.
	ld a, b
	call PackNotebook_GetIcon ; a = icon, hl = colors
	push af
	call WildLoadPopUpPalette
	pop af
	ld b, BANK(ItemIconsGFX1)
	ld hl, ItemIconsGFX1
	cp ITEM_ICONS_PER_SECTION
	jr c, .got_section
	sub ITEM_ICONS_PER_SECTION
	ld b, BANK(ItemIconsGFX2)
	ld hl, ItemIconsGFX2
.got_section
	push bc
	ld bc, PACK_ICON_TILES tiles
	call AddNTimes
	pop bc
	ld d, h
	ld e, l
	ld hl, vTiles1 tile (POPUP_ICON_TILE - $80)
	ld c, PACK_ICON_TILES * TILE_SIZE / 2
.loop
	push bc
	push hl
	ld h, d
	ld l, e
	ld a, b
	call GetFarByte
	ld c, a
	inc hl
	ld a, b
	call GetFarByte
	inc hl
	ld d, h
	ld e, l
; Swap colors 0 and 1: sprites can be seen through color 0, and the background is color 1.
	ld b, a
	cpl
	xor c
	ld c, b
	ld b, a
	pop hl
	call WildWritePopUpBytes
	pop bc
	dec c
	jr nz, .loop
	ret

WildGetOtherPopUpPalette:
; Return the attributes for popups near swamps and some gradients, which need PAL_BG_TEXT, in a. The colors 1
; and 3 of these can be read, too.
	ld a, [wWildVolcanoColors]
	bit WILD_NO_GRAY_F, a
	ld a, PAL_BG_GRAY | BG_PRIO
	ret z
	ld a, PAL_BG_WATER | BG_PRIO
	ret

WildKeepPopUpPalette::
; The palettes of the next area have just been loaded. Take PAL_BG_TEXT back.
	ld a, [wWildPopUpTimer]
	and a
	ret z
	ld a, [wWildVolcanoColors]
	bit WILD_SWAMP_PLANTS_F, a
	jr nz, .swamp
	ld a, [wWildPopUps]
	and a
	ld hl, wBGPals1 palette PAL_BG_TEXT
	jr z, WildLoadPopUpPalette
	call PackNotebook_GetIcon
	jr WildLoadPopUpPalette

.swamp
; It may have come from another area.
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	ld hl, vTilemap1
	ld c, POPUP_HEIGHT * TILEMAP_WIDTH / 2
	call WildGetOtherPopUpPalette
	ld d, a
	ld e, a
.swamp_loop
	push bc
	ld b, d
	ld c, e
	call WildWritePopUpBytes
	pop bc
	dec c
	jr nz, .swamp_loop
	pop af
	ldh [rVBK], a
	ret

WildLoadPopUpPalette:
; Make PAL_BG_TEXT with the two colors at hl. Near swamps, their plants need it.
	ld a, [wWildVolcanoColors]
	bit WILD_SWAMP_PLANTS_F, a
	ret nz
	ldh a, [rWBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rWBK], a
	ld de, wBGPals1 palette PAL_BG_TEXT color 0
	call .Copy
	ld a, LOW(PALRGB_WHITE)
	ld [de], a
	inc de
	ld a, HIGH(PALRGB_WHITE)
	ld [de], a
	inc de
	call .Copy
	xor a
	ld [de], a
	inc de
	ld [de], a
	ld hl, wBGPals1 palette PAL_BG_TEXT
	ld de, wBGPals2 palette PAL_BG_TEXT
	ld bc, 1 palettes
	call CopyBytes
	pop af
	ldh [rWBK], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.Copy:
rept COLOR_SIZE
	ld a, [hli]
	ld [de], a
	inc de
endr
	ret

	const_def
	const POPUP_NOTHING   ; 0
	const POPUP_NONE_LEFT ; 1
	const POPUP_WOOD      ; 2
	const POPUP_STONE     ; 3
DEF POPUP_AURAS EQU const_value
; for each WILD_USING_* constant: on, off

WildPopUpStrings:
	db "NOTHING@"
	db "NONE LEFT@"
	db "WOOD ×{d:WILD_WOOD_PER_TREE}@"
	db "STONE ×{d:WILD_STONE_PER_ROCK}@"
	db "REPEL ON@"
	db "REPEL OFF@"
	db "CHARM ON@"
	db "CHARM OFF@"
	db "FLASH ON@"
	db "FLASH OFF@"

WildPopUpFrameGFX:
; color 1 is white: the left edge, the corner, and the bottom
rept 8
	db %11111111, %10000000
endr
rept WILD_POPUP_LINES % TILE_WIDTH - 1
	db %11111111, %10000000
endr
rept 9 - WILD_POPUP_LINES % TILE_WIDTH
	db %11111111, %11111111
endr
rept WILD_POPUP_LINES % TILE_WIDTH - 1
	db %11111111, %00000000
endr
rept 9 - WILD_POPUP_LINES % TILE_WIDTH
	db %11111111, %11111111
endr
	assert WILD_POPUP_LINES == (POPUP_HEIGHT - 1) * TILE_WIDTH + 4

WildBerryTreeScript::
	callasm WildCheckFastMoves
	iftrue .Fast
	farsjump WildTryBerryTree.Script

.Fast:
	callasm WildGetBerryTree
	iffalse .Picked
	callasm WildPickBerries
	iffalse .Full
	playsound SFX_GRASS_RUSTLE
	callasm WildMarkPickedTree
	callasm WildRedrawMap
	callasm WildPopUpItem
	end

.Full:
	callasm WildPopUpNoRoom
	end

.Picked:
	callasm WildPopUpNoneLeft
	end

WildRedrawMap::
; Show changes to wOverworldMapBlocks without moving the background map. The player can't be in
; the middle of a step.
	call LoadOverworldTilemapAndAttrmapPals
	call GetMovementPermissions
	ldh a, [rVBK]
	push af
	xor a
	ldh [rVBK], a
	ld hl, wBGMapAnchor
	ld a, [hli]
	ld h, [hl]
	ld l, a
	decoord 0, 0
	ld b, SCREEN_HEIGHT
.row
	push bc
	push hl
	ld b, SCREEN_WIDTH
.column
	push bc
	ld a, [de]
	ld c, a
	push hl
	ld hl, wAttrmap - wTilemap
	add hl, de
	ld b, [hl]
	pop hl
	di
.wait
	ldh a, [rSTAT]
	and STAT_BUSY
	jr nz, .wait
	ld [hl], c
	inc a ; 1
	ldh [rVBK], a
	ld [hl], b
	dec a
	ldh [rVBK], a
	ei
	pop bc
	inc de
; the next column wraps around
	inc l
	ld a, l
	and TILEMAP_WIDTH - 1
	jr nz, .got_column
	ld a, l
	sub TILEMAP_WIDTH
	ld l, a
.got_column
	dec b
	jr nz, .column
	pop hl
	ld bc, TILEMAP_WIDTH
	add hl, bc
	ld a, h
	and HIGH(TILEMAP_AREA - 1)
	or HIGH(vTilemap0)
	ld h, a
	pop bc
	dec b
	jr nz, .row
	pop af
	ldh [rVBK], a
	ret
