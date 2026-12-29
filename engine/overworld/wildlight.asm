; Some Pokemon glow at night: the tiles around them get a copy of their palette in warm colors.
; Those copies go in whatever background palettes the screen doesn't need. Everyone who isn't
; near a light is darker at night.

	assert BANK(wWildLitTiles) == BANK(wWildNaturalAttributes)
	assert BANK(wWildLitTiles) == BANK(wWildLights)
	assert BANK(wWildLitTiles) == BANK(wBGPals1)
	assert LOW(wWildLitTiles) == 0 && LOW(wWildNaturalAttributes) == 0
	assert HIGH(wWildLitTiles) & 3 == 0 && HIGH(wWildNaturalAttributes) & 3 == 0

MACRO light_tiles
; Call \1 for each tile lit by the object at column b, row c of the background map, with hl
; pointing to the tile in wWildLitTiles. \1 has to preserve hl, bc and d.
; With ON_SCREEN, leave out the tiles that aren't on the screen.
	ld a, c
	sub WILD_LIGHT_HEIGHT / 2
	and TILEMAP_WIDTH - 1
	ld c, a
	ld de, WildLightShape
.row\@
	push bc
IF _NARG == 2
	ld hl, wWildLightScreenY
	ld a, c
	sub [hl]
	and TILEMAP_HEIGHT - 1
	cp SCREEN_HEIGHT
	jr nc, .skip_row\@
ENDC
	ld a, [de]
	inc de
	add b
	and TILEMAP_WIDTH - 1
	ld b, a
	ld a, [de]
	inc de
	push de
	push af
	ld a, c
	call WildGetLitTile
	pop af
	ld c, a
IF _NARG == 2
	ld a, [wWildLightScreenX]
	ld d, a
ENDC
.tile\@
IF _NARG == 2
	ld a, l
	sub d
	and TILEMAP_WIDTH - 1
	cp SCREEN_WIDTH
	call c, \1
ELSE
	call \1
ENDC
	call WildNextLightColumn
	dec c
	jr nz, .tile\@
	pop de
IF _NARG == 2
	jr .next_row\@
.skip_row\@
	inc de
	inc de
.next_row\@
ENDC
	pop bc
	inc c
	ld a, c
	and TILEMAP_WIDTH - 1
	ld c, a
	ld a, [de]
	cp $80
	jr nz, .row\@
	ret
ENDM

WildLightShape:
; first column, number of tiles in each row
	table_width 2
	db -2, 4
	db -3, 6
	db -4, 8
	db -4, 8
	db -4, 8
	db -3, 6
	db -2, 4
	assert_table_length WILD_LIGHT_HEIGHT
	db $80

WildUpdateLight:
; Move the light along with the Pokemon. Called on every overworld update.
	ld a, [wStateFlags]
	bit TEXT_STATE_F, a
	ret nz
	ld a, [wMapTileset]
	cp TILESET_WILDS
	ret nz
	ld a, BANK(wWildLightFlags)
	ld hl, wWildLightFlags
	call GetFarWRAMByte
	ld b, a
	call WildCheckIfDark
	ld a, TRUE
	jr z, .got_time
	bit WILD_LIGHT_ON_F, b
	ret z
	xor a
.got_time
	push af

	ld hl, wBGMapAnchor
	ld a, [hli]
	ld [wWildLightAnchor], a
	ld h, [hl]
	ld l, a
	ld a, h
	ld [wWildLightAnchor + 1], a
	ld a, l
	and TILEMAP_WIDTH - 1
	ld [wWildLightScreenX], a
	add hl, hl
	add hl, hl
	add hl, hl
	ld a, h
	and TILEMAP_HEIGHT - 1
	ld [wWildLightScreenY], a

	ld c, 0
	ld hl, wWildLightObjects
.object_loop
	push bc
	push hl
	call WildGetLightObject
	pop hl
	ld bc, WILD_LIGHT_OBJECT_LENGTH
	add hl, bc
	pop bc
	inc c
	ld a, c
	cp NUM_WILD_LIGHTS
	jr nz, .object_loop

	call WildGetLightPlace
	ld a, l
	ld [wWildLightPlace], a
	ld a, h
	ld [wWildLightPlace + 1], a

	pop bc ; TRUE if it's night
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildLitTiles)
	ldh [rWBK], a
	ld hl, wWildLightFlags
	dec b
	jr z, .night
	res WILD_LIGHT_ON_F, [hl]
	bit WILD_LIGHT_RELOAD_F, [hl]
	call nz, WildReloadLight
.remove_loop
	call WildMoveNextLight
	jr c, .remove_loop
	call WildClearLight
	call WildApplyLightPals
	jr .got_light

.night
	bit WILD_LIGHT_ON_F, [hl]
	jr z, .reload
	bit WILD_LIGHT_RELOAD_F, [hl]
	jr z, .loaded
.reload
	set WILD_LIGHT_ON_F, [hl]
	call WildReloadLight
.loaded
; Do one thing at a time, to keep up with the player.
	call WildScrollLight
	jr c, .moved
	call WildMoveNextLight
	jr c, .moved
	ld a, [wWildLightFlags]
	bit WILD_LIGHT_RETRY_F, a
	call nz, WildRedoLight
.moved
	ld a, [wWildLightFlags]
	bit WILD_LIGHT_REDO_F, a
	call nz, WildRedoLight
	call WildFlickerLight
	ld a, [wWildLightFlags]
	bit WILD_LIGHT_NEW_PALS_F, a
	call nz, WildApplyLightPals
