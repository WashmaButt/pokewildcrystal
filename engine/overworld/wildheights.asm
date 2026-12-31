; Heights: mountains are stacks of terraces, with a cliff around each one.
;
; Every block corner has a level from 0 up, which depends on its elevation. Cold and hot ground is raised, more so
; the colder or hotter it is, so snowfields and volcanoes have mountains without a wall around the biome.
; The cliffs of a block are for a single step up, so corners of the same block never differ by more than one level.

DEF HEIGHT_LEVEL_F EQU 4 ; the level is in bits 4 to 7 of WILDS_FEATURES, until it becomes a mask of corners

WildFindHeights::
; For the corners in wWildGenRows, put the mask of the corners on top of a cliff in bits 4 to 7 of WILDS_FEATURES, for
; each block. It's 0 on level ground, or WILDS_FOOT_CLIFF if the cliff faces the player and is at the foot of a
; mountain. This is called by WildFindFeatures, from the WRAM bank of wWildGenRows.
	call .GetLevels
	ld a, b
	and a
	ret z ; it's all flat
	cp 1 << HEIGHT_LEVEL_F
	jr z, .masks
.limit_loop
	call .LimitSteps
	jr c, .limit_loop
.masks
	jp .GetMasks

.GetLevels:
; Return the bits of all levels in b.
	ld hl, wWildGenRows + WILDS_ELEVATION
	ld b, 0
	ld a, [wWildGenSize]
.level_row
	push af
	push hl
	ld a, [wWildGenSize]
.level_column
	push af
	ld a, [hl]
	cp WILDS_HEIGHT_MIN_LEVEL
	jr c, .low
	ld e, a
	ld a, l
	add WILDS_TEMPERATURE - WILDS_ELEVATION
	ld l, a
	ld d, [hl]
	call WildGetHeightLevel
	ld a, b
	or c
	ld b, a
	ld a, l
	add WILDS_FEATURES - WILDS_TEMPERATURE
	ld l, a
	ld a, [hl]
	or c
	ld [hl], a
	ld a, l
	sub WILDS_FEATURES - WILDS_ELEVATION
	ld l, a
.low
	inc l
	pop af
	dec a
	jr nz, .level_column
	pop hl
	ld de, WILDS_ROW_STRIDE
	add hl, de
	pop af
	dec a
	jr nz, .level_row
	ret

MACRO check_corner
; b = lowest level, c = highest level
	ld a, [\1]
	and %1111 << HEIGHT_LEVEL_F
	cp b
	jr nc, .not_lowest\@
	ld b, a
.not_lowest\@
	cp c
	jr c, .not_highest\@
	ld c, a
.not_highest\@
ENDM

MACRO limit_corner
; Lower the corner to level c if it's higher.
	ld a, [\1]
	ld b, a
	and %1111 << HEIGHT_LEVEL_F
	cp c
	jr c, .limited\@
	ld a, b
	and %1111
	or c
	ld [\1], a
.limited\@
ENDM

MACRO for_each_block
; Call \1 for all blocks, with hl and de at the left corners in WILDS_FEATURES. It has to increase both.
	ld hl, wWildGenRows + WILDS_FEATURES
	ld de, wWildGenRows + WILDS_FEATURES + WILDS_ROW_STRIDE
	ld a, [wWildGenSize]
	dec a
.row\@
	push af
	push hl
	push de
	ld a, [wWildGenSize]
	dec a
.column\@
	push af
	call \1
	pop af
	dec a
	jr nz, .column\@
	pop hl ; the next row
	ld d, h
	ld e, l
	ld a, e
	add WILDS_ROW_STRIDE
	ld e, a
	jr nc, .no_carry\@
	inc d
.no_carry\@
	add sp, 2
	pop af
	dec a
	jr nz, .row\@
ENDM

