; Thin ice on the islands above the clouds, like that of the ICE PATH but without a floor below.
;
; Thin ice cracks when the player gets on it. It holds while they slide over it, but breaks if they stay
; or come back. Cracks and holes are only in wOverworldMapBlocks, so it freezes again once the player has
; been in another area.

DEF WILD_ICE_DELAY EQU 24 ; overworld updates

WildCheckIce::
; Called above the clouds between the player's steps, unless they're flying. Return carry if the ice
; cracks, or if the player falls.
	ld a, [wMapTileset]
	cp TILESET_WILDS_SKY_ICE
	jp nz, .no
	ld a, [wPlayerTileCollision]
	cp COLL_PIT
	ld hl, WildIceFallScript
	jr z, .fall
	cp COLL_ICE
	jr nz, .solid
	ld a, [wXCoord]
	cp WILDS_AREA_SIZE * 2
	jr nc, .no
	srl a
	ld d, a
	ld a, [wYCoord]
	cp WILDS_AREA_SIZE * 2
	jr nc, .no
	srl a
	ld e, a
	ld hl, wOverworldMapBlocks + MAP_CONNECTION_PADDING_WIDTH * WILDS_BUFFER_SIZE + MAP_CONNECTION_PADDING_WIDTH
	ld bc, WILDS_BUFFER_SIZE
	call AddNTimes
	ld c, d
	ld b, 0
	add hl, bc
	ld a, [hl]
	cp ICE_THIN
	jr z, .crack
	sub ICE_CRACKED
	assert ICE_HOLE == ICE_CRACKED + 1
	cp 1 + 4
	jr nc, .solid
; It holds for a moment if it has just cracked.
	ld a, [wWildIceX]
	cp d
	jr nz, .break
	ld a, [wWildIceY]
	cp e
	jr nz, .break
	ld a, [wWildIceTimer]
	dec a
	ld [wWildIceTimer], a
	jr nz, .no
.break
	ld a, [wYCoord]
	and 1
	add a
	ld c, a
	ld a, [wXCoord]
	and 1
	add c
	add ICE_HOLE
	ld [hl], a
	ld hl, WildIceBreakScript
.fall
	ld a, -1
	ld [wWildIceX], a
	ld a, BANK(WildIceFallScript)
	assert BANK(WildIceFallScript) == BANK(WildIceBreakScript)
	call CallScript
	scf
	ret

.crack
	ld [hl], ICE_CRACKED
	ld a, d
	ld [wWildIceX], a
	ld a, e
	ld [wWildIceY], a
	ld a, WILD_ICE_DELAY
	ld [wWildIceTimer], a
	ld a, BANK(.CrackScript)
	ld hl, .CrackScript
	call CallScript
	scf
	ret

.solid
	ld a, -1
	ld [wWildIceX], a
.no
	and a
	ret

.CrackScript:
	playsound SFX_GLASS_TING
	callasm .Redraw
	end

.Redraw:
	farcall WildRedrawMap
	ret
