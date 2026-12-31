; The tiles of the borders between biomes (see engine/overworld/wildborders.asm).
;
; A tile of a gradient has two grounds, and a shape that says which pixels are those of the second one. It's
; drawn from their textures when it's needed. But every ground has its own palette, and most pairs of them
; can't be in the same tile with those. So the palettes that an area doesn't need get other colors, a few
; of each ground: WildChooseMixPalettes finds those of WildExtraPalettes that look the best for the pairs
; in the area. If there are none left for a pair, its tiles have the palette of the ground they have more of, and
; the closest colors to the other one.
;
; If there isn't enough room for all shapes, similar ones share a tile (see WildMixSmallTiers).

	assert BANK(wWildMixCodes) == BANK(wWildNumMixes) && BANK(wWildMixCodes) == BANK(wWildMixSkins)
	assert BANK(wWildMixCodes) == BANK(wWildSlotMarks) && BANK(wWildMixCodes) == BANK(wWildExtraPalettes)
	assert LOW(wWildMixCodes) == 0 && LOW(wWildMixKeyTiles) == 0
	assert wWildMixKeyAttributes == wWildMixKeyTiles + $100

DEF NUM_WILDS_MIX_TIERS EQU 3
DEF WILD_MIX_KEPT_F EQU 7 ; in wWildMixKeyTiles: a shape that doesn't depend on wWildMixTier
DEF WILD_MIX_BAD_LOOK EQU 40 ; in wWildMixErrors
DEF WILD_KEEP_EDGE EQU 2 ; in wWildMixKeepScreen, for the next area: only the slots with WILD_SLOT_EDGE_F

INCLUDE "data/tilesets/wilds_mixes.asm"

WildChooseMixPalettes::
; The skins of the area have been chosen. Fill wWildExtraPalettes, wWildMixPairIDs and wWildMixLooks.
	ldh a, [rWBK]
	push af
	ld a, -1
	ld [wWildMixTier], a
	xor a
	ld [wWildMixKeepScreen], a
	call .FindUsedPalettes
	ld a, BANK(wWildExtraPalettes)
	ldh [rWBK], a
	xor a
	ld [wWildMixNewTier], a
; While the next area is being loaded, those of the current one are here (see WildSwapNextPalettes).
	ld hl, wWildNextDirection
	bit WILD_NEXT_SHARED_F, [hl]
	ld hl, wWildNextExtraPalettes
	jr nz, .got_old
	ld hl, wWildExtraPalettes
.got_old
	ld de, wWildMixOldPalettes
	ld bc, 8
	call CopyBytes
	ld hl, wWildExtraPalettes
	ld c, 8
	xor a
.reset_loop
	ld [hli], a
	dec c
	jr nz, .reset_loop

; PAL_BG_TEXT is for swamps, or it can be used at the end.
	ld hl, wWildVolcanoColors
	res WILD_NO_GRAY_F, [hl]
	bit WILD_NO_SWAMP_F, [hl]
	jr z, .first_time
; There was a gradient there, but it didn't fit.
	res WILD_NO_SWAMP_F, [hl]
	res WILD_SWAMP_PLANTS_F, [hl]
.first_time
	bit WILD_SWAMP_PLANTS_F, [hl]
	ld hl, wWildMixUsedPalettes
	jr z, .no_swamp
	set PAL_BG_TEXT, [hl]
	ld a, WILD_SWAMP_PALETTE
	ld [wWildExtraPalettes + PAL_BG_TEXT], a
.no_swamp

	ld a, [wWildNumMixPairs]
	and a
	jp z, .done
	call .StartPairs
	call .KeepPalettes

.palette_loop
; Is there any left?
	ld a, [wWildMixUsedPalettes]
	cp $ff
	jr z, .done
	call .FindBest
; Is it worth it? If only PAL_BG_TEXT is left, there has to be a better reason.
	ld hl, wWildMixBest
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, h
	and a
	jr nz, .use
	ld a, [wWildMixUsedPalettes]
	cp ~(1 << PAL_BG_TEXT) & $ff
	ld a, l
	jr z, .last_palette
	cp 6
	jr c, .done
	jr .use
.last_palette
	cp 24
	jr c, .done
.use
	call .ChoosePalette
	call .TakePalette
	jr .palette_loop

.done
	ld hl, wWildVolcanoColors
	ld a, [wWildExtraPalettes + PAL_BG_TEXT]
	and a
	jr z, .text_done
	set WILD_SWAMP_PLANTS_F, [hl]
	cp WILD_SWAMP_PALETTE
	jr z, .text_done
	set WILD_NO_SWAMP_F, [hl]
.text_done
	ld a, [wWildExtraPalettes + PAL_BG_GRAY]
	and a
	jr z, .gray_done
	set WILD_NO_GRAY_F, [hl]
.gray_done
	pop af
	ldh [rWBK], a
	ret

.KeepPalettes:
; One would see it if the gradients on the screen got other colors. So first take the palettes that they have.
	call WildFindVisiblePairs
	ret c
	call .TakeOldPalettes
; Even better ones aren't worth it then, unless it looks bad now.
	ld de, wWildMixSlots
	ld hl, wWildMixErrors
	ld a, [wWildNumMixPairs]
	ld c, a
.good_loop
	ld a, [de]
	inc de
	and a
	jr z, .next_good
	ld a, [hl]
	cp WILD_MIX_BAD_LOOK
	jr nc, .next_good
	ld [hl], 0
.next_good
	inc hl
	dec c
	jr nz, .good_loop
	ret

.TakeOldPalettes:
	ld b, 0
.keep_loop
	ld hl, wWildMixSlots
	ld a, b
	add l
	ld l, a
	assert HIGH(wWildMixSlots) == HIGH(wWildMixSlots + NUM_WILDS_AREA_PAIRS)
	ld a, [hl]
	and a
	jr z, .keep_next
; Which one is that?
	ld a, b
	add LOW(wWildMixErrors)
	ld l, a
	adc HIGH(wWildMixErrors)
	sub l
	ld h, a
	ld d, [hl]
	ld e, 0
	ld hl, wWildMixOldPalettes
.old_palette_loop
	ld a, [hli]
	dec a
	cp NUM_WILDS_MIX_PALETTES
	jr nc, .next_old_palette ; none, or that of swamps
	ld c, a
	push hl
	call .GetError
	pop hl
	cp d
	jr nc, .next_old_palette
	ld d, a
	ld e, c
	inc e
.next_old_palette
	ld a, l
	cp LOW(wWildMixOldPalettes + 8)
	jr nz, .old_palette_loop
	ld a, e
	and a
	jr z, .keep_next
	dec a
	ld [wWildMixBestPalette], a
	ld a, [wWildMixUsedPalettes]
	inc a
	ret z
	push bc
	call .ChoosePalette
	call .TakePalette
	pop bc
