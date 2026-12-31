; A SUDOWOODO in the forest that looks like one of its small trees.
;
; Whenever the player isn't looking its way, it sneaks a bit closer. Once they're looking, it's a tree again. It
; attacks if the player tries to cut it, and leaves something behind when it's beaten. If the first Pokemon is a
; WATER type, it gives up its disguise and runs away as soon as they come near.
;
; It's one of the visible wild Pokemon, and only has another sprite, other colors and other manners while
; wWildTreeSlot is its slot plus one.

DEF WILD_TREE_CHANCE         EQU 14 percent ; that a new Pokemon of the forest is one
DEF WILD_TREE_SNEAK_DISTANCE EQU 7 ; steps
DEF WILD_TREE_FEAR_DISTANCE  EQU 3 ; likewise, from a WATER type
DEF WILD_WOOD_PER_SUDOWOODO  EQU 2 * WILD_WOOD_PER_TREE

WildTryTree::
; The Pokemon in wTempWildMonSpecies is about to appear in slot [wWildMonSlot], in biome c. Sometimes, replace it
; with a SUDOWOODO in disguise.
	ld a, c
	cp BIOME_FOREST
	ret nz
	ld a, [wMapTileset]
	cp TILESET_WILDS
	ret nz
	ld a, [wWildTreeSlot]
	and a
	ret nz
	call Random
	cp WILD_TREE_CHANCE
	ret nc
	ld a, [wWildMonNewX]
	ld d, a
	ld a, [wWildMonNewY]
	ld e, a
	call WildIsTreeGround
	ret nz
	ld a, SUDOWOODO
	ld [wTempWildMonSpecies], a
	ld a, [wWildMonSlot]
	inc a
	ld [wWildTreeSlot], a
	ret

WildIsTreeGround:
; Return z if there's bare ground at d, e, and its collision in a. Preserves bc and de.
	push bc
	push de
	call GetCoordTileCollision
	pop de
	pop bc
	cp COLL_FLOOR
	ret

WildLoadTreePal::
; Called after the colors of all visible Pokemon were loaded. The tree has those of the real ones around it.
	ld a, [wWildTreeSlot]
	and a
	ret z
	dec a
	ld c, a
	farcall WildGetMonPalette ; to e
	ld l, e
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, wOBPals1 + COLOR_SIZE
	add hl, de
	ld d, h
	ld e, l
	ld hl, wBGPals1 palette PAL_BG_ROOF color 1
	ld bc, 2 * COLOR_SIZE
	ld a, BANK(wOBPals1)
	assert BANK(wBGPals1) == BANK(wOBPals1)
	jp FarCopyWRAM

WildGetTreeDistance:
; Return the distance from the tree with object struct bc to the player: d to the right, e down, and the longer one
; in a. Preserves bc.
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, [wPlayerMapX]
	sub [hl]
	ld d, a
	inc hl
	assert OBJECT_MAP_Y == OBJECT_MAP_X + 1
	ld a, [wPlayerMapY]
	sub [hl]
	ld e, a
	push bc
	call .Absolute
	ld b, a
	ld a, d
	call .Absolute
	cp b
	jr nc, .got_longer
	ld a, b
.got_longer
	pop bc
	ret

.Absolute:
	bit 7, a
	ret z
	cpl
	inc a
	ret

WildUpdateTree::
; Called on every overworld update without a script. If a WATER type is near, the tree runs away.
	ld a, [wWildTreeSlot]
	and a
	ret z
	ld a, [wPlayerState]
	cp PLAYER_FLY
	ret z
	ld a, [wPartyCount]
	and a
	ret z
	ld a, [wWildTreeSlot]
	dec a
	ld [wWildMonSlot], a
	add FIRST_WILD_MON_OBJECT
	call GetMapObject
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	ret z
	call GetObjectStruct
; not in the middle of a step
	ld hl, OBJECT_WALKING
	add hl, bc
	ld a, [hl]
	cp STANDING
	ret nz
	call WildGetTreeDistance
	cp WILD_TREE_FEAR_DISTANCE + 1
	ret nc
	ld c, WATER
	farcall WildHasLeadType
	ret nz
	call WildRevealTree
	ld a, SUDOWOODO
	jp PlayMonCry2

WildRevealTree:
; The tree in slot [wWildMonSlot] looks like a SUDOWOODO from now on. It's shy, so it runs away by itself.
	xor a
	ld [wWildTreeSlot], a
	ldh a, [hMapObjectIndex]
	push af
	farcall WildLoadMonGFX
	pop af
	ldh [hMapObjectIndex], a
	farcall WildLoadMonPals
	farcall ApplyWildMonPals
	ret

WildGetTreeStep::
; If the Pokemon in slot [wWildMonSlot], with object struct bc, is the tree, choose what it does next like
; WildGetMonStep does, and return carry. Preserves bc.
	ld a, [wWildMonSlot]
	inc a
	ld hl, wWildTreeSlot
	cp [hl]
	jr z, .tree
	and a
	ret

.tree
	push bc
	call .Choose
	pop bc
	scf
	ret

.Choose:
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr z, .stand
	ld a, [wRepelEffect]
	and a
	jr nz, .stand
	ld a, [wWildRepel]
	cp WILD_USING_REPEL
	jr z, .stand
	call WildGetTreeDistance
	cp WILD_TREE_SNEAK_DISTANCE + 1
	jr nc, .stand

; Is the player looking? They see what is at least as far ahead as to the side.
	ld a, d
	call WildGetTreeDistance.Absolute
	ld h, a
	ld a, e
	call WildGetTreeDistance.Absolute
	ld l, a
	add h
	cp 2
	jr c, .stand ; it's next to the player
	ld a, [wPlayerDirection]
	and %1100
	rrca
	rrca
	ld c, a
	assert DOWN == 0 && UP == 1 && LEFT == 2 && RIGHT == 3
	cp LEFT
	jr nc, .looks_sideways
	ld a, l
	cp h
	jr c, .not_looking
	ld a, e
	jr .check_side
