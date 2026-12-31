; The pages of the Pokedex, after the notebook of PokeWilds: a grid of icons, and pages about one
; Pokemon. Graphics are in gfx/pokedex/notebook/.

DEF DEX_COLUMNS EQU 6
DEF DEX_ROWS    EQU 5
DEF DEX_ICON_PITCH EQU 20 ; pixels between rows of icons

; list: the grid of icons is a bitmap of 12 columns by 12 tiles
DEF DEX_GRID_WIDTH  EQU DEX_COLUMNS * 2
DEF DEX_GRID_HEIGHT EQU 12
DEF DEX_GRID_Y      EQU 4
	assert (DEX_ROWS - 1) * DEX_ICON_PITCH + 2 * TILE_WIDTH == DEX_GRID_HEIGHT * TILE_WIDTH
DEF wDexGrid EQUS "w6_d000"
DEF wDexIcon EQUS "(w6_d000 + DEX_GRID_WIDTH * DEX_GRID_HEIGHT * TILE_SIZE)" ; one icon
DEF wDexStripPalettes EQUS "(w6_d000 + DEX_GRID_WIDTH * DEX_GRID_HEIGHT * TILE_SIZE + 4 * TILE_SIZE)"

; icon colors: background and object palettes
	const_def 1
	const DEX_ICON_BROWN  ; 1 (also the spine of the notebook)
	const DEX_ICON_RED    ; 2
	const DEX_ICON_BLUE   ; 3
	const DEX_ICON_GREEN  ; 4
	const DEX_ICON_PURPLE ; 5
	const DEX_ICON_GRAY   ; 6
	const DEX_ICON_YELLOW ; 7

; entry: tiles in VRAM bank 1
DEF DEX_ENTRY_TILES     EQUS "((DexEntryGFX.End - DexEntryGFX) / TILE_SIZE)"
DEF DEX_PANEL_TILES     EQU 3 * 7
; and in bank 0, after the picture
DEF DEX_DIGIT_TILES     EQU $31 ; whole, top part, bottom part
DEF DEX_BLANK_DIGIT     EQU 10
DEF DEX_DASH_DIGIT      EQU 11
DEF DEX_DIGITS          EQU 12
DEF DEX_SUN_TILE        EQU DEX_DIGIT_TILES + 3 * DEX_DIGITS
DEF DEX_MOON_TILE       EQU DEX_SUN_TILE + 1
DEF DEX_FEET_TILE       EQU DEX_SUN_TILE + 2
DEF DEX_INCHES_TILE     EQU DEX_SUN_TILE + 3

; sprites
DEF DEX_STRIP_ICONS EQU 5 ; next to an entry
	const_def $62 ; battles keep pictures in the first tiles while the player looks at a Pokemon
	const_skip DEX_STRIP_ICONS * 4
	const DEX_CURSOR_TILE
	const DEX_BALL_TILE
	const DEX_ARROW_TILE
	const DEX_STAR_TILE
DEF DEX_STRIP_TILES EQU DEX_CURSOR_TILE - DEX_STRIP_ICONS * 4

; wDexSingle
	const_def
	const DEXPAGE_LIST  ; a species of the list
	const DEXPAGE_NEW   ; a newly caught species
	const DEXPAGE_MON   ; a Pokemon

	const_def
	const DEXTAB_INFO
	const DEXTAB_BIO
	const DEXTAB_HABITAT
DEF NUM_DEXTABS EQU const_value

DEF DEX_TEXT_WIDTH EQU 13

; ---------------------------------------------------------------------------
; the list

DexNotebook_InitList::
	call DexNotebook_LoadCommonGFX
	xor a
	ldh [rVBK], a
	ld hl, vTiles2
	ld de, DexListGFX
	lb bc, BANK(DexListGFX), (DexListGFX.End - DexListGFX) / TILE_SIZE
	call Get2bppViaHDMA

	call .CountMons
	call DexNotebook_FixScroll

	ld hl, DexListTilemap
	ld de, DexListAttrmap
	call DexNotebook_LoadPage
	hlcoord 4, 1
	ld de, .Seen
	call PlaceString
	hlcoord 2, 2
	ld de, .Caught
	call PlaceString
	ld hl, wPokedexSeen
	ld b, wEndPokedexSeen - wPokedexSeen
	decoord 9, 1
	call .PrintCount
	ld hl, wPokedexCaught
	ld b, wEndPokedexCaught - wPokedexCaught
	decoord 9, 2
	call .PrintCount

	xor a
	ld [wDexGridSet], a
	call DexNotebook_DrawGrid
	ld hl, DexListPals
	call DexNotebook_LoadPalettes
	jp DexNotebook_DrawListSprites

.CountMons:
; The order ends with zeros when it doesn't have every Pokemon.
	ld hl, wPokedexOrder
	ld c, 0
.count_loop
	ld a, [hli]
	and a
	jr z, .counted
	inc c
	ld a, c
	cp NUM_POKEMON
	jr nz, .count_loop
.counted
	ld a, c
	ld [wDexCount], a
	ret

.PrintCount:
	push de
	call CountSetBits
	pop hl
	ld de, wNumSetBits
	lb bc, PRINTNUM_LEADINGZEROS | 1, 3
	call PrintNum
	ld de, .Total
	jp PlaceString

.Seen:   db "SEEN:@"
.Caught: db "CAUGHT:@"
.Total:  db "/251@"
	assert NUM_POKEMON == 251

DexNotebook_UpdateList::
; Return the buttons to act on in b.
	ldh a, [hJoyPressed]
	and PAD_A | PAD_B | PAD_START | PAD_SELECT
	ld b, a
	ret nz
	ldh a, [hJoyLast]
	ld d, a
	call DexNotebook_GetIndex
	ld b, a
	ld a, [wDexCount]
	and a
	jr z, .none
	dec a
	ld c, a ; last one
	ld a, b
	bit B_PAD_RIGHT, d
	jr nz, .right
	bit B_PAD_LEFT, d
	jr nz, .left
	bit B_PAD_DOWN, d
	jr nz, .down
	bit B_PAD_UP, d
	jr z, .none
; up
	sub DEX_COLUMNS
	jr c, .none
	jr .move

.down
	add DEX_COLUMNS
	jr c, .last
	cp c
	jr c, .move
	jr z, .move
.last
; The last row can be shorter.
	ld a, c
	call .GetRow
	ld e, a
	ld a, b
	call .GetRow
	cp e
	jr z, .none
	ld a, c
	jr .move

.right
	cp c
	jr z, .none
	inc a
	jr .move

.left
	and a
	jr z, .none
	dec a
.move
	call DexNotebook_SetIndex
	jr c, .scrolled
	call DexNotebook_DrawListSprites
	call DexNotebook_PrintListName
.none
	ld b, 0
	ret

.scrolled
	call DexNotebook_DrawGrid
	call DexNotebook_DrawListSprites
	ld b, 0
	ret

.GetRow:
	ld l, -1
.row_loop
	inc l
	sub DEX_COLUMNS
	jr nc, .row_loop
	ld a, l
	ret

DexNotebook_GetIndex:
	ld a, [wDexListingScrollOffset]
	ld l, a
	ld a, [wDexListingCursor]
	add l
	ret

DexNotebook_SetIndex:
; Select number a. Return carry if the list scrolled.
	ld hl, wDexListingScrollOffset
	ld c, [hl]
