; Wild Pokemon that walk around in the generated world.
;
; Up to NUM_WILD_MONS exist at a time. Each has a slot with its species and level, an
; object at FIRST_WILD_MON_OBJECT + slot, and its own sprite and object palette. They
; appear just outside the screen, and are gone once they're out of range again.

WildUpdateMons::
; Remove Pokemon that are too far away or got into a wall, and sometimes add one.
	call CheckWilds
	ret nc
	call WildTakeOff
	ld a, [wScriptRunning]
	and a
	ret nz
	farcall WildUpdateResidents
	farcall WildUpdateTricks
	farcall WildUpdateTree
	ld hl, wWildMonCooldown
	ld a, [hl]
	and a
	jr z, .no_cooldown
	dec [hl]
.no_cooldown

	ld c, 0
.prune_loop
	call WildGetMonSpecies
	jr z, .prune_next
	push bc
	call WildGetMonMapObject
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	pop bc
	cp -1
	jr z, .prune
	call WildIsMonInWall
	jr nc, .prune_next
.prune
	call WildRemoveMon
.prune_next
	inc c
	ld a, c
	cp NUM_WILD_MONS
	jr nz, .prune_loop

	ld a, [wWildDungeonFloor]
	cp DUNGEON_MIN_FLOORS + 1
	jr c, .no_lair
	farcall WildUpdateLair
	ret c
	jr .no_mew
.no_lair
	farcall WildUpdateMew
	ret c
	farcall WildUpdateSkyShrine
	ret c
.no_mew
	ld hl, wWildMonTimer
	ld a, [hl]
	and a
	jr z, .timer_done
	dec [hl]
	ret
.timer_done
	call Random
	and %1111
	add WILD_MON_SPAWN_DELAY
	ld [hl], a
	farcall WildIsInCavern
	jr nc, .not_in_cavern
	ld a, WILD_MON_CAVERN_DELAY
	ld [wWildMonTimer], a
.not_in_cavern
	ld a, [wPartyCount]
	and a
	ret z
	call WildIsQuiet
	ret c

	ld c, 0
.find_loop
	call WildGetMonSpecies
	jr nz, .taken
	push bc
	farcall WildIsSlotReserved
	pop bc
	jr nc, WildSpawnMon
.taken
	inc c
	ld a, c
	cp NUM_WILD_MONS
	jr nz, .find_loop
	ret

WildSpawnMon:
; Try to put a new Pokemon in slot c.
	ld a, c
	ld [wWildMonSlot], a
	call WildGetSpawnPoint
	ret nc
	ld a, d
	ld [wWildMonNewX], a
	ld a, e
	ld [wWildMonNewY], a

	call WildIsObjectAt
	ret c
	farcall WildIsFencedIn
	ret c
	push de
	call GetCoordTileCollision
	pop de
	ld b, SPRITEMOVEDATA_SWIMMING_WILD_MON
	ld c, BIOME_WATER
	cp COLL_WATER
	jr z, .got_biome
	ld b, SPRITEMOVEDATA_WILD_MON
	cp COLL_FLOOR
	jr z, .land
	cp COLL_SHALLOW_WATER
	jr z, .land
	cp COLL_LAVA
	jr z, .land
	cp COLL_TALL_GRASS
	ret nz
.land
	call WildGetDungeonHabitat
	ld c, a
	jr c, .got_biome
	ld a, [wPlayerState]
	cp PLAYER_DIVE
	ld c, BIOME_SEA
	jr z, .got_biome
	push bc
	call GetBlockLocation
	ld a, [hl]
	call WildGetBlockBiome
	pop bc
	ld c, a
	jr nc, .got_biome
	ld a, [wWildBiome]
	ld c, a
.got_biome
	ld a, b
	ld [wWildMonNewMovement], a
	push bc
	ld a, c
	call WildChooseMon
	farcall WildSkyChooseMon
	pop bc
	farcall WildTryTree
	farcall WildChooseTrick
	call WildAddMon
	farcall WildStartTrick
	ret c
	farcall WildRollShiny

	ld a, [wWildMonSlot]
	ld c, a
	call WildGetMonAttributes
	and ALWAYS_FRIENDLY
	ret z
	call WildGetMonFriendly
	or [hl]
	ld [hl], a
	ret

WildIsObjectAt::
; Return carry if there's an object other than the player at d, e. Preserves de.
	ld bc, wObjectStructs + OBJECT_LENGTH
	ld a, NUM_OBJECT_STRUCTS - 1
.loop
	push af
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, [hli]
	cp d
	jr nz, .next
	ld a, [hl] ; OBJECT_MAP_Y
	cp e
	jr nz, .next
	pop af
	scf
	ret

