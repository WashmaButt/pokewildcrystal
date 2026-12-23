; Animations of what happens above the clouds: Mew appears, the thick clouds open, and the player
; flies up and down through the clouds.
;
; They have up to NUM_WILD_PARTICLES stars and wisps of mist, which are drawn after the objects of
; the map. Nothing else moves in the meantime.

DEF WILD_PARTICLE_TILE EQU $f8 ; in VRAM bank 1, like the emotes
DEF WILD_CLOUD_SHADOW_SPRITES EQU 13 ; see WildDrawCloudShadow

; fields of wWildParticles
	rsreset
DEF PARTICLE_TIMER rb ; frames left, 0 if it's free
DEF PARTICLE_KIND  rb
DEF PARTICLE_X     rw ; 8.8 fixed point; OAM coordinates for an 8x8 sprite
DEF PARTICLE_Y     rw
DEF PARTICLE_DX    rb ; 1/16 pixels per frame
DEF PARTICLE_DY    rb
	assert _RS == WILD_PARTICLE_SIZE

	const_def
	const PARTICLE_STAR       ; 0: twinkles
	const PARTICLE_WISP       ; 1: 16x8 pixels, gets smaller and fades away
	const PARTICLE_SMALL_WISP ; 2

DEF WISP_SMALL_FRAMES EQU 16 ; from here on it's small...
DEF WISP_FADE_FRAMES  EQU 8  ; ...and blinks

DEF MEW_CIRCLE_FRAMES EQU 128 ; twice around the player
DEF MEW_BURST_FRAMES  EQU 40

WildMewAppears::
; Mew flies around the player before its battle starts.
	call WildStartAnim
	ld a, [wWildMonSlot]
	add FIRST_WILD_MON_OBJECT
	call GetMapObject
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	ret z
	call GetObjectStruct
	ld a, c
	ld [wWildAnimObject], a
	ld a, b
	ld [wWildAnimObject + 1], a

; It's next to the player. Find where, and the angle for that.
	ld hl, OBJECT_SPRITE_X
	add hl, bc
	ld a, [wPlayerStruct + OBJECT_SPRITE_X]
	ld d, a
	ld a, [hl]
	sub d
	ld [wWildAnimStartX], a
	ld d, a
	ld hl, OBJECT_SPRITE_Y
	add hl, bc
	ld a, [wPlayerStruct + OBJECT_SPRITE_Y]
	ld e, a
	ld a, [hl]
	sub e
	ld [wWildAnimStartY], a
	ld e, a
	xor a ; right
	bit 7, d
	jr z, .not_left
	ld a, 32
.not_left
	inc d
	dec d
	jr nz, .got_angle
	ld a, 16 ; down
	bit 7, e
	jr z, .got_angle
	ld a, 48 ; up
.got_angle
	ld [wWildAnimAngle], a

	ld de, SFX_TWINKLE
	call PlaySFX
	xor a
.circle_loop
	ld [wWildAnimTimer], a
	call .MoveInCircle
	ld a, [wWildAnimTimer]
	and 4 - 1
	jr nz, .no_star
	call WildGetAnimObjectPosition
	lb de, 0, 6
	ld a, 24
	call WildAddParticle
.no_star
	call WildAnimFrame
	ld a, [wWildAnimTimer]
	inc a
	cp MEW_CIRCLE_FRAMES
	jr nz, .circle_loop

; back where it was, with a twirl
	call WildGetAnimObject
	ld hl, OBJECT_SPRITE_X_OFFSET
	add hl, bc
	xor a
	ld [hli], a
	assert OBJECT_SPRITE_Y_OFFSET == OBJECT_SPRITE_X_OFFSET + 1
	ld [hl], a
	ld de, SFX_SHINE
	call PlaySFX
	xor a
.burst_loop
	ld [wWildAnimTimer], a
	and a
	jr z, .ring
	cp 10
	jr nz, .no_ring
.ring
	call WildGetAnimObjectPosition
	ld d, 28
	call WildAddRing
.no_ring
	ld a, [wWildAnimTimer]
	srl a
	and %1100
	call .SetObjectFacing
	call WildAnimFrame
	ld a, [wWildAnimTimer]
	inc a
	cp MEW_BURST_FRAMES
	jr nz, .burst_loop