.up_loop
	cp [hl]
	jr nc, .not_above
	ld b, a
	ld a, [hl]
	sub DEX_COLUMNS
	ld [hl], a
	ld a, b
	jr .up_loop
.not_above
	ld b, a
.down_loop
	ld a, b
	sub [hl]
	cp DEX_COLUMNS * DEX_ROWS
	jr c, .got_scroll
	ld a, [hl]
	add DEX_COLUMNS
	ld [hl], a
	jr .down_loop
.got_scroll
	ld [wDexListingCursor], a
	ld a, [hl]
	cp c
	ret z
	scf
	ret

DexNotebook_FixScroll:
; Start with a full row after the order changed.
	call DexNotebook_GetIndex
	ld b, a
	ld c, 0
.loop
	ld a, c
	add DEX_COLUMNS
	jr c, .got_row
	cp b
	jr z, .next
	jr nc, .got_row
.next
	ld c, a
	jr .loop
.got_row
; c = first of the row with the selected one. Keep the scroll if it's a full row that shows it.
	ld a, [wDexListingScrollOffset]
.multiple_loop
	sub DEX_COLUMNS
	jr nc, .multiple_loop
	add DEX_COLUMNS
	ld a, b
	jp z, DexNotebook_SetIndex
	ld a, c
	ld [wDexListingScrollOffset], a
	ld a, b
	jp DexNotebook_SetIndex

DexNotebook_GetMonAt:
; Return species number a of the list in a, or 0. Preserve bc.
	ld hl, wDexCount
	cp [hl]
	jr nc, .none
	ld e, a
	ld d, 0
	ld hl, wPokedexOrder
	add hl, de
	ld a, [hl]
	ret
.none
	xor a
	ret

DexNotebook_CheckSeen:
; Return nz if species a was seen. Preserve bc and the WRAM bank.
	push bc
	ld hl, CheckSeenMon
	jr DexNotebook_CheckFlag

DexNotebook_CheckCaught:
	push bc
	ld hl, CheckCaughtMon
	; fallthrough

DexNotebook_CheckFlag:
	ld b, a
	ldh a, [rWBK]
	push af
	ld a, BANK(wPokedexCaught)
	assert BANK(wPokedexCaught) == BANK(wPokedexSeen)
	ldh [rWBK], a
	ld a, b
	dec a
	call _hl_
	ld b, a
	pop af
	ldh [rWBK], a
	ld a, b
	and a
	pop bc
	ret

DexNotebook_CheckOwned:
; Return z if the page is about a Pokemon of a party or a box instead of a species.
	ld a, [wDexSingle]
	cp DEXPAGE_MON
	ret

DexNotebook_GetIcon:
; Copy the icon of species a to wDexIcon (in the current WRAM bank) as left and right columns,
; and return its palette in a. Species 0 is blank, and ones that weren't seen are "?".
; Preserve bc and de.
	push bc
	push de
	and a
	jr z, .blank
	ld b, a
	cp NUM_POKEMON + 1
	jr nc, .unknown ; egg
	call DexNotebook_CheckOwned
	jr z, .owned
	ld a, b
	call DexNotebook_CheckSeen
	jr z, .unknown
.owned
	ld a, b
	dec a
	ld l, a
	ld h, 0
rept 6
	add hl, hl
endr
	ld de, DexIconGFX
	add hl, de
	push bc
	ld de, wDexIcon
	ld bc, 4 tiles
	ld a, BANK(DexIconGFX)
	call FarCopyBytes
	pop bc
	call DexNotebook_CheckOwned
	jr z, .caught
	ld a, b
	call DexNotebook_CheckCaught
	ld a, DEX_ICON_GRAY
	jr z, .done
.caught
	ld c, b
	ld b, 0
	ld hl, DexIconColors - 1
	add hl, bc
	ld a, [hl]
	jr .done

.unknown
	ld hl, DexUnknownIconGFX
	ld de, wDexIcon
	ld bc, 4 tiles
	call CopyBytes
	ld a, DEX_ICON_GRAY
	jr .done

.blank
	ld hl, wDexIcon
	ld bc, 4 tiles
	xor a
	call ByteFill
	ld a, DEX_ICON_GRAY
.done
	pop de
	pop bc
	ret

DexNotebook_DrawGrid:
; Draw the icons with the tiles that aren't shown, in the BG map that isn't shown, then show it.
	xor a
	ldh [hBGMapMode], a
	ld a, [wDexGridSet]
	xor 1
	ld [wDexGridSet], a
	ldh a, [rWBK]
	push af
	ld a, BANK(wDexGrid)
	ldh [rWBK], a

	ld c, 0 ; position
	hlcoord 1, DEX_GRID_Y, wAttrmap
	ld de, wDexGrid
.icon_loop
	push hl
	push de
	ld a, [wDexListingScrollOffset]
	add c
	push de
	call DexNotebook_GetMonAt
	pop de
	call DexNotebook_GetIcon
	ld [wDexIconPalette], a

; copy both columns
	push bc
	ld hl, wDexIcon
	call .CopyColumn
	pop bc
	push bc
	push hl
	ld hl, DEX_GRID_HEIGHT tiles - DEX_ICON_PITCH * 2
	add hl, de
	ld d, h
	ld e, l
	pop hl
	call .CopyColumn
	pop bc
	pop de
	ld hl, 2 * DEX_GRID_HEIGHT tiles
	add hl, de
	ld d, h
	ld e, l
	pop hl

	push bc
	push de
	call .SetPalette
	pop de
	pop bc
	inc hl
	inc hl
	inc hl
	inc c
	ld a, c
.column_loop
	sub DEX_COLUMNS
	jr z, .next_row
	jr nc, .column_loop
	jr .icon_loop

.next_row
	ld a, c
	cp DEX_COLUMNS * DEX_ROWS
	jr z, .drawn
	push bc
	ld hl, DEX_ICON_PITCH * 2 - DEX_COLUMNS * 2 * DEX_GRID_HEIGHT tiles
	add hl, de
	ld d, h
	ld e, l
	call .GetRowOffset
	hlcoord 1, DEX_GRID_Y, wAttrmap
	ld bc, SCREEN_WIDTH
	call AddNTimes
	pop bc
	jr .icon_loop

.drawn
	call .PlaceTiles
	call .CopyTiles
	pop af
	ldh [rWBK], a
	call DexNotebook_PlaceListName
; show the other BG map
	ldh a, [hBGMapAddress + 1]
	xor HIGH(vTilemap0) ^ HIGH(vTilemap1)
	ldh [hBGMapAddress + 1], a
	call HDMATransferTilemapAndAttrmap_Menu
	call DelayFrame
	ldh a, [rLCDC]
	xor LCDC_BG_MAP
	ldh [rLCDC], a
	ret

.CopyColumn:
; Copy a column of 2 tiles from hl to de, and the gap below unless it's the last row.
	push bc
	ld b, 2 tiles
.copy_loop
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .copy_loop
	pop bc
	ld a, c
	cp DEX_COLUMNS * (DEX_ROWS - 1)
	ld b, DEX_ICON_PITCH * 2 - 2 tiles
	jr nc, .skip_gap
	xor a
.gap_loop
	ld [de], a
	inc de
	dec b
	jr nz, .gap_loop
	ret
.skip_gap
	inc de
	dec b
	jr nz, .skip_gap
	ret

.GetRowOffset:
; Return the first tile row of the icon at position c in a, and the number of its rows in b.
	ld a, c
	ld hl, .RowOffsets - 2
