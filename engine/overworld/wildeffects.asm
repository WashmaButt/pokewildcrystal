; Small animations for what the player does in the generated world: harvesting, diving, sending out
; Pokemon, making friends with them, riding them, lighting campfires and crafting.
;
; They have up to NUM_WILD_EFFECT_PARTICLES particles, which are drawn in front of the objects of
; the map. Nothing else moves in the meantime.

DEF WILD_EFFECT_TILE EQU $f8 ; in VRAM bank 1, like the emotes

; fields of wWildEffectParticles
	rsreset
DEF EFFECT_TIMER rb ; frames left, 0 if it's free
DEF EFFECT_KIND  rb
DEF EFFECT_X     rw ; 8.8 fixed point; OAM coordinates for an 8x8 sprite
DEF EFFECT_Y     rw
DEF EFFECT_DX    rb ; 1/16 pixels per frame
DEF EFFECT_DY    rb
	assert _RS == WILD_EFFECT_PARTICLE_SIZE

; sets of four tiles
	const_def
	const EFFECT_GFX_LEAVES ; 0
	const EFFECT_GFX_ROCKS  ; 1
	const EFFECT_GFX_POOF   ; 2
	const EFFECT_GFX_WATER  ; 3
	const EFFECT_GFX_BALL   ; 4: the ball, sparks, and smoke

	const_def
	const EFFECT_LEAF         ; 0
	const EFFECT_THIN_LEAF    ; 1
	const EFFECT_ROCK         ; 2
	const EFFECT_PEBBLE       ; 3
	const EFFECT_PUFF         ; 4
	const EFFECT_STAR         ; 5
	const EFFECT_DROP         ; 6
	const EFFECT_BUBBLE       ; 7
	const EFFECT_SPARK        ; 8
	const EFFECT_FLYING_BALL  ; 9
DEF NUM_EFFECT_KINDS EQU const_value

DEF EFFECT_BLINK_FRAMES EQU 6 ; before a particle disappears

DEF HARVEST_SHAKE_FRAMES EQU 12

MACRO effect_particle
; kind, frames, x and y from the center, speed to the right and down (1/16 pixels per frame)
	db \2, \1, \3, \4, \5, \6
ENDM

WildHarvestEffect::
; What was in front of the player breaks.
	ld a, [wWildHarvestLoot]
	ld hl, WildHarvestColors
	ld bc, 2 * COLOR_SIZE
	call AddNTimes
	ld c, EFFECT_GFX_LEAVES
	ld de, .Leaves
	ld a, [wWildHarvestTool]
	and a
	assert HARVEST_CUT == 0
	jr z, .got_particles
	ld c, EFFECT_GFX_ROCKS
	ld de, .Rocks
	dec a
	assert HARVEST_SMASH == 1
	jr z, .got_particles
	ld de, .Dirt
.got_particles
	push de
	call WildStartHarvestEffect
	call WildGetHarvestCenter
	pop hl
	call WildAddParticles
	ld a, HARVEST_SHAKE_FRAMES
.shake_loop
	ld [wWildEffectTimer], a
	ld a, [wWildHarvestTool]
	cp HARVEST_SMASH
	call z, .Shake
	call WildEffectFrame
	ld a, [wWildEffectTimer]
	dec a
	jr nz, .shake_loop
	ld a, [wWildEffectScroll]
	ldh [hSCY], a
; That's enough when the player is in a hurry.
	ld a, [wOptions2]
	bit FAST_FIELD_MOVES, a
	jp nz, WildEndEffect
	ld c, 26 - HARVEST_SHAKE_FRAMES
	ld a, [wWildHarvestTool]
	and a
	jr nz, .got_frames
	ld c, 36 - HARVEST_SHAKE_FRAMES ; leaves take longer
.got_frames
	call WildEffectFrames
	jp WildEndEffect

.Shake:
	ld a, [wWildEffectTimer]
	and %10
	dec a ; 1 or -1
	ld hl, wWildEffectScroll
	add [hl]
	ldh [hSCY], a
	ret

.Leaves:
	effect_particle EFFECT_LEAF,      34, -10,  -8, -12, -16
	effect_particle EFFECT_THIN_LEAF, 30,   6, -12,   8, -18
	effect_particle EFFECT_LEAF,      36,  12,  -4,  14, -12
	effect_particle EFFECT_THIN_LEAF, 34,  -4,   2,  -6, -14
	effect_particle EFFECT_LEAF,      30,   2,  -4,   3, -20
	effect_particle EFFECT_THIN_LEAF, 36, -12,   6, -14,  -8
	effect_particle EFFECT_LEAF,      32,   8,   8,  10, -10
	effect_particle EFFECT_THIN_LEAF, 32,  -6, -12,  -9, -10
	effect_particle EFFECT_LEAF,      28,  -2,  10,  -3, -12
	effect_particle EFFECT_THIN_LEAF, 28,  12,   4,  16, -16
	db 0

