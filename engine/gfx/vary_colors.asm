; Small differences in color between Pokemon of the same species, from their DVs. After
; Polished Crystal's engine/gfx/vary_colors.asm, with the DVs of the official games.

VaryMonColors::
; Change the two colors at wVariedMonColors for the DVs at bc. Preserve de.
; Shiny Pokemon keep their colors, so that they're easy to recognize.
	push bc
	farcall CheckShininess
	pop bc
	ret c
	push de
	ld a, [bc]
	ld d, a ; Attack and Defense
	inc bc
	ld a, [bc]
	ld e, a ; Speed and Special

; The light color: HP for red, Attack for green, Defense for blue
	ld hl, wVariedMonColors
	call .GetHPDV
	call .VaryRed
	ld a, d
	swap a
	call .VaryGreen
	ld a, d
	call .VaryBlue

; The dark color: Speed for red, Special for green and blue
	inc hl
	ld a, e
	swap a
	call .VaryRed
	ld a, e
	call .VaryGreen
	ld a, e
	call .VaryBlue
	pop de
	ret

.GetHPDV:
; Combine the last bit of each DV in de in a, like the games do.
	ld a, d
	swap a
	and 1 ; Attack
	add a
	ld c, a
	ld a, d
	and 1 ; Defense
	or c
	add a
	ld c, a
	ld a, e
	swap a
	and 1 ; Speed
	or c
	add a
	ld c, a
	ld a, e
	and 1 ; Special
	or c
	ret

.VaryRed:
; Change the red of the color at hl for the DV in the low nybble of a.
	ld c, a
	ld a, [hl]
	and %00011111
	call .VaryChannel
	xor [hl]
	and %00011111
	xor [hl]
	ld [hl], a
	ret

.VaryBlue:
; The blue of the color whose second byte is at hl.
	ld c, a
	ld a, [hl]
	rrca
	rrca
	and %00011111
	call .VaryChannel
	add a
	add a
	xor [hl]
	and %01111100
	xor [hl]
	ld [hl], a
	ret

.VaryGreen:
; The green of the color at hl. Return the address of its second byte in hl.
	ld c, a
	ld a, [hli]
	and %11100000
	ld b, a
	ld a, [hl]
	and %00000011
	or b
	swap a
	rrca ; ggg000GG -> 000GGggg
	and %00011111
	call .VaryChannel
	rlca
	swap a
	ld b, a
	xor [hl]
	and %00000011
	xor [hl]
	ld [hld], a
	ld a, b
	xor [hl]
	and %11100000
	xor [hl]
	ld [hli], a
	ret

.VaryChannel:
; Add bits 0-1 of c to the channel in a and subtract bits 2-3, so that DVs in general don't make
; colors lighter or darker. What goes past the limit comes back.
	ld b, a
	ld a, c
	and %1100
	rrca
	rrca
	cpl
	inc a
	add b
	ld b, a
	ld a, c
	and %0011
	add b
	bit 7, a
	jr z, .not_negative
	cpl
	inc a
	ret
.not_negative
	cp %00011111 + 1
	ret c
	cpl
	add 2 * %00011111 + 1
	ret