.row_offset_loop
	inc hl
	inc hl
	sub DEX_COLUMNS
	jr nc, .row_offset_loop
	ld a, [hli]
	ld b, [hl]
	ret

.RowOffsets:
for n, DEX_ROWS
	db n * DEX_ICON_PITCH / TILE_WIDTH
	db (n * DEX_ICON_PITCH + 2 * TILE_WIDTH + TILE_WIDTH - 1) / TILE_WIDTH - n * DEX_ICON_PITCH / TILE_WIDTH
endr

.SetPalette:
; Set the palette of the icon at position c, whose attributes start at hl.
	push hl
	push hl
	call .GetRowOffset
	pop hl
	ld a, [wDexIconPalette]
	ld de, SCREEN_WIDTH - 1
.palette_loop
	ld [hli], a
	ld [hl], a
	add hl, de
	dec b
	jr nz, .palette_loop
	pop hl
	ret

.PlaceTiles:
	ld de, .TileSets
	ld a, [wDexGridSet]
	and a
	jr z, .got_set
	ld de, .TileSets + 2 * DEX_GRID_WIDTH
.got_set
	push de
	hlcoord 1, DEX_GRID_Y
	ld c, 0
.place_loop
	push hl
	ld a, [de]
	inc de
	push de
	ld b, DEX_GRID_HEIGHT
	ld de, SCREEN_WIDTH
.tile_loop
	ld [hl], a
	inc a
	add hl, de
	dec b
	jr nz, .tile_loop
	pop de
	pop hl
	push hl
	push de
	ld de, wAttrmap - wTilemap
	add hl, de
	pop de
	ld a, [de]
	inc de
	and a
	push de
	ld de, SCREEN_WIDTH
	ld b, DEX_GRID_HEIGHT
.attr_loop
	res B_BG_BANK1, [hl]
	jr z, .got_attr
	set B_BG_BANK1, [hl]
.got_attr
	push af
	add hl, de
	pop af
	dec b
	jr z, .attrs_done
	and a
	jr .attr_loop
.attrs_done
	pop de
	pop hl
	inc hl
	inc c
	bit 0, c
	jr nz, .next_column
	inc hl
.next_column
	ld a, c
	cp DEX_GRID_WIDTH
	jr nz, .place_loop
	pop de
	ret

.CopyTiles:
; de = tile set
	ld hl, wDexGrid
	ld c, DEX_GRID_WIDTH
.copy_tiles_loop
	push bc
	ld a, [de]
	inc de
	ld b, a
	ld a, [de]
	inc de
	ld [wDexVRAMBank], a
	push de
	ld a, b
	call DexNotebook_GetTileAddress
	ld c, DEX_GRID_HEIGHT
	call DexNotebook_CopyWRAMTiles
	pop de
	pop bc
	dec c
	jr nz, .copy_tiles_loop
	ret

.TileSets:
; first tile and VRAM bank of each column
for n, 10
	db n * DEX_GRID_HEIGHT, 1
endr
for n, 2
	db $80 + n * DEX_GRID_HEIGHT, 1
endr
for n, 2, 10
	db $80 + n * DEX_GRID_HEIGHT, 1
endr
for n, 4
	db $4c + n * DEX_GRID_HEIGHT, 0
endr
	assert $4c + 4 * DEX_GRID_HEIGHT <= $7f

DexNotebook_GetTileAddress:
; Return the address of background tile a in de.
	ld e, a
	swap e
	ld d, e
	push af
	ld a, e
	and $f0
	ld e, a
	ld a, d
	and $0f
	ld d, a
	pop af
	cp $80
	ld a, d
	jr nc, .upper
	add HIGH(vTiles2 - vTiles0)
.upper
	add HIGH(vTiles0)
	ld d, a
	ret

DexNotebook_CopyWRAMTiles:
; Copy c tiles from hl, in the current WRAM bank, to de in VRAM bank [wDexVRAMBank].
; Return with hl after them. It takes a line per tile, and VBlank stays on time.
	ld a, SCREEN_HEIGHT_PX - 6
	sub c
	ld b, a
.wait_line
	ldh a, [rLY]
	cp b
	jr nc, .wait_line
	di
	ldh a, [rVBK]
	push af
	ld a, [wDexVRAMBank]
	ldh [rVBK], a
	ld a, h
	ldh [rVDMA_SRC_HIGH], a
	ld a, l
	ldh [rVDMA_SRC_LOW], a
	ld a, d
	ldh [rVDMA_DEST_HIGH], a
	ld a, e
	ldh [rVDMA_DEST_LOW], a
.wait_draw
	ldh a, [rSTAT]
	and STAT_MODE
	jr z, .wait_draw
	ld a, c
	dec a
	or VDMA_LEN_MODE_HBLANK
	ldh [rVDMA_LEN], a
; wait for c + 1 lines
	ld b, c
	inc b
	ldh a, [rLY]
.wait_copy
	push hl
	ld hl, rLY
.same_line
	cp [hl]
	jr z, .same_line
	ld a, [hl]
	pop hl
	dec b
	jr nz, .wait_copy
	pop af
	ldh [rVBK], a
	ei
	ld b, 0
	swap c ; * TILE_SIZE, up to 15 tiles
	add hl, bc
	ret

DexNotebook_PlaceListName:
; the selected one
	hlcoord 1, 16
	lb bc, 1, 16
	call ClearBox
	call DexNotebook_GetIndex
	call DexNotebook_GetMonAt
	and a
	ret z
	ld [wTempSpecies], a
	hlcoord 1, 16
	ld de, wTempSpecies
	lb bc, PRINTNUM_LEADINGZEROS | 1, 3
	call PrintNum
	ld a, [wTempSpecies]
	call DexNotebook_CheckSeen
	ld de, .Unknown
	jr z, .got_name
	call GetPokemonName
.got_name
	hlcoord 5, 16
	jp PlaceString

.Unknown:
	db "-----@"

DexNotebook_PrintListName:
	call DexNotebook_PlaceListName
	ld a, 1
	ldh [hBGMapMode], a
	ret

DexNotebook_DrawListSprites:
	call ClearSprites
	ld a, [wDexCount]
	and a
	ret z
	ld a, [wDexListingCursor]
	ld d, DEX_GRID_Y * TILE_WIDTH
.row_loop
	sub DEX_COLUMNS
	jr c, .got_row
	ld e, a
	ld a, d
	add DEX_ICON_PITCH
	ld d, a
	ld a, e
	jr .row_loop
.got_row
	add DEX_COLUMNS
	ld b, a
	add b
	add b
	add a
	add a
	add a
	add 1 * TILE_WIDTH
	ld e, a
	ld hl, wShadowOAMSprite00
	call DexNotebook_DrawCursor
; was it caught?
	push hl
	call DexNotebook_GetIndex
	call DexNotebook_GetMonAt
	and a
	call nz, DexNotebook_CheckCaught
	pop hl
	jr z, .no_ball
	lb de, 16 * TILE_WIDTH, 15 * TILE_WIDTH + 2
	lb bc, DEX_BALL_TILE, 0
	call DexNotebook_DrawSprite
.no_ball
; arrows
	ld a, [wDexListingScrollOffset]
	and a
	jr z, .no_up_arrow
	lb de, 3 * TILE_WIDTH + 3, 9 * TILE_WIDTH + 1
	lb bc, DEX_ARROW_TILE, 0
	call DexNotebook_DrawSprite