.next
	ld hl, OBJECT_LENGTH
	add hl, bc
	ld b, h
	ld c, l
	pop af
	dec a
	jr nz, .loop
	and a
	ret

WildAddMon::
; Put [wTempWildMonSpecies] at level [wCurPartyLevel] in slot [wWildMonSlot], at
; [wWildMonNewX], [wWildMonNewY].
	ld a, [wWildMonSlot]
	ld e, a
	ld d, 0
	ld hl, wWildMonSpecies
	add hl, de
	ld a, [wTempWildMonSpecies]
	ld [hl], a
	ld hl, wWildMonLevels
	add hl, de
	ld a, [wCurPartyLevel]
	ld [hl], a
	xor a
	ld [wTempWildMonSpecies], a
	ld c, e
	call WildGetMonFlag
	cpl
	ld b, a
	swap a ; not shiny, either
	and b
	and [hl]
	ld [hl], a
	ld hl, wWildMonFriendly
	ld a, b
	and [hl]
	ld [hl], a

	farcall WildCheckHovers
	call WildLoadMonGFX
	call WildLoadMonPals
	farcall ApplyWildMonPals

	ld a, [wWildMonNewX]
	ld d, a
	ld a, [wWildMonNewY]
	ld e, a
	ld a, [wWildMonNewMovement]
	ld b, a
	ld a, [wWildMonSlot]
	ld c, a
	call WildPlaceMonMapObject
	ld a, [wWildMonSlot]
	add FIRST_WILD_MON_OBJECT
	ldh [hMapObjectIndex], a
	ld e, a
	ld d, 0
	ld hl, wObjectMasks
	add hl, de
	ld [hl], 0
	ld a, e
	call GetMapObject
	farcall CopyObjectStruct
	farcall WildAlignNewSprite
	ret

WildGetSpawnPoint:
; Return a point just outside the screen in d, e, as object coordinates.
; Half of the time, that's where the player is headed. Return no carry if it's too far
; outside the current area.
	call Random
	ld b, a
	bit 7, a
	jr nz, .got_direction
	ld a, [wPlayerDirection]
	rrca
	rrca
	ld b, a
.got_direction
	ld a, [wXCoord]
	dec a
	ld d, a
	ld a, [wYCoord]
	dec a
	ld e, a
	ld a, b
	maskbits NUM_DIRECTIONS
	cp LEFT
	jr nc, .horizontal

	and a ; DOWN
	jr nz, .got_y
	ld a, e
	add MAPOBJECT_SCREEN_HEIGHT - 1
	ld e, a
.got_y
	ld a, MAPOBJECT_SCREEN_WIDTH
	call RandomRange
	add d
	ld d, a
	jr .check

.horizontal
	jr z, .got_x ; LEFT
	ld a, d
	add MAPOBJECT_SCREEN_WIDTH - 1
	ld d, a
.got_x
	ld a, MAPOBJECT_SCREEN_HEIGHT
	call RandomRange
	add e
	ld e, a

.check
	ld a, d
	cp WILD_MON_COORD_LIMIT
	ret nc
	ld a, e
	cp WILD_MON_COORD_LIMIT
	ret

WildGetMonSpecies:
; Return the species in slot c in a, and z if there is none.
	ld hl, wWildMonSpecies
	ld b, 0
	add hl, bc
	ld a, [hl]
	and a
	ret

WildGetMonFlag:
; Return the bit for slot c in a, and point hl to wWildMonAlert.
	ld hl, wWildMonAlert
	ld a, 1
	inc c
.loop
	dec c
	ret z
	add a
	jr .loop

WildGetMonFriendly:
; Return the bit for slot c in a, and point hl to wWildMonFriendly.
	call WildGetMonFlag
	ld hl, wWildMonFriendly
	ret

WildGetMonAttributes:
; Return the attributes of the Pokemon in slot c in a.
	push bc
	call WildGetMonSpecies
	dec a
	ld c, a
	ld hl, WildMonAttributes
	add hl, bc
	ld a, [hl]
	pop bc
	ret

WildGetMonMapObject:
; Point bc to the map object of slot c.
	ld a, c
	add FIRST_WILD_MON_OBJECT
	jp GetMapObject

WildRemoveMon::
; Remove the Pokemon in slot c.
	call WildForgetTree
	push bc
	call WildGetMonSpecies
	ld [hl], 0
	call WildGetMonMapObject
	ld hl, MAPOBJECT_SPRITE
	add hl, bc
	ld [hl], 0
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	jr z, .done
	call GetObjectStruct
	farcall DeleteMapObject