; look at the player
	ld a, [wPlayerDirection]
	and %1100
	xor OW_UP ; the other way: down and up, or left and right
	assert OW_DOWN ^ OW_UP == OW_LEFT ^ OW_RIGHT
	call .SetObjectFacing
	jp WildEndAnim

.MoveInCircle:
	ld a, [wWildAnimTimer]
	ld b, a
	ld hl, wWildAnimAngle
	add [hl]
	ld c, a ; angle
; The circle gets wider, and then narrower again.
	ld a, MEW_CIRCLE_FRAMES - 1
	sub b
	cp b
	jr c, .got_distance
	ld a, b
.got_distance
	srl a
	srl a
	ld b, a
	add 16
	ld d, a ; radius
	push bc
	ld a, c
	push de
	add 16
	call WildAnimSine
	ld hl, wWildAnimStartX
	sub [hl]
	pop de
	pop bc
	push af ; x
	push bc
	ld a, c
	call WildAnimSine
	ld hl, wWildAnimStartY
	sub [hl]
	pop bc
	ld d, a
	ld a, b
	cp 8 ; height above the ground
	jr c, .got_height
	ld a, 8
.got_height
	cpl
	inc a
	add d
	ld d, a ; y
	pop af
	ld e, a
	push bc
	call WildGetAnimObject
	ld hl, OBJECT_SPRITE_X_OFFSET
	add hl, bc
	ld a, e
	ld [hli], a
	ld [hl], d
	pop bc

; Turn both of them.
	ld a, c
	add 8
	swap a
	and 4 - 1
	ld e, a
	ld d, 0
	ld hl, .PlayerFacings
	add hl, de
	ld a, [hl]
	ld [wPlayerStruct + OBJECT_DIRECTION], a
	ld [wPlayerStruct + OBJECT_FACING], a
	ld hl, .MewFacings
	add hl, de
	ld a, [wWildAnimTimer]
	rrca
	rrca
	rrca
	and 1 ; keep flapping
	or [hl]
.SetObjectFacing:
	push af
	call WildGetAnimObject
	pop af
	ld hl, OBJECT_FACING
	add hl, bc
	ld [hl], a
	ret

; at the right, bottom, left and top
.PlayerFacings:
	db FACING_STEP_RIGHT_0, FACING_STEP_DOWN_0, FACING_STEP_LEFT_0, FACING_STEP_UP_0
.MewFacings:
	db FACING_STEP_DOWN_0, FACING_STEP_LEFT_0, FACING_STEP_UP_0, FACING_STEP_RIGHT_0

WildSkyMapGlow::
; Golden stars rise from the player.
	call WildStartAnim
	ld hl, WildSkyGoldPal
	call WildSetAnimPal
	xor a
.loop
	ld [wWildAnimTimer], a
	and 32 - 1
	jr nz, .no_ring
	call WildGetPlayerPosition
	ld d, 20
	call WildAddRing
.no_ring
	ld a, [wWildAnimTimer]
	cp 40
	jr nc, .no_star
	and 4 - 1
	jr nz, .no_star
	call Random
	and 32 - 1
	sub 16
	ld d, a
	call WildGetPlayerPosition
	add b
	ld b, a
	ld a, c
	add 8
	ld c, a
	lb de, 0, -16
	ld a, 32
	call WildAddParticle
.no_star
	call WildAnimFrame
	ld a, [wWildAnimTimer]
	inc a
	cp 40 + 24
	jr nz, .loop
	jp WildEndAnim

WildPartClouds::
; The thick clouds move away from the player.
	call WildStartAnim
	ld a, 1
.loop
	ld [wWildAnimTimer], a
	call .Clear
	xor a
	ldh [hBGMapMode], a
	call LoadOverworldTilemapAndAttrmapPals
	farcall HDMATransferTilemapAndAttrmap_Overworld
	ld c, 8
.frame_loop
	push bc
	bit 0, c
	call z, .AddWisp
	call WildAnimFrame
	pop bc
	dec c
	jr nz, .frame_loop
	ld a, [wWildAnimTimer]
	inc a
	cp 11
	jr nz, .loop
	jp WildEndAnim

