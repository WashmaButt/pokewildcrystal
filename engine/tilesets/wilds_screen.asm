; The tiles and attributes of the screen, and the tilesets of the other generated places
; (see engine/tilesets/wilds_tiles.asm)

_LoadTilesetGFX::
; Copy all tiles of wMapTileset to VRAM. The LCD is off.
	ld a, [wMapTileset]
	cp TILESET_WILDS
	jr nz, .not_wilds
	jp WildReloadTiles

.not_wilds
	ld hl, wTilesetAddress
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wTilesetBank]
	ld e, a

	ldh a, [rWBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rWBK], a

	ld a, e
	ld de, wDecompressScratch
	call FarDecompress

	ld hl, wDecompressScratch
	ld de, vTiles2
	ld bc, $60 tiles
	call CopyBytes

	ldh a, [rVBK]
	push af
	ld a, BANK(vTiles5)
	ldh [rVBK], a

	ld hl, wDecompressScratch + $60 tiles
	ld de, vTiles5
	ld bc, $80 tiles ; few tilesets have more than $60 here
	call CopyBytes

	pop af
	ldh [rVBK], a

	pop af
	ldh [rWBK], a

; These tilesets support dynamic per-mapgroup roof tiles.
	ld a, [wMapTileset]
	cp TILESET_JOHTO
	jr z, .load_roof
	cp TILESET_JOHTO_MODERN
	jr z, .load_roof
	cp TILESET_BATTLE_TOWER_OUTSIDE
	ret nz
.load_roof
	farcall LoadMapGroupRoof
	ret

WildReloadTiles:
; Copy the tiles of all slots.
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildSlotQueue)
	ldh [rWBK], a
	ld hl, wWildSlotQueue
	ld a, 1
.loop
	ld [hli], a
	inc a
	jr nz, .loop
	dec a
	ld [wWildSlotQueueLength], a
	farcall WildCopyQueuedTiles
	pop af
	ldh [rWBK], a
	ret

LoadConnectedMapTileset::
; When the player goes from the sky to the pavilion of Mew or back, to another kind of islands, or
; from one biome of the underground to another, replace the tiles while the LCD is on. Only tiles that are the same in both
; are visible then.
	ld hl, wTilesetAddress
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ld a, [wTilesetBank]
	ld b, a
	push bc
	push de
	call LoadMapTileset
	pop de
	pop bc
	ld a, [wTilesetBank]
	cp b
	jr nz, .changed
	ld hl, wTilesetAddress
	ld a, [hli]
	cp e
	jr nz, .changed
	ld a, [hl]
	cp d
	ret z
.changed
	ld a, [wMapTileset]
	cp TILESET_WILDS_SKY
	jr z, .replace
	assert TILESET_WILDS_SKY_MAGNET == TILESET_WILDS_SKY_JUNGLE + 1
	assert TILESET_WILDS_SKY_ICE == TILESET_WILDS_SKY_MAGNET + 1
	assert TILESET_WILDS_SKY_STORM == TILESET_WILDS_SKY_ICE + 1
	assert TILESET_WILDS_SKY_FIRE == TILESET_WILDS_SKY_STORM + 1
	assert TILESET_WILDS_SKY_SHRINE_ICE == TILESET_WILDS_SKY_FIRE + 1
	assert TILESET_WILDS_SKY_FOG == TILESET_WILDS_SKY_SHRINE_ICE + NUM_WILD_SKY_SHRINES
	assert TILESET_WILDS_UG_ROCK == TILESET_WILDS_SKY_FOG + 1
	cp TILESET_WILDS_SKY_JUNGLE
	jr nc, .replace
	cp TILESET_WILDS_PAVILION
	ret nz
.replace
	ld hl, wTilesetAddress
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wTilesetBank]
	ld e, a
	ldh a, [rWBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rWBK], a
	ld a, e
	ld de, wDecompressScratch
	call FarDecompress

	ldh a, [rVBK]
	push af
	ld a, BANK(vTiles2)
	ldh [rVBK], a
	ld hl, wDecompressScratch
	ld de, vTiles2
	ld c, $60
	call .Transfer
	ld a, BANK(vTiles5)
	ldh [rVBK], a
	ld hl, wDecompressScratch + $60 tiles
	ld de, vTiles5
	ld c, $80
	call .Transfer
	pop af
	ldh [rVBK], a
	pop af
	ldh [rWBK], a
	xor a
	ldh [hTileAnimFrame], a
	ret

.Transfer:
; Copy c tiles from hl to de, one in each line of a single frame.
	ld a, h
	ldh [rHDMA1], a
	ld a, l
	ldh [rHDMA2], a
	ld a, d
	and $1f
	ldh [rHDMA3], a
	ld a, e
	ldh [rHDMA4], a
	dec c
	set 7, c ; one tile for each HBlank
	di
.wait_frame
	ldh a, [rLY]
	and a
	jr nz, .wait_frame
	ld a, c
	ldh [rHDMA5], a
.wait_transfer
	ldh a, [rHDMA5]
	inc a
	jr nz, .wait_transfer
	ei
	ret

LoadWildsMetatiles::
; Fill wSurroundingTiles, like LoadMetatiles.
	call WildsGetScreenSkins
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildSkinTiles)
	ldh [rWBK], a
	ld de, wSurroundingTiles
	ld b, SCREEN_META_HEIGHT
.row
	ld c, SCREEN_META_WIDTH
.column
	ld a, [hli]
	push hl
	push de
	swap a
	ld h, a
	and $f0
	ld l, a
	ld a, h
	and $f
	add HIGH(wWildSkinTiles)
	ld h, a
	assert LOW(wWildSkinTiles) == 0