.done
	pop bc
	ret

WildForgetTree:
; Slot c doesn't have the tree anymore (see engine/overworld/wildtree.asm).
	ld hl, wWildTreeSlot
	ld a, [hl]
	dec a
	cp c
	ret nz
	ld [hl], 0
	ret

WildPlaceMonMapObject:
; Set up the map object for slot c with movement b at d, e.
	push bc
	call WildGetMonMapObject
	ld h, b
	ld l, c
	pop bc
	ld a, -1
	ld [hli], a ; object struct
	ld a, c
	add SPRITE_WILD_MON_1
	ld [hli], a
	ld a, e
	ld [hli], a
	ld a, d
	ld [hli], a
	ld a, b
	ld [hli], a
	xor a
	ld [hli], a ; radius
	dec a
	ld [hli], a ; hours
	ld [hli], a
	push hl
	call WildGetMonPalette
	pop hl
	add PAL_NPC_RED
	swap a
	or OBJECTTYPE_3 ; does nothing when talked to
	ld [hli], a
	xor a
	ld [hli], a ; sight range
	ld [hli], a ; script
	ld [hli], a
	dec a
	ld [hli], a ; event flag
	ld [hl], a
	ret

WildLoadMonPals::
; Give each visible wild Pokemon its own palette, and the one the player rides too.
; Load the colors of the weather and of the berries on the screen as well.
	call WildGetWeatherColor
	ld de, wOBPals1 palette PAL_OW_EMOTE color 2
	ld bc, COLOR_SIZE
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
; The campfire and some berries need these colors. Otherwise, they are those of the grass, for what the
; player shakes.
	farcall WildNeedsCampfireColors
	ld hl, .CampfireColors
	jr c, .got_campfire_colors
	ld hl, wBGPals1 palette PAL_BG_GREEN
.got_campfire_colors
	ld de, wOBPals1 palette PAL_OW_TREE color 1
	ld bc, 2 * COLOR_SIZE
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
	call WildGetBerryColor
	ld de, wOBPals1 palette PAL_OW_TREE color 3
	ld bc, COLOR_SIZE
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
	ld a, [wPlayerState]
	cp PLAYER_SURF
	jr c, .got_mount
	ld a, [wWildMount]
	ld de, wOBPals1 palette PAL_OW_ROCK + COLOR_SIZE
	call .LoadPal
	ld hl, .Black ; rocks have a gray outline
	ld bc, COLOR_SIZE
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
.got_mount
	ld c, 0
.loop
	call WildGetMonSpecies
	jr z, .next
	push bc
	push af
	call WildGetMonPalette
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, wOBPals1 + COLOR_SIZE
	add hl, de
	ld d, h
	ld e, l
	pop af
	call .LoadPal
	pop bc
.next
	inc c
	ld a, c
	cp NUM_WILD_MONS
	jr nz, .loop
	farcall WildLoadShinyPals
	farcall WildLoadDittoColor
	call WildDarkenObjects
	farcall WildLoadTreePal
	ret

.LoadPal:
; Copy the two colors of species a to de.
	ld c, a
	farcall WildLoadMonColors
	ret

.Black:
	RGB 00, 00, 00
.CampfireColors:
	RGB 31, 28, 14
	RGB 31, 11, 02

WildGetMonSprite::
; Return the sprite of species e in slot c like GetSprite does: address in de, bank in b, and
; length in tiles in c.
	ld a, [wWildTreeSlot]
	dec a
	cp c
	jr z, .tree
.not_tree
	ld a, e
	cp UNOWN
	jr z, .unown
	ld d, 0
	ld hl, WildMonSprites - 3
	add hl, de
	add hl, de
	add hl, de
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld d, [hl]
	ld e, a
	ld c, 12
	ret

.unown
	farcall WildGetUnownSprite
	ret

.tree
	ld a, e
	cp SUDOWOODO
	jr nz, .not_tree
	ld de, WildTreeDisguiseGFX
	lb bc, BANK(WildTreeDisguiseGFX), 12
	ret

WildGetMonPalette::
; Return the object palette for slot c in a and e: PAL_OW_GREEN to PAL_OW_PINK, and
; the player's palette for the other gender.
	ld a, c
	add PAL_OW_GREEN
	cp PAL_OW_PINK + 1
	jr c, .done
	ld a, [wPlayerGender]
	and 1 << PLAYERGENDER_FEMALE_F
	assert PAL_OW_RED == 0 && PAL_OW_BLUE == 1
	xor 1
.done
	ld e, a
	ret

