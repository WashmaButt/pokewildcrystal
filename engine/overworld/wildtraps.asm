; Pokemon that ambush the player on the islands above the clouds.
;
; Jungle islands: a VICTREEBEL hides in some of the bushes, which look like all others but can be walked into. They
; shake when the player is near. It swallows the player, who has to win a battle to get out, and can't run.
;
; Magnetic islands: a MAGNETON in the same row or column charges up, and then pulls the player to it, off a
; terrace if there's one. With a STEEL type in front, it's faster and nothing but rocks is in the way.
;
; What the first Pokemon is matters for both: with a GRASS type, the VICTREEBEL doesn't move.

DEF WILD_TRAP_DISTANCE  EQU 2 ; cells from the player to a bush that shakes
DEF WILD_PULL_DISTANCE  EQU 4 ; likewise to a MAGNETON
DEF WILD_CHARGE_TIME    EQU 45 ; overworld updates
DEF WILD_PULL_WAIT      EQU 150 ; likewise, before the next one
DEF WILD_PULL_SPARKS    EQU 8
DEF WILD_VICTREEBEL_OBJECT EQU FIRST_WILD_MON_OBJECT ; it always gets the first slot

; there's no weather on these islands
DEF WILD_TRAP_TILE EQU WILD_WEATHER_TILE

WildDrawTraps::
; Called on every overworld update.
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr z, .none
	ld a, [wMapTileset]
	cp TILESET_WILDS_SKY_MAGNET
	jr z, .magnet
	cp TILESET_WILDS_SKY_JUNGLE
	jp z, WildDrawTrapBush
.none
	xor a
	ld [wWildTrapX], a
	ld [wWildPullSlot], a
	ret

.magnet
	ld a, [wScriptRunning]
	and a
	ret nz
	ld hl, wWildPullTimer
	ld a, [hl]
	and a
	jr z, .no_tick
	dec [hl]
.no_tick
	ld a, [wWildPullSlot]
	and a
	ret z
	dec a
	ld c, a
	call WildGetPullStruct
	ret nc

; Sparks come closer in a circle.
	ld hl, OBJECT_SPRITE_X
	add hl, bc
	ld a, [wPlayerBGMapOffsetX]
	add [hl]
	add OAM_X_OFS + TILE_WIDTH / 2
	ld [wWildTrapPixelX], a
	ld hl, OBJECT_SPRITE_Y
	add hl, bc
	ld a, [wPlayerBGMapOffsetY]
	add [hl]
	add OAM_Y_OFS + TILE_WIDTH / 2
	ld [wWildTrapPixelY], a
	ld c, WILD_PULL_SPARKS
.spark_loop
	push bc
	ld a, c
	and 1
	swap a
	ld b, a ; every other one is in another circle
	ld a, [wWildPullTimer]
	add b
	and 32 - 1
	add 6
	ld d, a
	ld a, [wWildPullTimer]
	ld b, a
	ld a, c
	add a
	add a
	add a
	add b
	ld e, a
	push de
	add 16
	call .Sine
	ld hl, wWildTrapPixelX
	add [hl]
	pop de
	push af
	ld a, e
	call .Sine
	ld hl, wWildTrapPixelY
	add [hl]
	ld e, a
	pop af
	ld d, a
	cp SCREEN_WIDTH_PX + OAM_X_OFS
	jr nc, .next_spark
	ld a, e
	cp SCREEN_HEIGHT_PX + OAM_Y_OFS
	jr nc, .next_spark
	pop bc
	push bc
	ld a, [wWildPullTimer]
	rrca
	add c
	and 1
	add WILD_TRAP_TILE
	ld b, a
	ld c, PAL_OW_EMOTE
	farcall WildAddSprite
.next_spark
	pop bc
	dec c
	jr nz, .spark_loop
	ret

.Sine:
; a = d * sin(a * pi/32)
	calc_sine_wave
	ret