.Rocks:
	effect_particle EFFECT_ROCK,   24, -8, -4, -16, -28
	effect_particle EFFECT_ROCK,   26,  8, -4,  16, -32
	effect_particle EFFECT_ROCK,   22, -4,  4,  -8, -22
	effect_particle EFFECT_ROCK,   22,  5,  5,   9, -20
	effect_particle EFFECT_PEBBLE, 26,  0, -8,   2, -36
	effect_particle EFFECT_PEBBLE, 22, 10,  2,  24, -22
	effect_particle EFFECT_PEBBLE, 22, -9,  2, -24, -24
	effect_particle EFFECT_PEBBLE, 24, -3, -6,  -9, -34
	effect_particle EFFECT_PEBBLE, 24,  4, -2,  11, -30
	db 0

.Dirt:
	effect_particle EFFECT_PEBBLE, 24, -6, 4, -12, -28
	effect_particle EFFECT_PEBBLE, 26,  6, 4,  12, -30
	effect_particle EFFECT_PEBBLE, 22, -3, 4,  -5, -34
	effect_particle EFFECT_PEBBLE, 22,  3, 4,   6, -24
	effect_particle EFFECT_PEBBLE, 20,  9, 4,  20, -20
	effect_particle EFFECT_PEBBLE, 20, -9, 4, -20, -20
	effect_particle EFFECT_PEBBLE, 26,  0, 4,   1, -38
	effect_particle EFFECT_ROCK,   24, -2, 4,  -9, -20
	effect_particle EFFECT_ROCK,   24,  4, 4,   8, -18
	db 0

WildPickEffect::
; A few leaves fall from the tree in front of the player.
	ld a, [wWildHarvestLoot]
	ld hl, WildHarvestColors
	ld bc, 2 * COLOR_SIZE
	call AddNTimes
	ld c, EFFECT_GFX_LEAVES
	call WildStartHarvestEffect
	call WildGetHarvestCenter
	ld hl, .Leaves
	call WildAddParticles
	ld c, 36
	ld a, [wOptions2]
	bit FAST_FIELD_MOVES, a
	jr z, .got_frames
	ld c, HARVEST_SHAKE_FRAMES
.got_frames
	call WildEffectFrames
	jp WildEndEffect

.Leaves:
	effect_particle EFFECT_LEAF,      32, -8,  0, -6, -8
	effect_particle EFFECT_THIN_LEAF, 36,  6, -4,  5, -10
	effect_particle EFFECT_LEAF,      30,  1,  2,  3, -4
	db 0

WildStartHarvestEffect:
; Like WildStartEffectWithColors, but the colors are darker at night, like those of the ground.
	call WildStartEffectWithColors
	ld a, [wMapTileset]
	cp TILESET_WILDS
	ret nz
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	cp NITE_F
	ret nz
	ldh a, [rWBK]
	push af
	ld a, BANK(wOBPals2)
	ldh [rWBK], a
	ld hl, wOBPals2 palette PAL_OW_EMOTE color 1
	call .Halve
	call .Halve
	pop af
	ldh [rWBK], a
	ret

.Halve:
	inc hl
	srl [hl]
	dec hl
	rr [hl]
	ld a, [hl]
	and LOW(%0011110111101111)
	ld [hli], a
	ld a, [hl]
	and HIGH(%0011110111101111)
	ld [hli], a
	ret

WildGetHarvestCenter:
; Point wWildEffectX and wWildEffectY to the middle of the block in front of the player, or of the
; cell if they dig.
	call WildGetFacingCenter
	ld a, [wWildHarvestTool]
	cp HARVEST_DIG
	ret z
	push bc
	call GetFacingTileCoord
	pop bc
	ld a, b
	bit 0, d
	call .MoveToMiddle
	ld [wWildEffectX], a
	ld a, c
	bit 0, e
	call .MoveToMiddle
	ld [wWildEffectY], a
	ret

.MoveToMiddle:
	jr z, .first_half
	sub 8
	ret
.first_half
	add 8
	ret

WildGetFacingCenter:
; Point wWildEffectX and wWildEffectY (also b, c) to the cell in front of the player.
	call WildGetPlayerCenter
	ld a, [wPlayerDirection]
	and %1100
	jr z, .down
	cp OW_LEFT
	jr c, .up
	jr z, .left
	ld a, b
	add 16
	ld b, a
	jr WildSetEffectCenter
.left
	ld a, b
	sub 16
	ld b, a
	jr WildSetEffectCenter
.up
	ld a, c
	sub 16
	ld c, a
	jr WildSetEffectCenter
.down
	ld a, c
	add 16
	ld c, a
	; fallthrough

WildSetEffectCenter:
	ld a, b
	ld [wWildEffectX], a
	ld a, c
	ld [wWildEffectY], a
	ret

WildFacingPoof::
; A Pokemon comes out of its ball in front of the player, or goes back.
	ld c, EFFECT_GFX_POOF
	call WildStartEffect
	call WildGetFacingCenter
	; fallthrough

WildPoof:
	ld hl, WildPoofParticles
	call WildAddParticles
	ld c, 26
	call WildEffectFrames
	jp WildEndEffect