WildLoadMonGFX::
; Load the sprite for slot [wWildMonSlot] while the screen is on. Get2bpp would make the
; player stutter.
	ld a, [wWildMonSlot]
	add SPRITE_WILD_MON_1
	ldh [hMapObjectIndex], a ; anything but the player
	call GetSpriteVTile
	ret c ; not loaded
; These are the first sprites in WildsGroupSprites, so they're in VRAM bank 1.
	swap a
	ld d, a
	and $f0
	ld l, a
	ld a, d
	and $f
	or HIGH(vTiles0)
	ld h, a
	push hl

	ld a, [wWildMonSlot]
	ld c, a
	call WildGetMonSpecies
	ld e, a
	call WildGetMonSprite
	ld h, d
	ld l, e
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildMonGFX)
	ldh [rWBK], a
	call WildRestartNextArea
	ld a, b
	ld de, wWildMonGFX
	ld bc, 2 * 12 tiles
	call FarCopyBytes
	pop af
	pop hl
	push af

	ld a, 1
	ldh [rVBK], a
	ld de, wWildMonGFX
	call .Copy12Tiles ; standing
	ld bc, vTiles1 - vTiles0 - 12 tiles
	add hl, bc
	call .Copy12Tiles ; walking
	xor a
	ldh [rVBK], a
	pop af
	ldh [rWBK], a
	ret

.Copy12Tiles:
; Only three bytes at a time, because VRAM can become busy soon after it's checked.
	ld b, 12 * TILE_SIZE / 3
.loop
	di
.wait
	ldh a, [rSTAT]
	and STAT_BUSY
	jr nz, .wait
rept 3
	ld a, [de]
	ld [hli], a
	inc de
endr
	ei
	dec b
	jr nz, .loop
	ret

WildStartMap::
; Called when a map is entered. When walking to the next area, the Pokemon that are
; still in range come along. Otherwise, there are none yet.
	call WildResetCooldown
	ldh a, [hMapEntryMethod]
	cp MAPSETUP_CONNECTION
	jr nz, .clear
	call CheckWilds
	jr nc, .clear

	ld c, 0
.loop
	call WildGetMonSpecies
	jr z, .next
	ld b, 0
	ld hl, wWildMonX
	add hl, bc
	ld d, [hl]
	ld hl, wWildMonY
	add hl, bc
	ld e, [hl]
	ld a, d
	cp WILD_MON_COORD_LIMIT
	jr nc, .remove
	ld a, e
	cp WILD_MON_COORD_LIMIT
	jr nc, .remove
	ld hl, wWildMonMovements
	add hl, bc
	ld b, [hl]
	push bc
	call WildPlaceMonMapObject
	pop bc
	jr .next
.remove
	call WildForgetTree
	call WildGetMonSpecies
	ld [hl], 0
.next
	inc c
	ld a, c
	cp NUM_WILD_MONS
	jr nz, .loop
	ret

.clear
	call CheckWilds
	jr c, .got_repel
	xor a
	ld [wWildRepel], a
.got_repel
	ld hl, wWildMonSpecies
	ld bc, NUM_WILD_MONS
	xor a
	ld [wWildTreeSlot], a
	call ByteFill
	ret

WildMoveMonsToNextArea:
; Remember where the Pokemon are, as seen from the area the player is walking into.
	lb de, 0, WILDS_AREA_SIZE * 2
	ld a, [wPlayerStepDirection]
	and a ; DOWN
	jr z, .got_offset
	ld e, -WILDS_AREA_SIZE * 2
	cp UP
	jr z, .got_offset
	lb de, -WILDS_AREA_SIZE * 2, 0
	cp LEFT
	jr z, .got_offset
	ld d, WILDS_AREA_SIZE * 2
.got_offset

	ld c, 0
.loop
	push bc
	call WildGetMonMapObject
	ld hl, MAPOBJECT_MOVEMENT
	add hl, bc
	ld a, [hl]
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld l, [hl]
	pop bc
	push hl
	ld b, 0
	ld hl, wWildMonMovements
	add hl, bc
	ld [hl], a
	pop hl
	ld a, l
	cp -1
	jr z, .gone
	push bc
	call GetObjectStruct
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, [hli]
	ld h, [hl] ; OBJECT_MAP_Y
	pop bc
	push hl
	sub d
	ld hl, wWildMonX
	add hl, bc
	ld [hl], a
	pop af
	sub e
	ld hl, wWildMonY
	add hl, bc
	ld [hl], a
	jr .next
.gone
	call WildForgetTree
	ld hl, wWildMonSpecies
	add hl, bc
	ld [hl], 0