.got_light
	call WildGetLitObjects
	pop af
	ldh [rWBK], a

	ld a, [wWildLitObjects]
	cp b
	ret z
	ld a, b
	ld [wWildLitObjects], a
	call WildLoadMonPals
	farcall ApplyWildMonPals
	ret

WildCheckIfDark:
; Return z if it's night outside.
	ld a, [wMapTileset]
	cp TILESET_WILDS
	ret nz
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	cp NITE_F
	ret

WildGetLightPlace:
; Return where the player is in hl.
	ld a, [wXCoord]
	ld l, a
	ld a, [wWildOriginX]
	add a
	add l
	ld l, a
	ld a, [wYCoord]
	ld h, a
	ld a, [wWildOriginY]
	add a
	add h
	ld h, a
	ret

WildGetLightObject:
; Fill the entry at hl in wWildLightObjects for visible Pokemon c, the player or the campfire.
	push hl
	ld a, c
	cp NUM_WILD_MONS + 1
	jr z, .campfire
	cp NUM_WILD_MONS
	jr nz, .mon
; The one the player rides may glow.
	ld a, [wPlayerState]
	cp PLAYER_RIDE
	jr nc, .mounted
; Someone in the party may be using FLASH.
	ld a, [wWildRepel]
	cp WILD_USING_FLASH
	ld a, 0
	jr nz, .got_mount
	ld a, PIKACHU ; anyone who glows
	jr .got_mount
.mounted
	ld a, [wWildMount]
.got_mount
	push af
	xor a ; the player
	jr .got_object
.mon
	call WildGetMonSpecies
	jr z, .no_object
	push af
	call WildGetMonMapObject
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	jr nz, .got_object
	pop af
.no_object
	pop hl
	ld [hl], 0
	ret

.campfire
	farcall WildGetCampfireTile
	jr nc, .no_object
	pop hl
	push hl
	inc hl
	ld a, d
	ld [hli], a
	ld [hl], e
	pop hl
	ld [hl], 1 << WILD_LIGHT_OBJECT_F
	jr .check_place

.got_object
	call GetObjectStruct
; find the tile of its center
	ld hl, OBJECT_SPRITE_X
	add hl, bc
	ld a, [hl]
	ld hl, OBJECT_SPRITE_X_OFFSET
	add hl, bc
	add [hl]
	ld hl, wPlayerBGMapOffsetX
	add [hl]
	ld hl, hSCX
	call .GetTile
	ld d, a
	ld hl, OBJECT_SPRITE_Y
	add hl, bc
	ld a, [hl]
	ld hl, OBJECT_SPRITE_Y_OFFSET
	add hl, bc
	add [hl]
	ld hl, wPlayerBGMapOffsetY
	add [hl]
	ld hl, hSCY
	call .GetTile
	ld e, a

	pop af
	pop hl
	ld b, a
	ld [hl], 1 << WILD_LIGHT_OBJECT_F
	push hl
	inc hl
	ld a, d
	ld [hli], a
	ld [hl], e

; does it glow, and is any of its light on the screen?
	pop hl
	ld a, b
	and a
	ret z
	push hl
	dec a
	ld c, a
	ld b, 0
	ld hl, WildMonAttributes
	add hl, bc
	bit GLOWS_AT_NIGHT_F, [hl]
	pop hl
	ret z
.check_place
	call WildCheckIfDark
	ret nz
	ld a, [wWildLightScreenX]
	ld b, a
	ld a, d
	sub b
	add WILD_LIGHT_WIDTH / 2 - 1
	and TILEMAP_WIDTH - 1
	cp SCREEN_WIDTH + WILD_LIGHT_WIDTH - 1
	ret nc
	ld a, [wWildLightScreenY]
	ld b, a
	ld a, e
	sub b
	add WILD_LIGHT_HEIGHT / 2
	and TILEMAP_HEIGHT - 1
	cp SCREEN_HEIGHT + WILD_LIGHT_HEIGHT - 1
	ret nc
	set WILD_LIGHT_GLOWS_F, [hl]
	ret

.GetTile:
	add [hl]
	add TILE_WIDTH + TILE_WIDTH / 2
	rrca
	rrca
	rrca
	and TILEMAP_WIDTH - 1
	ret

; The functions below run with BANK(wWildLitTiles) on.

WildMoveNextLight:
; Move a light that isn't at its object anymore: add it at the new place, then remove it from
; the old one. Return no carry if they're all right.
	ld c, NUM_WILD_LIGHTS
.loop
	push bc
; start with the one after the last one that moved
	ld hl, wWildNextLight
	ld a, [hl]
	inc a
	cp NUM_WILD_LIGHTS
	jr nz, .got_light
	xor a
.got_light
	ld [hl], a
	ld c, a
	add a
	add c
	assert WILD_LIGHT_OBJECT_LENGTH == 3
	ld c, a
	ld b, 0
	ld hl, wWildLightObjects
	add hl, bc
	ld d, h
	ld e, l
	ld hl, wWildLights
	add hl, bc
	pop bc
	ld a, [de]
	xor [hl]
	and 1 << WILD_LIGHT_GLOWS_F
	jr nz, .moved
	bit WILD_LIGHT_GLOWS_F, [hl]
	jr z, .next
	inc hl
	inc de
	ld a, [de]
	cp [hl]
	jr nz, .moved_column
	inc hl
	inc de
	ld a, [de]
	cp [hl]
	jr nz, .moved_row
.next
	dec c
	jr nz, .loop
	and a
	ret

.moved_row
	dec hl
	dec de
.moved_column
	dec hl
	dec de