WildPlayerPoof::
; Likewise, where the player stands.
	ld c, EFFECT_GFX_POOF
	call WildStartEffect
	call WildGetPlayerCenter
	call WildSetEffectCenter
	jr WildPoof

WildSlotPoof::
; Likewise, for the visible Pokemon in slot c, or where the player stands if it isn't out. It's
; still there.
	push bc
	ld c, EFFECT_GFX_POOF
	call WildStartEffect
	pop bc
	ld a, c
	call WildSetEffectObject
	jr nc, .player
	ld hl, OBJECT_FLAGS1
	add hl, bc
	bit INVISIBLE_F, [hl]
	jr nz, .player
	ld hl, OBJECT_FACING
	add hl, bc
	ld [hl], STANDING ; hide it
	call WildGetObjectCenter
	jr .got_center
.player
	call WildGetPlayerCenter
.got_center
	call WildSetEffectCenter
	jr WildPoof

WildPoofParticles:
	effect_particle EFFECT_PUFF, 22,   0, -4,   0, -16
	effect_particle EFFECT_PUFF, 20,   4, -3,  12, -10
	effect_particle EFFECT_PUFF, 22,   5,  0,  16,   0
	effect_particle EFFECT_PUFF, 20,   4,  3,  12,   9
	effect_particle EFFECT_PUFF, 22,   0,  4,   0,  13
	effect_particle EFFECT_PUFF, 20,  -4,  3, -12,   9
	effect_particle EFFECT_PUFF, 22,  -5,  0, -16,   0
	effect_particle EFFECT_PUFF, 20,  -4, -3, -12, -10
	effect_particle EFFECT_STAR, 26,  -6, -6, -16, -16
	effect_particle EFFECT_STAR, 26,   6, -6,  16, -16
	effect_particle EFFECT_STAR, 26,   6,  6,  16,  14
	effect_particle EFFECT_STAR, 26,  -6,  6, -16,  14
	db 0

WildJoinEffect::
; The Pokemon in slot [wWildMonSlot] jumps for joy, and goes into the player's ball.
	ld a, [wWildMonSlot]
	call WildSetEffectObject
	ret nc
	ld hl, .GoldPal
	ld c, EFFECT_GFX_POOF
	call WildStartEffectWithColors
	ld a, [wWildMonSlot]
	call WildSetEffectObject
	call WildGetObjectCenter
	call WildSetEffectCenter
	call .Jump
	call .Jump

; the ball
	ld hl, .BallPal
	ld c, EFFECT_GFX_BALL
	call WildStartEffectWithColors
	ld a, [wWildMonSlot]
	call WildSetEffectObject
	call WildGetObjectCenter
	call WildSetEffectCenter
	ld a, [wPlayerDirection]
	and %1100
	assert OW_DOWN == 0 && OW_UP == 1 << 2
	ld hl, .BallDown
	jr z, .got_ball
	ld hl, .BallUp
	cp OW_LEFT
	jr c, .got_ball
	ld hl, .BallLeft
	jr z, .got_ball
	ld hl, .BallRight
.got_ball
	call WildAddParticles
	ld c, 16
	call WildEffectFrames

	ld a, [wWildMonSlot]
	push af
	ld de, SFX_BALL_POOF
	call PlaySFX
	pop af
	ld c, a
	jp WildSlotPoof

.Jump:
	ld hl, .Stars
	call WildAddParticles
	xor a
.jump_loop
	ld [wWildEffectTimer], a
	add a
	ld d, 8
	call WildEffectSine
	call WildSetObjectHeight
	call WildEffectFrame
	ld a, [wWildEffectTimer]
	inc a
	cp 16 + 1
	jr nz, .jump_loop
	ret

.Stars:
	effect_particle EFFECT_STAR, 22, -6, -8, -14, -12
	effect_particle EFFECT_STAR, 22,  6, -8,  14, -12
	effect_particle EFFECT_STAR, 18, -8,  0, -18,  -2
	effect_particle EFFECT_STAR, 18,  8,  0,  18,  -2
	db 0

; thrown from where the player is, in an arc; it's replaced after 16 frames
.BallDown:
	effect_particle EFFECT_FLYING_BALL, 22, 0, -16, 0, -8
	db 0
.BallUp:
	effect_particle EFFECT_FLYING_BALL, 22, 0, 16, 0, -40
	db 0
.BallLeft:
	effect_particle EFFECT_FLYING_BALL, 22, 16, 0, -16, -24
	db 0
.BallRight:
	effect_particle EFFECT_FLYING_BALL, 22, -16, 0, 16, -24
	db 0

.GoldPal:
	RGB 31,31,20, 31,24,03
.BallPal:
	RGB 31,31,31, 31,06,04

WildJumpUp::
; The first half of a small jump, before the player gets on or off a Pokemon.
	ld c, EFFECT_GFX_POOF
	call WildStartEffect
	ld bc, wPlayerStruct
	call WildSetEffectObject.got_object
	xor a
	ld b, 8
	call WildJump