.next
	inc c
	ld a, c
	cp NUM_WILD_MONS
	jr nz, .loop
	ret

WildIsMonInWall:
; Return carry if the Pokemon in slot c, with object struct a, is where nobody can be in the
; underground. Preserves bc.
	ld b, a
	ld a, [wWildDungeonFloor]
	cp UNDERGROUND_FLOOR
	jr nz, .no
	push bc
	ld a, b
	call GetObjectStruct
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, [hli]
	ld d, a
	ld e, [hl]
	call WildIsPointInBuffer
	jr nc, .outside_buffer
	call GetCoordTileCollision
	call GetTilePermission
	cp WALL_TILE
	pop bc
	scf
	ret z
.no
	and a
	ret

.outside_buffer
	pop bc
	and a
	ret

WildIsPointInBuffer::
; Return carry if there's a block in wOverworldMapBlocks for object coordinates d, e.
	ld a, d
	cp WILD_MON_COORD_LIMIT
	ret nc
	ld a, e
	cp WILD_MON_COORD_LIMIT
	ret

WildGetMonStep::
; Choose what the Pokemon with object struct bc does next. Return in e a direction, plus
; 4 to go at the player's speed, or STANDING.
	push bc
	call .Choose
	pop bc
	ld a, e
	cp STANDING
	ret z
; Beyond the blocks that are loaded, there may be a wall.
	and %11
	push de
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld d, [hl]
	inc hl
	ld e, [hl]
	assert DOWN == 0 && UP == 1 && LEFT == 2 && RIGHT == 3
	and a
	jr z, .down
	dec a
	jr z, .up
	dec a
	jr z, .left
	inc d
	jr .got_point
.down
	inc e
	jr .got_point
.up
	dec e
	jr .got_point
.left
	dec d
.got_point
	call WildIsPointInBuffer
	pop de
	ret c
	ld e, STANDING
	ret

.Choose:
	ld hl, OBJECT_MAP_OBJECT_INDEX
	add hl, bc
	ld a, [hl]
	sub FIRST_WILD_MON_OBJECT
	ld [wWildMonSlot], a
	ld e, STANDING
	ld a, [wScriptRunning]
	and a
	ret nz
	ld a, [wWildMonSlot]
	inc a
	ld hl, wWildPullSlot
	cp [hl]
	ret z ; it's charging up

	farcall WildGetTreeStep
	ret c
	farcall WildGetHomeStep
	ret c
	farcall WildGetLairStep
	ret c

; distance to the player: d to the right, e down
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, [wPlayerMapX]
	sub [hl]
	ld d, a
	ld hl, OBJECT_MAP_Y
	add hl, bc
	ld a, [wPlayerMapY]
	sub [hl]
	ld e, a

	push bc
	ld a, [wWildMonSlot]
	ld c, a
	call WildGetMonFriendly
	pop bc
	and [hl]
	jr nz, .friendly
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr z, .wander
	push bc
	ld a, [wWildMonSlot]
	ld c, a
	call WildIsMonRepelled
	pop bc
	jr c, .repelled
	farcall WildGetTrickStep
	jr nc, .no_trick
	ld a, e
	cp TRICK_WANDER
	ret nz
	; the player's distance again
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, [wPlayerMapX]
	sub [hl]
	ld d, a
	inc hl
	ld a, [wPlayerMapY]
	sub [hl]
	ld e, a
	jr .wander
.no_trick
	push bc
	ld a, [wWildMonSlot]
	ld c, a
	call WildIsMonCharmed
	pop bc
	jr c, .wander
	ld a, [wRepelEffect]
	and a
	jr nz, .wander
	ld a, [wWildMonSlot]
	ld c, a
	call WildGetMonSpecies
	jr z, .wander
	dec a
	ld c, a
	ld hl, WildMonAttributes
	add hl, bc
	ld a, [hl]
	and MOOD_MASK
	cp MOOD_AGGRESSIVE
	jp z, .aggressive
	cp MOOD_SHY
	jr z, .shy

.wander
; Come into view first.
	call .GetDistance
	cp 5
	jr c, .anywhere
	call .GetDirectionToPlayer
	ld e, a
	ret

.anywhere
; Rest most of the time.
	ld e, STANDING
	call Random
	cp 20 percent
	ret nc
	call Random
	and %11
	ld e, a
	ret

.friendly
; Look at the player from nearby.
	push bc
	call .GetDistance
	pop bc
	cp WILD_MON_GREET_DISTANCE + 1
	jr nc, .wander
	push bc
	call .GetMainDirectionToPlayer
	pop bc
	add a
	add a
	ld hl, OBJECT_DIRECTION
	add hl, bc
	ld [hl], a
	ld e, STANDING
	ret