WildDrawTrapBush:
; Draw the bush over itself, a bit to the left or right.
	ld a, [wWildTrapX]
	and a
	ret z
	ld a, [wWildWeatherTimer]
	ld b, a
	and %11000
	ret z ; it rests in between
	ld a, b
	and %10
	dec a
	ld b, a ; 1 or -1
	ldh a, [hSCX]
	ld c, a
	ld a, [wWildTrapPixelX]
	sub c
	add b
	add OAM_X_OFS
	ld d, a
	ldh a, [hSCY]
	ld c, a
	ld a, [wWildTrapPixelY]
	sub c
	add OAM_Y_OFS
	ld e, a
	ld b, WILD_TRAP_TILE
	call .Draw
	ld a, d
	add TILE_WIDTH
	ld d, a
	call .Draw
	ld a, d
	sub TILE_WIDTH
	ld d, a
	ld a, e
	add TILE_WIDTH
	ld e, a
	call .Draw
	ld a, d
	add TILE_WIDTH
	ld d, a
	; fallthrough

.Draw:
; Draw tile b at OAM coordinates d, e, and return the next tile in b. Preserves de.
	ld a, d
	cp SCREEN_WIDTH_PX + OAM_X_OFS
	jr nc, .drawn
	ld a, e
	cp SCREEN_HEIGHT_PX + OAM_Y_OFS
	jr nc, .drawn
	push bc
	push de
	ld c, PAL_OW_TREE
	farcall WildAddSprite
	pop de
	pop bc
.drawn
	inc b
	ret

WildLoadTrapGFX::
; If they're needed, replace some tiles of the weather.
	ld de, .BushGFX
	ld a, [wWildTrapX]
	and a
	jr nz, .got_gfx
	ld de, .SparkGFX
	ld a, [wWildPullSlot]
	and a
	ret z
.got_gfx
	ld hl, vTiles0 tile WILD_TRAP_TILE
	lb bc, BANK(.BushGFX), 4
	assert BANK(.BushGFX) == BANK(.SparkGFX)
	jp Get2bpp

.BushGFX:
INCBIN "gfx/overworld/wild_trap_bush.2bpp"
	assert @ - .BushGFX == 4 tiles
.SparkGFX:
INCBIN "gfx/overworld/wild_sparks.2bpp"
	assert @ - .SparkGFX == 4 tiles

WildCheckTraps::
; Called above the clouds between the player's steps, unless they're flying. Return carry if there's an ambush.
	ld a, [wPartyCount]
	and a
	ret z
	ld a, [wMapTileset]
	cp TILESET_WILDS_SKY_MAGNET
	jp z, WildCheckPull
	cp TILESET_WILDS_SKY_JUNGLE
	jr z, WildCheckTrapBush
	and a
	ret

WildCheckTrapBush:
; The bushes only have to be looked for after a step.
	ld a, [wXCoord]
	ld d, a
	ld a, [wYCoord]
	ld e, a
	ld hl, wWildTrapPlayerX
	ld a, [hli]
	cp d
	jr nz, .moved
	ld a, [hl] ; wWildTrapPlayerY
	cp e
	jr z, .find_pixel
.moved
	ld a, e
	ld [hld], a
	ld [hl], d
	ld a, [wWildTrapX]
	push af
	call .Find
	pop bc
	ld a, [wWildTrapX]
	and a
	jr z, .none
	ld a, b
	and a
	call z, WildLoadTrapGFX
.find_pixel
	ld a, [wWildTrapX]
	and a
	jr z, .no
	ld d, a
	ld a, [wXCoord]
	add MAP_CONNECTION_PADDING_WIDTH * 2 - 4
	cpl
	inc a
	add d
	cp 4
	ld e, a
	swap a
	ld hl, hSCX
	add [hl]
	ld [wWildTrapPixelX], a
	ld a, [wYCoord]
	add MAP_CONNECTION_PADDING_WIDTH * 2 - 4
	ld b, a
	ld a, [wWildTrapY]
	sub b
	ld d, a
	swap a
	ld hl, hSCY
	add [hl]
	ld [wWildTrapPixelY], a
	ld a, d
	and e
	cp 4
	jr nz, .no
	ld a, d
	cp e
	jr nz, .no
; The player is in the bush.
	xor a
	ld [wWildTrapX], a
	ld a, BANK(WildVictreebelScript)
	ld hl, WildVictreebelScript
	call CallScript
	scf
	ret