.AddWisp:
; Add a wisp about where the clouds are now, which moves away from the player.
	call Random
	ld c, a ; angle
	ld a, [wWildParticleKind]
	cp PARTICLE_WISP
	ld a, PARTICLE_WISP
	jr nz, .got_kind
	ld a, PARTICLE_SMALL_WISP
.got_kind
	ld [wWildParticleKind], a
	ld a, [wWildAnimTimer]
	add a
	add a
	add a
	ld b, a
	ld d, a
	ld a, c
	call WildAnimSine
	push af
	ld d, b
	ld a, c
	add 16
	call WildAnimSine
	push af
	ld d, 10
	ld a, c
	call WildAnimSine
	ld b, a
	ld d, 14
	ld a, c
	add 16
	call WildAnimSine
	ld d, a
	ld e, b
	push de
	call WildGetPlayerPosition
	pop de
	pop af
	add b
	ld b, a
	pop af
	add c
	ld c, a
	ld a, 28
	jp WildAddParticle

.Clear:
; Remove the corners of clouds up to [wWildAnimTimer] blocks away.
	ld hl, wOverworldMapBlocks
	ld c, 0
.row
	ld b, 0
.column
	ld a, [hl]
	sub SKY_FOG + 1
	cp %1111
	jr nc, .next
	inc a
	ld d, a
	ld e, %0001
	call .Corner
	inc b
	ld e, %0010
	call .Corner
	inc c
	ld e, %1000
	call .Corner
	dec b
	ld e, %0100
	call .Corner
	dec c
	ld a, d
	and a
	ld a, SKY_CLEAR
	jr z, .got_block
	ld a, d
	add SKY_FOG
.got_block
	ld [hl], a
.next
	inc hl
	inc b
	ld a, b
	cp WILDS_BUFFER_SIZE
	jr nz, .column
	inc c
	ld a, c
	cp WILDS_BUFFER_SIZE
	jr nz, .row
	ret

.Corner:
; Remove bit e from d if the corner at b, c is close enough.
	push hl
	push de
	ld a, [wYCoord]
	ld l, c
	call .GetDistance
	ld d, a
	ld a, [wXCoord]
	ld l, b
	call .GetDistance
	cp d
	jr nc, .got_longer
	ld e, d
	ld d, a
	ld a, e
.got_longer
	srl d
	add d
	ld hl, wWildAnimTimer
	cp [hl]
	pop de
	pop hl
	ret nc
	ld a, e
	cpl
	and d
	ld d, a
	ret

.GetDistance:
; Return the distance between corner l and coordinate a.
	inc a
	srl a
	add MAP_CONNECTION_PADDING_WIDTH
	sub l
	ret nc
	cpl
	inc a
	ret

WildSkyRise::
; Fly up, faster and faster, while the clouds come down.
	call WildStartAnim
	ld hl, WILD_FLY_MAX_HEIGHT << 8
	call WildSetFlyHeight
	xor a
.loop
	ld [wWildAnimTimer], a
	ld c, 0 ; from the top
	lb de, 0, 48
	call WildAddCloudAcross
	ld a, [wWildAnimTimer]
	ld e, a
	ld d, 0
rept 4
	sla e
	rl d
endr
	ld hl, wWildAnimHeight
	ld a, [hli]
	ld h, [hl]
	ld l, a
	add hl, de
	call WildSetFlyHeight
	call WildAnimFrame
	ld a, [wWildAnimTimer]
	inc a
	cp 56
	jr nz, .loop
	ld hl, wPlayerStruct + OBJECT_FACING
	ld [hl], STANDING ; hide the player
	call WildEndAnim
; They'll be just above the clouds.
	xor a
	ld [wWildFlyHeight], a
	ret

WildSkyRiseOut::
; Then jump out of the clouds.
	call WildStartAnim
	call .Ring
	xor a
.loop
	ld [wWildAnimTimer], a
	ld d, 16
	call WildAnimSine
	ld b, a
	ld a, [wWildAnimTimer]
	srl a
	srl a
	add b
	ld [wWildFlyHeight], a
	call WildAnimFrame
	ld a, [wWildAnimTimer]
	inc a
	cp 32
	jr nz, .loop
	ld a, WILD_FLY_MAX_HEIGHT
	ld [wWildFlyHeight], a
	jp WildEndAnim

