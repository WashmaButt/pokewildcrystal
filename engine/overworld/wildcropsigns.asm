; What grows in a garden can be seen: ripe trees have two berries in the color of their kind, and there's a
; card while the player stands in front of a plant (see engine/overworld/wildpopup.asm).
;
; There aren't enough palettes for all kinds at once. Some use colors that are always there. The others have to
; share WILD_BERRY_COLOR with the berry trees of the world: only the kind of the nearest tree has its color,
; and the rest look green, as in the tile.

; color 3 of PAL_OW_TREE, see WildGetBerryColor
DEF WILD_BERRY_COLOR EQU 2 << 4 | PAL_OW_TREE

WildRipeBerries:
; item; color - 1 in the upper half, and PAL_OW_*
	table_width 2
	db BERRY,        WILD_BERRY_COLOR
	db PSNCUREBERRY, WILD_BERRY_COLOR
	db PRZCUREBERRY, 1 << 4 | PAL_OW_RED
	db BITTER_BERRY, 0 << 4 | PAL_OW_RED
	db MINT_BERRY,   WILD_BERRY_COLOR
	db MYSTERYBERRY, 1 << 4 | PAL_OW_TREE ; the campfire's colors
	db ICE_BERRY,    WILD_BERRY_COLOR
	db BURNT_BERRY,  0 << 4 | PAL_OW_TREE
	db MIRACLEBERRY, WILD_BERRY_COLOR
	db GOLD_BERRY,   WILD_BERRY_COLOR
	assert_table_length NUM_WILD_CROP_KINDS

; in pixels from the tree
DEF WILD_RIPE_BERRY_X EQU 4
DEF WILD_RIPE_BERRY_Y EQU 5

WildAddRipeCrop:
; Remember the ripe crop at hl in sWildCrops, which is in block d, e. Preserves b, de and hl.
	push bc
	push de
	push hl
	ld c, [hl]
	assert WILD_CROP_CELL == 0
	ld a, [wWildOriginX]
	sub MAP_CONNECTION_PADDING_WIDTH + 1
	cpl
	inc a
	add d
	add a
	srl c
	adc 0
	ld d, a
	ld a, [wWildOriginY]
	sub MAP_CONNECTION_PADDING_WIDTH + 1
	cpl
	inc a
	add e
	add a
	srl c
	adc 0
	ld e, a
	ld bc, WILD_CROP_ITEM
	add hl, bc
	ld b, [hl]
	ld hl, WildRipeBerries
	ld c, 0
.loop
	ld a, [hli]
	cp b
	jr z, .found
	inc hl
	inc c
	ld a, c
	cp NUM_WILD_CROP_KINDS
	jr c, .loop
	jr .done

.found
	ld a, TRUE
	ld [wWildTreeBerryChanged], a ; they can need the campfire's colors
; Put bits 0 and 1 of c in d, and the others in e.
	ld a, c
	rrca
	rrca
	and %11 << 6
	or d
	ld d, a
	ld a, c
	swap a
	and %11 << 6
	or e
	ld e, a
	assert WILD_BUILD_GRID_WIDTH <= 1 << 6 && WILD_BUILD_GRID_HEIGHT <= 1 << 6 && NUM_WILD_CROP_KINDS <= 16

	ldh a, [rWBK]
	push af
	ld a, BANK(wWildRipeCropCount)
	ldh [rWBK], a
	ld hl, wWildRipeCropCount
	ld a, [hl]
	cp NUM_WILD_RIPE_CROPS
	jr nc, .full
	inc [hl]
	add a
	ld c, a
	ld b, 0
	ld hl, wWildRipeCrops
	add hl, bc
	ld a, d
	ld [hli], a
	ld [hl], e
.full
	pop af
	ldh [rWBK], a
.done
	pop hl
	pop de
	pop bc
	ret

WildLoadRipeBerryGFX::
	ld de, WildRipeBerryGFX
	ld hl, vTiles0 tile WILD_RIPE_BERRY_TILE
	lb bc, BANK(WildRipeBerryGFX), (WildRipeBerryGFX.End - WildRipeBerryGFX) / TILE_SIZE
	assert WILD_RIPE_BERRY_TILE + 3 <= WILD_CAMPFIRE_TILE
	jp Get2bpp

WildRipeBerryGFX:
INCBIN "gfx/overworld/wild_ripe_berries.2bpp"
.End

WildCheckGardens:
; Return z if the player is where gardens can be.
	ld a, [wMapTileset]
	cp TILESET_WILDS
	ret nz
	ld a, [wWildDungeonFloor]
	and a
	ret

WildDrawRipeCrops::
; Draw the berries of the ripe crops on the screen. If [wWildTreeNearby] is set, a berry tree of the world
; has WILD_BERRY_COLOR already.
	call WildCheckGardens
	ret nz
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildRipeCropCount)
	ldh [rWBK], a
	ld a, [wWildRipeCropCount]
	ld b, a
	pop af
	ldh [rWBK], a
	ld a, b
	and a
	ret z
	push bc
	lb de, 0, 0
	farcall WildGetSpritePlace
	pop bc
	ld a, [wPlayerMapX]
	cpl
	inc a
	ld h, a
	ld a, [wPlayerMapY]
	cpl
	inc a
	ld l, a
	ld a, [wWildTreeBerry]
	push af
	ld a, BANK(wWildRipeCropCount)
	ldh [rWBK], a
	pop af
	ld [wWildRipeColor], a
	ld a, h
	ld [wWildRipeOffsetX], a
	ld a, l
	ld [wWildRipeOffsetY], a
	ld a, d
	add WILD_RIPE_BERRY_X
	ld [wWildRipeOriginX], a
	ld a, e
	add WILD_RIPE_BERRY_Y
	ld [wWildRipeOriginY], a
	ld a, [wWildTreeNearby]
	and a
	jr nz, .got_color