; A cloud covers the player, because their graphics are about to change one by one.
	call WildGetPlayerCenter
	call WildSetEffectCenter
	ld hl, .Cloud
	call WildAddParticles
	jp WildEffectFrame

.Cloud:
	effect_particle EFFECT_PUFF, 20, -4, -8, -12, -12
	effect_particle EFFECT_PUFF, 20,  4, -8,  12, -12
	effect_particle EFFECT_PUFF, 18, -4,  1, -14,   4
	effect_particle EFFECT_PUFF, 18,  4,  1,  14,   4
	effect_particle EFFECT_PUFF, 18,  0, -4,   0, -10
	effect_particle EFFECT_PUFF, 20,  0,-11,   0, -16
	effect_particle EFFECT_PUFF, 18, -7, -3, -16,  -4
	effect_particle EFFECT_PUFF, 18,  7, -3,  16,  -4
	effect_particle EFFECT_PUFF, 18,  0,  4,   0,  10
	db 0

WildJumpDown::
; The other half. There's some dust when they land.
	ld bc, wPlayerStruct
	call WildSetEffectObject.got_object
	ld b, 16 + 1
	push bc
	ld a, [wPlayerState]
	cp PLAYER_SURF
	call z, WildShowSurfMount ; after flying
	pop bc
	ld a, 8
	call WildJump
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr nz, WildLand
	; fallthrough

WildTakeOffEffect:
	ld hl, WildLand.MoreDust
	jr WildLand.got_dust

WildLand::
; The player reaches the ground, or the water.
	ld a, [wPlayerTileCollision]
	cp COLL_WATER
	jr z, WildSplash
	ld hl, .Dust
.got_dust
	push hl
	ld hl, WildDustPal
	ld c, EFFECT_GFX_POOF
	call WildStartEffectWithColors
	call WildGetPlayerFeet
	pop hl
	call WildAddParticles
	ld c, 20
	call WildEffectFrames
	jp WildEndEffect

.Dust:
	effect_particle EFFECT_PUFF, 16, -6, 0, -14, -3
	effect_particle EFFECT_PUFF, 16,  6, 0,  14, -3
	db 0

.MoreDust:
	effect_particle EFFECT_PUFF, 20, -6,  0, -20, -3
	effect_particle EFFECT_PUFF, 20,  6,  0,  20, -3
	effect_particle EFFECT_PUFF, 18, -4,  3, -14,  5
	effect_particle EFFECT_PUFF, 18,  4,  3,  14,  5
	effect_particle EFFECT_PUFF, 18, -4, -3, -14, -9
	effect_particle EFFECT_PUFF, 18,  4, -3,  14, -9
	db 0

WildJump:
; Move the player from step a to b of a jump.
.loop
	push bc
	ld [wWildEffectTimer], a
	add a
	ld d, 10
	call WildEffectSine
	call WildSetObjectHeight
	call WildEffectFrame
	pop bc
	ld a, [wWildEffectTimer]
	inc a
	cp b
	jr nz, .loop
	ret

WildDustPal:
	RGB 31,30,26, 24,21,16

WildSplash::
; Around the player, who's in the water now.
	call WildStartSplash
	ld c, 26
	call WildEffectFrames
	jp WildEndEffect

WildStartSplash:
	ld de, SFX_WATER_GUN
	call PlaySFX
	ld c, EFFECT_GFX_WATER
	call WildStartEffect
	call WildGetPlayerFeet
	ld hl, .Drops
	jp WildAddParticles

.Drops:
	effect_particle EFFECT_DROP, 24,  -3,  0,  -6, -36
	effect_particle EFFECT_DROP, 20,   4,  1,  13, -25
	effect_particle EFFECT_DROP, 18,  -6,  1, -20, -20
	effect_particle EFFECT_DROP, 26,   2, -1,   4, -41
	effect_particle EFFECT_DROP, 16,  -8,  2, -13, -14
	effect_particle EFFECT_DROP, 19,   7,  0,  24, -21
	effect_particle EFFECT_DROP, 22,  -1, -2, -11, -29
	effect_particle EFFECT_DROP, 15,   8,  3,  15, -12
	effect_particle EFFECT_DROP, 21,   0,  2,   2, -26
	db 0

WildDiveEffect::
; The player goes under water with a splash, and some bubbles are left.
	ld a, STANDING
	ld [wPlayerStruct + OBJECT_FACING], a ; hide the player
	call WildStartSplash
	ld c, 12
	call WildEffectFrames
	jr WildBubbles.got_effect

WildBubbles::
; Bubbles rise from where the player is.
	ld c, EFFECT_GFX_WATER
	call WildStartEffect
.got_effect
	call WildGetPlayerCenter
	call WildSetEffectCenter
	ld hl, .Bubbles
	call WildAddParticles
	ld c, 34
	call WildEffectFrames
	jp WildEndEffect