.Ring:
	ld a, PARTICLE_WISP
	ld [wWildParticleKind], a
	call WildGetPlayerPosition
	ld a, c
	add 4
	ld c, a
	ld d, 24
	jp WildAddRing

WildSkyDive::
; Gain some height, and dive into the clouds.
	call WildStartAnim
	xor a
.up_loop
	ld [wWildAnimTimer], a
	ld d, 14
	call WildAnimSine
	add WILD_FLY_MAX_HEIGHT
	ld [wWildFlyHeight], a
	call WildAnimFrame
	ld a, [wWildAnimTimer]
	inc a
	cp 32
	jr nz, .up_loop
	ld a, WILD_FLY_MAX_HEIGHT
	ld [wWildFlyHeight], a
.down_loop
	ld hl, wWildFlyHeight
	dec [hl]
	dec [hl]
	call WildAnimFrame
	ld a, [wWildFlyHeight]
	and a
	jr nz, .down_loop
	assert WILD_FLY_MAX_HEIGHT % 2 == 0
	ld hl, wPlayerStruct + OBJECT_FACING
	ld [hl], STANDING ; hide the player
	call WildSkyRiseOut.Ring
	ld c, 30
	call WildAnimFrames
	call WildEndAnim
; They'll be above the top of the screen.
	ld a, HIGH(WILD_DIVE_HEIGHT)
	ld [wWildFlyHeight], a
	ret

DEF WILD_DIVE_FRAMES EQU 48
DEF WILD_DIVE_HEIGHT EQU (WILD_FLY_MAX_HEIGHT << 8) + 20 * WILD_DIVE_FRAMES * (WILD_DIVE_FRAMES + 1) / 2

WildSkyDiveOut::
; Then come down, slower and slower.
	call WildStartAnim
	ld hl, WILD_DIVE_HEIGHT
	call WildSetFlyHeight
	ld a, WILD_DIVE_FRAMES
.loop
	ld [wWildAnimTimer], a
	cp WILD_DIVE_FRAMES / 2
	jr c, .no_cloud
	ld c, 160 ; from the bottom
	lb de, 0, -56
	call WildAddCloudAcross
.no_cloud
	ld a, [wWildAnimTimer]
	ld bc, -20
	ld hl, wWildAnimHeight
	push af
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop af
	call AddNTimes
	call WildSetFlyHeight
	call WildAnimFrame
	ld a, [wWildAnimTimer]
	dec a
	jr nz, .loop
	jp WildEndAnim

WildSkySplash::
; The player fell into the water.
	call WildStartAnim
	ld a, PARTICLE_SMALL_WISP
	ld [wWildParticleKind], a
	call WildGetPlayerPosition
	ld a, c
	add 4
	ld c, a
	ld d, 20
	call WildAddRing
	ld c, 30
	call WildAnimFrames
	jp WildEndAnim

WildFadeOut::
; Fade to white before loading another map. The map setup script does it again, so make sure that
; the old map doesn't show up for that.
	farcall FadeOutToWhite
	ldh a, [rWBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rWBK], a
	assert wOBPals1 == wBGPals1 + 8 palettes
	ld hl, wBGPals1
	ld c, 16 * NUM_PAL_COLORS
.loop
	ld a, LOW(PALRGB_WHITE)
	ld [hli], a
	ld a, HIGH(PALRGB_WHITE)
	ld [hli], a
	dec c
	jr nz, .loop
	pop af
	ldh [rWBK], a
	ret

WildSetFlyHeight:
	ld a, l
	ld [wWildAnimHeight], a
	ld a, h
	ld [wWildAnimHeight + 1], a
	ld [wWildFlyHeight], a
	ret

WildAddCloudAcross:
; Every few frames, add a wisp at height c with speed d, e.
	ld a, [wWildAnimTimer]
	and 4 - 1
	ret nz
	ld a, [wWildAnimTimer]
	and 4
	ld a, PARTICLE_WISP
	jr z, .got_kind
	ld a, PARTICLE_SMALL_WISP