.no_up_arrow
	ld a, [wDexListingScrollOffset]
	add DEX_COLUMNS * DEX_ROWS
	ret c
	ld b, a
	ld a, [wDexCount]
	cp b
	ret z
	ret c
	lb de, 16 * TILE_WIDTH, 17 * TILE_WIDTH
	lb bc, DEX_ARROW_TILE, OAM_YFLIP
	; fallthrough

DexNotebook_DrawSprite:
; Draw a sprite with tile b and attributes c at x = e, y = d, to hl.
	ld a, d
	add OAM_Y_OFS
	ld [hli], a
	ld a, e
	add OAM_X_OFS
	ld [hli], a
	ld a, b
	ld [hli], a
	ld a, c
	ld [hli], a
	ret

DexNotebook_DrawCursor:
; Draw the cursor around the icon at x = e, y = d.
	push de
	dec d
	dec d
	dec e
	dec e
	lb bc, DEX_CURSOR_TILE, 0
	call DexNotebook_DrawSprite
	pop de
	ld a, d
	add 2 * TILE_WIDTH + 2 - TILE_WIDTH
	ld d, a
	ld a, e
	add 2 * TILE_WIDTH + 2 - TILE_WIDTH
	ld e, a
	lb bc, DEX_CURSOR_TILE, OAM_XFLIP | OAM_YFLIP
	jr DexNotebook_DrawSprite

; ---------------------------------------------------------------------------
; shared by both

DexNotebook_LoadCommonGFX:
	xor a
	ldh [hBGMapMode], a
	call ClearBGPalettes
	call ClearSprites
	xor a
	ldh [hBGMapMode], a
	ldh [hSCX], a
	ld a, WX_OFS + SCREEN_WIDTH_PX
	ldh [hWX], a
	ld a, SCREEN_HEIGHT_PX
	ldh [hWY], a
	call LoadStandardFont
	call LoadFontsExtra
	xor a
	ldh [rVBK], a
	ld hl, vTiles0 tile DEX_CURSOR_TILE
	ld de, DexSpriteGFX
	lb bc, BANK(DexSpriteGFX), 4
	jp Get2bppViaHDMA

DexNotebook_LoadPage:
; Load tilemap hl and attrmap de.
	push de
	decoord 0, 0
	ld bc, SCREEN_AREA
	call CopyBytes
	pop hl
	decoord 0, 0, wAttrmap
	ld bc, SCREEN_AREA
	jp CopyBytes

DexNotebook_LoadPalettes:
; Load background palettes hl and the palettes of the sprites.
	push hl
	ld de, wBGPals1
	call .Copy
	pop hl
	ld de, wBGPals2
	call .Copy
	ld hl, DexSpritePals
	ld de, wOBPals1
	call .Copy
	ld hl, DexSpritePals
	ld de, wOBPals2
	call .Copy
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.Copy:
	ld bc, 8 palettes
	ld a, BANK(wBGPals1)
	jp FarCopyWRAM

DexNotebook_Leave::
; Show the first BG map, as everything else expects.
	call ClearSprites
	call ClearBGPalettes
DexNotebook_ShowFirstMap:
	ld a, HIGH(vTilemap0)
	ldh [hBGMapAddress + 1], a
	ldh a, [rLCDC]
	res B_LCDC_BG_MAP, a
	ldh [rLCDC], a
	ret

; ---------------------------------------------------------------------------
; pages about one Pokemon

DexNotebook_InitEntry::
; for the selected one
	xor a
	ld [wDexSingle], a
	call DexNotebook_GetIndex
	call DexNotebook_GetMonAt
	ld [wTempSpecies], a
	jr DexNotebook_LoadEntry

DexNotebook_ShowNewEntry::
; for [wTempSpecies], until the player presses A or B
	ld a, DEXPAGE_NEW
	ld [wDexSingle], a
	call DexNotebook_LoadEntry
.loop
	call JoyTextDelay
	call DexNotebook_UpdateEntry
	push af
	call DelayFrame
	pop af
	jr nc, .loop
	ret

DexNotebook_LoadEntry:
	xor a
	ld [wDexTab], a
	call DexNotebook_LoadCommonGFX
	call .LoadDigits
	ld de, DexEntryGFX
	ld b, BANK(DexEntryGFX)
	call .LoadPageGFX
	jr DexNotebook_LoadEntryMon

.LoadDigits:
	call DexNotebook_ShowFirstMap
	ld hl, vTiles2 tile DEX_DIGIT_TILES
	ld de, DexDigitGFX
	lb bc, BANK(DexDigitGFX), 3 * DEX_DIGITS + 4
	jp Get2bppViaHDMA

.LoadPageGFX:
; Load DEX_ENTRY_TILES tiles from b:de.
	ld a, 1
	ldh [rVBK], a
	ld hl, vTiles2
	ld c, 100
	call .LoadPart
	ld hl, vTiles2 tile 100
	ld c, 28
	call .LoadPart
	ld hl, vTiles1
	ld c, DEX_ENTRY_TILES - 128
	call .LoadPart
	xor a
	ldh [rVBK], a
	ret

.LoadPart:
; Load c tiles to hl and move de after them.
	push bc
	push de
	call Get2bppViaHDMA
	pop de
	pop bc
	push bc
	ld l, c
	ld h, 0
rept 4
	add hl, hl
endr
	add hl, de
	ld d, h
	ld e, l
	pop bc
	ret

DexNotebook_LoadEntryMon:
	ld a, [wTempSpecies]
	ld [wPrevDexEntry], a
	ld [wCurSpecies], a
	ld [wCurPartySpecies], a
	call GetBaseData
	call .LoadPicture
	call .LoadPanels
	call .LoadStrip
	call DexNotebook_DrawTab
	call .LoadPalettes
	call .DrawSprites
	ld a, [wTempSpecies]
	jp PlayMonCry2

.LoadPicture:
	ld a, [wFirstUnownSeen]
	ld [wUnownLetter], a
	ld de, vTiles2
	predef GetMonFrontpic
	xor a
	ldh [hBGMapMode], a
	ret

.LoadPanels:
	ld a, 1
	ldh [rVBK], a
	ld a, [wBaseType1]
	call .GetPanel
	ld hl, vTiles1 tile (DEX_ENTRY_TILES - $80)
	call .LoadPanel
	ld a, [wBaseType2]
	call .GetPanel
	ld hl, DEX_PANEL_TILES tiles ; the second one is on the right
	add hl, de
	ld d, h
	ld e, l
	ld hl, vTiles1 tile (DEX_ENTRY_TILES + DEX_PANEL_TILES - $80)
	call .LoadPanel
	xor a
	ldh [rVBK], a
	ret

.LoadPanel:
	lb bc, BANK(DexPanelGFX), DEX_PANEL_TILES
	jp Get2bppViaHDMA

.GetPanel:
; Return the pair of panels of type a in de.
	call .GetTypeIndex
	ld hl, DexPanelGFX
	ld bc, 2 * DEX_PANEL_TILES tiles
	call AddNTimes
	ld d, h
	ld e, l
	ret

.GetTypeIndex:
	cp SPECIAL
	jr nc, .special
	cp BIRD ; not a real type
	ret c
	dec a
	ret
.special
	sub SPECIAL - STEEL
	ret