.keep_next
	inc b
	ld a, [wWildNumMixPairs]
	cp b
	jr nz, .keep_loop
	ret

.FindUsedPalettes:
; Fill wWildMixUsedPalettes. Water may be anywhere, because it's in the palette for animated tiles.
	ld b, 1 << PAL_BG_WATER
	ld c, NUM_WILDS_LOADED_SKINS + NUM_WILDS_SPARE_SKINS - 1
.skin_loop
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	ld h, HIGH(wWildSkinMarks)
	ld l, c
	ld a, [hl]
	and 1 << WILD_SKIN_USED_F | 1 << WILD_SKIN_MIXED_F
	cp 1 << WILD_SKIN_USED_F
	jr nz, .next_skin
	ld a, BANK(wWildSkinList)
	ldh [rWBK], a
	ld h, HIGH(wWildSkinList)
	ld a, [hl]
	inc h
	ld h, [hl]
	ld l, a
	ld de, WildSkinPalettes
	add hl, de
	ld a, [hl]
	or b
	ld b, a
.next_skin
	dec c
	jr nz, .skin_loop

; the grounds of the gradients
	ld a, BANK(wWildMixPairs)
	ldh [rWBK], a
	ld a, [wWildNumMixPairs]
	and a
	jr z, .got_used
	ld c, a
	ld hl, wWildMixPairs
.pair_loop
	ld a, [hl]
	swap a
	call .UseGround
	ld a, [hli]
	call .UseGround
	dec c
	jr nz, .pair_loop
.got_used
	ld a, b
	and ~(1 << PAL_BG_TEXT)
	ld [wWildMixUsedPalettes], a
	ret

.UseGround:
	push hl
	call .GetGroundPalette
	pop hl
	ld d, a
	inc d
	ld a, 1 << 7
.bit_loop
	rlca
	dec d
	jr nz, .bit_loop
	or b
	ld b, a
	ret

.GetGroundPalette:
; Return the usual palette of ground a (bits 0-3) in a. Clobbers hl.
	and %1111
	add LOW(WildMixGroundPalettes)
	ld l, a
	adc HIGH(WildMixGroundPalettes)
	sub l
	ld h, a
	ld a, [hl]
	ret

.StartPairs:
; At first, all pairs use the palettes of their grounds.
	ld c, 0
.start_loop
	ld hl, wWildMixPairs
	ld b, 0
	add hl, bc
	ld a, [hl]
	ld e, a
	swap a
	and %1111
	ld d, a
; the number of the pair
	add a
	add a
	add d
	add a
	assert NUM_WILDS_GROUNDS == 10
	ld d, a
	ld a, e
	and %1111
	add d
	add LOW(WildMixPairs)
	ld l, a
	adc HIGH(WildMixPairs)
	sub l
	ld h, a
	ld d, [hl]
	ld hl, wWildMixPairIDs
	add hl, bc
	ld [hl], d
	push de
	ld e, d
	ld d, 0
	ld hl, WildMixSplitErrors
	add hl, de
	ld a, [hl]
	ld hl, wWildMixErrors
	add hl, bc
	ld [hl], a
	ld hl, WILDS_FIRST_SPLIT_MIX
	add hl, de
	ld a, l
	ld e, h
	call .GetLook
	ld [hli], a
	ld [hl], e
	inc hl
	pop de
	ld a, e
	swap a
	push hl
	call .GetGroundPalette
	pop hl
	ld [hli], a
	ld a, e
	push hl
	call .GetGroundPalette
	pop hl
	ld [hl], a
	inc c
	ld a, [wWildNumMixPairs]
	cp c
	jr nz, .start_loop
	ret

.GetLook:
; Point hl to entry c of wWildMixLooks. Preserves a.
	push af
	ld a, c
	add a
	add a
	add LOW(wWildMixLooks)
	ld l, a
	adc HIGH(wWildMixLooks)
	sub l
	ld h, a
	pop af
	ret

.FindBest:
; Find out how much better the pairs look with each of WildExtraPalettes, together. wWildMixSlots isn't needed
; yet, so the sums are there.
	assert NUM_WILDS_MIX_PALETTES * 2 <= NUM_WILDS_MIX_SHAPES
	ld hl, wWildMixSlots
	ld c, NUM_WILDS_MIX_PALETTES
	xor a
.clear_loop
	ld [hli], a
	ld [hli], a
	dec c
	jr nz, .clear_loop
	ld b, c
.sum_loop
; b = pair
	ld a, b
	add LOW(wWildMixErrors)
	ld l, a
	adc HIGH(wWildMixErrors)
	sub l
	ld h, a
	ld a, [hl]
	and a
	jr z, .next_sum ; it can't get better
	push bc
	ld c, 0
	push af
	call .GetEntry
	ld de, WildMixErrors
	add hl, de
	pop af
	ld b, a
	ld de, wWildMixSlots
	ld c, NUM_WILDS_MIX_PALETTES
.better_loop
	ld a, b
	sub [hl]
	inc hl
	jr c, .not_better
	push bc
	ld b, a
	ld a, [de]
	add b
	ld [de], a
	inc de
	jr nc, .no_carry
	ld a, [de]
	inc a
	ld [de], a
.no_carry
	inc de
	pop bc
	dec c
	jr nz, .better_loop
	jr .pair_done
.not_better
	inc de
	inc de
	dec c
	jr nz, .better_loop
.pair_done
	pop bc
.next_sum
	inc b
	ld a, [wWildNumMixPairs]
	cp b
	jr nz, .sum_loop

; Keep the first one of those that are the best.
	ld de, 0
	ld b, d ; the best one
	ld c, d
	ld hl, wWildMixSlots
.best_loop
	ld a, [hli]
	push hl
	ld h, [hl]
	ld l, a
	ld a, e
	sub l
	ld a, d
	sbc h
	jr nc, .not_best
	ld d, h
	ld e, l
	ld b, c
.not_best
	pop hl
	inc hl
	inc c
	ld a, c
	cp NUM_WILDS_MIX_PALETTES
	jr nz, .best_loop
	ld hl, wWildMixBest
	ld a, e
	ld [hli], a
	ld [hl], d
	ld a, b
	ld [wWildMixBestPalette], a
	ret

.GetError:
; Return how bad pair b looks with palette c in a. Preserves bc and de.
	push de
	call .GetEntry
	ld de, WildMixErrors
	add hl, de
	ld a, [hl]
	pop de
	ret

.GetEntry:
; hl = WildMix pair ID * NUM_WILDS_MIX_PALETTES + c. Clobbers a and de.
	ld a, b
	add LOW(wWildMixPairIDs)
	ld l, a
	adc HIGH(wWildMixPairIDs)
	sub l
	ld h, a
	ld l, [hl]
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	ld d, h
	ld e, l
	add hl, hl
	add hl, de
	assert NUM_WILDS_MIX_PALETTES == 24
	ld d, 0
	ld e, c
	add hl, de
	ret