.got_kind
	ld [wWildParticleKind], a
	push bc
	push de
	call Random
	pop de
	pop bc
	and $7f
	add 24
	ld b, a
	ld a, 60
	jr WildAddParticle

WildAddRing:
; Add 8 particles around b, c, which move away at speed d. If they're wisps, every other one is
; small.
	xor a
.loop
	push af
	push bc
	push de
	add a
	add a
	add a
	push af
	call WildAnimSine
	ld l, a
	pop af
	pop de
	push de
	push hl
	add 16
	call WildAnimSine
	pop hl
	ld d, a
	ld e, l
	ld a, 28
	call WildAddParticle
	ld a, [wWildParticleKind]
	and a
	jr z, .next
	xor PARTICLE_WISP ^ PARTICLE_SMALL_WISP
	ld [wWildParticleKind], a
.next
	pop de
	pop bc
	pop af
	inc a
	cp 8
	jr nz, .loop
	ret

WildAddParticle:
; Add one at b, c with speed d, e for a frames, if there's room.
	push af
	ld hl, wWildParticles
	ld a, NUM_WILD_PARTICLES
.loop
	push af
	ld a, [hl]
	and a
	jr z, .found
	ld a, l
	add WILD_PARTICLE_SIZE
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	pop af
	dec a
	jr nz, .loop
	pop af
	ret

.found
	pop af
	pop af
	ld [hli], a
	ld a, [wWildParticleKind]
	ld [hli], a
	xor a
	ld [hli], a
	ld a, b
	ld [hli], a
	xor a
	ld [hli], a
	ld a, c
	ld [hli], a
	ld a, d
	ld [hli], a
	ld [hl], e
	ret

WildGetAnimObject:
	ld a, [wWildAnimObject]
	ld c, a
	ld a, [wWildAnimObject + 1]
	ld b, a
	ret

WildGetPlayerPosition:
; Return where to draw an 8x8 sprite to center it on the player in b, c. Preserves d in a.
	push de
	ld bc, wPlayerStruct
	call WildGetAnimObjectPosition.got_object
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr nz, .done
	ld a, [wWildFlyHeight]
	ld d, a
	ld a, c
	sub d
	ld c, a
.done
	pop de
	ld a, d
	ret

WildGetAnimObjectPosition:
; Likewise, for the object at [wWildAnimObject].
	call WildGetAnimObject
.got_object
	ld hl, OBJECT_SPRITE_X_OFFSET
	add hl, bc
	ld a, [hli]
	ld d, a
	ld e, [hl]
	ld hl, OBJECT_SPRITE_X
	add hl, bc
	ld a, [hl]
	add d
	ld d, a
	ld a, [wPlayerBGMapOffsetX]
	add d
	add OAM_X_OFS + 4
	ld d, a
	ld hl, OBJECT_SPRITE_Y
	add hl, bc
	ld a, [hl]
	add e
	ld e, a
	ld a, [wPlayerBGMapOffsetY]
	add e
	add OAM_Y_OFS
	ld c, a
	ld b, d
	ret

WildAnimSine:
; a = d * sin(a * pi/32). Preserves bc.
	calc_sine_wave

WildStartAnim:
; Load the graphics. The colors are those of EMOTES, except that colors 1 and 2 are for clouds.
	ld hl, wWildParticles
	ld bc, wWildParticlesEnd - wWildParticles
	xor a ; the kind is PARTICLE_STAR
	assert PARTICLE_STAR == 0
	call ByteFill
	ld a, 1
	ldh [rVBK], a
	ld de, WildSkyAnimsGFX
	ld hl, vTiles0 tile WILD_PARTICLE_TILE
	lb bc, BANK(WildSkyAnimsGFX), 4
	call Get2bpp
	xor a
	ldh [rVBK], a
	ld hl, WildSkyAnimsPal
	jr WildSetAnimPal

WildEndAnim:
; Remove what's left, and take back the colors.
	ld hl, wWildParticles
	ld bc, NUM_WILD_PARTICLES * WILD_PARTICLE_SIZE
	xor a
	call ByteFill
	call WildAnimFrame
	ld hl, wOBPals1 palette PAL_OW_EMOTE color 1
	; fallthrough

