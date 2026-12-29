; Skins for the borders between biomes (see engine/overworld/wildborders.asm).
;
; Every ground has its own palette, so most pairs of them can't be in the same tile. That's why there's
; one more palette that has the grounds of the grassland, the forests, the dry biomes and the swamp
; together. It goes in whatever palette an area doesn't need, and those are different ones: see
; WildChooseColors. Until then, its tiles have PAL_BG_TEXT, which no block uses.
;
; Mixed skins only last for one area. The generator has already chosen a code for each of their tiles.
; There are far fewer codes than tiles, so the codes get their slots first, and then the skins are
; copied from those.

	assert BANK(wWildMixCodes) == BANK(wWildNumMixes) && BANK(wWildMixCodes) == BANK(wWildMixSkins)
	assert LOW(wWildMixCodes) == 0 && LOW(wWildMixCodeTiles) == 0 && LOW(wWildMixCodeAttributes) == 0

INCLUDE "data/tilesets/wilds_mix_codes.asm"

WildReserveMixes:
; Find a place for the skin of each kind of mixed block, and put it in wWildMixSkins.
; Return carry if there are too many.
	ld a, BANK(wWildNumMixes)
	ldh [rWBK], a
	ld a, [wWildNumMixes]
	and a
	jr z, .done
	ld b, a
	ld de, wWildMixSkins
.loop
	push bc
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	call WildFindFreeSkin
	jr c, .full
; It isn't new, because WildAssignSlots doesn't have to draw it.
	ld h, HIGH(wWildSkinMarks)
	ld l, c
	ld [hl], 1 << WILD_SKIN_USED_F | 1 << WILD_SKIN_MIXED_F
	ld a, BANK(wWildSkinList)
	ldh [rWBK], a
	ld h, HIGH(wWildSkinList)
	xor a
	ld [hl], a
	inc h
	ld [hl], a
	ld a, BANK(wWildMixSkins)
	ldh [rWBK], a
	ld a, c
	ld [de], a
	inc e
	pop bc
	dec b
	jr nz, .loop
.done
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	and a
	ret

.full
	pop bc
	ret

WildKeepMixSlots:
; Find out which codes the mixed skins have, and mark the slots of their tiles in wWildSlotMarks.
	ld a, BANK(wWildMixCodes)
	ldh [rWBK], a
	ld hl, wWildMixCodeTiles
	ld bc, $100
	xor a
	call ByteFill
	ld a, [wWildNumMixes]
	and a
	ret z
	ld hl, wWildMixCodes
	ld d, HIGH(wWildMixCodeTiles)
.mark_loop
rept METATILE_WIDTH * METATILE_WIDTH
	ld e, [hl]
	inc hl
	ld [de], a ; not zero
endr
	dec a
	jr nz, .mark_loop

	ld c, NUM_WILDS_MIX_CODES
.loop
	dec c
	call WildGetNextMixCode
	ret c
	call WildGetMixCodeTile
	ld a, [de]
	ld l, a
	ld h, HIGH(wWildSlotMarks)
	assert LOW(wWildSlotMarks) == 0
	ld [hl], 1
	inc c
	dec c
	jr nz, .loop
	ret

WildGetNextMixCode:
; Return the last code in c that's used, from c down. Return carry if there's none.
	ld a, BANK(wWildMixCodeTiles)
	ldh [rWBK], a
	ld h, HIGH(wWildMixCodeTiles)
	ld l, c
	inc l
.loop
	dec l
	ld a, [hl]
	and a
	jr nz, .found
	ld a, l
	and a
	jr nz, .loop
	scf
	ret
.found
	ld c, l
	and a
	ret

WildGetMixCodeTile:
; Point de to the entry in wWildTileSlots of the tile with code c, and turn its bank on.
; Return the second byte of the tile in b.
	ld l, c
	ld h, 0
	add hl, hl
	add hl, hl
	ld de, WildMixCodeTiles
	add hl, de
	inc hl
	ld a, [hld]
	and BG_PALETTE
	cp PAL_BG_TEXT
	ld b, 0
	jr nz, .got_palette
	ld a, [wWildColors]
	and WILD_MIX_PALETTE
	swap a
	xor PAL_BG_TEXT ; that turns PAL_BG_TEXT into the one that's free
	ld b, a
	jr nz, .got_palette
