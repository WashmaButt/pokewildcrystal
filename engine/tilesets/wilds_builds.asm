; Shows what the player has built (see engine/overworld/wildbuild.asm).
;
; A piece is half as wide and as high as a block, so the blocks with pieces get a skin of their own:
; a copy of what WildChooseSkins has loaded for the block, with the tiles of the pieces in place of
; some of its own. The same combinations share one. The tiles come from the skins from
; WILDS_BUILD_SKINS up, which are loaded like any others.
;
; In wWildSkinList, these copies have the ID of the original. As wWildSkinIndexes doesn't point back
; to them, they count as free when the next area is loaded. The upper bits of wWildSkinMarks tell
; which of the block's cells are solid (see GetCoordTileCollision).

; bits of BUILD_LOOK_FENCE
	const_def
	const FENCE_LEFT_F  ; 0
	const FENCE_RIGHT_F ; 1
	const FENCE_UP_F    ; 2
	const FENCE_DOWN_F  ; 3

DEF BUILD_COPY_KEY_LENGTH EQU 5 ; the skin's index, then the looks of the four cells

WildUseBuildSkins:
; Load the skins of the pieces in the area. Return carry if there are too many.
	ld a, [wWildBuildFlags]
	bit WILD_BUILD_SHOWN_F, a
	ret z ; carry isn't set
	ld c, NUM_BUILD_SKINS
.loop
	ld a, BANK(wWildBuildSkins)
	ldh [rWBK], a
	ld b, HIGH(wWildBuildSkins)
	ld a, c
	add LOW(wWildBuildSkins)
	ld l, a
	ld h, b
	ld a, [hl]
	and a
	jr z, .next
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	push hl
	ld a, c
	add LOW(WILDS_BUILD_SKINS - 1)
	ld e, a
	ld d, HIGH(wWildSkinIndexes + $100)
	assert HIGH(WILDS_BUILD_SKINS) == 1 && HIGH(WILDS_BUILD_SKINS + NUM_BUILD_SKINS - 1) == 1
	call WildUseSkin
	pop hl
	jr c, .full
	ld b, a
	ld a, BANK(wWildBuildSkins)
	ldh [rWBK], a
	ld [hl], b
.next
	dec c
	jr nz, .loop
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	and a
	ret

.full
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	scf
	ret

WildShowBuilds:
; Make the skins for the blocks with pieces. The other skins and all tiles have been loaded.
	ld a, [wWildBuildFlags]
	bit WILD_BUILD_SHOWN_F, a
	ret z
	xor a
	ld [wWildBuildNumCopies], a
	ld a, 1
	ld [wWildNextSkin], a
	ld hl, wWildBuildGrid + 2 * WILD_BUILD_GRID_WIDTH + 2 ; the first block is outside of the border
	ld de, wWildBlockSkins
	ld b, WILDS_BUFFER_SIZE
.row
	ld c, WILDS_BUFFER_SIZE
.column
	ld a, BANK(wWildBuildGrid)
	ldh [rWBK], a
; any pieces in this block?
	push hl
	ld a, [hli]
	or [hl]
	set 6, l
	assert WILD_BUILD_GRID_WIDTH == 1 << 6
	or [hl]
	dec l
	or [hl]
	pop hl
	jr z, .next
	push bc
	push de
	push hl
	call .Block
	pop hl
	pop de
	pop bc
.next
	inc l
	inc l
	inc de
	dec c
	jr nz, .column
	ld a, l
	sub WILDS_BUFFER_SIZE * 2
	add 2 * WILD_BUILD_GRID_WIDTH
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	dec b
	jr nz, .row
	ret

.Block:
; Choose a skin for the block whose skin is at de, and whose first cell in the grid is hl.
	push de
	ld a, [de]
	ld de, wWildTileBuffer
	ld [de], a
	inc e
	call .GetLook
	inc l
	call .GetLook
	set 6, l
	dec l
	call .GetLook
	inc l
	call .GetLook
	call WildFindBuildCopy
	jr c, .got_copy
	call WildAddBuildCopy
	jr c, .got_copy
; no room
	ld hl, wWildBuildFlags
	set WILD_BUILD_FAILED_F, [hl]
	pop de
	ret