WildSetAnimPal:
	ldh a, [rWBK]
	push af
	ld a, BANK(wOBPals2)
	ldh [rWBK], a
	assert BANK(wOBPals1) == BANK(wOBPals2)
	ld de, wOBPals2 palette PAL_OW_EMOTE color 1
	ld bc, 2 * COLOR_SIZE
	call CopyBytes
	pop af
	ldh [rWBK], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

WildAnimFrames:
; Draw c frames.
	push bc
	call WildAnimFrame
	pop bc
	dec c
	jr nz, WildAnimFrames
	ret

WildAnimFrame:
; Draw the same as _UpdateSprites, as well as the particles. Move them, and wait for a frame.
	ld a, TRUE
	ldh [hOAMUpdate], a ; not until it's done
	xor a
	ldh [hUsedSpriteIndex], a
	farcall InitSprites
	farcall WildDrawBerry
	farcall WildDrawCampfire
	ldh a, [hUsedSpriteIndex]
	ld e, a
	ld d, HIGH(wShadowOAM)
	ld hl, wWildParticles
	ld a, NUM_WILD_PARTICLES
.loop
	push af
	push hl
	ld a, [hl]
	and a
	call nz, .Update
	pop hl
	ld bc, WILD_PARTICLE_SIZE
	add hl, bc
	pop af
	dec a
	jr nz, .loop
	ld a, e
	ldh [hUsedSpriteIndex], a
; Shadows of clouds are the least important. When there's no room for one, it's gone until the end of
; the animation.
	cp (OAM_COUNT - WILD_CLOUD_SHADOW_SPRITES) * OBJ_SIZE + 1
	jr c, .room
	ld a, TRUE
	ld [wWildAnimNoShadow], a
.room
	ld a, [wWildAnimNoShadow]
	and a
	jr nz, .no_shadow
	farcall WildDrawCloudShadow
.no_shadow
	farcall _UpdateSprites.fill
	xor a
	ldh [hOAMUpdate], a
	jp DelayFrame

.Update:
; Move the particle at hl, and draw it at de.
	dec [hl]
	push hl
	inc hl
	inc hl
	push de
	ld d, h
	ld e, l
	ld bc, PARTICLE_DX - PARTICLE_X
	add hl, bc
	call .Move
	call .Move
	pop de
	pop hl
	ld a, [hli] ; PARTICLE_TIMER
	ld c, a
	ld a, [hli]
	inc hl
	push af
	ld a, [hli] ; x
	inc hl
	ld h, [hl] ; y
	ld l, a
	ld a, h
	cp OAM_YCOORD_HIDDEN + 8
	jr nc, .outside
	pop af
	ld b, WILD_PARTICLE_TILE
	and a
	jr nz, .wisp
	bit 2, c
	jr z, .one_sprite
	inc b
	jr .one_sprite

.outside
	pop af
	ret

.wisp
	ld b, a
	ld a, c
	cp WISP_FADE_FRAMES
	jr nc, .not_fading
	rra
	ret c
.not_fading
	ld a, b
	ld b, WILD_PARTICLE_TILE + 3
	cp PARTICLE_SMALL_WISP
	jr z, .one_sprite
	ld a, c
	cp WISP_SMALL_FRAMES
	jr c, .one_sprite
	dec b
	ld a, l
	sub 4
	ld l, a
	ld c, 0
	call .Draw
	ld a, l
	add 8
	ld l, a
	ld c, OAM_XFLIP
	jr .Draw

.one_sprite
	ld c, 0

.Draw:
; Draw tile b at l, h with attributes c.
	ld a, e
	cp LOW(wShadowOAMEnd)
	ret nc
	ld a, h
	ld [de], a
	inc e
	ld a, l
	ld [de], a
	inc e
	ld a, b
	ld [de], a
	inc e
	ld a, c
	or OAM_BANK1 | PAL_OW_EMOTE
	ld [de], a
	inc e
	ret

.Move:
; Add the speed at hl to the word at de, and point both to the next.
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

WildSkyAnimsPal:
; The other colors of the palette are for shadows.
	RGB 31,31,31, 20,26,31

WildSkyGoldPal:
	RGB 31,25,04, 31,31,31

WildSkyAnimsGFX:
INCBIN "gfx/overworld/wild_sky_anims.2bpp"