.moved
	push de
	push hl
	push hl
	ld h, d
	ld l, e
	call .GetLight
	call nz, WildAddLight
	pop hl
	call .GetLight
	call nz, WildRemoveLight
	pop de
	pop hl
	ld bc, WILD_LIGHT_OBJECT_LENGTH
	call CopyBytes
	scf
	ret

.GetLight:
	bit WILD_LIGHT_GLOWS_F, [hl]
	inc hl
	ld b, [hl]
	inc hl
	ld c, [hl]
	ret

WildAddLight:
	light_tiles .AddTile
.AddTile:
	ld a, [hl]
	inc [hl]
	and a
	ret nz
	jp WildLightTile

WildRemoveLight:
	light_tiles .RemoveTile
.RemoveTile:
	dec [hl]
	ret nz
; back to normal
	push hl
	ld a, h
	sub HIGH(wWildLitTiles) - HIGH(wWildNaturalAttributes)
	ld h, a
	ld a, [hl]
	bit WILD_TILE_UNKNOWN_F, a
	call z, WildWriteAttribute
	pop hl
	ret

WildMarkLight:
; Like WildAddLight, but the tiles look right already.
	light_tiles .MarkTile
.MarkTile:
	inc [hl]
	ret

WildLightTile:
; Show the tile at hl in wWildLitTiles with a lit palette.
	push hl
	push bc
	ld a, h
	sub HIGH(wWildLitTiles) - HIGH(wWildNaturalAttributes)
	ld h, a
	ld a, [hl]
	bit WILD_TILE_UNKNOWN_F, a
	jr nz, .done
	call WildGetLitAttributes
	call WildWriteAttribute
.done
	pop bc
	pop hl
	ret

WildGetLitTile:
; Point hl to the tile at column b, row a in wWildLitTiles.
	rrca
	rrca
	rrca
	ld l, a
	and HIGH(TILEMAP_AREA - 1)
	add HIGH(wWildLitTiles)
	ld h, a
	ld a, l
	and -TILEMAP_WIDTH & $ff
	or b
	ld l, a
	ret

WildNextLightColumn:
; Move hl to the next column of the background map, which wraps around.
	inc l
	ld a, l
	and TILEMAP_WIDTH - 1
	ret nz
	ld a, l
	sub TILEMAP_WIDTH
	ld l, a
	ret

WildWriteAttribute:
; Write a to the background map, for the tile at hl in wWildNaturalAttributes.
	push hl
	ld b, a
	ld a, h
	and HIGH(TILEMAP_AREA - 1)
	or HIGH(vTilemap0)
	ld h, a
	di
	ld a, 1
	ldh [rVBK], a
.wait
	ldh a, [rSTAT]
	and STAT_BUSY
	jr nz, .wait
	ld [hl], b
	ldh [rVBK], a
	ei
	pop hl
	ret

WildGetLitAttributes:
; Return attributes a with a lit palette instead. If there's none, find an unused palette for
; it. hl points to the tile in wWildNaturalAttributes.
	push de
	ld b, a
	and BG_PALETTE
	add LOW(wWildLitPalettes)
	ld e, a
	ld d, HIGH(wWildLitPalettes)
	ld a, [de]
	and a
	jr nz, .got_palette
	call WildCheckTileOnScreen
	jr nc, .none
	call WildFindLitPalette
	jr nz, .got_palette
	ld a, [wWildLightFlags]
	set WILD_LIGHT_FAILED_F, a
	set WILD_LIGHT_RETRY_F, a
	ld [wWildLightFlags], a
.none
	ld a, b
	pop de
	ret

.got_palette
	xor b
	and BG_PALETTE
	xor b
	pop de
	ret

WildCheckTileOnScreen:
; Return carry if tile hl of the background map is on the screen.
	push hl
	push de
	ld a, [wWildLightScreenX]
	ld d, a
	ld a, l
	sub d
	and TILEMAP_WIDTH - 1
	cp SCREEN_WIDTH
	jr nc, .got_column
	add hl, hl
	add hl, hl
	add hl, hl
	ld a, [wWildLightScreenY]
	ld d, a
	ld a, h
	sub d
	and TILEMAP_HEIGHT - 1
	cp SCREEN_HEIGHT
.got_column
	pop de
	pop hl
	ret

WildFindLitPalette:
; Find a palette for the lit version of the one whose entry in wWildLitPalettes is de. Return
; it in a, or 0 if there is none.
	push hl
	call WildFindFreePalette
	jr z, .done
	ld [de], a
	inc [hl] ; in wWildLentPalettes
	ld hl, wWildLightFlags
	set WILD_LIGHT_NEW_PALS_F, [hl]
; other tiles may have missed it
	bit WILD_LIGHT_FAILED_F, [hl]
	jr z, .no_redo
	set WILD_LIGHT_REDO_F, [hl]
.no_redo
	and a
.done
	pop hl
	ret

WildFindFreePalette:
; Return a palette that nobody uses in a, with hl pointing to it in wWildLentPalettes, or
; return z if there is none.
	push bc
	ld bc, .Palettes
.loop
	ld a, [bc]
	inc bc
	and a
	jr z, .done
	add LOW(wWildUsedPalettes)
	ld l, a
	ld h, HIGH(wWildUsedPalettes)
	ld a, [hl]
	set 3, l
	assert wWildLastUsedPalettes == wWildUsedPalettes + 8
	or [hl]
	set 4, l
	assert wWildLentPalettes == wWildUsedPalettes + 3 * 8
	or [hl]
	jr nz, .loop
	ld a, l
	sub LOW(wWildLentPalettes)
.done
	pop bc
	ret