.ChoosePalette:
; Return a free palette in a. The best one is that which has the same colors already.
	ld a, [wWildMixBestPalette]
	inc a
	ld d, a
	ld hl, .Palettes
.same_loop
	ld a, [hli]
	cp PAL_BG_TEXT
	jr z, .any
	ld e, a
	call .IsFree
	jr nz, .same_loop
	push hl
	ld a, e
	add LOW(wWildMixOldPalettes)
	ld l, a
	adc HIGH(wWildMixOldPalettes)
	sub l
	ld h, a
	ld a, [hl]
	pop hl
	cp d
	ld a, e
	jr nz, .same_loop
	ret

.any
	ld hl, .Palettes
.any_loop
	ld a, [hli]
	ld e, a
	call .IsFree
	jr nz, .any_loop
	ld a, e
	ret

.Palettes:
	db PAL_BG_GRAY, PAL_BG_RED, PAL_BG_ROOF, PAL_BG_YELLOW, PAL_BG_BROWN, PAL_BG_GREEN, PAL_BG_TEXT

.IsFree:
; Return z if palette a isn't in wWildMixUsedPalettes. Clobbers bc.
	ld b, a
	inc b
	ld a, [wWildMixUsedPalettes]
.free_loop
	rrca
	dec b
	jr nz, .free_loop
	and 1 << 7
	ret

.TakePalette:
; Use palette a for wWildMixBestPalette, and for all pairs that look better with it.
	ld d, a
	add LOW(wWildExtraPalettes)
	ld l, a
	adc HIGH(wWildExtraPalettes)
	sub l
	ld h, a
	ld a, [wWildMixBestPalette]
	ld c, a
	inc a
	ld [hl], a
	ld b, d
	inc b
	ld a, 1 << 7
.take_bit_loop
	rlca
	dec b
	jr nz, .take_bit_loop
	ld hl, wWildMixUsedPalettes
	or [hl]
	ld [hl], a

	ld b, 0
.take_loop
	call .GetError
	ld e, a
	ld a, b
	add LOW(wWildMixErrors)
	ld l, a
	adc HIGH(wWildMixErrors)
	sub l
	ld h, a
	ld a, e
	cp [hl]
	jr nc, .next_pair
	ld [hl], a
	push de
	call .GetEntry
	add hl, hl
	ld de, WildMixLooks
	add hl, de
	ld a, [hli]
	ld e, [hl]
	push bc
	ld c, b
	call .GetLook
	pop bc
	ld [hli], a
	ld a, e
	ld [hli], a
	pop de
	ld a, d
	ld [hli], a
	ld [hl], a
.next_pair
	inc b
	ld a, [wWildNumMixPairs]
	cp b
	jr nz, .take_loop
	ret

WildGetMixShapes:
; Fill wWildMixSlots for wWildMixPair: 0 for the shapes that it doesn't need with wWildMixTier, or else the slot
; that has the tile, or $ff if there's none. WildFindMixSlots has found that out. Turns on
; BANK(wWildMixKeyTiles).
	ld a, BANK(wWildMixTable)
	ldh [rWBK], a
	ld a, [wWildMixPair]
	ld l, 0
	call WildGetMixTableEntry
	ld de, wWildMixSlots
	ld c, NUM_WILDS_MIX_SHAPES / 8
.loop
rept 8
	ld a, [hli]
	ld [de], a
	inc de
endr
	dec c
	jr nz, .loop
	ld a, BANK(wWildMixKeyTiles)
	ldh [rWBK], a
	ret

WildGetMixTableEntry:
; Point hl to the entry for pair a and shape l. Each pair has $40 of them.
	rrca
	rrca
	assert NUM_WILDS_MIX_SHAPES <= $40
	ld h, a
	and %11000000
	or l
	ld l, a
	ld a, h
	and %00111111
	add HIGH(wWildMixTable)
	ld h, a
	assert LOW(wWildMixTable) == 0
	ret

WildFindMixSlots:
; Do what WildGetMixShapes needs for all pairs.
	ld a, BANK(wWildNumMixPairs)
	ldh [rWBK], a
	ld a, [wWildNumMixPairs]
	ld b, a
	ld a, [wWildNumMixKeys]
	ld c, a
	ld a, BANK(wWildMixTable)
	ldh [rWBK], a
	ld a, b
	ld hl, wWildMixTable
	ld de, $40 - NUM_WILDS_MIX_SHAPES
.clear_loop
	push af
	ld b, NUM_WILDS_MIX_SHAPES / 8
	xor a
.clear_pair
rept 8
	ld [hli], a
endr
	dec b
	jr nz, .clear_pair
	add hl, de
	pop af
	dec a
	jr nz, .clear_loop

	ld b, HIGH(wWildMixKeyAttributes)
	dec c
.key_loop
	ld a, BANK(wWildMixKeyAttributes)
	ldh [rWBK], a
	ld a, [bc]
	sub WILDS_MIX_KEY
	cp NUM_WILDS_AREA_PAIRS
	jr nc, .next_key
; hl = the pair's entries, as from WildGetMixTableEntry
	rrca
	rrca
	ld h, a
	and %11000000
	ld l, a
	ld a, h
	and %00111111
	add HIGH(wWildMixTable)
	ld h, a
	dec b
	ld a, [bc]
	inc b
	push hl
	call WildGetTierShape
	pop hl
	or l
	ld l, a
	ld a, BANK(wWildMixTable)
	ldh [rWBK], a
	ld [hl], $ff
.next_key
	ld a, c
	dec c
	and a
	jr nz, .key_loop

; Look for them in the slots that have mixed tiles.
WildFindMixTiles:
	ld a, BANK(wWildNumMixPairs)
	ldh [rWBK], a
	ld a, [wWildNumMixPairs]
	ld c, a
	ld de, wWildSlotTiles + $100 + 1
	assert LOW(wWildSlotTiles) == 0
.slot_loop
	ld a, BANK(wWildSlotTiles)
	ldh [rWBK], a
.next_slot
	ld a, [de]
	bit WILDS_MIXED_TILE_F, a
	jr nz, .mixed_tile
.not_needed
	inc e
	ld a, e
	cp WILDS_BLOCKED_SLOTS
	jr nz, .next_slot
	ld a, BANK(wWildMixKeyTiles)
	ldh [rWBK], a
	ret

.mixed_tile
	push bc
	push de
	ld b, a
	dec d
	ld a, [de]
	ld d, a
; Does a pair have this look now?
	ld hl, wWildMixLooks
.pair_loop
	ld a, [hli]
	cp d
	jr nz, .next_pair
	ld a, [hl]
	xor b
	and 1
	jr z, .found