.got_copy
	pop de
	ld [de], a
	ret

.GetLook:
; Write the look of the cell at hl to de.
	ld a, [hl]
	cp FIRST_BUILD_PART
	jr nc, .HousePart
	cp BUILD_GATE
	jr z, .gate
	cp BUILD_FENCE
	jr nz, .got_look
	ld b, BUILD_LOOK_FENCE
	push hl
	dec l
	call .IsFence
	jr nz, .no_left
	set FENCE_LEFT_F, b
.no_left
	inc l
	inc l
	call .IsFence
	jr nz, .no_right
	set FENCE_RIGHT_F, b
.no_right
	dec l
	push de
	ld de, -WILD_BUILD_GRID_WIDTH
	add hl, de
	call .IsFence
	jr nz, .no_up
	set FENCE_UP_F, b
.no_up
	ld de, 2 * WILD_BUILD_GRID_WIDTH
	add hl, de
	pop de
	call .IsFence
	jr nz, .no_down
	set FENCE_DOWN_F, b
.no_down
	pop hl
	ld a, b
.got_look
	ld [de], a
	inc e
	ret

.gate:
; It belongs to a fence that goes up and down if there's one above or below, but none on the sides.
	push hl
	ld b, BUILD_GATE
	dec l
	call .IsFence
	jr z, .got_gate
	inc l
	inc l
	call .IsFence
	jr z, .got_gate
	dec l
	push de
	ld de, -WILD_BUILD_GRID_WIDTH
	add hl, de
	call .IsFence
	jr z, .side_gate
	ld de, 2 * WILD_BUILD_GRID_WIDTH
	add hl, de
	call .IsFence
	jr nz, .got_side
.side_gate
	ld b, BUILD_LOOK_SIDE_GATE
.got_side
	pop de
.got_gate
	pop hl
	ld a, b
	jr .got_look

.IsFence:
	ld a, [hl]
	cp BUILD_FENCE
	ret z
	cp BUILD_GATE
	ret

.HousePart:
; Write the look of the part of a house at hl. Its edges depend on what else is there in the same style:
; roofs belong together, and so do walls, windows and doors.
	push hl
	push de
	sub FIRST_BUILD_PART
	ld b, BUILD_LOOK_HOUSE
.style_loop
	cp NUM_HOUSE_PARTS
	jr c, .got_style
	sub NUM_HOUSE_PARTS
	ld c, a
	ld a, b
	add NUM_HOUSE_LOOKS
	ld b, a
	ld a, c
	jr .style_loop

.got_style
	ld c, a ; BUILD_* - FIRST_BUILD_PART
; d = first part that it's connected to, e = how many there are
	ld a, [hl]
	ld d, a
	ld e, 1
	ld a, c
	and a
	assert BUILD_ROOF == FIRST_BUILD_PART
	jr z, .got_parts
	ld a, d
	sub c
	inc a
	ld d, a
	ld e, NUM_HOUSE_PARTS - 1
.got_parts
	push bc
	ld b, 0
	dec l
	call .IsConnected
	jr nc, .no_left_part
	set FENCE_LEFT_F, b
.no_left_part
	inc l
	inc l
	call .IsConnected
	jr nc, .no_right_part
	set FENCE_RIGHT_F, b
.no_right_part
	dec l
	push hl
	ld a, l
	sub WILD_BUILD_GRID_WIDTH
	ld l, a
	jr nc, .no_carry_up
	dec h
.no_carry_up
	call .IsConnected
	jr nc, .no_part_above
	set FENCE_UP_F, b
.no_part_above
	pop hl
	ld a, l
	add WILD_BUILD_GRID_WIDTH
	ld l, a
	jr nc, .no_carry_down
	inc h
.no_carry_down
	call .IsConnected
	jr nc, .no_part_below
	set FENCE_DOWN_F, b