.LimitSteps:
; Lower corners that are more than a level above another one of the same block. Return carry if there were any.
; The result doesn't depend on the order, so areas next to each other agree.
	xor a
	ld [wWildGenCount], a
	for_each_block .LimitBlock
	ld a, [wWildGenCount]
	add -1
	ret

.LimitBlock:
	ld a, [hli]
	and %1111 << HEIGHT_LEVEL_F
	ld b, a
	ld c, a
	check_corner hl
	check_corner de
	inc e
	check_corner de
	ld a, c
	sub b
	cp 2 << HEIGHT_LEVEL_F
	ret c
	ld a, TRUE
	ld [wWildGenCount], a
	ld a, b
	add 1 << HEIGHT_LEVEL_F
	ld c, a
	limit_corner de
	dec e
	limit_corner de
	inc e
	limit_corner hl
	dec l
	limit_corner hl
	inc l
	ret

.GetMasks:
	for_each_block .GetBlockMask
	ret

.GetBlockMask:
	ld a, [hli]
	and %1111 << HEIGHT_LEVEL_F
	ld b, a
	ld c, a
	check_corner hl
	check_corner de
	inc e
	check_corner de
	ld a, b
	cp c
	ld b, 0
	jr z, .got_mask
; The first corner goes to the lowest bit.
	ld a, [de]
	call .CheckHigh
	dec e
	ld a, [de]
	call .CheckHigh
	inc e
	ld a, [hld]
	call .CheckHigh
	ld a, [hli]
	call .CheckHigh
	ld a, b
	cp WILDS_FRONT_CLIFF + 1
	jr nz, .got_mask
	ld a, c
	cp 1 << HEIGHT_LEVEL_F
	jr nz, .got_mask
	ld b, WILDS_FOOT_CLIFF
.got_mask
	swap b
	dec l
	ld a, [hl]
	and %1111
	or b
	ld [hli], a
	ret

.CheckHigh:
; Add a bit to b: is the corner with features a at level c?
	and %1111 << HEIGHT_LEVEL_F
	cp c
	ccf
	rl b
	ret

WildGetHeightLevel::
; Return the level for elevation e and temperature d in bits 4 to 7 of c. Preserves b and hl.
	call WildRaiseHeight
	ld c, 0
	sub WILDS_CLIFF_LEVEL
	ret c
.level_loop
	ld e, a
	ld a, c
	add 1 << HEIGHT_LEVEL_F
	ret c ; the highest level
	ld c, a
	ld a, e
	sub WILDS_TERRACE_HEIGHT
	jr nc, .level_loop
	ret

WildRaiseHeight::
; Raise elevation e for temperature d. Return it in a and e. Preserves b and hl.
	call .Raise
	ld e, a
	ret

.Raise:
	ld a, WILDS_HEIGHT_COLD
	sub d
	jr c, .not_cold
	add e
	ret

.not_cold
	ld a, d
	sub WILDS_HEIGHT_HOT
	jr nc, .hot
	ld a, e
	jr .limit_heat

.hot
	add a
	ld c, a
; Volcanoes are steeper than other mountains.
	ld a, e
	sub WILDS_VOLCANO_LEVEL
	jr nc, .above
	xor a
.above
	srl a
	cp c
	jr c, .got_slope
	ld a, c
.got_slope
	add e
	ld e, a
	ld a, c
	cp WILDS_HEIGHT_MAX_HOT_RAISE
	jr c, .got_hot_raise
	ld a, WILDS_HEIGHT_MAX_HOT_RAISE
.got_hot_raise
	add e

.limit_heat
; The tops of volcanoes are flat, because there's lava.
	ld e, a
	ld a, d
	cp WILDS_CRATER_HOT
	jr c, .not_crater
	ld a, WILDS_CRATER_HOT
.not_crater
	ld c, a
	ld a, WILDS_CRATER_HOT
	sub c
	add a
	add WILDS_CRATER_LEVEL
	ld c, a
	ld a, e
	ret c ; more than 255
	cp c
	ret c
	ld a, c
	ret