.next_pair
	inc hl
	inc hl
	inc hl
	dec c
	jr nz, .pair_loop
	pop de
	pop bc
	jr .not_needed

.found
	ld a, b
	rrca
	and NUM_WILDS_MIX_SHAPES | $f
	ld b, a
	ld de, -wWildMixLooks - 1
	add hl, de
	ld a, l
	rrca
	rrca
	and NUM_WILDS_AREA_PAIRS - 1
	ld l, b
	call WildGetMixTableEntry
	pop de
	ld a, BANK(wWildMixTable)
	ldh [rWBK], a
	ld a, [hl]
	and a
	jr z, .not_this_shape
	ld [hl], e
.not_this_shape
	pop bc
	inc e
	ld a, e
	cp WILDS_BLOCKED_SLOTS
	jr nz, .slot_loop
	ld a, BANK(wWildMixKeyTiles)
	ldh [rWBK], a
	ret

WildGetTierShape:
; Return what to use for shape a, depending on wWildMixTier, in a. Preserves bc.
	bit WILD_MIX_KEPT_F, a
	res WILD_MIX_KEPT_F, a
	ret nz
	ld e, a
	ld a, [wWildMixTier]
	and a
	ld a, e
	ret z
	ld hl, WildMixSmallTiers
	ld a, [wWildMixTier]
	dec a
	jr z, .got_tier
	ld hl, WildMixSmallTiers + NUM_WILDS_MIX_SHAPES
.got_tier
	ld d, 0
	add hl, de
	ld a, [hl]
	ret

WildKeepMixSlots::
; Mark the slots of tiles that the gradients still need.
	ldh a, [rWBK]
	push af
	xor a
	ld [wWildMixTier], a
	inc a
	ld [wWildMixKeepScreen], a
	ld a, [wWildNextDirection]
	bit WILD_NEXT_SHARED_F, a
	call nz, WildKeepVisibleShapes
	call WildMarkMixSlots
	call WildKeepGroundSlots
	call WildKeepScreenSlots
	pop af
	ldh [rWBK], a
	ret

WildFindVisiblePairs:
; Set the entries in wWildMixSlots of the pairs that are on the screen already when the player gets to the
; new area. Return carry if there can't be any.
	ld a, [wWildNextDirection]
	bit WILD_NEXT_SHARED_F, a
	jr nz, .next_area
	ldh a, [hMapEntryMethod]
	cp MAPSETUP_CONNECTION
	jr z, .entered
	and a
	jr z, .same_area
	cp MAPSETUP_RELOADMAP
	jr z, .same_area
	cp MAPSETUP_SUBMENU
	scf
	ret nz
.same_area
	ld hl, wWildBlockSkins
	lb bc, WILDS_BUFFER_SIZE, WILDS_BUFFER_SIZE
	jr .got_blocks

.next_area
	ld de, wWildLoadHashes - wWildBlockSkins
	jr .got_place
.entered
	ld de, 0
.got_place
; the opposite of WildSaveTables.FindEdgeSkins
	and WILD_NEXT_DIRECTION_MASK
	ld hl, wWildBlockSkins
	lb bc, 2 * MAP_CONNECTION_PADDING_WIDTH + 1, WILDS_BUFFER_SIZE
	cp DOWN
	jr z, .got_side
	ld hl, wWildBlockSkins + (WILDS_AREA_SIZE - 1) * WILDS_BUFFER_SIZE
	cp UP
	jr z, .got_side
	ld hl, wWildBlockSkins
	lb bc, WILDS_BUFFER_SIZE, 2 * MAP_CONNECTION_PADDING_WIDTH + 1
	cp RIGHT
	jr z, .got_side
	ld hl, wWildBlockSkins + WILDS_AREA_SIZE - 1
.got_side
	add hl, de

.got_blocks
; Nothing needs wWildSlotMarks yet, so mark the skins there.
	push hl
	push bc
	ld a, BANK(wWildSlotMarks)
	ldh [rWBK], a
	ld hl, wWildSlotMarks
	ld bc, $100
	xor a
	call ByteFill
	pop bc
	pop hl
	ld d, HIGH(wWildSlotMarks)
	assert LOW(wWildSlotMarks) == 0
.row
	push bc
	push hl
.column
	ld a, BANK(wWildLoadHashes)
	ldh [rWBK], a
	ld e, [hl]
	inc hl
	ld a, BANK(wWildSlotMarks)
	ldh [rWBK], a
	ld [de], a
	dec c
	jr nz, .column
	pop hl
	ld bc, WILDS_BUFFER_SIZE
	add hl, bc
	pop bc
	dec b
	jr nz, .row

	ld hl, wWildMixSlots
	ld c, NUM_WILDS_AREA_PAIRS
	xor a
.clear_loop
	ld [hli], a
	dec c
	jr nz, .clear_loop
	assert BANK(wWildMixSkins) == BANK(wWildSlotMarks) && BANK(wWildNumMixes) == BANK(wWildSlotMarks)
	ld a, [wWildNumMixes]
	ld b, a
	inc b
	ld de, wWildMixCodes
	ld hl, wWildMixSkins
.mix_loop
	dec b
	ret z ; no carry
	ld a, [hli]
	push hl
	ld h, HIGH(wWildSlotMarks)
	ld l, a
	ld a, [hl]
	and a
	jr z, .next_mix
	push de
	ld c, METATILE_WIDTH * METATILE_WIDTH
.key_loop
	ld a, [de]
	inc e
	ld h, HIGH(wWildMixKeyAttributes)
	ld l, a
	ld a, [hl]
	sub WILDS_MIX_KEY
	cp NUM_WILDS_AREA_PAIRS
	jr nc, .next_key
	add LOW(wWildMixSlots)
	ld l, a
	ld h, HIGH(wWildMixSlots)
	ld [hl], TRUE
.next_key
	dec c
	jr nz, .key_loop
	pop de
.next_mix
	ld hl, METATILE_WIDTH * METATILE_WIDTH
	add hl, de
	ld d, h
	ld e, l
	pop hl
	jr .mix_loop

WildKeepVisibleShapes:
; One would also see it if the gradients on the screen got other shapes. So the next area has the same ones,
; even if it could have better ones, or if it needs a higher tier.
	ld a, BANK(wWildNumMixPairs)
	ldh [rWBK], a
	ld a, [wWildNumMixPairs]
	and a
	ret z
; Find the slots of all shapes.
	ld b, a
	ld c, 0
	srl b
	rr c
	srl b
	rr c
	ld a, BANK(wWildMixTable)
	ldh [rWBK], a
	ld hl, wWildMixTable
	ld a, $ff
	call ByteFill
	call WildFindMixTiles

	assert BANK(wWildMixKeyTiles) == BANK(wWildMixNewTier)
	ld a, [wWildNumMixKeys]
	ld c, a
	inc c
