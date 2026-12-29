LoadFishingGFX:
	ldh a, [rVBK]
	push af
	ld a, $1
	ldh [rVBK], a

	ld a, [wPlayerState]
	cp PLAYER_SURF
	jr z, .got_body ; the player just sits on the Pokemon
	ld hl, .Bodies
	ld a, [wPlayerGender]
	bit PLAYERGENDER_FEMALE_F, a
	jr z, .got_gender
	inc hl
	inc hl
.got_gender
	ld a, [hli]
	ld d, [hl]
	ld e, a

	ld hl, vTiles3 tile $02
	call .LoadGFX
	ld hl, vTiles3 tile $06
	call .LoadGFX
	ld hl, vTiles3 tile $0a
	call .LoadGFX
.got_body
	ld de, FishingGFX tile 6 ; the rod
	ld hl, vTiles3 tile $fc
	call .LoadGFX

	pop af
	ldh [rVBK], a
	ret

.LoadGFX:
	lb bc, BANK(FishingGFX), 2
	push de
	call Get2bpp
	pop de
	ld hl, 2 tiles
	add hl, de
	ld d, h
	ld e, l
	ret

.Bodies:
	dw FishingGFX, KrisFishingGFX

FishingGFX:
INCBIN "gfx/overworld/chris_fish.2bpp"

KrisFishingGFX:
INCBIN "gfx/overworld/kris_fish.2bpp"