.Bubbles:
	effect_particle EFFECT_BUBBLE, 34,  -6,  3,  -4,  -9
	effect_particle EFFECT_BUBBLE, 26,   7, -2,   3, -17
	effect_particle EFFECT_BUBBLE, 30,   1,  5,  -2, -12
	effect_particle EFFECT_BUBBLE, 22,  -3, -5,  -6, -20
	effect_particle EFFECT_BUBBLE, 28,   9,  6,   6, -10
	effect_particle EFFECT_BUBBLE, 32, -10, -3,   2, -14
	db 0

WildSurfaceEffect::
; The player swims up.
	ld c, EFFECT_GFX_WATER
	call WildStartEffect
	ld bc, wPlayerStruct
	call WildSetEffectObject.got_object
	call WildGetPlayerCenter
	call WildSetEffectCenter
	ld hl, WildBubbles.Bubbles
	call WildAddParticles
	xor a
.loop
	ld [wWildEffectTimer], a
	call WildSetObjectHeight
	call WildEffectFrame
	ld a, [wWildEffectTimer]
	inc a
	cp 30
	jr nz, .loop
	ld a, STANDING
	ld [wPlayerStruct + OBJECT_FACING], a
	xor a
	call WildSetObjectHeight
	jp WildEndEffect

WildCampfireEffect::
; Sparks fly where the campfire was lit. They have its colors.
	ld c, EFFECT_GFX_BALL
	call WildStartEffect
	call WildGetFacingCenter
	ld hl, .Sparks
	call WildAddParticles
	ld c, 12
	call WildEffectFrames
	ld hl, .MoreSparks
	call WildAddParticles
	ld c, 32
	call WildEffectFrames
	jp WildEndEffect

.Sparks:
	effect_particle EFFECT_SPARK, 28,  0, -2,   1, -28
	effect_particle EFFECT_SPARK, 24, -3,  0,  -8, -24
	effect_particle EFFECT_SPARK, 24,  3,  0,   8, -24
	effect_particle EFFECT_SPARK, 20, -5,  2, -16, -18
	effect_particle EFFECT_SPARK, 20,  5,  2,  16, -18
	effect_particle EFFECT_SPARK, 26, -2, -2,  -4, -34
	effect_particle EFFECT_SPARK, 26,  2, -2,   5, -32
	db 0

.MoreSparks:
	effect_particle EFFECT_SPARK, 28, -2, -4,  -3, -26
	effect_particle EFFECT_SPARK, 30,  2, -4,   4, -30
	effect_particle EFFECT_SPARK, 24,  4,  0,  10, -20
	effect_particle EFFECT_SPARK, 24, -4,  0, -10, -20
	db 0

WildCraftEffect::
; The icon of the item that was made shines in the crafting menu.
	ld hl, .GoldPal
	ld c, EFFECT_GFX_POOF
	call WildStartEffectWithColors
	ld a, TRUE
	ld [wWildEffectInMenu], a
	ld b, OAM_X_OFS + 8 ; middle of the icon
	ld c, OAM_Y_OFS + 5 * TILE_HEIGHT + 8
	call WildSetEffectCenter
	ld hl, .Stars
	call WildAddParticles
	ld a, 32
.loop
	ld [wWildEffectTimer], a
	call .Flash
	call WildEffectFrame
	ld a, [wWildEffectTimer]
	dec a
	jr nz, .loop
	jp WildEndEffect

.Flash:
; Switch between its colors and white ones.
	ld a, [wWildEffectTimer]
	and %111
	ret nz
	hlcoord 0, 5, wAttrmap
	ld a, [hl]
	and OAM_PALETTE
	add a
	add a
	add a
	inc a
	inc a
	ld e, a
	ld d, 0
	ldh a, [rWBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rWBK], a
	ld hl, wBGPals1
	add hl, de
	push hl
	ld hl, wBGPals2
	add hl, de
	ld d, h
	ld e, l
	pop hl
	ld a, [wWildEffectTimer]
	bit 3, a
	jr nz, .colors
	ld hl, .FlashPal
.colors
	ld bc, 2 * COLOR_SIZE
	call CopyBytes
	pop af
	ldh [rWBK], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.Stars:
	effect_particle EFFECT_STAR, 30, -8, -8,  -7,  -7
	effect_particle EFFECT_STAR, 26,  8, -8,   7,  -7
	effect_particle EFFECT_STAR, 28,  8,  8,   7,   7
	effect_particle EFFECT_STAR, 24, -8,  8,  -5,   7
	effect_particle EFFECT_STAR, 32,  0, -9,   1, -10
	effect_particle EFFECT_STAR, 32,  9,  0,  10,   1
	db 0

.FlashPal:
	RGB 31,31,31, 31,31,22
.GoldPal:
	RGB 31,28,10, 31,21,00