.key_loop
	dec c
	ret z
	ld h, HIGH(wWildMixKeyAttributes)
	ld l, c
	dec l
	ld a, [hl]
	sub WILDS_MIX_KEY
	cp NUM_WILDS_AREA_PAIRS
	jr nc, .key_loop
	ld b, a
	dec h
	ld e, [hl]
	push hl
	call .IsVisible
	jr c, .keep
; It may have had a higher tier.
	ld a, [wWildMixOldTier]
	and a
	jr z, .next_key
	ld hl, WildMixSmallTiers
	call .TryTier
	jr c, .keep_1
	ld a, [wWildMixOldTier]
	dec a
	jr z, .next_key
	ld hl, WildMixSmallTiers + NUM_WILDS_MIX_SHAPES
	call .TryTier
	jr nc, .next_key
	ld a, 2
	ld [wWildMixNewTier], a
	jr .keep_shape
.keep_1
	ld hl, wWildMixNewTier
	ld a, [hl]
	and a
	jr nz, .keep_shape
	inc [hl]
.keep_shape
	ld e, d
.keep
	pop hl
	ld a, e
	or 1 << WILD_MIX_KEPT_F
	ld [hl], a
	jr .key_loop
.next_key
	pop hl
	jr .key_loop

.TryTier:
; Return the shape for e in d, and carry if it's on the screen. Preserves bc and e.
	ld d, 0
	add hl, de
	ld d, [hl]
	push de
	ld e, d
	call .IsVisible
	pop de
	ret

.IsVisible:
; Return carry if shape e of pair b is on the screen where the player leaves the area. Preserves bc and de.
	ld a, BANK(wWildMixTable)
	ldh [rWBK], a
	ld l, e
	ld a, b
	call WildGetMixTableEntry
	ld l, [hl]
	ld a, BANK(wWildSlotFlags)
	ldh [rWBK], a
	ld h, HIGH(wWildSlotFlags)
	assert LOW(wWildSlotFlags) == 0
	assert WILD_SLOT_EDGE_F == 1
	ld a, [hl]
	rra
	rra ; slot $ff can't have a gradient
	ld a, BANK(wWildMixKeyTiles)
	ldh [rWBK], a
	ret

WildForgetKeptShapes:
; There isn't enough room for them. Return carry if there were any.
	ld a, BANK(wWildMixKeyTiles)
	ldh [rWBK], a
	ld hl, wWildMixKeyTiles
	assert LOW(wWildMixKeyTiles) == 0
	ld a, [wWildNumMixKeys]
	ld c, a
	ld b, 0
.loop
	ld a, [hl]
	or b
	ld b, a
	res WILD_MIX_KEPT_F, [hl]
	inc l
	dec c
	jr nz, .loop
	rl b
	ret

WildKeepScreenSlots:
; The tiles that are on the screen can only change along with the tilemap and the palettes (see
; WildShowChanges). If they were replaced now, one would see that. The new area has all of the usual ones, too,
; but not always those of the gradients. Mark the slots of these with WILD_SLOT_SHOWN, so that others are used
; first.
	ld a, [wWildMixKeepScreen]
	and a
	ret z
	ld a, [wWildNextDirection]
	bit WILD_NEXT_SHARED_F, a
	jr nz, .keep_area
	ld a, BANK(wWildSlotMarks)
	ldh [rWBK], a
; First set the highest bit of the marks for all tile IDs.
	hlcoord 0, 0
	ld d, HIGH(wWildSlotMarks)
	assert LOW(wWildSlotMarks) == 0
	ld bc, (1 << 7) << 8 | SCREEN_AREA / 8
	assert SCREEN_AREA % 8 == 0
.screen_loop
rept 8
	ld a, [hli]
	ld e, a
	ld a, [de]
	or b
	ld [de], a
endr
	dec c
	jr nz, .screen_loop

; Those from WILDS_BANK_1_SLOTS up aren't for walkable tiles, so they don't count.
	ld h, d
	ld l, WILDS_BANK_1_SLOTS
.clear_loop
	res 7, [hl]
	inc l
	jr nz, .clear_loop

	assert WILDS_BLOCKED_SLOTS == 2 * WILDS_BANK_1_SLOTS
.loop
; wAttrmap may be out of date by now, so the tile may come from either VRAM bank.
	bit 7, [hl]
	jr z, .next
	res 7, [hl]
	call .Mark
	ld a, l
	add WILDS_BANK_1_SLOTS
	ld l, a
	call .Mark
	sub WILDS_BANK_1_SLOTS
	ld l, a
.next
	inc l
	ld a, l
	cp WILDS_BANK_1_SLOTS
	jr nz, .loop
	ret

.Mark:
; If slot l has a mixed tile that isn't needed, mark it. Return l in a.
	ld a, [hl]
	and a
	ld a, l
	ret nz
	ld a, BANK(wWildSlotTiles)
	ldh [rWBK], a
	ld d, HIGH(wWildSlotTiles) + 1
	assert LOW(wWildSlotTiles) == 0
	ld e, l
	ld a, [de]
	ld c, a
	ld a, BANK(wWildSlotMarks)
	ldh [rWBK], a
	ld a, l
	bit WILDS_MIXED_TILE_F, c
	ret z
	ld [hl], WILD_SLOT_SHOWN
	ret

.keep_area
; This is for the next area, so everything here has to stay for now.
	ld a, [wWildMixKeepScreen]
	cp WILD_KEEP_EDGE
	ld b, 1 << WILD_SLOT_EDGE_F
	jr z, .got_flag
	ld b, 1 << WILD_SLOT_NEEDED_F
.got_flag
	ld hl, wWildSlotFlags
	assert LOW(wWildSlotFlags) == 0 && LOW(wWildSlotMarks) == 0
	ld d, HIGH(wWildSlotMarks)
.area_loop
	ld a, BANK(wWildSlotFlags)
	ldh [rWBK], a
.area_next
	inc l
	jr z, .area_done
	ld a, [hl]
	and b
	jr z, .area_next
	ld e, l
	ld a, BANK(wWildSlotMarks)
	ldh [rWBK], a
	ld a, [de]
	and a
	jr nz, .area_loop
	ld a, WILD_SLOT_SHOWN
	ld [de], a
	jr .area_loop
.area_done
	ld a, BANK(wWildSlotMarks)
	ldh [rWBK], a
	ret

WildStopKeepingScreen::
; There isn't enough room without the slots that have WILD_SLOT_SHOWN. Make them free, but put them in
; wWildLateSlots. Return carry if that has been done already. Preserves bc.
	ld a, [wWildMixKeepScreen]
	and a
	scf
	ret z
	ldh a, [rWBK]
	push af
	push bc
	ld a, [wWildNextDirection]
	bit WILD_NEXT_SHARED_F, a
	jr nz, .release_area
	xor a
	ld [wWildMixKeepScreen], a
	ld a, BANK(wWildSlotMarks)
	ldh [rWBK], a
	ld a, [wWildNumLateSlots]
	ld c, a
	add LOW(wWildLateSlots)
	ld e, a
	adc HIGH(wWildLateSlots)
	sub e
	ld d, a
	ld hl, wWildSlotMarks + 1