.no_part_below
	ld d, b ; mask
	pop bc
	ld a, c
	and a
	ld a, d
	assert HOUSE_LOOK_ROOF == 0
	jr z, .got_part_look
	dec c
	add HOUSE_LOOK_WALL
	assert BUILD_WALL == BUILD_ROOF + 1
	inc c
	dec c
	jr z, .got_part_look
	dec c
	ld a, HOUSE_LOOK_DOOR
	assert BUILD_WINDOW == BUILD_WALL + 1 && BUILD_DOOR == BUILD_WINDOW + 1
	jr nz, .got_part_look
	ld a, d
	srl a
	srl a
	assert FENCE_UP_F == 2 && FENCE_DOWN_F == 3
	add HOUSE_LOOK_WINDOW
.got_part_look
	add b
	pop de
	pop hl
	ld [de], a
	inc e
	ret

.IsConnected:
	ld a, [hl]
	sub d
	cp e
	ret

WildFindBuildCopy:
; Return carry and the index of the copy with the key in wWildTileBuffer in a, if there's one.
	ld hl, wWildBuildCopies
	ld a, [wWildBuildNumCopies]
	and a
	ret z ; carry isn't set
	ld b, a
.loop
	push hl
	ld de, wWildTileBuffer
	ld c, BUILD_COPY_KEY_LENGTH
.compare
	ld a, [de]
	cp [hl]
	jr nz, .next
	inc e
	inc hl
	dec c
	jr nz, .compare
	ld a, [hl]
	pop hl
	scf
	ret

.next
	pop hl
	ld de, BUILD_COPY_KEY_LENGTH + 1
	add hl, de
	dec b
	jr nz, .loop
	and a
	ret

WildAddBuildCopy:
; Make a skin for the key in wWildTileBuffer. Return carry and its index in a, or no carry if there's
; no room.
	ld a, [wWildNextSkin]
	ld c, a
.find_loop
	ld a, c
	cp NUM_WILDS_LOADED_SKINS
	ret nc
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	ld b, HIGH(wWildSkinMarks)
	assert LOW(wWildSkinMarks) == 0
	ld a, [bc]
	and a
	jr nz, .taken
	call WildGetSkinIndex
	jr nz, .found
.taken
	inc c
	jr .find_loop

.found
	ld a, c
	ld [wWildSkin], a
	inc a
	ld [wWildNextSkin], a

; Add it to the list.
	ld a, BANK(wWildBuildCopies)
	ldh [rWBK], a
	ld hl, wWildBuildNumCopies
	ld a, [hl]
	inc [hl]
	ld hl, wWildBuildCopies
	push bc
	ld bc, BUILD_COPY_KEY_LENGTH + 1
	call AddNTimes
	ld de, wWildTileBuffer
	ld c, BUILD_COPY_KEY_LENGTH
.key_loop
	ld a, [de]
	inc e
	ld [hli], a
	dec c
	jr nz, .key_loop
	pop bc
	ld [hl], c

; It has the ID of the original.
	ld a, BANK(wWildSkinList)
	ldh [rWBK], a
	ld h, HIGH(wWildSkinList)
	assert LOW(wWildSkinList) == 0
	ld b, h
	ld a, [wWildTileBuffer]
	ld l, a
	ld a, [hl]
	ld [bc], a
	inc h
	inc b
	ld a, [hl]
	ld [bc], a

; and its tiles and attributes
	ld a, [wWildTileBuffer]
	call WildGetLoadedSkin
	ld d, h
	ld e, l
	ld a, c
	call WildGetLoadedSkin
	ld c, WILDS_SKIN_SIZE / 2
.copy_loop
	ld a, BANK(wWildSkinTiles)
	ldh [rWBK], a
	ld a, [de]
	ld [hl], a
	assert BANK(wWildSkinTiles) == BANK(wWildSkinAttributes) + 1
	assert wWildSkinTiles == wWildSkinAttributes
	ld a, BANK(wWildSkinAttributes)
	ldh [rWBK], a
	ld a, [de]
	ld [hli], a
	inc de
	dec c
	jr nz, .copy_loop

; Put the pieces on it.
	ld de, wWildTileBuffer + 1
	ld bc, 0 ; b = marks, c = cell
.cell_loop
	ld a, [de]
	and a
	jr z, .next_cell
	call .Piece