.repelled
	call .GetDistance
	cp WILD_REPEL_DISTANCE + 1
	jr nc, .wander
	jr .flee

.shy
	call .GetDistance
	cp WILD_MON_SHY_DISTANCE + 1
	jr nc, .wander
; Hesitate sometimes, so the player can catch up.
	call Random
	cp 25 percent
	jr c, .stand
.flee
	call .GetDirectionToPlayer
	xor 1 ; the other way
	ld b, a
; Sometimes dodge to a side, to get out of corners.
	call Random
	cp 40 percent
	ld a, b
	jr nc, .fast
	call Random
	and 1
	bit 1, b
	jr nz, .fast ; UP or DOWN
	assert LEFT == 2
	or LEFT
	jr .fast

.aggressive
	call .GetDistance
	cp WILD_MON_CHASE_DISTANCE + 1
	jr nc, .lost
	ld a, [wWildMonCooldown]
	and a
	jp nz, .wander
	ld a, [wWildMonSlot]
	ld c, a
	call WildGetMonFlag
	ld b, a
	and [hl]
	jr nz, .chase
	ld a, [hl]
	or b
	ld [hl], a
; It has noticed the player.
	ld a, [wWildMonSlot]
	ld c, a
	call WildGetMonSpecies
	call PlayMonCry2
	ld e, STANDING
	ret

.chase
; Stand still next to the player: WildCheckMonContact starts the battle.
	ld a, d
	call .Absolute
	ld b, a
	ld a, e
	call .Absolute
	add b
	cp 2
	jr c, .stand
	call Random
	cp 20 percent
	jr c, .stand
	call .GetDirectionToPlayer
.fast
	assert LEFT == 2
	add STEP_WALK << 2
	ld e, a
	ret

.stand
	ld e, STANDING
	ret

.lost
	ld a, [wWildMonSlot]
	ld c, a
	call WildGetMonFlag
	cpl
	and [hl]
	ld [hl], a
	jp .wander

.GetDistance:
; Return the longer of the distances in a.
	ld a, d
	call .Absolute
	ld b, a
	ld a, e
	call .Absolute
	cp b
	ret nc
	ld a, b
	ret

.Absolute:
	bit 7, a
	ret z
	cpl
	inc a
	ret

.GetMainDirectionToPlayer:
; Likewise, but always along the longer distance.
	ld a, d
	call .Absolute
	ld b, a
	ld a, e
	call .Absolute
	cp b
	jr .got_axis

.GetDirectionToPlayer:
; Return the direction in a. Go along the longer distance first, but sometimes along the
; other one, to get around obstacles.
	ld a, d
	call .Absolute
	ld b, a
	ld a, e
	call .Absolute
	cp b
	push af
	call Random
	cp 25 percent
	jr nc, .longer
	pop af
	ccf
	jr .got_axis
.longer
	pop af
.got_axis
	jr c, .horizontal
	bit 7, e
	ld a, DOWN
	ret z
	ld a, UP
	ret
.horizontal
	bit 7, d
	ld a, RIGHT
	ret z
	ld a, LEFT
	ret

WildCheckMonContact::
; Start a battle if the player walks into a Pokemon, or if one that's chasing the player
; has got there. Talk to it if the player presses A in front of it. Return carry if so.
	call CheckWilds
	ret nc
	ld a, [wPartyCount]
	and a
	jr nz, .got_starter
	ld a, [wMapNumber]
	cp MAP_WILDS_CAMP
	jr nz, .got_starter
	ld a, BANK(WildStarterScript)
	ld hl, WildStarterScript
	call CallScript
	scf
	ret

.got_starter
	farcall WildSkyInput
	ret c
	call WildCheckGetOff
	ret c
	ld a, [wPlayerState]
	cp PLAYER_FLY
	ret z
	ld c, 0
.loop
	call WildGetMonSpecies
	jr z, .next
	push bc
	call WildGetMonMapObject
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	jr z, .no_contact
	call GetObjectStruct
	call .GetDirection
	jr nc, .no_contact
	ld d, a

; Is the player facing it, and pressing A or that direction?
	ld a, [wPlayerDirection]
	rrca
	rrca
	maskbits NUM_DIRECTIONS
	cp d
	jr nz, .not_facing
	ldh a, [hJoyPressed]
	and PAD_A
	jp nz, .talk
	pop bc
	push bc
	ld a, [wWildTreeSlot]
	dec a
	cp c
	jp z, .no_contact ; nothing happens at a tree
	push de
	call WildGetMonFriendly
	pop de
	and [hl]
	jr nz, .no_contact
	ld hl, .Buttons
	ld e, d
	ld d, 0
	add hl, de
	ldh a, [hJoyDown]
	and [hl]
	jr nz, .contact
	pop bc
	push bc
	call WildGetMonMapObject
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	call GetObjectStruct