.loop
	ld a, [hl]
	cp WILD_SLOT_SHOWN
	jr nz, .next
	ld [hl], 0
	ld a, c
	cp NUM_WILDS_LATE_SLOTS
	jr z, .next ; no room; one may see this one
	inc c
	ld a, l
	ld [de], a
	inc de
.next
	inc l
	ld a, l
	cp WILDS_BLOCKED_SLOTS
	jr nz, .loop
	ld a, c
	ld [wWildNumLateSlots], a
.released
	pop bc
	pop af
	ldh [rWBK], a
	and a
	ret

.release_area
; This is for the next area. What gets one of these slots goes there when the player enters it (see
; WildCopyNextTiles). There's little
; time then, so first only take those that won't be on the screen.
	ld a, [wWildMixKeepScreen]
	cp WILD_KEEP_EDGE
	ld a, 0
	jr z, .got_step
	ld a, WILD_KEEP_EDGE
.got_step
	ld [wWildMixKeepScreen], a
	ld b, a
	ld hl, wWildSlotMarks
	ld d, HIGH(wWildSlotFlags)
.release_loop
	ld a, BANK(wWildSlotMarks)
	ldh [rWBK], a
.release_next
	inc l
	jr z, .released
	ld a, [hl]
	cp WILD_SLOT_SHOWN
	jr nz, .release_next
	ld e, l
	ld a, BANK(wWildSlotFlags)
	ldh [rWBK], a
	ld a, [de]
	bit WILD_SLOT_EDGE_F, a
	jr z, .release
	inc b
	dec b
	jr nz, .release_loop
.release
	ld a, BANK(wWildSlotMarks)
	ldh [rWBK], a
	ld [hl], 0
	jr .release_loop

WildDrawLateTiles::
; Draw the tiles for wWildLateSlots, and where they go in VRAM, to wWildLateTiles and wWildLateAddresses.
	ld a, [wWildNumLateSlots]
	and a
	ret z
	ldh a, [rWBK]
	push af
	ld b, a
	ld c, 0
	ld hl, wWildLateSlots
.loop
	push hl
	ld l, [hl]
; Has it been used?
	ld a, BANK(wWildSlotMarks)
	ldh [rWBK], a
	ld h, HIGH(wWildSlotMarks)
	ld a, [hl]
	and a
	jr z, .next
	push bc
	ld a, l
	push af
	ld b, l
	farcall WildGetSlotTile
	pop af
	pop bc
	push bc
	ld b, a
	ld a, BANK(wWildLateTiles)
	ldh [rWBK], a
; its address
	ld a, c
	add a
	add a
	add LOW(wWildLateAddresses)
	ld l, a
	ld h, HIGH(wWildLateAddresses)
	assert HIGH(wWildLateAddresses) == HIGH(wWildLateAddresses + 4 * NUM_WILDS_LATE_SLOTS)
	ld a, b
	ld d, 0
	cp WILDS_BANK_1_SLOTS
	jr c, .bank_0
	sub WILDS_BANK_1_SLOTS
	inc d
.bank_0
	ld [hl], d
	inc l
	ld b, a
	swap a
	and $f
	add HIGH(vTiles2 - vTiles0)
	ld [hli], a
	ld a, b
	swap a
	and $f0
	ld [hli], a
; its place in wWildLateTiles
	ld a, c
	swap a
	ld b, a
	and $f0
	ld e, a
	ld a, b
	and $f
	add HIGH(wWildLateTiles)
	assert LOW(wWildLateTiles) == 0
	ld d, a
	ld hl, wWildTileBuffer
	ld b, TILE_SIZE
.copy_loop
	ld a, [hli]
	ld [de], a
	inc e
	dec b
	jr nz, .copy_loop
	pop bc
	inc c
.next
	pop hl
	inc hl
	ld a, [wWildNumLateSlots]
	add LOW(wWildLateSlots)
	cp l
	jr nz, .loop
	ld a, c
	ld [wWildNumLateSlots], a
	pop af
	ldh [rWBK], a
	ret

WildMarkMixSlots:
; Mark the slots that wWildMixTier can use, and count the tiles that aren't there in wWildMixMissing.
	xor a
	ld [wWildMixMissing], a
	ld [wWildMixPair], a
	ld a, BANK(wWildNumMixPairs)
	ldh [rWBK], a
	ld a, [wWildNumMixPairs]
	and a
	ret z
	call WildFindMixSlots
.loop
	ld a, BANK(wWildNumMixPairs)
	ldh [rWBK], a
	ld a, [wWildNumMixPairs]
	ld hl, wWildMixPair
	cp [hl]
	ret z
	call WildGetMixShapes
	assert BANK(wWildMixKeyTiles) == BANK(wWildSlotMarks)
	ld hl, wWildMixSlots
	ld c, NUM_WILDS_MIX_SHAPES
	ld d, HIGH(wWildSlotMarks)
	assert LOW(wWildSlotMarks) == 0
.shape_loop
	ld a, [hli]
	and a
	jr z, .next
	ld e, a
	inc a
	jr z, .missing
	ld a, 1
	ld [de], a
	jr .next
.missing
	ld a, [wWildMixMissing]
	inc a
	jr z, .next ; there are too many anyway
	ld [wWildMixMissing], a
.next
	dec c
	jr nz, .shape_loop
	ld hl, wWildMixPair
	inc [hl]
	jr .loop

WildKeepGroundSlots:
; The mixed blocks also have tiles with only one ground. Mark their slots.
	ld a, BANK(wWildNumMixKeys)
	ldh [rWBK], a
	ld a, [wWildNumMixKeys]
	and a
	ret z
	ld c, a
.loop
	dec c
	ld h, HIGH(wWildMixKeyAttributes)
	ld l, c
	ld a, [hl]
	cp WILDS_GROUND_KEY
	jr c, .next
	call WildGetGroundSlot
	ld a, [de]
	ld e, a
	ld d, HIGH(wWildSlotMarks)
	ld a, BANK(wWildSlotMarks)
	ldh [rWBK], a
	ld a, 1
	ld [de], a
.next
	inc c
	dec c
	jr nz, .loop
	ret

WildGetGroundSlot:
; For the key in entry l of wWildMixKeyAttributes, whose value is a, point de to the entry in wWildTileSlots of
; the tile, and turn on its bank. Return the second byte of the tile in b. Preserves c.
	ld h, HIGH(wWildMixKeyTiles)
	ld l, [hl]