.Palettes:
; Start with the ones that most screens don't need. Text boxes load PAL_BG_TEXT again, so it's
; fine for tiles that WildLightAttrmap doesn't light.
	db PAL_BG_RED, PAL_BG_ROOF, PAL_BG_YELLOW, PAL_BG_WATER, PAL_BG_BROWN, PAL_BG_GREEN
	db PAL_BG_TEXT, 0

WildReloadLight:
; The whole screen has been loaded, with the light from wWildLights (see WildLightAttrmap).
	ld hl, wWildNaturalAttributes
	ld bc, TILEMAP_AREA
	ld a, 1 << WILD_TILE_UNKNOWN_F
	call ByteFill
	ld hl, wWildLitTiles
	ld bc, TILEMAP_AREA
	xor a
	call ByteFill
	ld hl, wWildPaletteCounts
	ld bc, 2 * 8
	xor a
	call ByteFill

	ld a, 1
	ldh [rWBK], a
	farcall _LoadWildsAttrmap
	ld a, BANK(wWildLitTiles)
	ldh [rWBK], a
	decoord 0, 0, wAttrmap
	call WildGetScreenAttributes
	ld b, SCREEN_HEIGHT
.row
	push hl
	ld c, SCREEN_WIDTH
.column
	ld a, [de]
	inc de
	ld [hl], a
	call WildCountPalette
	call WildNextLightColumn
	dec c
	jr nz, .column
	pop hl
	call WildNextLightRow
	dec b
	jr nz, .row

; any palettes that are still in use at the edge of the screen are unknown
	ld hl, wWildLastUsedPalettes
	ld c, 8
	ld a, TRUE
.unknown_loop
	ld [hli], a
	dec c
	jr nz, .unknown_loop
	call WildCheckUsedPalettes

; the lights are still at the same place on the screen
	call WildGetScreenScroll
	ld hl, wWildLights
	ld a, NUM_WILD_LIGHTS
.light_loop
	push af
	push de
	ld c, [hl]
	inc hl
	ld a, [hl]
	add d
	and TILEMAP_WIDTH - 1
	ld b, a
	ld [hli], a
	ld a, [hl]
	add e
	and TILEMAP_HEIGHT - 1
	bit WILD_LIGHT_GLOWS_F, c
	ld c, a
	ld [hli], a
	push hl
	call nz, WildMarkLight
	pop hl
	pop de
	pop af
	dec a
	jr nz, .light_loop

	call WildSaveLightAnchor
	ld hl, wWildLightFlags
	res WILD_LIGHT_RELOAD_F, [hl]
	set WILD_LIGHT_REDO_F, [hl]
	ret

WildGetScreenScroll:
; Return how far the screen has moved on the background map: columns in d, rows in e.
	ld hl, wWildLightLastScreenX
	ld a, [wWildLightScreenX]
	sub [hl]
	and TILEMAP_WIDTH - 1
	ld d, a
	inc hl
	ld a, [wWildLightScreenY]
	sub [hl]
	and TILEMAP_HEIGHT - 1
	ld e, a
	ret

WildGetScreenAttributes:
; Point hl to the top left corner of the screen in wWildNaturalAttributes.
	ld hl, wWildLightAnchor
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, h
	and HIGH(TILEMAP_AREA - 1)
	or HIGH(wWildNaturalAttributes)
	ld h, a
	ret

WildNextLightRow:
; Move hl to the next row of wWildNaturalAttributes, which wraps around.
	ld a, l
	add TILEMAP_WIDTH
	ld l, a
	ret nc
	ld a, h
	inc a
	and HIGH(TILEMAP_AREA - 1)
	or HIGH(wWildNaturalAttributes)
	ld h, a
	ret

WildSaveLightAnchor:
	ld a, [wWildLightScreenX]
	ld [wWildLightLastScreenX], a
	ld a, [wWildLightScreenY]
	ld [wWildLightLastScreenY], a
	ret

WildScrollLight:
; If the player took a step, handle the new tiles and return carry.
	call WildGetScreenScroll
	ld a, d
	or e
	jr nz, .scrolled

; Once the screen doesn't move anymore, the edge that was left behind doesn't matter.
	ld a, [wWildLightFlags]
	bit WILD_LIGHT_EDGE_F, a
	ret z
	ld a, [wWildLightScreenX]
	add a
	add a
	add a
	ld b, a
	ldh a, [hSCX]
	sub b
	and a
	ret nz
	ld a, [wWildLightScreenY]
	add a
	add a
	add a
	ld b, a
	ldh a, [hSCY]
	sub b
	and a
	ret nz
	ld hl, wWildLastUsedPalettes
	ld c, 8
	xor a
.clear_loop
	ld [hli], a
	dec c
	jr nz, .clear_loop
	ld hl, wWildLightFlags
	res WILD_LIGHT_EDGE_F, [hl]
	bit WILD_LIGHT_FAILED_F, [hl]
	ret z
	set WILD_LIGHT_RETRY_F, [hl]
	ret

.scrolled
	call .RemoveEdge
	jr c, .got_length
; the player can't get that far in one step
	call WildReloadLight
	scf
	ret
.got_length
	push bc
	call .CopyAttributes
	call WildSaveLightAnchor

	ld hl, wWildUsedPalettes
	ld de, wWildLastUsedPalettes
	ld bc, 8
	call CopyBytes
	call WildCheckUsedPalettes
	pop bc

; light the new tiles
	ld de, wBGMapBufferPointers
	ld hl, wBGMapPalBuffer
