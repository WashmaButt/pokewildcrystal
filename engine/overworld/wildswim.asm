; Pokemon that swim or wade: only what's above the water is drawn. To cut a sprite off, parts of its tiles are
; cleared, as each Pokemon has its own. They're put back when it leaves the water. For the player, and for the
; Pokemon they surf on, see InitSprites.

WildCheckHovers::
; Remember if the Pokemon in slot [wWildMonSlot] hovers, so it doesn't wade in shallow water. Its sprite is new, so
; none of it is cut off.
	ld a, [wWildMonSlot]
	ld c, a
	call WildGetSlotSpecies
	ld de, 1
	push bc
	ld hl, WildHoveringMons
	call IsInArray
	pop bc
	sbc a ; $ff if it does
	ld d, a
	call WildGetSlotFlag
	ld e, a
	swap a
	ld b, a
	or e
	cpl
	ld hl, wWildMonsCut
	and [hl]
	ld [hl], a
	ld a, b
	and d
	or [hl]
	ld [hl], a
	ret

WildGetSunkFlags::
; The object at bc is in water, in quicksand, or neither of them while a sprite is cut off. Return carry and its
; SUNK_* flags in [hCurSpriteOAMFlags], or no carry if it's drawn as usual. Preserves bc and de.
	push de
	ld hl, OBJECT_TILE_COLLISION
	add hl, bc
	ld d, [hl]
	ld a, c
	cp LOW(wPlayerStruct)
	jr z, .player
	ld hl, OBJECT_MAP_OBJECT_INDEX
	add hl, bc
	ld a, [hl]
	sub FIRST_WILD_MON_OBJECT
	jr c, .other
	cp NUM_WILD_MONS
	jr nc, .other
	push bc
	ld c, a
	call WildGetSlotSpecies
	jr z, .no_mon
	call WildGetSlotFlag
	ld e, a
	ld a, d
	cp COLL_WATER
	lb hl, SUNK_SWIM_ROWS, 1 << SUNK_SWIM_F
	jr z, .cut
	cp COLL_SHALLOW_WATER
	jr nz, .not_in_water
	ld a, e
	swap a
	ld hl, wWildMonsCut
	and [hl]
	lb hl, SUNK_FACE_ROWS, 0
	jr z, .cut
.not_in_water
	push de
	ld hl, wWildMonsCut
	ld a, e
	and [hl]
	jr z, .whole
	xor [hl]
	ld [hl], a
	call WildRestoreMonGFX
.whole
	pop de
	pop bc
	jr .other

.no_mon
	pop bc
.other
	ld a, d
	cp COLL_QUICKSAND
	ld a, 1 << SUNK_F
	jr z, .got_flags
; Shallow water isn't grass, but it counts as that.
	ld a, d
	sub COLL_SHALLOW_WATER
	jr z, .got_flags
.none
	pop de
	and a
	ret

.cut
	push hl
	ld b, h
	ld hl, wWildMonsCut
	ld a, e
	and [hl]
	jr nz, .already_cut
	ld a, e
	or [hl]
	ld [hl], a
	call WildCutMonGFX
.already_cut
	pop hl
	ld a, l
	pop bc
.got_flags
	ldh [hCurSpriteOAMFlags], a
	pop de
	scf
	ret

.player
	ld a, [wPlayerState]
	ld e, a
	ld a, d
	cp COLL_WATER
	ld a, e
	jr z, .deep
	ld a, d
	cp COLL_QUICKSAND
	jr z, .wading ; in front of the sand
	cp COLL_SHALLOW_WATER
	jr nz, .none
.wading
; During a jump, the tile is still the one that it started from.
	ld hl, OBJECT_STEP_TYPE
	add hl, bc
	ld a, [hl]
	cp STEP_TYPE_PLAYER_JUMP
	jr z, .above
	ld a, e
	cp PLAYER_RIDE ; the Pokemon wades, and the player stays dry
	jr z, .surfing
	cp PLAYER_SURF
	jr c, .surfing
.above
	xor a
	jr .got_flags
.deep
	cp PLAYER_SURF
	jr z, .surfing
	cp PLAYER_SURF_PIKA
	jr nz, .none
.surfing
	ld a, 1 << SUNK_PLAYER_F
	jr .got_flags