WildHarvestColors:
; light and dark colors of the pieces
	table_width 2 * COLOR_SIZE
	RGB 20,29,09, 08,18,04 ; LOOT_RED_TREE
	RGB 20,29,09, 08,18,04 ; LOOT_GRN_TREE
	RGB 20,29,09, 08,18,04 ; LOOT_YLW_TREE
	RGB 20,29,09, 08,18,04 ; LOOT_BLU_TREE
	RGB 20,29,09, 08,18,04 ; LOOT_LARGE_RED_TREE
	RGB 20,29,09, 08,18,04 ; LOOT_LARGE_GRN_TREE
	RGB 20,29,09, 08,18,04 ; LOOT_LARGE_YLW_TREE
	RGB 20,29,09, 08,18,04 ; LOOT_LARGE_BLU_TREE
	RGB 31,23,27, 27,11,17 ; LOOT_LARGE_PNK_TREE
	RGB 31,31,31, 17,24,31 ; LOOT_SNOWY_TREE
	RGB 31,31,31, 17,24,31 ; LOOT_LARGE_SNOWY_TREE
	RGB 16,14,21, 08,06,13 ; LOOT_DARK_TREE
	RGB 16,14,21, 08,06,13 ; LOOT_LARGE_DARK_TREE
	RGB 20,29,09, 08,18,04 ; LOOT_JUNGLE_TREE
	RGB 20,29,09, 08,18,04 ; LOOT_BUSH
	RGB 18,27,12, 07,17,07 ; LOOT_CACTUS
	RGB 27,20,10, 17,10,04 ; LOOT_DRY_BUSH
	RGB 31,23,17, 26,07,05 ; LOOT_MUSHROOMS
	RGB 25,21,15, 16,12,08 ; LOOT_ROCK
	RGB 25,21,15, 16,12,08 ; LOOT_ROCKS
	RGB 29,23,12, 20,13,05 ; LOOT_DESERT_ROCK
	RGB 27,31,31, 13,22,30 ; LOOT_ICE_ROCK
	RGB 19,15,16, 11,07,08 ; LOOT_VOLCANIC_ROCK
	RGB 26,24,19, 17,14,10 ; LOOT_BEACH_ROCK
	RGB 21,17,14, 13,09,07 ; LOOT_CAVE_ROCK
	RGB 23,23,22, 13,13,14 ; LOOT_RUINS_ROCK
	RGB 31,28,12, 17,12,08 ; LOOT_CAVE_VEIN
	RGB 27,31,31, 10,17,31 ; LOOT_ICE_VEIN
	RGB 31,21,08, 25,07,03 ; LOOT_VOLCANIC_VEIN
	RGB 24,31,31, 07,18,24 ; LOOT_RUINS_VEIN
	RGB 21,14,07, 12,07,03 ; LOOT_MEADOW
	RGB 30,25,13, 22,15,06 ; LOOT_DESERT
	RGB 31,31,31, 19,26,31 ; LOOT_SNOW
	RGB 21,15,09, 13,08,04 ; LOOT_HIGHLANDS
	RGB 16,13,14, 09,06,08 ; LOOT_GRAVEYARD
	RGB 31,28,18, 23,17,09 ; LOOT_BEACH
	RGB 21,17,14, 13,09,07 ; LOOT_CAVE
	RGB 23,23,22, 13,13,14 ; LOOT_RUINS
	RGB 20,29,09, 08,18,04 ; LOOT_SKY_TREE
	RGB 20,29,09, 08,18,04 ; LOOT_SKY_GRASS
	RGB 27,20,12, 16,10,06 ; LOOT_SKY_ROCK
	RGB 31,31,31, 17,24,31 ; LOOT_SKY_FEATHER
	RGB 31,24,31, 20,09,28 ; LOOT_CRYSTALS
	RGB 27,25,19, 14,11,08 ; LOOT_BONES
	RGB 25,21,15, 16,12,08 ; LOOT_METAL_ROCK
	RGB 27,31,31, 13,22,30 ; LOOT_FROZEN_ROCK
	RGB 19,15,16, 11,07,08 ; LOOT_FIERY_ROCK
	RGB 21,17,14, 13,09,07 ; LOOT_JUNGLE_ROCK
	RGB 20,29,09, 08,18,04 ; LOOT_JUNGLE_BUSH
	RGB 26,24,19, 17,14,10 ; LOOT_SPRING_ROCK
	RGB 29,23,12, 20,13,05 ; LOOT_GOLDEN_ROCK
	RGB 31,24,31, 20,09,28 ; LOOT_ELECTRIC_CRYSTALS
	RGB 21,17,14, 13,09,07 ; LOOT_MUDDY_ROCK
	RGB 31,23,17, 26,07,05 ; LOOT_SWAMP_MUSHROOMS
	RGB 31,28,12, 17,12,08 ; LOOT_METAL_VEIN
	RGB 20,29,09, 08,18,04 ; LOOT_JUNGLE_VEIN
	RGB 31,28,12, 25,12,03 ; LOOT_GOLDEN_VEIN
	RGB 19,18,17, 08,08,08 ; LOOT_BURNT_TREE
	RGB 19,18,17, 08,08,08 ; LOOT_CHARCOAL
	RGB 20,29,09, 08,18,04 ; LOOT_VICTREEBEL
	RGB 20,29,09, 08,18,04 ; LOOT_SUDOWOODO
	RGB 31,24,08, 27,07,02 ; LOOT_LAVA
	RGB 31,31,31, 14,17,23 ; LOOT_SUMMIT
	assert_table_length NUM_LOOTS