.light_loop
	push bc
	call .GetTile
	push de
	call .LightTile
	inc hl
	inc c ; next column
	call .LightTile
	inc hl
	pop de
	pop bc
	dec c
	jr nz, .light_loop
	scf
	ret

.RemoveEdge:
; Forget the tiles that aren't on the screen anymore. Return how many pairs of new ones there
; are in c, and carry if the player has taken a single step.
; d, e = columns, rows
	ld a, [wWildLightLastScreenY]
	rrca
	rrca
	rrca
	ld l, a
	and HIGH(TILEMAP_AREA - 1)
	or HIGH(wWildNaturalAttributes)
	ld h, a
	ld a, l
	and -TILEMAP_WIDTH & $ff
	ld l, a
	ld a, [wWildLightLastScreenX]
	or l
	ld l, a
	ld a, e
	and a
	jr z, .horizontal
	ld a, d
	and a
	ret nz

	lb bc, 2, SCREEN_WIDTH
	ld a, e
	cp 2
	jr z, .remove ; down
	cp TILEMAP_HEIGHT - 2
	jr nz, .too_far
	ld de, (SCREEN_HEIGHT - 2) * TILEMAP_WIDTH ; up
	add hl, de
	ld a, h
	and HIGH(TILEMAP_AREA - 1)
	or HIGH(wWildNaturalAttributes)
	ld h, a
	jr .remove

.horizontal
	lb bc, SCREEN_HEIGHT, 2
	ld a, d
	cp 2
	jr z, .remove ; right
	cp TILEMAP_WIDTH - 2
	jr nz, .too_far
	ld a, l ; left
	and -TILEMAP_WIDTH & $ff
	ld d, a
	ld a, l
	add SCREEN_WIDTH - 2
	and TILEMAP_WIDTH - 1
	or d
	ld l, a
.remove
	push bc
.row
	push bc
	push hl
.column
	ld a, [hl]
	push hl
	and BG_PALETTE
	add LOW(wWildPaletteCounts)
	ld l, a
	ld h, HIGH(wWildPaletteCounts)
	ld a, [hl]
	dec [hl]
	and a
	jr nz, .removed
	set 3, l
	dec [hl]
.removed
	pop hl
	call WildNextLightColumn
	dec c
	jr nz, .column
	pop hl
	call WildNextLightRow
	pop bc
	dec b
	jr nz, .row
	pop bc
	ld a, b
	cp 2
	jr z, .got_pairs
	ld c, b
.got_pairs
	scf
	ret

.too_far
	and a
	ret

.CopyAttributes:
	ld de, wBGMapBufferPointers
	ld hl, wBGMapPalBuffer
.copy_loop
	push bc
	call .GetTile
	ld a, [hli]
	ld [bc], a
	call WildCountPalette
	inc c
	ld a, [hli]
	ld [bc], a
	call WildCountPalette
	pop bc
	dec c
	jr nz, .copy_loop
	ret

.GetTile:
; Point bc to the next tile from de in wWildNaturalAttributes.
	ld a, [de]
	inc de
	ld c, a
	ld a, [de]
	inc de
	and HIGH(TILEMAP_AREA - 1)
	or HIGH(wWildNaturalAttributes)
	ld b, a
	ret

.LightTile:
; Light tile bc if it needs that. hl points to its attributes in wBGMapPalBuffer, which may
; or may not be on the background map already.
	push hl
	push bc
	ld d, h
	ld e, l
	ld h, b
	ld l, c
	ld a, h
	add HIGH(wWildLitTiles) - HIGH(wWildNaturalAttributes)
	ld h, a
	ld a, [hl]
	ld h, b
	and a
	jr z, .unlit
	ld a, [hl]
	call WildGetLitAttributes
	ld [de], a
	call WildWriteAttribute
.unlit
	pop bc
	pop hl
	ret

WildCountPalette:
; Add a tile with attributes a to the ones on the screen.
	push hl
	and BG_PALETTE
	add LOW(wWildPaletteCounts)
	ld l, a
	ld h, HIGH(wWildPaletteCounts)
	inc [hl]
	jr nz, .done
	set 3, l
	inc [hl]
.done
	pop hl
	ret

WildCheckUsedPalettes:
; Find out which palettes the screen needs, and take them back from the light.
	ld hl, wWildPaletteCounts
	ld de, wWildUsedPalettes
	ld c, 8
.used_loop
	ld a, [hl]
	set 3, l
	or [hl]
	res 3, l
	ld [de], a
	inc l
	inc e
	dec c
	jr nz, .used_loop

	ld hl, wWildLightFlags
	set WILD_LIGHT_EDGE_F, [hl]
	bit WILD_LIGHT_FAILED_F, [hl]
	jr z, .check_lent
	set WILD_LIGHT_RETRY_F, [hl]
.check_lent
	ld c, 8
	ld de, wWildLitPalettes
.lent_loop
	ld a, [de]
	and a
	jr z, .next
	add LOW(wWildUsedPalettes)
	ld l, a
	ld h, HIGH(wWildUsedPalettes)
	ld a, [hl]
	and a
	jr z, .next
	call WildReturnLitPalette
	ld hl, wWildLightFlags
	set WILD_LIGHT_REDO_F, [hl]
	set WILD_LIGHT_NEW_PALS_F, [hl]
.next
	inc e
	dec c
	jr nz, .lent_loop
	ret

WildReturnLitPalette:
; Forget the lit palette at de in wWildLitPalettes. Preserves c and de.
	ld a, [de]
	add LOW(wWildLentPalettes)
	ld l, a
	ld h, HIGH(wWildLentPalettes)
	xor a
	ld [hl], a
	ld [de], a
	ret