; There's none. Use the other tile.
	inc hl
	inc hl
.got_palette
	push bc
	wild_tile_slot
	ld a, b
	pop bc
	xor b
	ld b, a
	ld a, BANK(wWildTileSlots)
	ldh [rWBK], a
	ret

WildDrawMixes:
; Find slots for the tiles of the mixed skins, and fill wWildSkinTiles and wWildSkinAttributes for them.
; Return carry if there are too many tiles.
	ld a, BANK(wWildNumMixes)
	ldh [rWBK], a
	ld a, [wWildNumMixes]
	and a
	jp z, .done
	ld c, NUM_WILDS_MIX_CODES
.code_loop
	dec c
	call WildGetNextMixCode
	jr c, .codes_done
	call WildGetMixCodeTile
	ld a, [de]
	and a
	call z, WildAssignSlot
	ret c
	wild_slot_tile
	ld a, BANK(wWildMixCodeTiles)
	ldh [rWBK], a
	ld h, HIGH(wWildMixCodeTiles)
	ld l, c
	ld [hl], e
	inc h
	assert wWildMixCodeTiles + $100 == wWildMixCodeAttributes
	ld [hl], d
	inc c
	dec c
	jr nz, .code_loop
.codes_done

	ld c, 0
.loop
	ld a, BANK(wWildMixCodes)
	ldh [rWBK], a
	ld a, [wWildNumMixes]
	cp c
	jr z, .done
	push bc
	ld a, c
	add LOW(wWildMixSkins)
	ld l, a
	ld h, HIGH(wWildMixSkins)
	assert HIGH(wWildMixSkins) == HIGH(wWildMixSkins + NUM_WILDS_MIXES - 1)
	ld b, [hl]
	push bc
	ld a, c
	swap a
	ld b, a
	and $f0
	ld e, a
	ld a, b
	and $f
	add HIGH(wWildMixCodes)
	ld d, a
; Collect them in WRAM0. The generator's stack is free, because the area is done.
	ld hl, wWildNextStack
	ld b, HIGH(wWildMixCodeTiles)
	call .Translate
	ld a, e
	sub METATILE_WIDTH * METATILE_WIDTH
	ld e, a
	inc b
	call .Translate

	pop bc
	ld a, b
	swap a
	ld b, a
	and $f0
	ld e, a
	ld a, b
	and $f
	add HIGH(wWildSkinTiles)
	assert wWildSkinTiles == wWildSkinAttributes
	ld d, a
	ld hl, wWildNextStack
	ld a, BANK(wWildSkinTiles)
	call .Copy
	ld a, e
	sub METATILE_WIDTH * METATILE_WIDTH
	ld e, a
	ld a, BANK(wWildSkinAttributes)
	call .Copy
	pop bc
	inc c
	jr .loop

.done
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	and a
	ret

.Translate:
; Look up 16 codes from de in page b.
rept METATILE_WIDTH * METATILE_WIDTH
	ld a, [de]
	inc e
	ld c, a
	ld a, [bc]
	ld [hli], a
endr
	ret

.Copy:
	ldh [rWBK], a
rept METATILE_WIDTH * METATILE_WIDTH
	ld a, [hli]
	ld [de], a
	inc e
endr
	ret

WildChooseColors:
; Set wWildColors. If there's a volcano, PAL_BG_RED has the colors of lava, and PAL_BG_GRAY has
; those of its rock, unless something else in the area needs the usual ones.
; Then find a palette that nothing needs for the gradients. Keep the one of the last area if possible.
	ld hl, wOverworldMapBlocks
	ld d, HIGH(WildBlockColors)
	assert LOW(WildBlockColors) == 0
	ld b, 0
	ld c, WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE / 4
	assert WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE % 4 == 0 && WILDS_BUFFER_SIZE * WILDS_BUFFER_SIZE / 4 < $100