.none
; Load the tiles of the weather again if there was one before.
	ld a, b
	and a
	jr z, .no
	farcall WildLoadWeatherGFX
.no
	and a
	ret

.Find:
; Set wWildTrapX and wWildTrapY to the cell of wOverworldMapBlocks with a trap near the player, or wWildTrapX to 0.
	xor a
	ld [wWildTrapX], a
	ld c, GRASS
	call WildHasLeadType
	ret z
	ld a, [wYCoord]
	add MAP_CONNECTION_PADDING_WIDTH * 2 - WILD_TRAP_DISTANCE
	ld e, a
	srl a
	ld hl, wOverworldMapBlocks
	ld bc, WILDS_BUFFER_SIZE
	call AddNTimes
	ld a, [wXCoord]
	add MAP_CONNECTION_PADDING_WIDTH * 2 - WILD_TRAP_DISTANCE
	ld d, a
	srl a
	ld c, a
	ld b, 0
	add hl, bc
; first cell in d, e
	ld b, 3
.row
	push hl
	ld c, 3
.column
	ld a, [hli]
	sub JUNGLE_TRAP
	cp NUM_JUNGLE_TRAPS
	call c, .CheckCell
	inc d
	inc d
	dec c
	jr nz, .column
	ld a, d
	sub 3 * 2
	ld d, a
	inc e
	inc e
	pop hl
	push bc
	ld bc, WILDS_BUFFER_SIZE
	add hl, bc
	pop bc
	dec b
	jr nz, .row
	ret

.CheckCell:
; The trap is always in the right half of the block. For kind a, it's in row a.
	push bc
	ld b, a
	ld a, e
	and ~1
	add b
	ld c, a
	ld a, d
	or 1
	ld b, a
; Is it near enough?
	ld a, [wXCoord]
	add MAP_CONNECTION_PADDING_WIDTH * 2 + WILD_TRAP_DISTANCE
	sub b
	cp WILD_TRAP_DISTANCE * 2 + 1
	jr nc, .too_far
	ld a, [wYCoord]
	add MAP_CONNECTION_PADDING_WIDTH * 2 + WILD_TRAP_DISTANCE
	sub c
	cp WILD_TRAP_DISTANCE * 2 + 1
	jr nc, .too_far
	ld a, b
	ld [wWildTrapX], a
	ld a, c
	ld [wWildTrapY], a
.too_far
	pop bc
	ret

WildHasLeadType:
; Return z if the first Pokemon of the party is of type c. Preserves de.
	push de
	push bc
	ld a, [wPartySpecies]
	cp EGG
	jr z, .egg
	ld [wCurSpecies], a
	call GetBaseData
	pop bc
	pop de
	ld a, [wBaseType1]
	cp c
	ret z
	ld a, [wBaseType2]
	cp c
	ret
.egg
	pop bc
	pop de
	or 1
	ret

WildVictreebelScript:
	callasm .Appear
	playsound SFX_GRASS_RUSTLE
	applymovement PLAYER, .HideMovement
	showemote EMOTE_SHOCK, WILD_VICTREEBEL_OBJECT + 1, 15
	cry VICTREEBEL
	applymovement WILD_VICTREEBEL_OBJECT + 1, .ChewMovement
	opentext
	writetext .SwallowedText
	waitbutton
	closetext
	randomwildmon ; uses wTempWildMonSpecies
	callasm .Prepare
	startbattle
	callasm .Leave
	reloadmapafterbattle
	applymovement PLAYER, .ShowMovement
	callasm .TakeLoot
	iffalse .end
	opentext
	getitemname STRING_BUFFER_3, USE_SCRIPT_VAR
	writetext .LootText
	playsound SFX_ITEM
	waitsfx
	waitbutton
	closetext
.end
	end

.HideMovement:
	hide_object
	step_end
.ShowMovement:
	show_object
	step_end
.ChewMovement:
	tree_shake 24
	step_end

.SwallowedText:
	text "The bush was a"
	line "VICTREEBEL!"

	para "It swallowed"
	line "<PLAYER>!"
	done