WildRedoLight:
; Light all of the tiles again, with palettes only for those on the screen.
	ld hl, wWildNeededPalettes
	ld c, 8
	xor a
.clear_loop
	ld [hli], a
	dec c
	jr nz, .clear_loop
	ld hl, WildNeedLight
	call .ForEachLight

	ld c, 8
	ld de, wWildLitPalettes
.palette_loop
	ld a, [de]
	and a
	jr z, .next
	ld a, e
	add wWildNeededPalettes - wWildLitPalettes
	ld l, a
	ld h, d
	ld a, [hl]
	and a
	call z, WildReturnLitPalette
.next
	inc e
	dec c
	jr nz, .palette_loop

; give the others to those with the most tiles
.assign_loop
	xor a
	call .FindPalette
	jr z, .assigned
	ld e, a
	ld d, HIGH(wWildLitPalettes)
	push bc
	call WildFindLitPalette
	pop bc
	jr nz, .assign_loop

; none left; does one with far fewer tiles have a palette?
	push de
	push bc
	ld a, TRUE
	call .FindPalette
	ld e, a
	ld d, HIGH(wWildLitPalettes)
	ld a, c
	pop bc
	jr z, .give_up
	add a
	cp b
	jr nc, .give_up
	call WildReturnLitPalette
	ld hl, wWildLightFlags
	set WILD_LIGHT_REDO_F, [hl]
	pop de
	jr .assign_loop

.give_up
	pop de
	ld a, e
	add wWildNeededPalettes - wWildLitPalettes
	ld l, a
	ld h, d
	ld [hl], 0
	jr .assign_loop

.assigned
	ld hl, wWildLightFlags
	res WILD_LIGHT_RETRY_F, [hl]
	bit WILD_LIGHT_REDO_F, [hl]
	ret z ; nothing has changed

	res WILD_LIGHT_FAILED_F, [hl]
	ld hl, WildRepeatLight
	call .ForEachLight
	ld hl, wWildLightFlags
	res WILD_LIGHT_REDO_F, [hl]
	res WILD_LIGHT_RETRY_F, [hl]
	ret

.FindPalette:
; If a is FALSE, find the palette without a lit version that the most tiles need. Return its
; entry in wWildLitPalettes in a and the number of tiles in b, or z if there is none.
; If a is TRUE, find the one with a lit version that the fewest tiles need, with the number in c.
	ld b, 0
	ld c, -1
	ld d, a
	ld e, 0 ; none
	ld hl, wWildNeededPalettes
.find_loop
	push hl
	ld a, l
	sub wWildNeededPalettes - wWildLitPalettes
	ld l, a
	ld a, [hl]
	pop hl
	and a
	jr nz, .has_palette
	bit 0, d
	jr nz, .find_next
	ld a, b
	cp [hl]
	jr nc, .find_next
	ld b, [hl]
	jr .found
.has_palette
	bit 0, d
	jr z, .find_next
	ld a, [hl]
	cp c
	jr nc, .find_next
	ld c, a
.found
	ld a, l
	sub wWildNeededPalettes - wWildLitPalettes
	ld e, a
.find_next
	inc l
	ld a, l
	cp LOW(wWildNeededPalettes) + 8
	jr nz, .find_loop
	ld a, e
	and a
	ret

.ForEachLight:
; Call hl for each light.
	ld de, wWildLights
	ld a, NUM_WILD_LIGHTS
.light_loop
	push af
	push de
	push hl
	ld a, [de]
	bit WILD_LIGHT_GLOWS_F, a
	jr z, .no_light
	inc de
	ld a, [de]
	ld b, a
	inc de
	ld a, [de]
	ld c, a
	call _hl_
.no_light
	pop hl
	pop de
	ld a, e
	add WILD_LIGHT_OBJECT_LENGTH
	ld e, a
	pop af
	dec a
	jr nz, .light_loop
	ret

WildRepeatLight:
	light_tiles WildLightTile, ON_SCREEN

WildNeedLight:
	light_tiles .NeedTile, ON_SCREEN
.NeedTile:
	push hl
	ld a, h
	sub HIGH(wWildLitTiles) - HIGH(wWildNaturalAttributes)
	ld h, a
	ld a, [hl]
	and BG_PALETTE
	add LOW(wWildNeededPalettes)
	ld l, a
	ld h, HIGH(wWildNeededPalettes)
	inc [hl]
	pop hl
	ret

WildClearLight:
; Forget all lights.
	ld hl, wWildLightState
	ld bc, wWildLightStateEnd - wWildLightState
	xor a
	jp ByteFill

WildFlickerLight:
	ld hl, wWildLights
	ld a, [hli]
FOR n, 1, NUM_WILD_LIGHTS
	inc hl
	inc hl
	or [hl]
	inc hl
ENDR
	and 1 << WILD_LIGHT_GLOWS_F
	ret z
	ld hl, wWildLightTimer
	ld a, [hl]
	and a
	jr z, .change
	dec [hl]
	ret
.change
	call Random
	ld c, a
	and 3
	add 2
	ld [hl], a
	ld a, c
	swap a
	and 3
	jr z, .got_brightness
	dec a
.got_brightness
	ld hl, wWildLightBrightness
	cp [hl]
	ret z
	ld [hl], a
	ld hl, wWildLightFlags
	set WILD_LIGHT_NEW_PALS_F, [hl]
	ret