WildGetGroundTile:
; Likewise, for tile l of the ground that has the key a.
	sub WILDS_GROUND_KEY
	add a
	add a
	add l
	add a
	add LOW(WildMixGroundTiles)
	ld l, a
	adc HIGH(WildMixGroundTiles)
	sub l
	ld h, a
	wild_tile_slot
	ld a, BANK(wWildTileSlots)
	ldh [rWBK], a
	ret

WildDrawMixes::
; The other tiles have their slots now. Find some for the gradients, and fill wWildSkinTiles and
; wWildSkinAttributes for the mixed blocks.
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildNumMixes)
	ldh [rWBK], a
	ld hl, wWildNumMixes
	ld a, [hl]
	ld hl, wWildMixesShown
	or [hl]
	ld [wWildMixesChanged], a
	ld a, [wWildNumMixes]
	ld [hl], a
	and a
	jp z, .done

	call .GrantGroundSlots
; Which tier fits? WildKeepMixSlots may have been there for the first one.
	ld a, [wWildMixTier]
	inc a
	jr nz, .count
.tier_loop
	ld [wWildMixTier], a
	call WildForgetMixMarks
	call WildMarkMixSlots
	call WildKeepScreenSlots
.count
	call .CountFree
	ld a, [wWildMixMissing]
	ld b, a
	ld a, c
	cp b
	jr nc, .got_tier
	ld a, [wWildMixTier]
	inc a
	cp NUM_WILDS_MIX_TIERS
	jr nz, .tier_loop
	call WildForgetKeptShapes
	ld a, 1
	jr c, .tier_loop
.got_tier
	ld a, BANK(wWildMixNewTier)
	ldh [rWBK], a
	ld hl, wWildMixNewTier
	ld a, [wWildMixTier]
	cp [hl]
	jr c, .not_higher
	ld [hl], a
.not_higher
	ld a, [wWildNextDirection]
	bit WILD_NEXT_SHARED_F, a
	jr nz, .old_tier_done
	ld a, [hl]
	ld [wWildMixOldTier], a
.old_tier_done

	xor a
	ld [wWildMixPair], a
	ld a, 1
	ld [wWildNextLowSlot], a
.pair_loop
	ld a, BANK(wWildNumMixPairs)
	ldh [rWBK], a
	ld a, [wWildNumMixPairs]
	ld hl, wWildMixPair
	cp [hl]
	jr z, .pairs_done
	call WildGetMixShapes
	call .NewShapes
	ld hl, wWildMixPair
	inc [hl]
	jr .pair_loop

.pairs_done
	call .TranslateKeys
	call .TranslateGrounds
	call .FillSkins
.done
	pop af
	ldh [rWBK], a
	ret

.GrantGroundSlots:
; Some grounds may only be in mixed blocks.
	ld a, [wWildNumMixKeys]
	ld c, a
.grant_loop
	dec c
	ld a, BANK(wWildMixKeyAttributes)
	ldh [rWBK], a
	ld h, HIGH(wWildMixKeyAttributes)
	ld l, c
	ld a, [hl]
	cp WILDS_GROUND_KEY
	jr c, .granted
	call WildGetGroundSlot
	ld a, [de]
	and a
	jr nz, .granted
	farcall WildAssignSlotFar
	jr nc, .granted
	call WildStopKeepingScreen
	jr c, .granted
	ld a, 1
	ld [wWildNextLowSlot], a
	inc c
	jr .grant_loop
.granted
	inc c
	dec c
	jr nz, .grant_loop
	ret

.CountFree:
; Return the number of slots that may be used in c.
	ld a, BANK(wWildSlotMarks)
	ldh [rWBK], a
	ld hl, wWildSlotMarks + 1
	ld c, 0
.count_loop
	ld a, [hli]
	dec a
	jr z, .not_free
	inc c
.not_free
	ld a, l
	cp WILDS_BLOCKED_SLOTS
	jr nz, .count_loop
	ret

.NewShapes:
; Find slots for the shapes of the pair that don't have one.
	ld c, 0
.shape_loop
	ld hl, wWildMixSlots
	ld b, 0
	add hl, bc
	ld a, [hl]
	inc a
	call z, .NewShape
	inc c
	ld a, c
	cp NUM_WILDS_MIX_SHAPES
	jr nz, .shape_loop
	ret

.NewShape:
	push hl
	ld a, BANK(wWildSlotMarks)
	ldh [rWBK], a
	ld a, [wWildNextLowSlot]
	ld l, a
	ld h, HIGH(wWildSlotMarks)
.find_loop
	ld a, l
	cp WILDS_BLOCKED_SLOTS
	jr z, .full
	ld a, [hl]
	and a
	jr z, .found
	inc l
	jr .find_loop
.full
	call WildStopKeepingScreen
	ld hl, wWildSlotMarks + 1
	jr nc, .find_loop
	ld a, WILDS_BLOCKED_SLOTS
	ld [wWildNextLowSlot], a
	pop hl
	ret

.found
	ld [hl], 1
	ld a, l
	ld [wWildNextLowSlot], a
	pop hl
	ld [hl], a
	push bc
	push af
	ld b, a
	ld a, BANK(wWildMixTable)
	ldh [rWBK], a
	ld l, c
	ld a, [wWildMixPair]
	call WildGetMixTableEntry
	ld [hl], b
; de = the value for wWildSlotTiles
	ld a, [wWildMixPair]
	add a
	add a
	add LOW(wWildMixLooks)
	ld l, a
	adc HIGH(wWildMixLooks)
	sub l
	ld h, a
	ld a, [hli]
	ld e, a
	ld a, c
	add a
	or [hl]
	or 1 << WILDS_MIXED_TILE_F
	ld d, a
	pop af
	; fallthrough

.SetSlot:
; Like WildSetSlot in engine/tilesets/wilds_tiles.asm, for the mixed tile de.
	ld l, a
	ld a, BANK(wWildSlotTiles)
	ldh [rWBK], a
	ld h, HIGH(wWildSlotTiles)
	assert LOW(wWildSlotTiles) == 0
	ld c, [hl]
	ld [hl], e
	inc h
	ld b, [hl]
	ld [hl], d
	ld e, l
	ld hl, wWildSlotQueueLength
	ld a, [hl]
	inc [hl]
	ld h, HIGH(wWildSlotQueue)
	ld l, a
	assert LOW(wWildSlotQueue) == 0 && BANK(wWildSlotQueue) == BANK(wWildSlotTiles)
	ld [hl], e
; The old tile isn't there anymore.
	bit WILDS_MIXED_TILE_F, b
	jr nz, .old_tile_done
	ld a, BANK(wWildTileSlots)
	ldh [rWBK], a
	ld hl, wWildTileSlots
	add hl, bc
	ld a, [hl]
	cp e
	jr nz, .old_tile_done
	ld [hl], 0