.loop
rept 4
	ld e, [hl]
	inc hl
	ld a, [de]
	or b
	ld b, a
endr
	dec c
	jr nz, .loop
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildNumMixes)
	ldh [rWBK], a
	ld a, [wWildNumMixes]
	ld c, a
	and a
	jr z, .no_mixes
	ld a, [wWildMixColors]
	or b
	ld b, a
.no_mixes
	pop af
	ldh [rWBK], a

; b = what the area needs, d = the new value
	ld d, 0
	bit WILD_COLORS_VOLCANO_F, b
	jr z, .got_volcano
	bit WILD_COLORS_RED_F, b
	jr nz, .got_volcano
	set WILD_VOLCANO_LAVA_F, d
	bit WILD_COLORS_GRAY_F, b
	jr nz, .got_volcano
	set WILD_VOLCANO_GROUND_F, d
.got_volcano

	ld a, [wWildColors]
	and WILD_MIX_PALETTE
	ld e, a
	ld hl, .Palettes
.find_old_loop
	ld a, [hli]
	cp -1
	jr z, .find_new
	cp e
	ld a, [hli]
	jr nz, .find_old_loop
	and b
	ld a, e
	jr z, .got_palette
.find_new
	ld hl, .Palettes
.find_loop
	ld a, [hli]
	cp -1
	jr z, .no_palette
	ld e, a
	ld a, [hli]
	and b
	jr nz, .find_loop
	ld a, e
	jr .got_palette

.no_palette
; Are flowers the only ones that need PAL_BG_RED? They're less important than the borders.
	ld a, c
	and a
	jr z, .none
	ld a, b
	and 1 << WILD_COLORS_VOLCANO_F | 1 << WILD_COLORS_RED_F
	jr nz, .none
	set WILD_NO_FLOWERS_F, d
	ld a, PAL_BG_RED << 4
	jr .got_palette
.none
	ld a, WILD_MIX_PALETTE ; PAL_BG_TEXT
	assert WILD_MIX_PALETTE == PAL_BG_TEXT << 4
.got_palette
	or d
	ld hl, wWildColors
	ld d, [hl]
	ld [hl], a
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildOldColors)
	ldh [rWBK], a
	ld a, d
	and ~(1 << WILD_COLORS_CHANGED_F)
	ld [wWildOldColors], a
	pop af
	ldh [rWBK], a
	ret

.Palettes:
; each palette, and what needs it
	db PAL_BG_GRAY << 4,   1 << WILD_COLORS_VOLCANO_F | 1 << WILD_COLORS_GRAY_F
	db PAL_BG_ROOF << 4,   1 << WILD_COLORS_ROOF_F
	db PAL_BG_RED << 4,    1 << WILD_COLORS_VOLCANO_F | 1 << WILD_COLORS_RED_F | 1 << WILD_COLORS_FLOWERS_F
	db PAL_BG_YELLOW << 4, 1 << WILD_COLORS_YELLOW_F
	db PAL_BG_BROWN << 4,  1 << WILD_COLORS_BROWN_F
	db PAL_BG_GREEN << 4,  1 << WILD_COLORS_GREEN_F
	db -1

WildCheckColorsChanged:
; Set WILD_COLORS_CHANGED_F if anything on the screen may look different now. The old look is in
; wWildOldColors. This changes the WRAM bank.
	ld a, BANK(wWildOldColors)
	ldh [rWBK], a
	ld hl, wWildColors
	ld a, [wWildPlainSkins]
	and a
	jr z, .variants
	set WILD_PLAIN_SKINS_F, [hl]
	set WILD_COLORS_CHANGED_F, [hl] ; there could be other mixed blocks too
	ret
.variants
	ld a, [wWildOldColors]
	cp [hl]
	ret z
	set WILD_COLORS_CHANGED_F, [hl]
	ret