WildApplyLightPals:
; Show the lit palettes, and the normal ones that aren't lit anymore.
	ld hl, wWildLightFlags
	res WILD_LIGHT_NEW_PALS_F, [hl]
	ld a, BANK(wTimeOfDayPal)
	ldh [rWBK], a
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	ld hl, WildsPalette
	ld bc, 8 palettes
	call AddNTimes
	ld a, BANK(wWildLitTiles)
	ldh [rWBK], a
	ld a, BANK(WildsPalette)
	ld de, wBGPals1
	ld bc, PAL_BG_TEXT palettes
	call FarCopyBytes
	farcall WildLoadAreaColors
	ld a, TRUE
	ld c, 8
	call WildCopyLightPals
	ld hl, wBGPals1
	ld de, wBGPals2
	ld bc, 8 palettes
	call CopyBytes
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

WildLoadLightPals::
; The palettes of the map have just been loaded. Put the lit ones back.
	ld a, [wMapTileset]
	cp TILESET_WILDS
	ret nz
	call WildCheckIfDark
	ld d, FALSE
	jr nz, .got_time
	inc d
.got_time
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildLitTiles)
	ldh [rWBK], a
	ld a, d
	ld c, PAL_BG_TEXT
	call WildCopyLightPals
	pop af
	ldh [rWBK], a
	ret

WildCopyLightPals:
; Fill the palettes in wBGPals1 that the light uses, if they're below c. If a is FALSE, it's not night anymore, but
; the tiles still have them, so just copy the normal ones.
	ld b, a
	ld de, wWildLitPalettes
.loop
	ld a, [de]
	and a
	jr z, .next
	cp c
	jr nc, .next
	push de
	push bc
	push af
	ld a, e
	sub LOW(wWildLitPalettes)
	ld hl, wBGPals1
	dec b
	jr nz, .got_table
	ld c, a
	ld a, [wWildColors]
	and WILD_MIX_PALETTE
	swap a
	cp c
	ld a, c
	jr z, .mix
	cp PAL_BG_RED + 1
	assert PAL_BG_GRAY == 0 && PAL_BG_RED == 1
	jr nc, .usual_colors
	call .CheckVolcano
	jr nz, .volcano
.usual_colors
	ld hl, wWildLightBrightness
	ld c, [hl]
	swap c
	srl c
	add c ; 8 palettes each
	ld hl, WildLightPalettes
.got_table
	call .GetPalette
.got_light
	ld d, h
	ld e, l
	pop af
	ld hl, wBGPals1
	call .GetPalette
	ld c, 1 palettes
.copy_loop
	ld a, [de]
	inc de
	ld [hli], a
	dec c
	jr nz, .copy_loop
	pop bc
	pop de
.next
	inc e
	ld a, e
	cp LOW(wWildLitPalettes) + 8
	jr nz, .loop
	ret

.volcano
	ld hl, wWildLightBrightness
	ld c, [hl]
	swap c ; 2 palettes each
	ld b, 0
	ld hl, WildVolcanoLightPalettes
	add hl, bc
	call .GetPalette
	jr .got_light

.mix
	ld a, [wWildLightBrightness]
	ld hl, WildMixLightPalettes
	call .GetPalette
	jr .got_light

.CheckVolcano:
; Return nz if palette a has the colors of a volcano. Clobbers only hl.
	ld hl, wWildColors
	assert WILD_VOLCANO_LAVA_F == 0 && WILD_VOLCANO_GROUND_F == 1
	and a
	jr z, .gray
	bit WILD_VOLCANO_LAVA_F, [hl]
	ret
.gray
	bit WILD_VOLCANO_GROUND_F, [hl]
	ret

.GetPalette:
; Point hl to palette a from there.
	add a
	add a
	add a
	assert 1 palettes == 8
	ld c, a
	ld b, 0
	add hl, bc
	ret

WildLightPalettes:
; the day and night colors mixed, with a warm tint; three times, from dim to bright
	table_width 8 palettes
INCLUDE "gfx/tilesets/wilds_light.pal"
	assert_table_length NUM_WILD_LIGHT_LEVELS

WildVolcanoLightPalettes:
; likewise, for the rock and lava of volcanoes
	table_width 2 palettes
	RGB 08,06,08, 13,09,10, 05,03,06, 01,00,02
	RGB 08,06,08, 31,21,06, 26,08,03, 06,01,03
	RGB 11,08,08, 18,11,10, 07,04,05, 02,01,02
	RGB 11,08,08, 31,22,07, 27,08,03, 07,02,02
	RGB 16,11,09, 25,16,11, 11,06,05, 03,02,02
	RGB 16,11,09, 31,25,08, 29,10,03, 09,02,02
	assert_table_length NUM_WILD_LIGHT_LEVELS

WildMixLightPalettes:
	table_width 1 palettes
INCLUDE "gfx/tilesets/wilds_mix_light.pal"
	assert_table_length NUM_WILD_LIGHT_LEVELS

WildLightAttrmap::
; wAttrmap has just been filled for the whole screen. If the player hasn't moved since the
; last update, put the light back, so it stays there when a menu or a text box shows up.
	call WildGetLightPlace
	ld a, [wWildLightPlace]
	xor l
	ld b, a
	ld a, [wWildLightPlace + 1]
	xor h
	or b
	ld b, a
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildLitTiles)
	ldh [rWBK], a
	ld a, b
	and a
	jr z, .same_place
	call WildClearLight
	jr .done

.same_place
	ld hl, wWildLightFlags
	bit WILD_LIGHT_ON_F, [hl]
	jr z, .done
	set WILD_LIGHT_RELOAD_F, [hl]
	ld hl, wWildLights
	ld a, NUM_WILD_LIGHTS