.LootText:
	text "It spat out"
	line "<PLAYER>!"

	para "Its belly held"
	line "@"
	text_ram wStringBuffer3
	text "!"
	done

.Appear:
; Replace the bush with a visible VICTREEBEL. It has lost its hiding place.
	farcall WildRememberTrap
	farcall WildRedrawMap
	farcall WildPlaceVictreebel
	ret

.Prepare:
	ld a, BATTLETYPE_TRAP
	ld [wBattleType], a
	ld a, [wWildMonSpecies]
	ld [wTempWildMonSpecies], a
	ld a, [wWildMonLevels]
	ld [wCurPartyLevel], a
	ld c, 0
	farcall WildPrepareMon
	ret

.Leave:
; wScriptVar is the result of the battle.
	xor a
	ld [wBattleType], a
	ld a, [wScriptVar]
	ld [wWildTrapY], a
	farcall WildRemoveTalkedMon
	ret

.TakeLoot:
	ld a, [wWildTrapY]
	and a
	ld a, FALSE
	jr nz, .no_loot
	farcall WildTakeTrapLoot
	ret
.no_loot
	ld [wScriptVar], a
	ret

WildGetPullStruct:
; Point bc to the object struct of the MAGNETON in slot c. Return no carry if there's none.
	ld b, 0
	ld hl, wWildMonSpecies
	add hl, bc
	ld a, [hl]
	cp MAGNETON
	jr nz, .no
	ld a, c
	add FIRST_WILD_MON_OBJECT
	call GetMapObject
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	jr z, .no
	call GetObjectStruct
	scf
	ret
.no
	and a
	ret

WildCheckPull:
	ld a, [wWildPullSlot]
	and a
	jr nz, .charging
	ld a, [wWildPullTimer]
	and a
	jp nz, .no
	ld a, [wWildMonCooldown]
	and a
	jp nz, .no
	ld a, [wRepelEffect]
	and a
	jp nz, .no
	ld a, [wWildRepel]
	cp WILD_USING_REPEL
	jp z, .no
	ld c, 0
.loop
	push bc
	farcall WildCanMonPull
	pop bc
	jr nc, .next
	push bc
	call .FindPath
	pop bc
	jr c, .start
.next
	inc c
	ld a, c
	cp NUM_WILD_MONS
	jr nz, .loop
	jr .no

.start
	ld a, c
	inc a
	ld [wWildPullSlot], a
	ld a, WILD_CHARGE_TIME
	ld [wWildPullTimer], a
	call WildLoadTrapGFX
	ld de, SFX_CHARGE
	call PlaySFX
	jr .no

.charging
	ld a, [wWildPullTimer]
	and a
	jr nz, .no
	ld a, [wWildPullSlot]
	dec a
	ld [wWildMonSlot], a
	ld c, a
	call .FindPath
	push af
	xor a
	ld [wWildPullSlot], a
	ld a, WILD_PULL_WAIT
	ld [wWildPullTimer], a
	pop af
	jr nc, .escaped
	ld a, BANK(WildPullScript)
	ld hl, WildPullScript
	call CallScript
	scf
	ret

.escaped
	farcall WildLoadWeatherGFX
.no
	and a
	ret

.FindPath:
; If the MAGNETON in slot c can pull the player, put the movement in wMovementBuffer and return carry.
	call WildGetPullStruct
	ret nc
	ld a, [wPlayerState]
	cp PLAYER_SURF
	jr z, .no
	ld hl, OBJECT_WALKING
	add hl, bc
	ld a, [hl]
	cp STANDING
	jr nz, .no
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, [wPlayerMapX]
	ld d, a
	ld a, [hli]
	sub d
	ld b, a
	ld a, [wPlayerMapY]
	ld e, a
	ld a, [hl]
	sub e
	ld c, a
; b to the right, c down; one of them has to be 0
	ld a, b
	and a
	jr z, .vertical
	ld a, c
	and a
	jr nz, .no
	ld a, b
	ld bc, RIGHT
	ld hl, 1 << 8
	bit 7, a
	jr z, .got_direction
	cpl
	inc a
	ld bc, LEFT
	ld hl, LOW(-1) << 8
	jr .got_direction