.looks_sideways
	ld a, h
	cp l
	jr c, .not_looking
	ld a, d
.check_side
; a = from the tree to the player, along the way they're looking
	rlca
	xor c
	and 1
	jr z, .not_looking
.stand
	ld e, STANDING
	ret

.not_looking
; Go along the longer distance, or else along the other one, but only on bare ground or through tall grass.
	push hl
	ld a, h
	cp l
	jr c, .vertical_first
	call .TryHorizontal
	pop hl
	jr c, .go
	ld a, l
	and a
	jr z, .stand
	call .TryVertical
	jr c, .go
	jr .stand
.vertical_first
	call .TryVertical
	pop hl
	jr c, .go
	ld a, h
	and a
	jr z, .stand
	call .TryHorizontal
	jr nc, .stand
.go
	ld e, a
	push de
	call CheckSFX
	ld de, SFX_GRASS_RUSTLE
	call nc, PlaySFX
	pop de
	ret

.TryHorizontal:
; Return carry and the step in a if the tree can go to the player's column. Preserves de.
	push de
	bit 7, d
	lb hl, 1, 0
	ld c, RIGHT
	jr z, .try
	lb hl, -1, 0
	ld c, LEFT
	jr .try
.TryVertical:
	push de
	bit 7, e
	lb hl, 0, 1
	ld c, DOWN
	jr z, .try
	lb hl, 0, -1
	ld c, UP
.try
; d, e = from the tree to the player; h, l = step
	ld a, [wPlayerMapX]
	sub d
	add h
	ld d, a
	ld a, [wPlayerMapY]
	sub e
	add l
	ld e, a
; There are no blocks further away.
	ld a, d
	cp WILD_MON_COORD_LIMIT
	jr nc, .cannot
	ld a, e
	cp WILD_MON_COORD_LIMIT
	jr nc, .cannot
	call WildIsTreeGround
	jr z, .can
	cp COLL_TALL_GRASS
	jr nz, .cannot
.can
	pop de
	ld a, c
	add STEP_WALK << 2
	scf
	ret
.cannot
	pop de
	and a
	ret

WildAttackTree::
; The player presses A in front of the tree in slot c.
	call WildPrepareTreeScript
	ld a, BANK(WildTreeScript)
	ld hl, WildTreeScript
	jp CallScript

WildCutTreeFromMenu::
; Return carry if the player uses CUT from the menu in front of the tree.
	ld a, [wWildTreeSlot]
	and a
	ret z
	dec a
	push af
	add FIRST_WILD_MON_OBJECT
	call GetMapObject
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	jr z, .no
	call GetObjectStruct
	push bc
	call GetFacingTileCoord
	pop bc
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, [hli]
	cp d
	jr nz, .no
	ld a, [hl]
	cp e
	jr nz, .no
	pop af
	ld c, a
	call WildPrepareTreeScript
	ld a, BANK(WildTreeFromMenuScript)
	ld hl, WildTreeFromMenuScript
	call QueueScript
	ld a, TRUE
	ld [wFieldMoveSucceeded], a
	scf
	ret
.no
	pop af
	and a
	ret

WildPrepareTreeScript:
	ld a, c
	ld [wWildMonSlot], a
	add FIRST_WILD_MON_OBJECT
	ldh [hLastTalked], a
	ret

WildTreeFromMenuScript:
	refreshmap
	special UpdateTimePals
	closetext
	; fallthrough

WildTreeScript:
	playsound SFX_GRASS_RUSTLE
	applymovementlasttalked .ShakeMovement
	callasm WildRevealTree
	showemote EMOTE_SHOCK, PLAYER, 15
	cry SUDOWOODO
	opentext
	writetext .RevealedText
	waitbutton
	closetext
	callasm .Prepare
	randomwildmon ; uses wTempWildMonSpecies
	startbattle
	callasm .Leave
	reloadmapafterbattle
	callasm .TakeLoot
	iffalse .end
	opentext
	getitemname STRING_BUFFER_3, USE_SCRIPT_VAR
	writetext .LootText
	playsound SFX_ITEM
	waitsfx
	promptbutton
	writetext .WoodText
	waitbutton
	closetext
.end
	end

.ShakeMovement:
	tree_shake 24
	step_end

.RevealedText:
	text "The tree was a"
	line "SUDOWOODO!"

	para "It attacked!"
	done

.LootText:
	text "It left behind"
	line "@"
	text_ram wStringBuffer3
	text "!"
	done

.WoodText:
	text "And {d:WILD_WOOD_PER_SUDOWOODO} WOOD to"
	line "build with!"
	done

.Prepare:
	ld a, [wWildMonSlot]
	ld c, a
	farcall WildPrepareContact
	ret

.Leave:
; wScriptVar is the result of the battle.
	ld a, [wScriptVar]
	push af
	farcall WildRemoveTalkedMon
	pop af
	ld [wWildHarvestLoot], a
	ret

.TakeLoot:
	ld a, [wWildHarvestLoot]
	and a
	ld a, FALSE
	jr nz, .no_loot
	lb bc, WILD_WOOD_PER_SUDOWOODO, 0
	farcall WildAddMaterials
	farcall WildTakeTreeLoot
	ret
.no_loot
	ld [wScriptVar], a
	ret

SECTION "Wild Tree Disguise", ROMX

WildTreeDisguiseGFX:: INCBIN "gfx/overworld/wild_tree_disguise.2bpp"
	assert @ - WildTreeDisguiseGFX == 24 tiles