.LoadPalettes:
	ld hl, DexEntryPals
	call DexNotebook_LoadPalettes
	ld a, [wTempSpecies]
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, PokemonPalettes
	add hl, de
	ldh a, [rWBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rWBK], a
	push hl
	ld de, wBGPals1 palette 1 color 1
	call .CopyMonPalette
	pop hl
	ld de, wBGPals2 palette 1 color 1
	call .CopyMonPalette
	pop af
	ldh [rWBK], a
	ld a, [wBaseType1]
	call .GetTypeIndex
	call .GetPanelPalette
	ld de, wBGPals1 palette 2
	ld bc, 1 palettes
	call .CopyPalette
	ld a, [wBaseType2]
	call .GetTypeIndex
	call .GetPanelPalette
	ld bc, 1 palettes
	add hl, bc
	ld de, wBGPals1 palette 3
	; fallthrough

.CopyPalette:
; Copy bc bytes from hl to de in both sets of background palettes.
	push hl
	push de
	push bc
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	pop bc
	pop hl
	ld de, wBGPals2 - wBGPals1
	add hl, de
	ld d, h
	ld e, l
	pop hl
	ld a, BANK(wBGPals2)
	call FarCopyWRAM
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.CopyMonPalette:
	ld bc, 2 * COLOR_SIZE
	ld a, BANK(PokemonPalettes)
	call FarCopyBytes
	xor a ; black
	ld [de], a
	inc de
	ld [de], a
	ret

.GetPanelPalette:
	ld hl, DexPanelPals
	ld bc, 2 palettes
	jp AddNTimes

.LoadStrip:
; Load the icons of the Pokemon around it in the list.
	ldh a, [rWBK]
	push af
	ld a, BANK(wDexGrid)
	ldh [rWBK], a
	ld c, 0
.strip_loop
	push bc
	ld a, BANK(wTempSpecies)
	ldh [rWBK], a
	call .GetStripMon
	ld b, a
	ld a, BANK(wDexGrid)
	ldh [rWBK], a
	ld a, b
	call DexNotebook_GetIcon
	pop bc
	ld hl, wDexStripPalettes
	ld b, 0
	add hl, bc
	ld [hl], a
	push bc
	xor a
	ld [wDexVRAMBank], a
	ld a, c
	add a
	add a
	add $80 + DEX_STRIP_TILES
	call DexNotebook_GetTileAddress
	ld a, d
	sub HIGH(vTiles1 - vTiles0)
	ld d, a
	ld hl, wDexIcon
	ld c, 4
	call DexNotebook_CopyWRAMTiles
	pop bc
	inc c
	ld a, c
	cp DEX_STRIP_ICONS
	jr nz, .strip_loop
	pop af
	ldh [rWBK], a
	ret

.GetStripMon:
; Return the species at position c in a, or 0.
	call DexNotebook_CheckOwned
	jp z, MonNotebook_GetStripMon
	ld a, [wDexSingle]
	and a
	jr nz, .single
	call DexNotebook_GetIndex
	add c
	jr c, .no_mon
	sub DEX_STRIP_ICONS / 2
	jr c, .no_mon
	jp DexNotebook_GetMonAt
.single
	ld a, c
	cp DEX_STRIP_ICONS / 2
	ld a, [wTempSpecies]
	ret z
.no_mon
	xor a
	ret

.DrawSprites:
	call ClearSprites
	ld hl, wShadowOAMSprite00
	lb de, 8 * TILE_WIDTH, 0
	call DexNotebook_DrawCursor
	call DexNotebook_CheckOwned
	jr nz, .species
	ld a, [wDexTab]
	and a
	jr nz, .no_ball
	ld bc, wTempMonDVs
	push hl
	farcall CheckShininess
	pop hl
	jr nc, .no_ball
	lb de, 3 * TILE_WIDTH - 1, 14 * TILE_WIDTH + 1
	lb bc, DEX_STAR_TILE, 0
	call DexNotebook_DrawSprite
	jr .no_ball

.species
	ld a, [wTempSpecies]
	push hl
	call DexNotebook_CheckCaught
	pop hl
	jr z, .no_ball
	lb de, 1 * TILE_WIDTH + 1, 16 * TILE_WIDTH + 2
	lb bc, DEX_BALL_TILE, 0
	call DexNotebook_DrawSprite
.no_ball
	ldh a, [rWBK]
	push af
	ld a, BANK(wDexGrid)
	ldh [rWBK], a
	ld de, wDexStripPalettes
	ld b, DEX_STRIP_TILES
.sprite_loop
	ld a, [de]
	inc de
	push de
	ld c, a
	ld a, b
	sub DEX_STRIP_TILES
	add a ; 8 pixels per tile, 24 per icon
	ld d, a
	add a
	add d
	add 2 * TILE_WIDTH
	ld d, a
	ld e, 0
	call .DrawColumn
	ld a, d
	sub TILE_WIDTH * 2
	ld d, a
	ld e, TILE_WIDTH
	call .DrawColumn
	pop de
	ld a, b
	cp DEX_STRIP_TILES + DEX_STRIP_ICONS * 4
	jr nz, .sprite_loop
	pop af
	ldh [rWBK], a
	ret

.DrawColumn:
rept 2
	call DexNotebook_DrawSprite
	inc b
	ld a, d
	add TILE_WIDTH
	ld d, a
endr
	ret

DexNotebook_UpdateEntry::
; Return carry when it's time to leave.
	ldh a, [hJoyPressed]
	ld b, a
	and PAD_B
	jr nz, .leave
	ld a, b
	and PAD_A
	jr nz, .a
	ldh a, [hJoyLast]
	ld b, a
	ld hl, wDexTab
	bit B_PAD_RIGHT, b
	jr nz, .right
	bit B_PAD_LEFT, b
	jr nz, .left
	ld a, [wDexSingle]
	and a
	ret nz
	bit B_PAD_DOWN, b
	jr nz, .down
	bit B_PAD_UP, b
	jr nz, .up
.no_carry
	and a
	ret

.a
	ld a, [wDexSingle]
	and a
	jr nz, .leave
	ld a, [wTempSpecies]
	call PlayMonCry2
	and a
	ret

.leave
	scf
	ret

.right
	ld a, [hl]
	cp NUM_DEXTABS - 1
	jr nc, .no_carry
	inc [hl]
	jr .draw_tab

.left
	ld a, [hl]
	and a
	jr z, .no_carry
	dec [hl]
.draw_tab
	call DexNotebook_DrawTab
	and a
	ret

.up
	call DexNotebook_GetIndex
.up_loop
	and a
	jr z, .no_carry
	dec a
	call .CheckMon
	jr z, .up_loop
	jr .new_mon

.down
	call DexNotebook_GetIndex
.down_loop
	inc a
	ld hl, wDexCount
	cp [hl]
	jr nc, .no_carry
	call .CheckMon
	jr z, .down_loop

.new_mon
	call DexNotebook_SetIndex
	call .HideMon
	call DexNotebook_GetIndex
	call DexNotebook_GetMonAt
	ld [wTempSpecies], a
	call DexNotebook_LoadEntryMon
	and a
	ret

.CheckMon:
; Return z if number a wasn't seen. Preserve a.
	push af
	call DexNotebook_GetMonAt
	call DexNotebook_CheckSeen
	jr z, .not_seen
	pop af
	ld b, a
	or 1
	ld a, b
	ret
.not_seen
	pop af
	ld b, a
	xor a
	ld a, b
	ret

.HideMon:
; Whiten the picture and the panels while they change.
	ld hl, DexEntryPals
	ld de, wBGPals2
	ld bc, 4 palettes
	ld a, BANK(wBGPals2)
	call FarCopyWRAM
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	jp DelayFrame