.old_tile_done
	pop bc
	ret

.TranslateKeys:
; Replace the keys of all pairs with the tile and its attributes.
	ld a, BANK(wWildMixKeyAttributes)
	ldh [rWBK], a
	ld a, [wWildNumMixKeys]
	ld c, a
.key_loop
	dec c
	ld h, HIGH(wWildMixKeyAttributes)
	ld l, c
	ld a, [hl]
	sub WILDS_MIX_KEY
	cp NUM_WILDS_AREA_PAIRS
	jr nc, .next_key
	ld [wWildMixPair], a
	ld b, a
	dec h
	ld a, [hl]
	call WildGetTierShape
	ld e, a
; as in WildGetMixTableEntry
	ld a, b
	rrca
	rrca
	ld h, a
	and %11000000
	or e
	ld l, a
	ld a, h
	and %00111111
	add HIGH(wWildMixTable)
	ld h, a
	ld a, BANK(wWildMixTable)
	ldh [rWBK], a
	ld b, [hl]
	ld a, BANK(wWildMixKeyAttributes)
	ldh [rWBK], a
	ld a, e
	inc b
	jr z, .no_slot
	dec b
	cp FIRST_DENSE_MIX_SHAPE
	ld a, [wWildMixPair]
	ld d, a
	ld a, 0
	adc 0 ; 1 if there's more of the first ground
	xor 1
	sla d
	sla d
	add d
	add LOW(wWildMixLooks + 2)
	ld l, a
	adc HIGH(wWildMixLooks + 2)
	sub l
	ld h, a
	ld a, b
	ld b, [hl]
	wild_slot_tile
	ld h, HIGH(wWildMixKeyTiles)
	ld l, c
	ld [hl], e
	inc h
	ld [hl], d
.next_key
	inc c
	dec c
	jr nz, .key_loop
	ret

.no_slot
; There's no room at all. Use the ground that there's more of, later.
	ld e, a
	ld a, [wWildMixPair]
	add LOW(wWildMixPairs)
	ld l, a
	ld h, HIGH(wWildMixPairs)
	assert HIGH(wWildMixPairs) == HIGH(wWildMixPairs + NUM_WILDS_AREA_PAIRS - 1)
	ld a, e
	cp FIRST_DENSE_MIX_SHAPE
	ld a, [hl]
	jr nc, .dense
	swap a
.dense
	and %1111
	add WILDS_GROUND_KEY
	ld h, HIGH(wWildMixKeyAttributes)
	ld l, c
	ld [hl], a
	dec h
	ld [hl], 0
	jr .next_key

.TranslateGrounds:
; Likewise, for the tiles with only one ground.
	ld a, [wWildNumMixKeys]
	ld c, a
.ground_loop
	dec c
	ld a, BANK(wWildMixKeyAttributes)
	ldh [rWBK], a
	ld h, HIGH(wWildMixKeyAttributes)
	ld l, c
	ld a, [hl]
	and %11110000
	cp WILDS_GROUND_KEY
	ld a, [hl]
	jr nz, .next_ground
	call WildGetGroundSlot
	ld a, [de]
	wild_slot_tile
	ld a, BANK(wWildMixKeyAttributes)
	ldh [rWBK], a
	ld h, HIGH(wWildMixKeyTiles)
	ld l, c
	ld [hl], e
	inc h
	ld [hl], d
.next_ground
	inc c
	dec c
	jr nz, .ground_loop
	ret

.FillSkins:
	ld c, 0
.skin_loop
	ld a, BANK(wWildMixCodes)
	ldh [rWBK], a
	ld a, [wWildNumMixes]
	cp c
	ret z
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
; Collect them in WRAM0.
	ld hl, wWildNextStack
	ld b, HIGH(wWildMixKeyTiles)
	call .Translate
	ld a, e
	sub METATILE_WIDTH * METATILE_WIDTH
	ld e, a
	inc b
	call .Translate

	pop bc
	ld a, b
	cp NUM_WILDS_LOADED_SKINS
	jr c, .got_place
	xor a ; that of the first skin, which isn't used
.got_place
	push bc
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
	ld a, b
	cp NUM_WILDS_LOADED_SKINS
	call nc, WildMoveSpareSkin
	pop bc
	inc c
	jp .skin_loop

.Translate:
; Look up 16 keys from de in page b.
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

WildForgetMixMarks:
; Remove the marks of slots with mixed tiles.
	ld hl, wWildSlotTiles + $100
.forget_loop
	ld a, BANK(wWildSlotTiles)
	ldh [rWBK], a
.forget_next
	inc l
	ld a, l
	cp WILDS_BLOCKED_SLOTS
	ret z
	bit WILDS_MIXED_TILE_F, [hl]
	jr z, .forget_next
	ld a, BANK(wWildSlotMarks)
	ldh [rWBK], a
	ld d, HIGH(wWildSlotMarks)
	ld e, l
	xor a
	ld [de], a
	jr .forget_loop

WildDrawMixedTile::
; Draw the tile with the value in wWildMixTile, as in wWildSlotTiles, to wWildTileBuffer.
	ld a, [wWildMixTile]
	ld l, a
	ld a, [wWildMixTile + 1]
	ld h, a
	rrca
	and NUM_WILDS_MIX_SHAPES | $f
	ld e, a ; shape
; Tiles without an extra palette are for only one of the grounds.
	ld a, h
	and 1
	ld h, a
	ld a, e
	cp FIRST_DENSE_MIX_SHAPE
	jr c, .got_look
	ld a, l
	sub LOW(WILDS_FIRST_SPLIT_MIX)
	ld a, h
	sbc HIGH(WILDS_FIRST_SPLIT_MIX)
	jr c, .got_look
	ld bc, NUM_WILDS_MIX_PAIRS
	add hl, bc
.got_look
	add hl, hl
	ld bc, WildMixTextures
	add hl, bc
	push de
	ld a, [hli]
	push af
	ld a, [hl]
	call .GetTexture
	ld b, d
	ld c, e
	pop af
	call .GetTexture
	pop hl ; l = shape
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	push de
	ld de, WildMixMasks
	add hl, de
	pop de
FOR n, TILE_SIZE / 2
	ld a, [hli]
	ld [wWildMixSlots + n], a
ENDR
	wait_for_tile
; de = first ground, bc = second ground
FOR n, TILE_SIZE / 2
	ld a, [wWildMixSlots + n]
	ld h, a
	FOR m, 2
		ld a, [bc]
		inc c
		ld l, a
		ld a, [de]
		xor l
		and h
		ld l, a
		ld a, [de]
		inc e
		xor l
		ld [wWildTileBuffer + n * 2 + m], a
	ENDR
ENDR
	ret

.GetTexture:
; Point de to tile a.
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, WildMixTextureTiles
	add hl, de
	ld d, h
	ld e, l
	ret