.next_cell
	inc e
	inc c
	ld a, c
	cp 4
	jr nz, .cell_loop
	ld a, b
	or 1 << WILD_SKIN_USED_F
	ld b, a
	ld a, BANK(wWildSkinMarks)
	ldh [rWBK], a
	ld h, HIGH(wWildSkinMarks)
	ld a, [wWildSkin]
	ld l, a
	ld [hl], b
	scf
	ret

.Piece:
; Put the piece with look a in cell c. If it's solid, set the bit in b.
	cp BUILD_LOOK_HOUSE
	jp nc, .HouseLook
	push de
	ld d, a
	cp BUILD_LOOK_SIDE_GATE
	ld a, BUILD_GATE
	jr z, .got_kind
	ld a, d
	and BUILD_LOOK_FENCE
	ld a, d
	jr z, .got_kind
	ld a, BUILD_FENCE
.got_kind
	ld e, a
	push de
	ld d, 0
	ld hl, WildBuildIsSolid - 1
	add hl, de
	ld a, [hl]
	and a
	jr z, .not_solid
	ld a, c
	add 4
	ld e, a
	ld hl, WildBuildCellBits - 4
	add hl, de
	ld a, [hl]
	or b
	ld b, a
.not_solid
	pop de
.got_look
; d = look, e = its place in wWildBuildSkins
	push bc

; hl = the skin with its tiles
	ld a, BANK(wWildBuildSkins)
	ldh [rWBK], a
	ld a, e
	add LOW(wWildBuildSkins)
	ld l, a
	ld h, HIGH(wWildBuildSkins)
	ld a, [hl]
	call WildGetLoadedSkin
	push hl

; b = place of the cell's first tile
	ld b, 0
	ld hl, WildBuildCellPlaces
	add hl, bc
	ld b, [hl]
	pop hl
	ld c, 0
.tile_loop
	push hl
	push bc
	call WildGetPieceTile ; in a
	add l
	ld l, a ; it doesn't cross a multiple of 16
; b = place in the block
	push hl
	ld hl, WildBuildTilePlaces
	ld a, b
	ld b, 0
	add hl, bc
	add [hl]
	ld c, a
	ld a, [wWildSkin]
	call WildGetLoadedSkin
	add hl, bc
	ld b, h
	ld c, l
	pop hl
; from hl to bc
	ld a, BANK(wWildSkinTiles)
	ldh [rWBK], a
	ld a, [hl]
	ld [bc], a
	ld a, BANK(wWildSkinAttributes)
	ldh [rWBK], a
	ld a, [hl]
	ld h, a
	and BG_PALETTE
	cp PAL_BG_RED
	jr nz, .got_attribute
	bit 7, d
	assert BUILD_LOOK_HOUSE == 1 << 7
	jr nz, .red_house
; It has the palette of the ground, so that they have the same background.
	ld a, [bc]
	and BG_PALETTE
	push bc
	ld c, a
	ld a, [wWildVolcanoColors]
	bit WILD_VOLCANO_LAVA_F, a
	ld a, c
	jr z, .no_lava
	add 8
.no_lava
	ld c, a
	ld b, 0
	ld a, h
	ld hl, WildBuildPalettes
	add hl, bc
	and ~BG_PALETTE
	or [hl]
	ld h, a
	pop bc
	jr .got_attribute

.red_house
; It stays red, but not near lava.
	ld a, [wWildVolcanoColors]
	bit WILD_VOLCANO_LAVA_F, a
	jr z, .got_attribute
	ld a, h
	and ~BG_PALETTE
	or PAL_BG_BROWN
	ld h, a
.got_attribute
	call WildIsGateLook
	ld a, h
	jr nz, .not_gate
	set BUILD_GATE_F, a
.not_gate
	ld [bc], a
	pop bc
	pop hl
	inc c
	ld a, c
	cp 4
	jr nz, .tile_loop
	pop bc
	pop de
	ret

.HouseLook:
; Likewise for the part of a house with look a.
	push de
	sub BUILD_LOOK_HOUSE
	ld e, 1 + NUM_BUILDS
.style_loop
	cp NUM_HOUSE_LOOKS
	jr c, .got_style
	sub NUM_HOUSE_LOOKS
	inc e
	inc e
	inc e
	assert HOUSE_STYLE_SKINS == 3
	jr .style_loop