DexNotebook_DrawTab:
	xor a
	ldh [hBGMapMode], a
	ld hl, DexPageTilemap
	ld de, DexPageAttrmap
	ld a, [wDexTab]
	and a
	jr nz, .got_page
	assert DEXTAB_INFO == 0
	ld hl, DexInfoTilemap
	ld de, DexInfoAttrmap
.got_page
	call DexNotebook_LoadPage

	ld a, [wDexTab]
	ld hl, DexTabTilemaps
	ld bc, 2 * SCREEN_HEIGHT * 2
	call AddNTimes
	decoord 18, 0
	call .CopyTabs
	decoord 18, 0, wAttrmap
	call .CopyTabs

; name
	call GetPokemonName
	hlcoord 6, 1
	ld c, MON_NAME_LENGTH - 1
	call DexNotebook_PlaceCentered

	ld a, [wDexTab]
	ld hl, .Tabs
	rst JumpTable
	jp HDMATransferTilemapAndAttrmap_Menu

.Tabs:
	table_width 2
	dw DexNotebook_DrawInfo
	dw DexNotebook_DrawBio
	dw DexNotebook_DrawHabitat
	assert_table_length NUM_DEXTABS

.CopyTabs:
	ld c, SCREEN_HEIGHT
.tabs_loop
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	push hl
	ld hl, SCREEN_WIDTH - 1
	add hl, de
	ld d, h
	ld e, l
	pop hl
	dec c
	jr nz, .tabs_loop
	ret

DexNotebook_PlaceCentered:
; Place string de in the middle of c tiles from hl.
	push de
	ld b, 0
.length_loop
	ld a, [de]
	inc de
	inc b
	cp '@'
	jr nz, .length_loop
	pop de
	ld a, c
	inc a
	sub b
	srl a
	ld c, a
	ld b, 0
	add hl, bc
	jp PlaceString

DexNotebook_CopyCategory:
; Copy the category of the Pokemon to wStringBuffer2, and return b:hl after it.
	ld a, [wTempSpecies]
	ld b, a
	farcall GetDexEntryPointer
	ld h, d
	ld l, e
	ld de, wStringBuffer2
.loop
	ld a, b
	call GetFarByte
	inc hl
	ld [de], a
	inc de
	cp '@'
	jr nz, .loop
	ret

DexNotebook_DrawInfo:
	call DexNotebook_CopyCategory
	ld de, wStringBuffer2
	hlcoord 6, 11
	ld c, 11
	call DexNotebook_PlaceCentered

	ld a, [wTempSpecies]
	call DexNotebook_CheckCaught
	push af ; z if it's only been seen
	ld a, [wBaseHP]
	hlcoord 8, 13
	call .PrintWhole
	pop af
	push af
	ld a, [wBaseSpecialAttack]
	hlcoord 14, 13
	call .PrintWhole
	pop af
	push af
	ld a, [wBaseAttack]
	hlcoord 8, 14
	call .PrintSplit
	pop af
	push af
	ld a, [wBaseSpecialDefense]
	hlcoord 14, 14
	call .PrintSplit
	pop af
	push af
	ld a, [wBaseDefense]
	hlcoord 8, 16
	call .PrintWhole
	pop af
	ld a, [wBaseSpeed]
	hlcoord 14, 16
	; fallthrough

.PrintWhole:
	call .GetDigits
	ld b, DEX_DIGIT_TILES
	jr .PlaceDigits

.PrintSplit:
	call .GetDigits
	push hl
	ld b, DEX_DIGIT_TILES + DEX_DIGITS
	call .PlaceDigits
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	ld b, DEX_DIGIT_TILES + 2 * DEX_DIGITS
.PlaceDigits:
	ld de, wStringBuffer2
	ld c, 3
.digit_loop
	ld a, [de]
	inc de
	add b
	ld [hli], a
	dec c
	jr nz, .digit_loop
	ret

.GetDigits:
; Write the three digits of a to wStringBuffer2, or dashes if z.
	push hl
	ld hl, wStringBuffer2
	jr z, .dashes
	ld c, DEX_BLANK_DIGIT
	ld b, 100
	call .Digit
	ld b, 10
	call .Digit
	ld [hl], a
	pop hl
	ret

.dashes
	ld a, DEX_DASH_DIGIT
	ld [hli], a
	ld [hli], a
	ld [hl], a
	pop hl
	ret

.Digit:
; Write a / b and return the rest in a. c is the digit for a leading 0.
	ld d, -1
.divide_loop
	inc d
	sub b
	jr nc, .divide_loop
	add b
	ld e, a
	ld a, d
	and a
	jr nz, .not_zero
	ld a, c
	jr .got_digit
.not_zero
	ld c, 0
.got_digit
	ld [hli], a
	ld a, e
	ret

DexNotebook_DrawBio:
	call DexNotebook_CopyCategory
	push bc
	push hl
	hlcoord 5, 3
	ld de, wStringBuffer2
	call PlaceString
	hlcoord 5, 4
	ld de, .HeightWeight
	call PlaceString
	pop hl
	pop bc
	ld a, [wTempSpecies]
	push hl
	call DexNotebook_CheckCaught
	pop hl
	jr nz, .caught
	hlcoord 5, 8
	ld de, .NotCaught
	jp PlaceString

.caught
	ld a, b
	push bc
	push hl
	call GetFarWord
	ld a, l ; PrintNum needs it the other way around
	ld [wStringBuffer2 + 1], a
	ld a, h
	ld [wStringBuffer2], a
	hlcoord 9, 4
	ld de, wStringBuffer2
	lb bc, 2, (2 << 4) | 4
	call PrintNum
	hlcoord 11, 4
	ld [hl], DEX_FEET_TILE
	hlcoord 14, 4
	ld [hl], DEX_INCHES_TILE
	pop hl
	inc hl
	inc hl
	pop bc
	push bc
	push hl
	ld a, b
	call GetFarWord
	ld a, l
	ld [wStringBuffer2 + 1], a
	ld a, h
	ld [wStringBuffer2], a
	hlcoord 8, 5
	ld de, wStringBuffer2
	lb bc, 2, (4 << 4) | 5
	call PrintNum
	hlcoord 14, 5
	ld de, .Pounds
	call PlaceString
	pop hl
	inc hl
	inc hl
	pop bc
	jr DexNotebook_PlaceDescription

.HeightWeight:
	db "HT<LF>WT@"
.Pounds:
	db "lb@"
.NotCaught:
	db "Catch it to<LF>learn more<LF>about it.@"

DexNotebook_PlaceDescription:
; Place both pages of the description at b:hl, with other line breaks.
	ldh a, [rWBK]
	push af
	ld a, BANK(w6_d000)
	ldh [rWBK], a

; First get it as one line.
	ld de, w6_d000
	ld c, 2
.page_loop
	ld a, b
	call GetFarByte
	inc hl
	cp '@'
	jr z, .end_page
	cp '<NEXT>'
	jr z, .next_line
	cp '#'
	jr z, .poke
	ld [de], a
	inc de
	jr .page_loop

.poke
	push hl
	ld hl, .POKe
	push bc
	ld c, 4
.poke_loop
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .poke_loop
	pop bc
	pop hl
	jr .page_loop

.end_page
	dec c
	jr z, .got_line
