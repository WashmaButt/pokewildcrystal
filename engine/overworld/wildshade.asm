; Who's in the light from above, in the underground and in deep forests during the day
; (see UndergroundTrimLight and WildPlaceForestLight)

WildGetObjectsInLight:
; Return in b who is bright: a bit for each visible Pokemon, then one for the player. Those that glow
; always are.
	lb bc, 0, 0
.loop
	push bc
	ld a, c
	cp NUM_WILD_MONS
	ld a, 0 ; the player
	jr z, .got_object
	ld b, 0
	ld hl, wWildMonSpecies
	add hl, bc
	ld a, [hl]
	and a
	jr z, .bright ; there is none
	push bc
	dec a
	ld c, a
	ld hl, WildMonAttributes
	add hl, bc
	ld a, BANK(WildMonAttributes)
	call GetFarByte
	pop bc
	bit GLOWS_AT_NIGHT_F, a
	jr nz, .bright
	ld a, c
	add FIRST_WILD_MON_OBJECT
	call GetMapObject
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	jr z, .bright
.got_object
	call .CheckObject
	jr .got_light
.bright
	scf
.got_light
	pop bc
	rr b
	inc c
	ld a, c
	cp NUM_WILD_MONS + 1
	jr nz, .loop
	assert NUM_WILD_MONS + 1 == 5
	srl b
	srl b
	srl b
	ret

.CheckObject:
; Return carry if object struct a stands in the light.
	call GetObjectStruct
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, [hli]
	ld d, a
	assert OBJECT_MAP_X + 1 == OBJECT_MAP_Y
	ld e, [hl]
	push de
	call GetBlockLocation
	pop de
	ld a, [wMapTileset]
	cp TILESET_WILDS
	ld a, [hl]
	jr z, .surface
	sub UNDERGROUND_LIGHT_BLOCKS
	ccf
	ret nc
	cp UNDERGROUND_PIT_BLOCKS - UNDERGROUND_LIGHT_BLOCKS
	ret nc ; there's no light around the pits
	cp %1111
	ccf
	ret c ; all of them, like UNDERGROUND_LIT_*

.CheckCorner:
; a has a bit for the light at each corner of the block.
	bit 0, d
	jr z, .got_column
	rrca
.got_column
	bit 0, e
	jr z, .got_row
	rrca
	rrca
.got_row
	rrca
	ret

.surface
; It's bright everywhere, except in deep forests.
	cp WILDS_DEEP_FOREST_GROUND
	jr z, .ground
	sub WILDS_DEEP_FOREST_GROUND
	cp NUM_WILDS_BIOME_BLOCKS
	ccf
	ret nc
	sub WILDS_GRASS_BLOCKS + BIOME_DEEP_FOREST * NUM_WILDS_GRASS_BLOCKS - WILDS_DEEP_FOREST_GROUND
	cp NUM_WILDS_GRASS_BLOCKS
	ccf
	ret nc
	cp WILDS_DEEP_FOREST_LARGE_TREE - (WILDS_GRASS_BLOCKS + BIOME_DEEP_FOREST * NUM_WILDS_GRASS_BLOCKS)
	ret z ; no carry
	scf
	ret

.ground
; Its skin says where the light is.
	ld bc, wWildBlockSkins - wOverworldMapBlocks
	add hl, bc
	ld c, [hl]
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildSkinList)
	ldh [rWBK], a
	ld b, HIGH(wWildSkinList)
	assert LOW(wWildSkinList) == 0
	ld a, [bc]
	ld c, a
	pop af
	ldh [rWBK], a
	ld a, c
	cp WILDS_FOREST_GROUND
	scf
	ret z
	assert LOW(WILDS_LIGHT_SKINS) > WILDS_DEEP_FOREST_GROUND
	sub LOW(WILDS_LIGHT_SKINS) - 1
	cp %1111
	ret nc
	jr .CheckCorner
