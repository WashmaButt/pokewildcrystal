; The wilds have an attribute for every tile of a block, rather than one for every tile ID
; like other tilesets. So blocks can use the same tiles in other colors, or flipped.
; Tile IDs in data/tilesets/wilds_metatiles.bin are the real ones: $00-$5f in VRAM bank 0,
; and $00-$7f and WILDS_EXTRA_TILES in bank 1.

LoadExtraTilesetGFX::
	ld a, [wMapTileset]
	cp TILESET_WILDS
	jr z, LoadWildsExtraTiles
; These tilesets support dynamic per-mapgroup roof tiles.
	cp TILESET_JOHTO
	jr z, .load_roof
	cp TILESET_JOHTO_MODERN
	jr z, .load_roof
	cp TILESET_BATTLE_TOWER_OUTSIDE
	ret nz
.load_roof
	farcall LoadMapGroupRoof
	ret

LoadWildsExtraTiles:
; Copy the rest of the tiles that LoadTilesetGFX just decompressed. The LCD is off.
	ldh a, [rWBK]
	push af
	ldh a, [rVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rWBK], a
	ld a, BANK(vTiles4)
	ldh [rVBK], a
	ld hl, wDecompressScratch + $e0 tiles
	ld de, vTiles4 tile (WILDS_EXTRA_TILES - $80)
	ld bc, NUM_WILDS_EXTRA_TILES tiles
	call CopyBytes
	pop af
	ldh [rVBK], a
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
	ld a, [wMapWidth]
	add MAP_CONNECTION_PADDING_WIDTH * 2
	add l
	ld l, a
	adc h
	sub l
	ld h, a
.same_block
	dec b
	jr nz, .loop
	ret

WildsGetRowAttributes:
; Copy the attributes of row c of 2x2-tile cells to de: a row of tiles, then the other one.
; Return de at the start of the other one.
	ld b, 0
	call WildsGetCell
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
	ret

WildsGetCell:
; For the cell at b, c on the screen, return its block in hl and its first tile within that
; block in c.
	ld a, [wPlayerMetatileX]
	add b
	ld b, a
	ld a, [wPlayerMetatileY]
	add c
	ld c, a

	push de
	ld hl, wOverworldMapAnchor
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wMapWidth]
	add MAP_CONNECTION_PADDING_WIDTH * 2
	ld e, a
	ld d, 0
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
; Point hl to the attributes of the cell that starts at tile c of the block at hl.
	ld a, [hl]
	and a
	jr nz, .got_block
	ld a, [wMapBorderBlock]
.got_block
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld b, 0
	add hl, bc
	ld bc, WildsAttributes
	add hl, bc
	ret

WildsAttributes:
INCBIN "data/tilesets/wilds_attributes.bin"