WildStartEffect:
; Load set of tiles c, with white and blue colors.
	ld hl, .Pal
	jr WildStartEffectWithColors

.Pal:
	RGB 31,31,31, 17,24,31

WildStartEffectWithColors:
; Likewise, with the two colors at hl.
	push hl
	push bc
	ld hl, wWildEffectParticles
	ld bc, wWildEffectEnd - wWildEffectParticles
	xor a
	call ByteFill
	ldh a, [hSCY]
	ld [wWildEffectScroll], a
	pop bc
	ld b, 0
	ld hl, WildEffectsGFX
rept 4
	sla c
endr
rept 4
	add hl, bc
endr
	ld d, h
	ld e, l
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	ld hl, vTiles0 tile WILD_EFFECT_TILE
	lb bc, BANK(WildEffectsGFX), 4
	call Get2bpp
	pop af
	ldh [rVBK], a
	pop hl
	ldh a, [rWBK]
	push af
	ld a, BANK(wOBPals2)
	ldh [rWBK], a
	ld de, wOBPals2 palette PAL_OW_EMOTE color 1
	ld bc, 2 * COLOR_SIZE
	call CopyBytes
	pop af
	ldh [rWBK], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

WildEndEffect:
; Remove what's left, and take back the colors.
	ld hl, wWildEffectParticles
	ld bc, NUM_WILD_EFFECT_PARTICLES * WILD_EFFECT_PARTICLE_SIZE
	xor a
	call ByteFill
	call WildEffectFrame
	farcall ApplyWildMonPals
	ret

WildSetEffectObject:
; Remember the object struct of the visible Pokemon in slot a, and return it in bc. Return carry if
; it has one.
	add FIRST_WILD_MON_OBJECT
	call GetMapObject
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	ret z
	call GetObjectStruct
.got_object
	ld a, c
	ld [wWildEffectObject], a
	ld a, b
	ld [wWildEffectObject + 1], a
	scf
	ret

WildSetObjectHeight:
; Draw the object at [wWildEffectObject] a pixels higher.
	cpl
	inc a
	ld e, a
	ld hl, wWildEffectObject
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, OBJECT_SPRITE_Y_OFFSET
	add hl, bc
	ld [hl], e
	ret

WildGetPlayerFeet:
; Point wWildEffectX and wWildEffectY (also b, c) to the ground under the player.
	call WildGetPlayerCenter
	ld a, c
	add 6
	ld c, a
	jp WildSetEffectCenter

WildGetPlayerCenter:
; Return where to draw an 8x8 sprite to center it on the player in b, c. The player may be higher
; when flying.
	ld bc, wPlayerStruct
	; fallthrough

WildGetObjectCenter:
; Likewise, for object struct bc.
	ld hl, OBJECT_SPRITE_X
	add hl, bc
	ld a, [wPlayerBGMapOffsetX]
	add [hl]
	ld hl, OBJECT_SPRITE_X_OFFSET
	add hl, bc
	add [hl]
	add OAM_X_OFS + 4
	ld d, a
	ld hl, OBJECT_SPRITE_Y
	add hl, bc
	ld a, [wPlayerBGMapOffsetY]
	add [hl]
	add OAM_Y_OFS
	ld c, a
	ld b, d
	ret

WildAddParticles:
; Add the list of particles at hl around wWildEffectX, wWildEffectY, if there's room.
	ld de, wWildEffectParticles
	ld c, NUM_WILD_EFFECT_PARTICLES
.loop
	ld a, [hl]
	and a
	ret z
.find_loop
	ld a, [de]
	and a
	jr z, .found
	ld a, e
	add WILD_EFFECT_PARTICLE_SIZE
	ld e, a
	jr nc, .no_carry
	inc d
.no_carry
	dec c
	jr nz, .find_loop
	ret

.found
	ld a, [hli]
	ld [de], a ; EFFECT_TIMER
	inc de
	ld a, [hli]
	ld [de], a ; EFFECT_KIND
	inc de
	inc de
	ld a, [wWildEffectX]
	add [hl]
	inc hl
	ld [de], a ; EFFECT_X + 1
	inc de
	inc de
	ld a, [wWildEffectY]
	add [hl]
	inc hl
	ld [de], a ; EFFECT_Y + 1
	inc de
	ld a, [hli]
	ld [de], a ; EFFECT_DX
	inc de
	ld a, [hli]
	ld [de], a ; EFFECT_DY
	inc de
	dec c
	jr nz, .loop
	ret

WildEffectFrames:
; Draw c frames.
	push bc
	call WildEffectFrame
	pop bc
	dec c
	jr nz, WildEffectFrames
	ret

