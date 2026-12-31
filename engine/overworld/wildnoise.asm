; The noise of the generated world. This is included by every bank that needs it, after a label of its own
; and with NOISE_TABLE as the name of the copy of wildsky_permutation.asm in that bank.

.GetNoise:
; Return the noise at grid point d, e in a. Preserves all other registers.
	ld a, [wWildGenAmplitude]
	bit NOISE_LARGE_F, a
	jr nz, .large
.GetPoint:
	push hl
	ld a, [wWildGenSalt1]
	call .Hash
	ld a, [wWildGenAmplitude]
	and %111
.amplitude_loop
	srl l
	dec a
	jr nz, .amplitude_loop
	ld a, [wWildGenAmplitude]
	and 1 << NOISE_RAISED_F
	assert 1 << NOISE_RAISED_F == 16
	add l
	add WILDS_NOISE_MARGIN
	pop hl
	ret

.Hash:
; Return a hash of point d, e in l, for salt a.
	ld h, HIGH(NOISE_TABLE)
	xor d
	ld l, a
	ld a, [hl]
	xor e
	ld l, a
	ld a, [wWildGenSalt2]
	xor [hl]
	ld l, a
	ld l, [hl]
	ret

.large
; Every other point of every other row is a real one.
	push hl
	push bc
	push de
	ld b, d
	ld c, e
	srl d
	srl e
	call .GetRow
	bit 0, c
	jr z, .got_average
	ld l, a
	inc e
	res 3, e
	call .GetRow
	add l
	rra
.got_average
	ld h, a
	ld a, b
	or c
	rra
	ld a, h
	jr nc, .done
	ld d, b
	ld e, c
	ld b, a
	ld a, [wWildGenSalt1]
	xor $55
	call .Hash
; 0 to 31, or up to 38
	ld a, l
	rrca
	rrca
	rrca
	and %11111
	ld c, a
	ld h, 16
	ld a, [wWildGenAmplitude]
	bit NOISE_ROUGH_F, a
	jr z, .got_offset
	ld a, c
	srl a
	srl a
	add c
	ld c, a
	ld h, 19
.got_offset
	ld a, b
	add c
	sub h
	jr c, .too_low
	cp WILDS_NOISE_MARGIN
	jr nc, .not_too_low
.too_low
	ld a, WILDS_NOISE_MARGIN
.not_too_low
	cp WILDS_NOISE_MARGIN + 128
	jr c, .done
	ld a, WILDS_NOISE_MARGIN + 127
.done
	pop de
	pop bc
	pop hl
	ret

.GetRow:
; Return the average of the points that are the closest to column b in row e.
	call .GetPoint
	bit 0, b
	ret z
	push de
	ld h, a
	inc d
	res 3, d ; there are eight
	call .GetPoint
	add h
	rra
	pop de
	ret