WildGetMonVTiles:
; Point hl to the sprite of slot c in VRAM bank 1. Return carry if it isn't loaded. Preserves bc and de.
	push de
	ldh a, [hMapObjectIndex]
	ld d, a
	ld a, c
	add SPRITE_WILD_MON_1
	ldh [hMapObjectIndex], a ; anything but the player
	call GetSpriteVTile
	ld e, a
	ld a, d
	ldh [hMapObjectIndex], a
	ld a, e
	pop de
	ret c
	swap a
	ld h, a
	and $f0
	ld l, a
	ld a, h
	and $f
	or HIGH(vTiles0)
	ld h, a
	ret

WildCutMonGFX:
; Clear the lower tiles of the sprite for slot c, but for their first b rows.
	call WildGetMonVTiles
	ret c
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	push hl
	call .Cut6Tiles ; standing
	pop hl
	ld de, vTiles1 - vTiles0
	add hl, de
	call .Cut6Tiles ; walking
	pop af
	ldh [rVBK], a
	ret

.Cut6Tiles:
	ld c, 3
.direction
; There are two upper tiles, then two lower ones.
	ld de, 2 tiles
	add hl, de
	call .CutTile
	call .CutTile
	dec c
	jr nz, .direction
	ret

.CutTile:
	ld a, b
	add a
	ld e, a
	ld d, 0
	add hl, de
	ld e, b
	ld d, SUNK_EDGE
.row
	di
.wait
	ldh a, [rSTAT]
	and STAT_BUSY
	jr nz, .wait
	ld a, [hl]
	and d
	ld [hli], a
	ld a, [hl]
	and d
	ld [hli], a
	ei
	ld d, 0
	inc e
	bit 3, e
	assert TILE_HEIGHT == 1 << 3
	jr z, .row
	ret

WildRestoreMonGFX:
; Load the lower tiles of the sprite for slot c again. This is much less than WildLoadMonGFX does.
	call WildGetMonVTiles
	ret c
	push hl
	call WildGetSlotSpecies
	ld e, a
	farcall WildGetMonSprite
	pop hl
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	push hl
	call .Restore6Tiles ; standing
	pop hl
	push bc
	ld bc, vTiles1 - vTiles0
	add hl, bc
	pop bc
	call .Restore6Tiles ; walking
	pop af
	ldh [rVBK], a
	ret

.Restore6Tiles:
; from b:de
	ld c, 3
.restore_direction
	push bc
	ld c, 2 tiles
	call .Skip
	call .RestoreTile
	call .RestoreTile
	pop bc
	dec c
	jr nz, .restore_direction
	ret

.RestoreTile:
	ld c, SUNK_SWIM_ROWS * 2
	call .Skip
	ld c, TILE_SIZE - SUNK_SWIM_ROWS * 2
.byte
	push hl
	ld h, d
	ld l, e
	ld a, b
	call GetFarByte
	pop hl
	inc de
	push bc
	ld b, a
	di
.wait_byte
	ldh a, [rSTAT]
	and STAT_BUSY
	jr nz, .wait_byte
	ld [hl], b
	ei
	pop bc
	inc hl
	dec c
	jr nz, .byte
	ret

.Skip:
; Add c to both de and hl.
	ld a, c
	add e
	ld e, a
	adc d
	sub e
	ld d, a
	ld a, c
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ret

WildGetSlotSpecies:
; Return the species in slot c in a, and z if there is none.
	ld hl, wWildMonSpecies
	ld b, 0
	add hl, bc
	ld a, [hl]
	and a
	ret

WildGetSlotFlag:
; Return the bit for slot c in a. Preserves bc.
	push bc
	ld a, 1
	inc c
.loop
	dec c
	jr z, .done
	add a
	jr .loop
.done
	pop bc
	ret

WildHoveringMons:
	db BUTTERFREE, BEEDRILL, PIDGEY, PIDGEOTTO, PIDGEOT, SPEAROW, FEAROW, ZUBAT, GOLBAT, CROBAT
	db VENOMOTH, MAGNEMITE, MAGNETON, GASTLY, HAUNTER, KOFFING, WEEZING, AERODACTYL
	db ARTICUNO, ZAPDOS, MOLTRES, MEW, HOOTHOOT, NOCTOWL, LEDYBA, LEDIAN, TOGETIC
	db HOPPIP, SKIPLOOM, JUMPLUFF, YANMA, MURKROW, MISDREAVUS, UNOWN, GLIGAR, SKARMORY
	db LUGIA, HO_OH, CELEBI
	db -1