.next_line
; A word that was cut in two is whole again.
	dec de
	ld a, [de]
	cp '-'
	jr z, .page_loop
	inc de
	cp ' '
	jr z, .page_loop
	ld a, ' '
	ld [de], a
	inc de
	jr .page_loop

.got_line
	ld a, '@'
	ld [de], a

; Now place it word by word.
	ld de, w6_d000
	hlcoord 5, 6
	ld b, 0 ; tiles used in this line
.word_loop
	push de
	ld c, 0
.length_loop
	ld a, [de]
	inc de
	cp ' '
	jr z, .got_length
	cp '@'
	jr z, .got_length
	inc c
	cp '-'
	jr nz, .length_loop
.got_length
	pop de
	ld a, b
	add c
	cp DEX_TEXT_WIDTH + 1
	call nc, .NewLine
	ld a, c
	and a
	jr z, .word_done
.char_loop
	ld a, b
	cp DEX_TEXT_WIDTH
	call z, .NewLine
	ld a, [de]
	inc de
	ld [hli], a
	inc b
	dec c
	jr nz, .char_loop
.word_done
	ld a, [de]
	cp '@'
	jr z, .done
	cp ' '
	jr nz, .word_loop
	inc de
	ld a, b
	and a
	jr z, .word_loop
	cp DEX_TEXT_WIDTH
	jr z, .word_loop
	inc hl
	inc b
	jr .word_loop

.done
	pop af
	ldh [rWBK], a
	ret

.NewLine:
	ld a, b
	and a
	ret z
	push de
	ld a, SCREEN_WIDTH
	sub b
	ld e, a
	ld d, 0
	add hl, de
	pop de
	ld b, 0
	ret

.POKe:
	db "POKé"

; ---------------------------------------------------------------------------
; where the Pokemon lives

; for each habitat: rings of the world or floors of the dungeons, and times of day
	const_def NUM_WILDS_RINGS
	shift_const DEX_DAY
	shift_const DEX_NIGHT
DEF DEX_RINGS EQU (1 << NUM_WILDS_RINGS) - 1

DexNotebook_DrawHabitat:
	call .FindHabitats
	jp .Draw

.FindHabitats:
	ld hl, wStringBuffer2
	ld bc, NUM_WILDS_HABITATS
	assert NUM_WILDS_HABITATS <= STRING_BUFFER_LENGTH * 2 ; and wStringBuffer3
	xor a
	call ByteFill

; friendly ones, near and far, day and night
	ld hl, WildsFriendlyMons + 1
	ld de, wStringBuffer2
	ld b, NUM_WILDS_HABITATS
.friendly_loop
	ld c, NUM_WILDS_FRIENDLY_SLOTS
.friendly_slot_loop
	call .CheckSlot
	jr nz, .not_friendly
	ld a, DEX_RINGS | DEX_DAY | DEX_NIGHT
	ld [de], a
.not_friendly
	inc hl
	inc hl
	dec c
	jr nz, .friendly_slot_loop
	inc de
	dec b
	jr nz, .friendly_loop

; the others
	ld hl, WildsMons
	ld de, wStringBuffer2
	ld b, NUM_WILDS_HABITATS
.habitat_loop
	push bc
	ld b, 1 << 0 | DEX_DAY
.ring_loop
	call .CheckSlots
	ld a, b
	xor DEX_DAY | DEX_NIGHT
	ld b, a
	call .CheckSlots
	ld a, b
	and DEX_RINGS
	add a
	bit NUM_WILDS_RINGS, a
	jr nz, .rings_done
	or DEX_DAY
	ld b, a
	jr .ring_loop
.rings_done
	inc de
	pop bc
	dec b
	jr nz, .habitat_loop
	ret

.CheckSlots:
; Add b to [de] if it's in one of the slots at hl.
	ld c, NUM_WILDS_SLOTS
.slot_loop
	call .CheckSlot
	jr nz, .next_slot
	ld a, [de]
	or b
	ld [de], a
.next_slot
	inc hl
	dec c
	jr nz, .slot_loop
	ret

.CheckSlot:
; Return z if [hl] is the species.
	assert BANK(WildsMons) == BANK(WildsFriendlyMons)
	push bc
	ld a, BANK(WildsMons)
	call GetFarByte
	ld b, a
	ld a, [wTempSpecies]
	cp b
	pop bc
	ret

.Draw:
; Count them: with many, there is only one line for each.
	ld hl, wStringBuffer2
	lb bc, NUM_WILDS_HABITATS, 0
.count_loop
	ld a, [hli]
	and a
	jr z, .not_counted
	inc c
.not_counted
	dec b
	jr nz, .count_loop
	ld a, c
	and a
	jp z, .Nowhere
	cp 8
	ld a, 2 * SCREEN_WIDTH
	jr c, .got_pitch
	ld a, SCREEN_WIDTH
.got_pitch
	ld [wDexIconPalette], a ; free here

	ld de, wStringBuffer2
	hlcoord 5, 3
	ld b, 0
.draw_loop
	ld a, [de]
	inc de
	and a
	jr z, .next_habitat
	push de
	push bc
	push hl
	call .DrawOne
	pop hl
	ld a, [wDexIconPalette]
	ld c, a
	ld b, 0
	add hl, bc
	pop bc
	pop de
.next_habitat
	inc b
	ld a, b
	cp NUM_WILDS_HABITATS
	jr nz, .draw_loop
	ret

.DrawOne:
; Draw habitat b with places a at hl.
	ld c, a
	push bc
	push hl
	ld a, b
	ld hl, DexHabitatNames
	call GetNthString
	ld d, h
	ld e, l
	pop hl
	push hl
	call PlaceString
	pop hl
	pop bc
	ld a, [wDexIconPalette]
	cp SCREEN_WIDTH
	ret z
	ld de, SCREEN_WIDTH + 1
	add hl, de
	bit DEX_DAY_F, c
	jr z, .no_day
	ld [hl], DEX_SUN_TILE
.no_day
	inc hl
	bit DEX_NIGHT_F, c
	jr z, .no_night
	ld [hl], DEX_MOON_TILE
.no_night
	inc hl
	inc hl
	ld a, b
	ld de, .Cavern
	cp BIOME_UNDERGROUND
	jr nc, .got_last_ring
	cp BIOME_CAVE
	jr nc, .floors
	ld de, .FarAway
.got_last_ring

; They can also appear farther away than the ring of the table (see WildChooseMon).
	bit 0, c
	jr z, .not_near
	ld de, .Near
	jr .got_distance
.not_near
	bit 1, c
	jr z, .got_distance
	ld de, .Farther
.got_distance
	jp PlaceString

.floors
	ld de, .Floor
	push bc
	push hl
	call PlaceString
	pop hl
	ld bc, 6
	add hl, bc
	pop bc
; first floor, then last floor if it isn't the same
	ld a, '1' - 1
	ld b, c
.first_floor_loop
	inc a
	srl b
	jr nc, .first_floor_loop
	ld [hli], a
	ld d, a
	ld a, '1' + NUM_WILDS_RINGS
	ld b, c
rept 8 - NUM_WILDS_RINGS
	sla b
endr
.last_floor_loop
	dec a
	sla b
	jr nc, .last_floor_loop
	cp d
	ret z
	ld [hl], '-'
	inc hl
	ld [hl], a
	ret