.vertical
	ld a, c
	ld bc, DOWN
	ld hl, 1
	bit 7, a
	jr z, .got_direction
	cpl
	inc a
	ld bc, UP
	ld hl, LOW(-1)
.got_direction
; a = distance, c = direction, h, l = step
	sub 2 ; it has to be further than next to the player
	cp WILD_PULL_DISTANCE - 1
	jr nc, .no
	inc a
	ld b, a ; steps
	ld a, l
	ld [wWildTrapPixelY], a ; not needed until the sparks are drawn
	ld a, h
	ld [wWildTrapPixelX], a
	push bc
	ld c, STEEL
	call WildHasLeadType
	pop bc
	ld a, movement_slide_step
	jr nz, .got_step
	set WILD_PULL_STEEL_F, b
	ld a, movement_fast_slide_step
.got_step
	or c
	ld c, a

	ld hl, wMovementBuffer
	ld a, movement_fix_facing
	ld [hli], a
	call .GetCell
	ld [wWildTrapY], a ; collision of the last cell
.path_loop
	push hl
	push bc
	call .CheckStep
	pop bc
	pop hl
	jr nc, .no_path
	ld a, c
	ld [hli], a
	dec b
	ld a, b
	and ~(1 << WILD_PULL_STEEL_F)
	jr nz, .path_loop
	ld a, movement_remove_fixed_facing
	ld [hli], a
	ld [hl], movement_step_end
	ld a, [wWildTrapY]
	cp COLL_FLOOR
	scf
	ret z
.no_path
	and a
	ret

.GetCell:
; Return the collision at d, e in a. Preserves all others.
	push hl
	push bc
	push de
	call GetCoordTileCollision
	pop de
	pop bc
	pop hl
	ret

.CheckStep:
; Go one step further from d, e. Return carry if the player can be there.
	ld a, d
	ld h, a
	ld l, e
	ld a, [wWildTrapPixelX]
	add d
	ld d, a
	ld a, [wWildTrapPixelY]
	add e
	ld e, a
; only in this area
	ld a, d
	sub 4
	cp WILDS_AREA_SIZE * 2
	ret nc
	ld a, e
	sub 4
	cp WILDS_AREA_SIZE * 2
	ret nc
	call .GetCell
	ld c, a
	ld a, [wWildTrapY]
	push af
	ld a, c
	ld [wWildTrapY], a
	pop af
	ld c, a ; collision before that
	ld a, [wWildTrapY]
	cp COLL_FLOOR
	jr z, .yes
	cp COLL_CLIFF
	jr z, .cliff
; A STEEL type can be pulled over water and the air.
	bit WILD_PULL_STEEL_F, b
	jp z, .no
	push de
	call GetBlockLocation
	pop de
	ld a, [hl]
	cp SKY_GRASS
	jr c, .yes
	cp SKY_WATER
	jp c, .no
	cp SKY_WATER + %1111 + 1
	jr c, .yes
	cp MAGNET_FLOATING_ROCK
	jp c, .no
	cp SKY_SIDE_BELOW_COAST + 2
	ret ; carry if it's below a coast

.cliff
	bit WILD_PULL_STEEL_F, b
	jr nz, .yes
	ld a, c
	cp COLL_CLIFF
	jr z, .yes
; The ground at the bottom of a cliff is in the same block, but the one at the top isn't (see .TryLeaveCliff in
; engine/overworld/player_movement.asm). It can't pull the player up.
	ld a, h
	xor d
	ld h, a
	ld a, l
	xor e
	or h
	and ~1
	jp z, .no
.yes
	scf
	ret

DEF WILD_PULL_STEEL_F EQU 7 ; in b

WildPullScript:
	showemote EMOTE_SHOCK, PLAYER, 10
	playsound SFX_KINESIS
	applymovement PLAYER, wMovementBuffer
	callasm .Prepare
	farsjump WildMonBattleScript
.Prepare:
	ld a, [wWildMonSlot]
	ld c, a
	farcall WildPrepareContact
	ret