.not_facing
	ld hl, OBJECT_WALKING
	add hl, bc
	ld a, [hl]
	cp STANDING
	jr nz, .no_contact
	ld a, [wWildMonCooldown]
	and a
	jr nz, .no_contact
	ld a, [wRepelEffect]
	and a
	jr nz, .no_contact
	pop bc
	push bc
	call WildIsMonRepelled
	jr c, .no_contact
	call WildIsMonCharmed
	jr c, .no_contact
	call WildGetMonFlag
	and [hl]
	jr nz, .contact

.no_contact
	pop bc
.next
	inc c
	ld a, c
	cp NUM_WILD_MONS
	jp nz, .loop
	and a
	ret

.contact
	pop bc
	farcall WildTouchTrick
	ret c
	jr nz, .no_battle
	call WildPrepareContact
	ld a, BANK(WildMonBattleScript)
	ld hl, WildMonBattleScript
	call CallScript
	scf
	ret

.talk
	pop bc
	ld a, [wWildTreeSlot]
	dec a
	cp c
	jr nz, .not_tree
	farcall WildAttackTree
	scf
	ret

.not_tree
	push bc
	farcall WildIsSlotLegend
	jr c, .contact
	pop bc
	farcall WildTouchTrick
	ret c
	jr nz, .no_battle
	ld a, c
	ld [wWildMonSlot], a
	add FIRST_WILD_MON_OBJECT
	ldh [hLastTalked], a
	call WildUpdateBiome
	farcall WildTalkToResident
	ret c
	ld a, BANK(WildMonTalkScript)
	ld hl, WildMonTalkScript
	call CallScript
	scf
	ret

.no_battle
	and a
	ret

.Buttons:
	db PAD_DOWN, PAD_UP, PAD_LEFT, PAD_RIGHT

.GetDirection:
; Return carry and the direction from the player in a if object struct bc is next to
; the player.
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, [wPlayerMapX]
	ld d, a
	ld a, [hli]
	sub d
	ld d, a
	ld a, [wPlayerMapY]
	ld e, a
	ld a, [hl]
	sub e
	jr z, .same_row
	ld e, a
	ld a, d
	and a
	jr nz, .no
	ld a, e
	cp 1
	ld a, DOWN
	jr z, .yes
	ld a, e
	cp -1
	ld a, UP
	jr z, .yes
.no
	and a
	ret
.same_row
	ld a, d
	cp 1
	ld a, RIGHT
	jr z, .yes
	ld a, d
	cp -1
	ld a, LEFT
	jr nz, .no
.yes
	scf
	ret

WildPrepareContact::
; Prepare the battle with the visible Pokemon in slot c.
	ld a, c
	ld [wWildMonSlot], a
	farcall WildPrepareMon
	call WildUpdateBiome
	ld a, [wWildMonSlot]
	ld c, a
	call WildGetMonSpecies
	ld [wTempWildMonSpecies], a
	ld hl, wWildMonLevels
	add hl, bc
	ld a, [hl]
	ld [wCurPartyLevel], a
	xor a ; BATTLETYPE_NORMAL
	ld [wBattleType], a
	ret

WildCanMonPull::
; Return carry if the Pokemon in slot c may pull the player (see engine/overworld/wildtraps.asm).
	call WildGetMonFriendly
	and [hl]
	ret nz
	call WildIsMonCharmed
	ccf
	ret

WildPlaceVictreebel::
; Put a VICTREEBEL where the player is, in the first slot.
	ld c, 0
	call WildGetMonSpecies
	call nz, WildRemoveMon
	xor a
	ld [wWildMonSlot], a
	farcall ChooseWildsEncounter ; for the level
	ld a, VICTREEBEL
	ld [wTempWildMonSpecies], a
	ld a, [wPlayerMapX]
	ld [wWildMonNewX], a
	ld a, [wPlayerMapY]
	ld [wWildMonNewY], a
	ld a, SPRITEMOVEDATA_WILD_MON
	ld [wWildMonNewMovement], a
	call WildAddMon
	farcall WildRollShiny
	ret

WildIsMonCharmed:
; Return carry if the Pokemon in slot c is under the influence of CHARM. Preserves bc and de.
	push bc
	ld b, 0
	ld hl, wWildMonLevels
	add hl, bc
	ld b, [hl]
	farcall WildIsCharmed
	pop bc
	ret

