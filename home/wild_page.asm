; The highest bits of block coordinates in the generated world (see WILDS_PAGE_MASK in
; constants/wilds_constants.asm)

WildGetBlockPage::
; Return the page of block d, e in a, which has to be less than 128 blocks away from the origin of the
; current area. Preserves all other registers.
	push hl
	push bc
	ld hl, wWildOriginY
	ld a, e
	call .IsPastEdge
	add a
	ld b, a
	assert wWildOriginX == wWildOriginY - 1
	dec hl
	ld a, d
	call .IsPastEdge
	or b
	ld hl, wWildPage
	xor [hl]
	pop bc
	pop hl
	ret

.IsPastEdge:
; Return 1 if the coordinate a is on another page than the origin's at hl: either it's higher, but
; there was a borrow, or it's lower without one.
	sub [hl]
	rla
	adc 0
	and 1
	ret

WildIsBlockNear::
; Return z if block d, e, whose coordinates are close to the current area, is really there and not on
; another page: a is its page.
	push bc
	ld b, a
	call WildGetBlockPage
	cp b
	pop bc
	ret

WildGetCampDistance::
; Return how many blocks away from the camp block d, e of page a is, along the longer axis, or 255 if
; it's even more. Preserves de.
	push bc
	ld c, a
	ld a, d
	sub WILDS_CAMP_X
	call .GetDistance
	ld b, a
	ld a, e
	sub WILDS_CAMP_Y
	call .GetDistance
	cp b
	jr nc, .done
	ld a, b
.done
	pop bc
	ret

.GetDistance:
; The highest bit is in bit 0 of c, and there may be a borrow from it. Move on to the next one.
	rr c
	jr nc, .first_half
	bit 7, c
	ret nz
	jr .negative
.first_half
	bit 7, c
	ret z
.negative
	cpl
	inc a
	ret nz
	dec a ; 256
	ret

WildGetPlayerDistance::
; Return WildGetCampDistance for the player.
	ld hl, wWildOriginX
	ld a, [wXCoord]
	srl a
	add [hl]
	ld d, a
	inc hl
	ld a, [wYCoord]
	srl a
	add [hl]
	ld e, a
	call WildGetBlockPage
	jr WildGetCampDistance

; sWildBuilds and sWildFurniture have as many entries. In all of these, bc is how many of them are
; left, including the one that's meant. SRAM has to be open. They preserve all other registers.

WildIsBuildEntryHere::
; Return z if the block in the entry of sWildBuilds at hl is really there, if it's close to the
; current area.
	push de
	inc hl
	ld d, [hl] ; WILD_BUILD_X
	inc hl
	ld e, [hl] ; WILD_BUILD_Y
	dec hl
	dec hl
	call WildIsBuildHere
	pop de
	ret

WildIsFurnitureEntryHere::
; Likewise for sWildFurniture.
	push de
	ld d, [hl] ; WILD_FURNITURE_X
	inc hl
	ld e, [hl] ; WILD_FURNITURE_Y
	dec hl
	call WildIsFurnitureHere
	pop de
	ret

WildIsBuildHere::
; Likewise, if the entry has block d, e.
	push hl
	ld hl, sWildBuildPages
	jr WildCompareEntryPage

WildIsFurnitureHere::
	push hl
	ld hl, sWildFurniturePages
WildCompareEntryPage:
	call WildGetEntryPage
	call WildIsBlockNear
	pop hl
	ret

WildSetBuildPage::
; The entry has got block d, e.
	push hl
	ld hl, sWildBuildPages
	jr WildStoreEntryPage

WildSetFurniturePage::
	push hl
	ld hl, sWildFurniturePages
WildStoreEntryPage:
	call WildGetBlockPage
	call WildSetEntryPage
	pop hl
	ret

WildGetEntryPage::
; Return the page of the entry in a. hl points to the pages, and is overwritten.
	call WildFindEntryPage
	push bc
	ld b, a
	ld a, [hl]
.loop
	dec b
	jr z, .done
	rrca
	rrca
	jr .loop
.done
	and WILDS_PAGE_MASK
	pop bc
	ret

WildSetEntryPage::
; Set the page of the entry to a. hl points to the pages, and is overwritten.
	push de
	ld e, a
	call WildFindEntryPage
	push bc
	ld b, a
	ld d, WILDS_PAGE_MASK
.loop
	dec b
	jr z, .done
	sla d
	sla d
	sla e
	sla e
	jr .loop
.done
	ld a, d
	cpl
	and [hl]
	or e
	ld [hl], a
	pop bc
	pop de
	ret

WildFindEntryPage:
; Point hl to the byte with the entry's page. a = which pair of its bits that is, from 1 up.
	push bc
	dec bc
	ld a, c
	and 4 - 1
	inc a
	srl b
	rr c
	srl b
	rr c
	add hl, bc
	pop bc
	ret
