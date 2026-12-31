; The shrines of Articuno, Zapdos and Moltres above the clouds: one on an ice, a storm and a fire
; island (see engine/overworld/wildsky.asm). They're the shrine of Shamouti Island in Pokemon Orange
; (https://github.com/PiaCarrot/pokeorange), in the colors of each kind of island.
;
; Each has an area of its own, in the middle of a region of its kind, with its own tileset. The
; region is chosen by the seed. There's no other land in that area, nor in what's visible from it.

; A place is a byte: the region's column in the lowest three bits, its row in the next ones, and which of
; the 2x2 areas in the middle of the region it is.
DEF SKY_SHRINE_COLUMN_F EQU 6
DEF SKY_SHRINE_ROW_F    EQU 7

; what the neighboring areas leave empty, in blocks from the shrine's area
DEF SKY_SHRINE_GAP        EQU 4
DEF SKY_SHRINE_EMPTY_SIZE EQU WILDS_AREA_SIZE + 2 * SKY_SHRINE_GAP

WildFindSkyShrines::
; Choose the places of the shrines.
	ld c, 0
.shrine
	push bc
	call .Find
	pop bc
	ld b, 0
	ld hl, wWildSkyShrines
	add hl, bc
	ld [hl], a
	inc c
	ld a, c
	cp NUM_WILD_SKY_SHRINES
	jr nz, .shrine
	ret

.Find:
; Return the place of shrine c in a: the first region of its kind, if the 64 of them are in some
; order that starts anywhere.
	ld b, 0
	ld hl, wWildSeed
	add hl, bc
	ld a, [wWildSeed + 3]
	swap a
	xor [hl]
	ld b, a
	add a
	add a
	add b
	add c
	ld b, a
	ld l, 64
.region
	call .GetRegion
	push hl
	push bc
	farcall WildGetSkyKindOfRegion
	ld a, c
	pop bc
	pop hl
	sub SKY_KIND_ICE
	cp c
	ld a, b
	ret z
	add 27 ; any odd number; bits 6 and 7 may also change
	ld b, a
	dec l
	jr nz, .region
; This world has none. The one that is the farthest from the pavilion always has normal islands.
	ld a, [wWildSeed + 3]
	xor SKY_SEED
	and $f0
	add SKY_PAVILION_AREA_Y
	call .GetPavilionRegion
	xor 4
	add a
	add a
	add a
	ld b, a
	ld a, [wWildSeed + 1]
	xor SKY_SEED
	and $f0
	add SKY_PAVILION_AREA_X
	call .GetPavilionRegion
	xor 4
	add c ; not the same one for all shrines
	and %111
	or b
	ret

.GetPavilionRegion:
; the bits of the page and of the area, as in WildGetSkyRegionKind
	ld h, a
	swap a
	and $f
	bit 7, h
	jr z, .got_pavilion_area
	add 16
.got_pavilion_area
	srl a
	srl a
	ret

.GetRegion:
; Return the region of place b in d, e.
	ld a, b
	and %111
	ld d, a
	ld a, b
	rrca
	rrca
	rrca
	and %111
	ld e, a
	ret

WildGetSkyShrineArea:
; Return the column and row of the area with shrine c in d, e. Preserves bc. This is called from any
; WRAM bank.
	push bc
	ld b, 0
	ld hl, wWildSkyShrines
	add hl, bc
	ldh a, [rWBK]
	ld c, a
	ld a, BANK(wWildSkyShrines)
	ldh [rWBK], a
	ld b, [hl]
	ld a, c
	ldh [rWBK], a
	call WildFindSkyShrines.GetRegion
	ld a, d
	add a
	bit SKY_SHRINE_COLUMN_F, b
	jr z, .left
	inc a
.left
	add a
	ld d, a
	ld a, e
	add a
	bit SKY_SHRINE_ROW_F, b
	jr z, .top
	inc a
.top
	add a
	ld e, a
; That's 0 or 2 more than the first area of the region, and the middle ones are at 1 and 2.
	ld a, d
	call .ToMiddle
	ld d, a
	ld a, e
	call .ToMiddle
	ld e, a
	pop bc
	ret

.ToMiddle:
	bit 1, a
	ret nz
	inc a
	ret

WildGetSkyArea:
; Return the column and row of the current area in d, e. Preserves bc.
	push bc
	ld a, [wWildOriginX]
	ld d, a
	ld a, [wWildOriginY]
	ld e, a
	ld a, [wWildPage]
	ld b, a
	call WildBlockToSkyArea
	pop bc
	ret

WildBlockToSkyArea:
; Return the column and row of the area with block d, e on page b in d, e.
	assert WILDS_PAGE_X_F == 0 && WILDS_PAGE_Y_F == 1
	ld a, d
	call .Get
	ld d, a
	ld a, e
	call .Get
	ld e, a
	ret

.Get:
	swap a
	and $f
	rr b
	ret nc
	add 16
	ret

WildIsSkyShrineArea::
; Return carry if the player is in the area of a shrine above the clouds, and which one in c.
	ld a, [wWildSky]
	and a
	ret z
	ld c, 0
.loop
	call WildGetSkyShrineDistance
	or b
	scf
	ret z
	inc c
	ld a, c
	cp NUM_WILD_SKY_SHRINES
	jr nz, .loop
	and a
	ret

WildGetSkyShrineDistance:
; Return how many areas shrine c is to the right of the current area in b, and below it in a, both
; from -16 to 15. Preserves c.
	call WildGetSkyArea
	push de
	call WildGetSkyShrineArea
	pop hl
	ld a, d
	sub h
	call .Wrap
	ld b, a
	ld a, e
	sub l
.Wrap:
	and %11111
	bit 4, a
	ret z
	or %11100000
	ret

WildUpdateSkyShrine::
; Called all the time outside of dungeons. If the player is at a shrine, return carry, so that no other
; Pokemon appear. Put its own one there when it's about to come into view.
	ld a, [wWildSky]
	and a
	ret z
	call .Cry
	ld a, [wPlayerState]
	cp PLAYER_DIVE
	jr z, .no
	call WildIsSkyShrineArea
	ret nc
	assert LEGEND_ARTICUNO == 0
	farcall WildIsLegendAround
	jr nc, .quiet
	lb de, SKY_SHRINE_MON_X, SKY_SHRINE_MON_Y
	farcall WildPlaceSkyLegend
.quiet
	scf
	ret
.no
	and a
	ret

.Cry:
; When the player comes to another area, they hear a Pokemon whose shrine is up to two areas away.
	call WildGetSkyArea
	ld a, e
	swap a
	add a
	xor d
	inc a ; 0 for none yet
	ld hl, wWildSkyShrineLastArea
	cp [hl]
	ret z
	ld [hl], a
	ld c, 0
.cry_loop
	call WildGetSkyShrineDistance
	add 2
	cp 5
	jr nc, .next_cry
	ld a, b
	add 2
	cp 5
	jr nc, .next_cry
	farcall WildIsLegendAround
	jr nc, .next_cry
	assert LEGEND_ARTICUNO == 0 && LEGEND_ZAPDOS == 1 && LEGEND_MOLTRES == 2
	assert ARTICUNO + 1 == ZAPDOS && ZAPDOS + 1 == MOLTRES
	ld a, c
	add ARTICUNO
	jp PlayMonCry2
.next_cry
	inc c
	ld a, c
	cp NUM_WILD_SKY_SHRINES
	jr nz, .cry_loop
	ret

WildFindNextSkyShrine:
; While an area is generated: return carry if there's a shrine there or in an area next to it. Then b, c =
; where the first block of the buffer is, from the first one of the shrine's area, and e = which one it is.
; The page is that of the first block of the buffer.
	ld a, [wWildGenPage]
	ld b, a
	ld a, [wWildGenX]
	add SKY_OFFSET_X
	add MAP_CONNECTION_PADDING_WIDTH
	ld d, a
	jr nc, .same_column
	ld a, b
	xor 1 << WILDS_PAGE_X_F
	ld b, a
.same_column
	ld a, [wWildGenY]
	add SKY_OFFSET_Y
	add MAP_CONNECTION_PADDING_WIDTH
	ld e, a
	jr nc, .same_row
	ld a, b
	xor 1 << WILDS_PAGE_Y_F
	ld b, a
.same_row
	call WildBlockToSkyArea
	ld c, 0
.loop
	push de
	call WildGetSkyShrineArea
	pop hl
	ld a, h
	sub d
	call .IsNext
	jr nc, .next
	ld b, a
	ld a, l
	sub e
	call .IsNext
	jr nc, .next
	ld e, c
	ld c, a
	ret
.next
	ld d, h
	ld e, l
	inc c
	ld a, c
	cp NUM_WILD_SKY_SHRINES
	jr nz, .loop
	and a
	ret

.IsNext:
; Return carry if a is -1, 0 or 1, with the blocks for that many areas in a.
	inc a
	and %11111
	cp 3
	ret nc
	dec a
	swap a
	and $f0
	sub MAP_CONNECTION_PADDING_WIDTH
	scf
	ret

WildClearSkyShrine::
; Remove the land around a shrine from the noise in wWildGenRows.
	call WildFindNextSkyShrine
	ret nc
	ld hl, SKY_FIRST_ROW + SKY_CORNERS - SKY_MARGIN
	ld e, -SKY_MARGIN
.row
	ld a, c
	add e
	add SKY_SHRINE_GAP
	cp SKY_SHRINE_EMPTY_SIZE
	jr nc, .next_row
	push hl
	ld d, -SKY_MARGIN
.column
	ld a, b
	add d
	add SKY_SHRINE_GAP
	cp SKY_SHRINE_EMPTY_SIZE
	jr nc, .next_column
	push hl
	ld [hl], 0
	ld a, l
	add SKY_LAKE_NOISE - SKY_CORNERS
	ld l, a
	ld [hl], 0
	pop hl
.next_column
	inc l
	inc d
	ld a, d
	cp WILDS_BUFFER_SIZE + 1 + SKY_MARGIN
	jr nz, .column
	pop hl
.next_row
	ld a, l
	add SKY_STRIDE
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	inc e
	ld a, e
	cp WILDS_BUFFER_SIZE + 1 + SKY_MARGIN
	jr nz, .row
	ret

WildPlaceSkyShrine::
; Put the island of a shrine in wWildNextBlocks. The rocks that float in the air around it are removed,
; because its tileset doesn't have them.
	call WildFindNextSkyShrine
	ret nc
	ld a, e
	add SKY_KIND_ICE ; a world without such a region has the shrine elsewhere
	ld [wWildGenRows + SKY_KIND], a
	ld hl, wWildNextBlocks
	ld e, 0
.row
	ld d, 0
.column
	ld a, c
	add e
	add SKY_SHRINE_GAP
	cp SKY_SHRINE_EMPTY_SIZE
	jr nc, .next
	ld a, b
	add d
	add SKY_SHRINE_GAP
	cp SKY_SHRINE_EMPTY_SIZE
	jr nc, .next
	ld a, [hl]
	cp ICE_FLOATING
	jr z, .floating
	cp MAGNET_FLOATING_ROCK
	jr nz, .not_floating
.floating
	ld [hl], SKY_CLEAR
.not_floating
; The island is only visible from its own area.
	ld a, b
	and c
	cp -MAP_CONNECTION_PADDING_WIDTH
	jr nz, .next
	ld a, b
	cp c
	call z, .PlaceBlock
.next
	inc hl
	inc d
	ld a, d
	cp WILDS_BUFFER_SIZE
	jr nz, .column
	inc e
	ld a, e
	cp WILDS_BUFFER_SIZE
	jr nz, .row
	ret

.PlaceBlock:
	ld a, d
	sub MAP_CONNECTION_PADDING_WIDTH
	cp WILDS_AREA_SIZE
	ret nc
	ld a, e
	sub MAP_CONNECTION_PADDING_WIDTH
	cp WILDS_AREA_SIZE
	ret nc
	push bc
	push de
	push hl
	swap a
	ld l, a
	ld a, d
	sub MAP_CONNECTION_PADDING_WIDTH
	add l
	ld l, a
	ld a, [wWildGenRows + SKY_KIND]
	call WildGetSkyShrineBlock
	pop hl
	pop de
	pop bc
	and a
	ret z
	ld [hl], a
	ret

WildGetSkyShrineBlock:
; Return block l of the area with the shrine on islands of SKY_KIND_* a.
	ld h, 0
	ld bc, WildSkyShrineBlocks
	add hl, bc
	sub SKY_KIND_ICE
	add h
	ld h, a
	ld a, [hl]
	ret

INCLUDE "data/wild/sky_shrines.asm"

WildFindSkyMapShrine::
; For the sky map: the blocks of the noise from b, c on page e on are about to be drawn, up to 32 of
; them. Return carry if a shrine may be there, with the low bytes of the noise's coordinates of its area in b, c.
	ld a, b
	add SKY_OFFSET_X
	ld d, a
	ld a, e
	jr nc, .same_column
	xor 1 << WILDS_PAGE_X_F
.same_column
	ld b, a
	ld a, c
	add SKY_OFFSET_Y
	ld e, a
	jr nc, .same_row
	ld a, b
	xor 1 << WILDS_PAGE_Y_F
	ld b, a
.same_row
	call WildBlockToSkyArea
	ld c, 0
.loop
	push de
	call WildGetSkyShrineArea
	pop hl
; from two areas before it to the one after it
	ld a, d
	sub h
	inc a
	and %11111
	cp 5
	jr nc, .next
	ld a, e
	sub l
	inc a
	and %11111
	cp 5
	jr nc, .next
	ld a, d
	swap a
	and $f0
	sub SKY_OFFSET_X
	ld b, a
	ld a, e
	swap a
	and $f0
	sub SKY_OFFSET_Y
	ld c, a
	scf
	ret
.next
	ld d, h
	ld e, l
	inc c
	ld a, c
	cp NUM_WILD_SKY_SHRINES
	jr nz, .loop
	and a
	ret

WildGetSkyMapShrineColor::
; Return in c what the sky map has at b, c in the area with a shrine: 0 for air, 1 for ground, 2 for the shrine.
	ld a, c
	swap a
	and $f0
	or b
	ld l, a
	ld h, 0
	ld bc, WildSkyShrineBlocks
	add hl, bc
	ld a, [hl]
	ld c, 0
	and a
	ret z
	inc c
	cp SKY_SHRINE_BLOCKS
	ret c
	inc c
	ret