; Which one is the nearest? The player is in column and row 4.
	ld a, -1
	ld [wWildRipeDistance], a
	ld hl, wWildRipeCrops
	push bc
.near_loop
	push bc
	call .GetCrop
	jr nc, .next_near
	ld a, c
	cp WILD_BERRY_COLOR
	jr nz, .next_near
	ld a, d
	sub 4
	jr nc, .right
	cpl
	inc a
.right
	ld d, a
	ld a, e
	sub 4
	jr nc, .below
	cpl
	inc a
.below
	add d
	ld d, a
	ld a, [wWildRipeDistance]
	cp d
	jr c, .next_near
	jr z, .next_near
	ld a, d
	ld [wWildRipeDistance], a
	ld a, b
	ld [wWildRipeNearest], a
.next_near
	pop bc
	dec b
	jr nz, .near_loop
	pop bc
	ld a, [wWildRipeDistance]
	inc a
	jr z, .got_color
	ld a, [wWildRipeNearest]
	ld hl, wWildRipeColor
	cp [hl]
	jr z, .got_color
	ld [hl], a
	ld d, a
	ld a, 1
	ldh [rWBK], a
	ld hl, wWildTreeBerry
	ld a, d
	ld [hli], a
	assert wWildTreeBerry + 1 == wWildTreeBerryChanged
	ld [hl], TRUE
	ld a, BANK(wWildRipeCropCount)
	ldh [rWBK], a

.got_color
	ld hl, wWildRipeCrops
.draw_loop
	push bc
	call .GetCrop
	jr nc, .next
	ld a, c
	cp WILD_BERRY_COLOR
	jr nz, .has_color
	ld a, [wWildRipeColor]
	cp b
	jr nz, .next
.has_color
	push hl
	ld a, d
	swap a
	and $f0
	ld hl, wWildRipeOriginX
	add [hl]
	ld d, a
	ld a, e
	swap a
	and $f0
	inc hl
	assert wWildRipeOriginX + 1 == wWildRipeOriginY
	add [hl]
	ld e, a
	ld a, 1
	ldh [rWBK], a
	push bc
	push de
	ld b, e
	ld c, d
	farcall WildIsSpriteVisible
	pop de
	pop bc
	jr nc, .hidden
	ldh a, [hUsedSpriteIndex]
	cp OAM_SIZE
	jr nc, .hidden
	ld l, a
	ld h, HIGH(wShadowOAM)
	ld a, e
	ld [hli], a
	ld a, d
	ld [hli], a
	ld a, c
	swap a
	and $f
	add WILD_RIPE_BERRY_TILE
	ld [hli], a
	ld a, c
	and $f
	ld [hli], a
	ld a, l
	ldh [hUsedSpriteIndex], a
.hidden
	ld a, BANK(wWildRipeCropCount)
	ldh [rWBK], a
	pop hl
.next
	pop bc
	dec b
	jr nz, .draw_loop
	ld a, 1
	ldh [rWBK], a
	ret

.GetCrop:
; Return the entry at hl: cell on the screen in d, e, item in b, colors in c. Point hl to the next one.
; Return no carry if it's not on the screen.
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld e, a
	push hl
	ld a, d
	and %11 << 6
	ld c, a
	ld a, e
	and %11 << 6
	srl a
	srl a
	or c
	; bits 6 and 7 are the lower ones, 4 and 5 the upper ones
	rlca
	rlca
	ld c, a
	and %11
	ld b, a
	ld a, c
	and %11 << 6
	swap a
	or b
	add a
	ld c, a
	ld b, 0
	ld hl, WildRipeBerries
	add hl, bc
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ld a, d
	and $3f
	ld hl, wWildRipeOffsetX
	add [hl]
	ld d, a
	ld a, e
	and $3f
	inc hl
	assert wWildRipeOffsetX + 1 == wWildRipeOffsetY
	add [hl]
	ld e, a
	pop hl
	inc a
	cp SCREEN_HEIGHT / 2 + 2
	ret nc
	ld a, d
	inc a
	cp SCREEN_WIDTH / 2 + 2
	ret

WildGetFacingCropCard::
; If something grows in front of the player, return carry, its item in b, and in c how it's shown by
; WildUpdatePopUp: WILD_POPUP_CROP plus the days until it's ripe.
	call WildCheckGardens
	jr nz, .no
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr z, .no
	call WildFindFacingCrop
	jr nc, .close
	call WildIsCropRipe
	ld c, WILD_POPUP_CROP
	jr c, .got_days
	push hl
	ld de, WILD_CROP_DAY
	add hl, de
	ld d, [hl]
	pop hl
	ld a, [wCurDay]
	sub d
	jr nc, .got_age
	add 20 * 7
.got_age
	cpl
	inc a
	add WILD_POPUP_CROP + WILD_CROP_DAYS
	ld c, a
.got_days
	ld de, WILD_CROP_ITEM
	add hl, de
	ld b, [hl]
	call CloseSRAM
	scf
	ret

.close
	call CloseSRAM
.no
	and a
	ret