.got_style
	ld d, a
	push de
	ld a, c
	add 4
	ld e, a
	ld d, 0
	ld hl, WildBuildCellBits - 4
	add hl, de
	pop de
	ld a, [hl]
	or b
	ld b, a
	ld a, d
	cp HOUSE_LOOK_WALL
	jr c, .got_skin
	inc e
	cp HOUSE_LOOK_WINDOW
	jr c, .got_skin
	inc e
.got_skin
	set 7, d
	jp .got_look

WildGetPieceTile:
; Return the place of tile c (0 to 3) of look d in its skin in a. Preserves bc, de and hl. For a house, d
; is BUILD_LOOK_HOUSE + HOUSE_LOOK_*.
	bit 7, d
	jr z, .not_house
	ld a, d
	and ~BUILD_LOOK_HOUSE
	cp HOUSE_LOOK_DOOR
	jr z, .door
	cp HOUSE_LOOK_WINDOW
	jr c, .four_of_each
; There are two of each: bit 0 is for the neighbor above or below.
	push bc
	sub HOUSE_LOOK_WINDOW
	bit 1, c
	jr z, .upper_half
	srl a
.upper_half
	and 1
	sla c
	or c
	pop bc
	ret

.door
	ld a, c
	add 8
	ret

.not_house
	bit 6, d
	assert BUILD_LOOK_FENCE == 1 << 6
	jr nz, .four_of_each
	ld a, d
	cp BUILD_LOOK_SIDE_GATE
	ld a, c
	ret nz
	add 4
	ret

.four_of_each
; There are four of each: bit 0 is for the neighbor on that side, bit 1 for the one above or below.
	push bc
	ld a, d
	bit 1, c
	jr z, .upper
	srl a
	assert FENCE_DOWN_F == FENCE_UP_F + 1
.upper
	srl a
	and %10
	ld b, a
	ld a, d
	bit 0, c
	jr z, .left
	srl a
	assert FENCE_RIGHT_F == FENCE_LEFT_F + 1
.left
	and 1
	or b
	ld b, a
	ld a, c
	add a
	add a
	or b
	pop bc
	ret

WildIsGateLook:
; Return z if only the player can go through a piece with look d, as for WildGetPieceTile. Preserves the
; other registers.
	ld a, d
	cp BUILD_GATE
	ret z
	cp BUILD_LOOK_SIDE_GATE
	ret z
	cp BUILD_LOOK_HOUSE + HOUSE_LOOK_DOOR
	ret

WildGetLoadedSkin:
; Point hl to the tiles or attributes of the skin at index a. Preserves the other registers.
	swap a
	ld h, a
	and $f0
	ld l, a
	ld a, h
	and $f
	add HIGH(wWildSkinTiles)
	ld h, a
	assert LOW(wWildSkinTiles) == 0
	ret

WildBuildCellBits: ; for wWildSkinMarks
	db 1 << 4, 1 << 5, 1 << 6, 1 << 7

WildBuildCellPlaces: ; first tile of each cell in the block
	db 0, 2, 8, 10

WildBuildTilePlaces: ; tiles of a cell
	db 0, 1, METATILE_WIDTH, METATILE_WIDTH + 1

WildBuildIsSolid:
	table_width 1
	db TRUE  ; BUILD_FENCE
	db TRUE  ; BUILD_GATE
	db TRUE  ; BUILD_HEDGE
	db FALSE ; BUILD_DIRT_PATH
	db FALSE ; BUILD_STONE_PATH
	db FALSE ; BUILD_WOOD_FLOOR
	assert_table_length NUM_BUILDS

WildBuildPalettes:
; what PAL_BG_RED of a piece turns into on each palette
	db PAL_BG_GRAY, PAL_BG_RED,   PAL_BG_RED,   PAL_BG_BROWN, PAL_BG_YELLOW, PAL_BG_BROWN, PAL_BG_RED,   PAL_BG_BROWN
; near lava, which needs that one
	db PAL_BG_GRAY, PAL_BG_BROWN, PAL_BG_BROWN, PAL_BG_BROWN, PAL_BG_YELLOW, PAL_BG_BROWN, PAL_BG_BROWN, PAL_BG_BROWN