.light_loop
	push af
	push hl
	bit WILD_LIGHT_GLOWS_F, [hl]
	inc hl
	call nz, .LightScreen
	pop hl
	ld bc, WILD_LIGHT_OBJECT_LENGTH
	add hl, bc
	pop af
	dec a
	jr nz, .light_loop
.done
	pop af
	ldh [rWBK], a
	ret

.LightScreen:
	ld a, [wWildLightLastScreenX]
	ld b, a
	ld a, [hli]
	sub b
	ld b, a
	ld a, [wWildLightLastScreenY]
	ld c, a
	ld a, [hl]
	sub c
	sub WILD_LIGHT_HEIGHT / 2
	ld c, a
	ld de, WildLightShape
.row
	ld a, c
	and TILEMAP_HEIGHT - 1
	cp SCREEN_HEIGHT
	jr nc, .next_row
	push bc
	push de
	ld bc, SCREEN_WIDTH
	ld hl, wAttrmap
	call AddNTimes
	pop de
	pop bc
	push bc
	push de
	ld a, [de]
	inc de
	add b
	ld b, a
	ld a, [de]
	ld c, a
.column
	ld a, b
	and TILEMAP_WIDTH - 1
	cp SCREEN_WIDTH
	jr nc, .next_column
	push hl
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	and BG_PALETTE
	add LOW(wWildLitPalettes)
	ld e, a
	ld d, HIGH(wWildLitPalettes)
	ld a, [de]
	and a
	jr z, .no_palette
	cp PAL_BG_TEXT
	jr z, .no_palette
	xor [hl]
	and BG_PALETTE
	xor [hl]
	ld [hl], a
.no_palette
	pop hl
.next_column
	inc b
	dec c
	jr nz, .column
	pop de
	pop bc
.next_row
	inc c
	inc de
	inc de
	ld a, [de]
	cp $80
	jr nz, .row
	ret

WildGetLitObjects:
; Return in b who is bright: a bit for each entry in wWildLightObjects.
	ld b, 0
	ld c, 1
	ld hl, wWildLightObjects
.loop
	push hl
	bit WILD_LIGHT_GLOWS_F, [hl]
	jr nz, .bright
	bit WILD_LIGHT_OBJECT_F, [hl]
	jr z, .next
	ld a, [wWildLightFlags]
	bit WILD_LIGHT_ON_F, a
	jr z, .next
	inc hl
	ld a, [hli]
	ld d, [hl]
	push bc
	ld b, a
	ld a, d
	call WildGetLitTile
	pop bc
	ld a, [hl]
	and a
	jr z, .next
.bright
	ld a, b
	or c
	ld b, a
.next
	pop hl
	ld de, WILD_LIGHT_OBJECT_LENGTH
	add hl, de
	sla c
	bit NUM_WILD_LIGHTS, c
	jr z, .loop
	ret

WildDarkenObjects:
; At night, darken the palettes of the player and the visible Pokemon that aren't in
; wWildLitObjects. Only the palettes of the Pokemon have been loaded.
	call WildCheckIfDark
	ret nz
	ldh a, [rWBK]
	push af
	call .GetPlayerPalette
	push af
	ld c, a
	ld b, 0
	ld hl, MapObjectPals palette (NITE_F * 8)
	add hl, bc
	ld de, wOBPals1
	call .AddPalette
	ld bc, 1 palettes
	ld a, BANK(wOBPals1)
	ldh [rWBK], a
	ld a, BANK(MapObjectPals)
	call FarCopyBytes
	ld a, BANK(wPlayerState)
	ldh [rWBK], a
	pop af

	ld hl, wWildLitObjects
	bit NUM_WILD_MONS, [hl]
	jr nz, .player_done
	call .Darken
	ld a, [wPlayerState]
	cp PLAYER_RIDE
	ld a, PAL_OW_ROCK * 8
	call nc, .Darken
.player_done
	ld c, 0
	ld a, [wWildLitObjects]
.loop
	rrca
	push af
	jr c, .next
	push bc
	call WildGetMonSpecies
	jr z, .no_mon
	call WildGetMonPalette
	add a
	add a
	add a
	call .Darken
.no_mon
	pop bc
.next
	pop af
	inc c
	bit 2, c
	assert NUM_WILD_MONS == 4
	jr z, .loop
	pop af
	ldh [rWBK], a
	ret

.GetPlayerPalette:
	ld a, [wPlayerGender]
	and 1 << PLAYERGENDER_FEMALE_F
	assert PAL_OW_RED == 0 && PAL_OW_BLUE == 1
	add a
	add a
	add a
	ret

.AddPalette:
; de += bc
	ld a, e
	add c
	ld e, a
	ret

.Darken:
; Halve the red and green of colors 1 and 2 in the palette at wOBPals1 + a, and some of the blue.
	ld c, a
	ld b, 0
	ld hl, wOBPals1 + COLOR_SIZE
	add hl, bc
	ldh a, [rWBK]
	push af
	ld a, BANK(wOBPals1)
	ldh [rWBK], a
	ld b, 2
.color_loop
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ld a, d
	rrca
	rrca
	and %11111
	ld c, a ; blue
	srl d
	rr e
	ld a, d
	and %1
	ld d, a
	ld a, e
	and %11101111
	ld e, a
; blue * 5 / 8 + 4
	ld a, c
	srl a
	srl c
	srl c
	srl c
	add c
	add 4
	add a
	add a
	or d
	ld [hld], a
	ld a, e
	ld [hli], a
	inc hl
	dec b
	jr nz, .color_loop
	pop af
	ldh [rWBK], a
	ret
