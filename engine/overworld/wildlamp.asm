; Lamps are pieces in sWildBuilds that light the ground around them at night, like a campfire. There are only
; NUM_WILD_LIGHTS lights, so that's the two lamps that are the nearest to the player, or one if there's a
; campfire. Lamps after the first MAX_WILD_LAMPS in the area stay dark.

WildAddLamp::
; Remember the lamp in cell d, e of wWildBuildGrid. Preserves bc and de.
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildLampCount)
	ldh [rWBK], a
	ld hl, wWildLampCount
	ld a, [hl]
	cp MAX_WILD_LAMPS
	jr nc, .done
	inc [hl]
	add a
	add LOW(wWildLamps)
	ld l, a
	adc HIGH(wWildLamps)
	sub l
	ld h, a
	ld a, d
	sub (MAP_CONNECTION_PADDING_WIDTH + 1) * 2
	ld [hli], a
	ld a, e
	sub (MAP_CONNECTION_PADDING_WIDTH + 1) * 2
	ld [hl], a
.done
	pop af
	ldh [rWBK], a
	ret

WildGetLampOnScreen::
; Return the coordinates of lamp WILD_LAMP_* b in d, e, like WildGetCampfireOnScreen. Return carry if there
; is one near the screen.
; what to add to a lamp's cell: 4, 4 is where the player is or is walking to
	ld a, [wPlayerMapX]
	cpl
	add 1 + 4 + 4
	ld d, a
	ld a, [wPlayerMapY]
	cpl
	add 1 + 4 + 4
	ld e, a
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildLampCount)
	ldh [rWBK], a
	ld hl, wWildNearLamps
	ld a, -1
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	push bc
	push de
	ld a, [wWildLampCount]
	ld b, a
	ld c, 0
	ld hl, wWildLamps
.loop
	ld a, c
	cp b
	jr nc, .got_nearest
	pop de
	push de
	push bc
	push hl
	call .GetPlace
	call c, .CheckDistance
	pop hl
	inc hl
	inc hl
	pop bc
	inc c
	jr .loop

.got_nearest
	pop de
	pop bc
	ld a, [wWildNearLamps] ; the nearest one
	ld c, a
	ld a, b
	cp WILD_LAMP_NEAREST
	jr z, .got_lamp
	and a
	assert WILD_LAMP_FIRST == 0
	ld a, [wWildNearLamps + 2]
	jr nz, .last
	cp c
	jr nc, .got_lamp
	ld c, a
	jr .got_lamp
.last
	cp c
	jr c, .got_lamp
	ld c, a
.got_lamp
	ld a, c
	cp -1
	jr z, .none
	add a
	ld c, a
	ld b, 0
	ld hl, wWildLamps
	add hl, bc
	call .GetPlace
.none
	ld b, a ; nothing changes f below
	pop hl
	ld a, h
	ldh [rWBK], a
	ret

.GetPlace:
; Add the lamp's cell at hl to d, e. Return carry if it's near the screen.
	ld a, [hli]
	add d
	ld d, a
	ld a, [hl]
	add e
	ld e, a
	add 4
	cp 4 + SCREEN_HEIGHT / 2 + 4
	ret nc
	ld a, d
	add 4
	cp 4 + SCREEN_WIDTH / 2 + 4
	ret

.CheckDistance:
; Lamp c is at d, e. Is it one of the nearest two?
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
	ld hl, wWildNearLamps + 1
	cp [hl]
	jr c, .nearest
	ld hl, wWildNearLamps + 3
	cp [hl]
	ret nc
	ld [hld], a
	ld [hl], c
	ret

.nearest
	ld a, [hld]
	ld [wWildNearLamps + 3], a
	ld a, [hl]
	ld [wWildNearLamps + 2], a
	ld a, c
	ld [hli], a
	ld [hl], d
	ret