WildIsMonRepelled:
; Return carry if the Pokemon in slot c has to stay away because of REPEL. Preserves bc and de.
	push bc
	ld b, 0
	ld hl, wWildMonLevels
	add hl, bc
	ld b, [hl]
	farcall WildIsRepelled
	pop bc
	ret

WildMonBattleScript::
	callasm WildLegendScene
	randomwildmon ; uses wTempWildMonSpecies
	startbattle
	callasm WildRemoveTalkedMon
	reloadmapafterbattle
	end

WildMonTalkScript:
	faceplayer
	callasm WildSetScriptVarToMon
	cry 0
	getmonname STRING_BUFFER_3, USE_SCRIPT_VAR
	callasm .CheckFriendly
	iftrue .Friendly
	opentext
	writetext WildMonOnGuardText
	waitbutton
	closetext
	end

.Friendly:
	showemote EMOTE_HEART, LAST_TALKED, 20
	opentext
	writetext WildMonFriendlyText
	yesorno
	iffalse .Declined
	callasm .CheckRoom
	iffalse .NoRoom
	writetext WildMonJoinedText
	playsound SFX_CAUGHT_MON
	waitsfx
	promptbutton
	callasm WildGiveMon
	closetext
	callasm WildJoinEffect
	callasm WildRemoveTalkedMon
	end

.Declined:
; It loses interest.
	callasm .Unfriend
	writetext WildMonDeclinedText
	waitbutton
	closetext
	end

.NoRoom:
	writetext WildMonNoRoomText
	waitbutton
	closetext
	end

.CheckFriendly:
	ld a, [wWildMonSlot]
	ld c, a
	call WildGetMonFriendly
	and [hl]
	ld [wScriptVar], a
	ret

.CheckRoom:
; Set wScriptVar if there is room in the party or in the current box.
	ld a, [wPartyCount]
	cp PARTY_LENGTH
	jr c, .room
	ld a, BANK(sBoxCount)
	call OpenSRAM
	ld a, [sBoxCount]
	ld b, a
	call CloseSRAM
	ld a, b
	cp MONS_PER_BOX
	jr c, .room
	xor a
	ld [wScriptVar], a
	ret
.room
	ld a, TRUE
	ld [wScriptVar], a
	ret

.Unfriend:
	ld a, [wWildMonSlot]
	ld c, a
	call WildGetMonFriendly
	cpl
	and [hl]
	ld [hl], a
	ld a, WILD_MON_BATTLE_COOLDOWN
	ld [wWildMonCooldown], a
	ret

WildSetScriptVarToMon::
	ld a, [wWildMonSlot]
	ld c, a
	call WildGetMonSpecies
	ld [wScriptVar], a
	ret

WildGiveMon:
; Give the Pokemon in slot [wWildMonSlot] to the player.
	ld a, [wWildMonSlot]
	ld c, a
	call WildGetMonSpecies
	ld [wCurPartySpecies], a
	ld hl, wWildMonLevels
	add hl, bc
	ld a, [hl]
	ld [wCurPartyLevel], a
	farcall WildPrepareMon
	xor a ; NO_ITEM
	ld [wCurItem], a
	ld b, FALSE ; not a trainer's
	farcall GivePoke
	ret

WildRemoveTalkedMon::
; Also after running away from a battle, or it would start all over.
	ld a, [wWildMonSlot]
	ld c, a
	call WildRemoveMon
	; fallthrough

WildResetCooldown:
; The battle is over, or there was none.
	ld a, WILD_MON_BATTLE_COOLDOWN
	ld [wWildMonCooldown], a
	ld hl, wWildMonFriendly
	ld a, [hl]
	and WILD_MON_BITS
	ld [hl], a
	ret

WildMonOnGuardText:
	text_ram wStringBuffer3
	text " is on"
	line "its guard<……>"

	para "It may attack if"
	line "provoked!"
	done

WildMonFriendlyText:
	text_ram wStringBuffer3
	text " seems"
	line "friendly!"

	para "Add it to your"
	line "party?"
	done

WildMonJoinedText:
	text "<PLAYER> and"
	line "@"
	text_ram wStringBuffer3
	text ""
	cont "became friends!"
	done

WildMonDeclinedText:
	text_ram wStringBuffer3
	text ""
	line "lost interest."
	done

WildMonNoRoomText:
	text "There's no room"
	line "for it in your"
	cont "party or box."
	done

INCLUDE "data/wild/wild_mons.asm"
INCLUDE "data/wild/wild_mon_sprites.asm"