.Nowhere:
	call .DrawSkyPlaces
	ret nz
	ld a, [wTempSpecies]
	ld [wCurPartySpecies], a
	farcall GetPreEvolution
	jr nc, .unknown
	ld a, [wCurPartySpecies]
	ld [wNamedObjectIndex], a
	call GetPokemonName
	hlcoord 5, 7
	call PlaceString
; back to this one
	ld a, [wCurSpecies]
	ld [wTempSpecies], a
	ld [wCurPartySpecies], a
	hlcoord 5, 5
	ld de, .EvolvesFrom
	jp PlaceString

.unknown
	hlcoord 5, 5
	ld de, .Unknown
	jp PlaceString

.DrawSkyPlaces:
; The Pokemon doesn't live on the ground. Draw the islands in the sky where it lives, and return nz if there are any.
	ld de, .SkyPlaces
	hlcoord 5, 3
	ld b, FALSE ; any?
.sky_place_loop
	push hl
	ld c, FALSE ; here?
.sky_list_loop
	ld a, [de]
	inc de
	ld l, a
	ld a, [de]
	inc de
	ld h, a
	or l
	jr z, .sky_lists_done
	call .CheckSkyList
	jr .sky_list_loop
.sky_lists_done
	pop hl
	ld a, c
	and a
	jr z, .skip_sky_name
	push de
	push hl
	call PlaceString
	pop hl
	ld bc, 2 * SCREEN_WIDTH
	add hl, bc
	pop de
	ld b, TRUE
.skip_sky_name
	ld a, [de]
	inc de
	cp '@'
	jr nz, .skip_sky_name
	assert .SkyPlacesEnd - .SkyPlaces < $100
	ld a, e
	cp LOW(.SkyPlacesEnd)
	jr nz, .sky_place_loop
	ld a, b
	and a
	ret

.CheckSkyList:
; Set c to TRUE if the species is in the list of sky_mon at hl. The last one has a total chance of 255.
	ld a, BANK(WildSkyChooseMon)
	call GetFarByte
	push af
	inc hl
	ld a, BANK(WildSkyChooseMon)
	call GetFarByte
	inc hl
	push hl
	ld hl, wTempSpecies
	cp [hl]
	pop hl
	jr nz, .not_in_slot
	ld c, TRUE
.not_in_slot
	pop af
	inc a
	jr nz, .CheckSkyList
	ret

.SkyPlaces:
; lists of WildSkyChooseMon, 0, name; the lakes and grottoes have nothing that isn't elsewhere, too
	dw WildSkyChooseMon.JungleMons, WildSkyChooseMon.HighJungleMons, 0
	db "JUNGLE ISLAND@"
	dw WildSkyChooseMon.MagnetMons, WildSkyChooseMon.HighMagnetMons, 0
	db "MAGNET ISLAND@"
	dw WildSkyChooseMon.IceMons, WildSkyChooseMon.HighIceMons, 0
	db "ICE ISLAND@"
	dw WildSkyChooseMon.StormMons, WildSkyChooseMon.HighStormMons, 0
	db "STORM ISLAND@"
	dw WildSkyChooseMon.FireMons, WildSkyChooseMon.HighFireMons, WildSkyChooseMon.LavaMons, 0
	db "FIRE ISLAND@"
	dw WildSkyChooseMon.DayMons, WildSkyChooseMon.NightMons, 0
	db "PALM ISLAND"
	next "FLOWER MEADOW@"
.SkyPlacesEnd:

.EvolvesFrom: db "EVOLVES FROM@"
.Unknown:     db "UNKNOWN@"
.Near:        db "NEAR CAMP@"
.Farther:     db "FARTHER@"
.FarAway:     db "FAR AWAY@"
.Floor:       db "FLOOR @"
.Cavern:      db "BIG CAVERN@"

DexHabitatNames:
	list_start
	li "GRASSLAND"
	li "FOREST"
	li "DESERT"
	li "SNOWFIELD"
	li "HIGHLANDS"
	li "SAVANNA"
	li "DEEP FOREST"
	li "SWAMP"
	li "GRAVEYARD"
	li "VOLCANO"
	li "BEACH"
	li "WATER"
	li "SEA FLOOR"
	li "CAVE"
	li "ICE CAVE"
	li "LAVA CAVE"
	li "SUNKEN RUINS"
; the underground; most are the ones of the Grand Underground in Pokemon Brilliant Diamond
	li "SPACIOUS CAVE"
	li "ICY CAVE"
	li "VOLCANIC CAVE"
	li "GRASSLAND CAVE"
	li "RIVERBANK CAVE"
	li "SANDSEAR CAVE"
	li "DAZZLING CAVE"
	li "SWAMPY CAVE"
	li "PRIMEVAL CAVE"
	li "ACID CAVE"
	li "PRIMEVAL LAKE"
	assert_list_length NUM_WILDS_HABITATS

INCLUDE "data/pokemon/dex_icon_colors.asm"

DexListGFX:
INCBIN "gfx/pokedex/notebook/list.2bpp"
.End:
DexEntryGFX:
INCBIN "gfx/pokedex/notebook/entry.2bpp"
.End:
DexDigitGFX:
INCBIN "gfx/pokedex/notebook/digits.2bpp"
DexSpriteGFX: ; cursor, Poke Ball, arrow, star
INCBIN "gfx/pokedex/notebook/sprites.2bpp"
DexUnknownIconGFX:
INCBIN "gfx/pokedex/notebook/unknown.2bpp"

DexListTilemap: INCBIN "gfx/pokedex/notebook/list.tilemap"
DexListAttrmap: INCBIN "gfx/pokedex/notebook/list.attrmap"
DexInfoTilemap: INCBIN "gfx/pokedex/notebook/info.tilemap"
DexInfoAttrmap: INCBIN "gfx/pokedex/notebook/info.attrmap"
DexPageTilemap: INCBIN "gfx/pokedex/notebook/page.tilemap"
DexPageAttrmap: INCBIN "gfx/pokedex/notebook/page.attrmap"

DexTabTilemaps:
	table_width 2 * SCREEN_HEIGHT * 2
	INCBIN "gfx/pokedex/notebook/tabs1.tilemap"
	INCBIN "gfx/pokedex/notebook/tabs1.attrmap"
	INCBIN "gfx/pokedex/notebook/tabs2.tilemap"
	INCBIN "gfx/pokedex/notebook/tabs2.attrmap"
	INCBIN "gfx/pokedex/notebook/tabs3.tilemap"
	INCBIN "gfx/pokedex/notebook/tabs3.attrmap"
	assert_table_length NUM_DEXTABS

DexListPals:
INCLUDE "gfx/pokedex/notebook/list.pal"
DexEntryPals:
INCLUDE "gfx/pokedex/notebook/entry.pal"
DexSpritePals:
INCLUDE "gfx/pokedex/notebook/sprites.pal"
DexPanelPals: ; two for each type
INCLUDE "gfx/pokedex/notebook/panels.pal"

INCLUDE "engine/pokemon/mon_notebook.asm"


; Icons from the Minidex by Chamber, Solo0993, Blue Emerald, Lake, Neslug, Pikachu25 and Ryta
SECTION "Pokedex Icons", ROMX

DexIconGFX: ; the left tiles of each, then the right ones
INCBIN "gfx/pokedex/notebook/icons.2bpp", 0, NUM_POKEMON * 4 * TILE_SIZE


SECTION "Pokedex Panels", ROMX

DexPanelGFX: ; for each type, a panel for the left and one for the right
INCBIN "gfx/pokedex/notebook/panels.2bpp"