rept METATILE_WIDTH - 1
rept METATILE_WIDTH
	ld a, [hli]
	ld [de], a
	inc de
endr
	ld a, e
	add SURROUNDING_WIDTH - METATILE_WIDTH
	ld e, a
	jr nc, .no_carry\@
	inc d
.no_carry\@
endr
rept METATILE_WIDTH
	ld a, [hli]
	ld [de], a
	inc de
endr
	pop de
	ld hl, METATILE_WIDTH
	add hl, de
	ld d, h
	ld e, l
	pop hl
	dec c
	jr nz, .column
	push bc
	ld bc, WILDS_BUFFER_SIZE - SCREEN_META_WIDTH
	add hl, bc
	push hl
	ld hl, SURROUNDING_WIDTH * (METATILE_WIDTH - 1)
	add hl, de
	ld d, h
	ld e, l
	pop hl
	pop bc
	dec b
	jr nz, .row
	pop af
	ldh [rWBK], a
	ret

_LoadWildsAttrmap:
; Fill wAttrmap for the current map position.
	decoord 0, 0, wAttrmap
	ld c, 0
.loop
	push bc
	call WildsGetRowAttributes
	ld hl, SCREEN_WIDTH ; that was two rows
	add hl, de
	ld d, h
	ld e, l
	pop bc
	inc c
	ld a, c
	cp SCREEN_HEIGHT / 2
	jr nz, .loop
	ret

_ScrollWildsAttributes:
; Fill wBGMapPalBuffer for the edge of the screen that was copied to wBGMapBuffer.
; de: end of the copied tiles in wTilemap, c: how many there are
	ld a, c
	cp 2 * SCREEN_WIDTH
	ld a, e
	jr nz, .column

	cp LOW(wTilemap + 2 * SCREEN_WIDTH)
	ld c, 0
	jr z, .got_row
	ld c, SCREEN_HEIGHT / 2 - 1
.got_row
	ld de, wBGMapPalBuffer
	jr WildsGetRowAttributes

.column
	cp LOW(wTilemap + SCREEN_AREA)
	ld b, 0
	jr z, .got_column
	ld b, SCREEN_WIDTH / 2 - 1
.got_column
	ld c, 0
	ld de, wBGMapPalBuffer
	; fallthrough

WildsGetColumnAttributes:
; Copy the attributes of column b of 2x2-tile cells to de, two tiles at a time.
	call WildsGetCell
	ld a, BANK(wWildSkinAttributes)
	ldh [rWBK], a
	ld b, SCREEN_HEIGHT / 2
.loop
	push bc
	push hl
	call WildsGetCellAttributes
rept 2
	ld a, [hli]
	ld [de], a
	inc de
endr
	inc hl
	inc hl
rept 2
	ld a, [hli]
	ld [de], a
	inc de
endr
	pop hl
	pop bc
	ld a, c
	xor 2 * METATILE_WIDTH
	ld c, a
	and 2 * METATILE_WIDTH
	jr nz, .same_block
	ld a, WILDS_BUFFER_SIZE
	add l
	ld l, a
	adc h
	sub l
	ld h, a
.same_block
	dec b
	jr nz, .loop
	ld a, 1
	ldh [rWBK], a
	ret

WildsGetRowAttributes:
; Copy the attributes of row c of 2x2-tile cells to de: a row of tiles, then the other one.
; Return de at the start of the other one.
	ld b, 0
	call WildsGetCell
	ld a, BANK(wWildSkinAttributes)
	ldh [rWBK], a
	ld b, SCREEN_WIDTH / 2
.loop
	push bc
	push hl
	call WildsGetCellAttributes
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	push de
	ld a, e
	add SCREEN_WIDTH - 1
	ld e, a
	adc d
	sub e
	ld d, a
	inc hl
	inc hl
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	pop de
	inc de
	pop hl
	pop bc
	ld a, c
	xor 2
	ld c, a
	and 2
	jr nz, .same_block
	inc hl
.same_block
	dec b
	jr nz, .loop
	ld a, 1
	ldh [rWBK], a
	ret

WildsGetCell:
; For the cell at b, c on the screen, return the skin of its block in hl and its first tile
; within that block in c.
	ld a, [wPlayerMetatileX]
	add b
	ld b, a
	ld a, [wPlayerMetatileY]
	add c
	ld c, a

	push de
	call WildsGetScreenSkins
	ld de, WILDS_BUFFER_SIZE
	ld a, c
	srl a
	jr z, .got_row
.row_loop
	add hl, de
	dec a
	jr nz, .row_loop
.got_row
	ld a, b
	srl a
	ld e, a
	add hl, de
	pop de

	ld a, c
	and 1
	add a
	add a
	ld c, a
	ld a, b
	and 1
	add c
	add a
	ld c, a
	ret

WildsGetCellAttributes:
; Point hl to the attributes of the cell that starts at tile c of the block with the skin at hl.
	ld a, [hl]
	swap a
	ld h, a
	and $f0
	or c
	ld l, a
	ld a, h
	and $f
	add HIGH(wWildSkinAttributes)
	ld h, a
	assert LOW(wWildSkinAttributes) == 0
	ret

WildsGetScreenSkins:
; Point hl to the skin of the block at the top left of the screen.
	ld hl, wOverworldMapAnchor
	ld a, [hli]
	ld h, [hl]
	add LOW(wWildBlockSkins - wOverworldMapBlocks)
	ld l, a
	ld a, h
	adc HIGH(wWildBlockSkins - wOverworldMapBlocks)
	ld h, a
	ret