WildEffectFrame:
; Draw the particles, and then the same as _UpdateSprites. Move the particles, and wait for a frame.
	ld a, TRUE
	ldh [hOAMUpdate], a ; not until it's done
	ld de, wShadowOAM
	ld hl, wWildEffectParticles
	ld a, NUM_WILD_EFFECT_PARTICLES
.loop
	push af
	push hl
	ld a, [hl]
	and a
	call nz, .Update
	pop hl
	ld bc, WILD_EFFECT_PARTICLE_SIZE
	add hl, bc
	pop af
	dec a
	jr nz, .loop
	ld a, e
	ldh [hUsedSpriteIndex], a
	ld a, [wWildEffectInMenu]
	and a
	jr nz, .in_menu
	farcall InitSprites
	farcall WildDrawBerry
	farcall WildDrawCampfire
.in_menu
	farcall _UpdateSprites.fill
	xor a
	ldh [hOAMUpdate], a
	jp DelayFrame

.Update:
; Move the particle at hl, and draw it at de.
	push de
	dec [hl]
	ld a, [hli]
	ld c, a ; EFFECT_TIMER
	ld a, [hli]
	ld b, a ; EFFECT_KIND
	push bc
	ld d, h
	ld e, l
	ld bc, EFFECT_DX - EFFECT_X
	add hl, bc
	call .Move ; returns the new coordinate in a
	ldh [hCurSpriteXPixel], a
	push hl
	call .Move
	ldh [hCurSpriteYPixel], a
	pop hl
	pop bc
	push hl
; the kind
	ld a, b
	ld hl, .Kinds
	add a
	add a
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hli]
	ld d, a ; tile
	ld a, [hli]
	ld e, a ; attributes
	ld b, [hl] ; when to show the other tile
	inc hl
	ld a, [hl]
	pop hl
; gravity
	add [hl]
	ld [hl], a
	bit 7, b
	jr z, .flutter
; smaller at the end
	ld a, b
	and %01111111
	cp c
	jr c, .got_tile
	inc d
	jr .got_tile
.flutter
	ld a, b
	and c
	jr z, .got_tile
	inc d
.got_tile
	ld a, c
	ld b, d
	ld c, e
	pop de
	cp EFFECT_BLINK_FRAMES
	jr nc, .visible
	rra
	ret c
.visible
	ldh a, [hCurSpriteYPixel]
	cp OAM_YCOORD_HIDDEN
	ret nc
	ld h, a
	ld a, e
	cp LOW(wShadowOAMEnd)
	ret nc
	ld a, h
	ld [de], a
	inc e
	ldh a, [hCurSpriteXPixel]
	ld [de], a
	inc e
	ld a, b
	ld [de], a
	inc e
	ld a, c
	ld [de], a
	inc e
	ret

.Move:
; Add the speed at hl to the word at de, and point both to the next. Return the high byte.
	ld a, [hli]
	swap a
	ld b, a
	and $f0
	ld c, a
	ld a, b
	and $0f
	bit 3, a
	jr z, .positive
	or $f0
.positive
	ld b, a
	ld a, [de]
	add c
	ld [de], a
	inc de
	ld a, [de]
	adc b
	ld [de], a
	inc de
	ret

MACRO effect_kind
; tile, palette, bits of the timer to show the next tile (or -1 * the frames left when it does), and
; what's added to the speed down on every frame
	db WILD_EFFECT_TILE + \1, OAM_BANK1 | \2
	if \3 < 0
		db -(\3) | 1 << 7
	else
		db \3
	endc
	db \4
ENDM

.Kinds:
	table_width 4
	effect_kind 0, PAL_OW_EMOTE,  8, 1 ; EFFECT_LEAF
	effect_kind 2, PAL_OW_EMOTE,  8, 1 ; EFFECT_THIN_LEAF
	effect_kind 0, PAL_OW_EMOTE, -8, 3 ; EFFECT_ROCK
	effect_kind 1, PAL_OW_EMOTE, -9, 3 ; EFFECT_PEBBLE
	effect_kind 0, PAL_OW_EMOTE, -12, 0 ; EFFECT_PUFF
	effect_kind 2, PAL_OW_EMOTE,  4, 0 ; EFFECT_STAR
	effect_kind 0, PAL_OW_EMOTE, -9, 3 ; EFFECT_DROP
	effect_kind 2, PAL_OW_EMOTE, -16, 0 ; EFFECT_BUBBLE
	effect_kind 1, PAL_OW_TREE, -10, 1 ; EFFECT_SPARK
	effect_kind 0, PAL_OW_EMOTE,  0, 3 ; EFFECT_FLYING_BALL
	assert_table_length NUM_EFFECT_KINDS

WildEffectSine:
; a = d * sin(a * pi/32). Preserves bc.
	calc_sine_wave

WildEffectsGFX:
; The leaves and the rocks are from the battle animations.
INCBIN "gfx/overworld/wild_effects.2bpp"

WildLoadSmokeGFX::
	ld de, WildEffectsGFX tile 19
	ld hl, vTiles0 tile WILD_SMOKE_TILE
	lb bc, BANK(WildEffectsGFX), 1
	jp Get2bpp
