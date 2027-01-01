DoPlayerMovement::
	call .GetDPad
	ld a, movement_step_sleep
	ld [wMovementAnimation], a
	xor a
	ld [wWalkingIntoEdgeWarp], a
	call .TranslateIntoMovement
	ld c, a
	ld a, [wMovementAnimation]
	ld [wPlayerNextMovement], a
	ret

.GetDPad:
	ldh a, [hJoyDown]
	ld [wCurInput], a

; Standing downhill instead moves down.

	ld hl, wBikeFlags
	bit BIKEFLAGS_DOWNHILL_F, [hl]
	ret z

	ld c, a
	and PAD_CTRL_PAD
	ret nz

	ld a, c
	or PAD_DOWN
	ld [wCurInput], a
	ret

.TranslateIntoMovement:
	ld a, [wPlayerState]
	cp PLAYER_NORMAL
	jr z, .Normal
	cp PLAYER_SURF
	jr z, .Surf
	cp PLAYER_SURF_PIKA
	jr z, .Surf
	cp PLAYER_BIKE
	jr z, .Normal
	cp PLAYER_RUN
	jr z, .Normal
	cp PLAYER_SKATE
	jr z, .Ice
	cp PLAYER_RIDE
	jr z, .Ride
	cp PLAYER_DIVE
	jr z, .Ride
	cp PLAYER_FLY
	jr z, .Fly

.Normal:
	call .CheckForced
	call .GetAction
	call .CheckTile
	ret c
	call .CheckTurning
	ret c
	call .TryLeaveCliff
	ret c
	call .TryStep
	ret c
	call .TryJump
	ret c
	call .CheckWarp
	ret c
	jr .NotMoving

.Ride:
	call .GetAction
	call .CheckTile
	ret c
	call .CheckTurning
	ret c
	call .TryCliff
	ret c
	call .TryStep
	ret c
	call .CheckWarp
	ret c
	jr .NotMoving

.Fly:
; Nothing is in the way up there.
	call .GetAction
	call .CheckTurning
	ret c
	call .DoMountStep
	scf
	ret

.Surf:
	call .CheckForced
	call .GetAction
	call .CheckTile
	ret c
	call .CheckTurning
	ret c
	call .TrySurf
	ret c
	jr .NotMoving

.Ice:
	call .CheckForced
	call .GetAction
	call .CheckTile
	ret c
	call .CheckTurning
	ret c
	call .TryStep
	ret c
	call .TryJump
	ret c
	call .CheckWarp
	ret c
	ld a, [wWalkingDirection]
	cp STANDING
	jr z, .HitWall
	call .BumpSound
.HitWall:
	call .StandInPlace
	xor a
	ret

.NotMoving:
	ld a, [wWalkingDirection]
	cp STANDING
	jr z, .Standing

; Walking into an edge warp won't bump.
	ld a, [wWalkingIntoEdgeWarp]
	and a
	jr nz, .CantMove
	call .BumpSound
.CantMove:
	call ._WalkInPlace
	xor a
	ret

.Standing:
	call .StandInPlace
	xor a
	ret

.CheckTile:
; Tiles such as waterfalls and warps move the player
; in a given direction, overriding input.

	ld a, [wPlayerTileCollision]
	ld c, a
	call CheckWhirlpoolTile
	jr c, .not_whirlpool
	ld a, PLAYERMOVEMENT_FORCE_TURN
	scf
	ret

.not_whirlpool
	and $f0
	cp HI_NYBBLE_CURRENT
	jr z, .water
	cp HI_NYBBLE_WALK
	jr z, .land1
	cp HI_NYBBLE_WALK_ALT
	jr z, .land2
	cp HI_NYBBLE_WARPS
	jr z, .warps
	jr .no_walk

.water
	ld a, c
	maskbits NUM_DIRECTIONS
	ld c, a
	ld b, 0
	ld hl, .water_table
	add hl, bc
	ld a, [hl]
	ld [wWalkingDirection], a
	jr .continue_walk

.water_table
	db RIGHT ; COLL_WATERFALL_RIGHT
	db LEFT  ; COLL_WATERFALL_LEFT
	db UP    ; COLL_WATERFALL_UP
	db DOWN  ; COLL_WATERFALL

.land1
	ld a, c
	and 7
	ld c, a
	ld b, 0
	ld hl, .land1_table
	add hl, bc
	ld a, [hl]
	cp STANDING
	jr z, .no_walk
	ld [wWalkingDirection], a
	jr .continue_walk

.land1_table
	db STANDING ; COLL_BRAKE
	db RIGHT    ; COLL_WALK_RIGHT
	db LEFT     ; COLL_WALK_LEFT
	db UP       ; COLL_WALK_UP
	db DOWN     ; COLL_WALK_DOWN
	db STANDING ; COLL_BRAKE_45
	db STANDING ; COLL_BRAKE_46
	db STANDING ; COLL_BRAKE_47

.land2
	ld a, c
	and 7
	ld c, a
	ld b, 0
	ld hl, .land2_table
	add hl, bc
	ld a, [hl]
	cp STANDING
	jr z, .no_walk
	ld [wWalkingDirection], a
	jr .continue_walk

.land2_table
	db RIGHT    ; COLL_WALK_RIGHT_ALT
	db LEFT     ; COLL_WALK_LEFT_ALT
	db UP       ; COLL_WALK_UP_ALT
	db DOWN     ; COLL_WALK_DOWN_ALT
	db STANDING ; COLL_BRAKE_ALT
	db STANDING ; COLL_BRAKE_55
	db STANDING ; COLL_BRAKE_56
	db STANDING ; COLL_BRAKE_57

.warps
	ld a, c
	cp COLL_DOOR
	jr z, .down
	cp COLL_DOOR_79
	jr z, .down
	cp COLL_STAIRCASE
	jr z, .down
	cp COLL_CAVE
	jr nz, .no_walk

.down
	ld a, DOWN
	ld [wWalkingDirection], a
	jr .continue_walk

.no_walk
	xor a
	ret

.continue_walk
	ld a, STEP_WALK
	call .DoStep
	ld a, PLAYERMOVEMENT_CONTINUE
	scf
	ret

.CheckTurning:
; If the player is turning, change direction first. This also lets
; the player change facing without moving by tapping a direction.

	ld a, [wPlayerTurningDirection]
	cp 0
	jr nz, .not_turning
	ld a, [wWalkingDirection]
	cp STANDING
	jr z, .not_turning

	ld e, a
	ld a, [wPlayerDirection]
	rrca
	rrca
	maskbits NUM_DIRECTIONS
	cp e
	jr z, .not_turning

	ld a, STEP_TURN
	call .DoStep
	ld a, PLAYERMOVEMENT_TURN
	scf
	ret

.not_turning
	xor a
	ret

.TryStep:
; Surfing actually calls .TrySurf directly instead of passing through here.
	ld a, [wPlayerState]
	cp PLAYER_SURF
	jp z, .TrySurf
	cp PLAYER_SURF_PIKA
	jp z, .TrySurf

	call .CheckLandPerms
	jp c, .bump

	call .CheckNPC
	and a
	jp z, .bump
	cp 2
	jp z, .bump

	ld a, [wPlayerTileCollision]
	call CheckIceTile
	jp nc, .ice
	cp COLL_QUICKSAND
	jr z, .quicksand
	cp COLL_SHALLOW_WATER
	jr nz, .bike_or_walk
; Bring the legs back before leaving the water (see .HideBody in engine/overworld/map_objects.asm). The Pokemon
; that the player rides has lost its legs too.
	ld a, [wWalkingTileCollision]
	cp COLL_SHALLOW_WATER
	call nz, UpdatePlayerSprite

; Downhill riding is slower when not moving down.
.bike_or_walk
	call .BikeCheck
	jr nz, .walk_or_run

	ld hl, wBikeFlags
	bit BIKEFLAGS_DOWNHILL_F, [hl]
	jr z, .fast

	ld a, [wWalkingDirection]
	cp DOWN
	jr z, .fast

	ld a, STEP_WALK
	call .DoStep
	scf
	ret

.fast
	ld a, [wPlayerState]
	cp PLAYER_RIDE
	jr z, .mount
	cp PLAYER_DIVE
	jr nz, .bike
.mount
; In shallow water, all Pokemon are as fast as someone who runs.
	ld a, [wPlayerTileCollision]
	cp COLL_SHALLOW_WATER
	jr z, .bike
	ld a, [wWalkingTileCollision]
	cp COLL_SHALLOW_WATER
	jr z, .bike
	call .DoMountStep
	scf
	ret

.bike
	ld a, STEP_BIKE
	call .DoStep
	scf
	ret

.walk_or_run
; Hold B to run.
	ld a, [wWalkingDirection]
	cp STANDING
	jr z, .stop_running
	ld a, [wCurInput]
	bit B_PAD_B, a
	jr z, .stop_running
	ld a, PLAYER_RUN
	call .SetOnFootState
	jr .fast

.stop_running
	call .StopRunning
.walk
	ld a, STEP_WALK
	call .DoStep
	scf
	ret

.quicksand
; Nobody can run in it, and Pokemon are as fast there as someone who walks.
	call .BikeCheck
	call nz, .StopRunning
; The body is hidden in the tiles of the sprite. Bring it back before leaving.
	ld a, [wWalkingTileCollision]
	cp COLL_QUICKSAND
	call nz, UpdatePlayerSprite
	call .BikeCheck
	jr z, .walk
	ld a, STEP_SLOW
	call .DoStep
	scf
	ret

.ice
	ld a, STEP_ICE
	call .DoStep
	scf
	ret

.unused ; unreferenced
	xor a
	ret

.bump
	xor a
	ret

.StopRunning:
	xor a ; PLAYER_NORMAL
.SetOnFootState:
; Change the sprite only when the player starts or stops running, because loading it takes time.
	push bc
	ld hl, wPlayerState
	cp [hl]
	ld [hl], a
	call nz, UpdatePlayerSprite
	pop bc
	ret

.TrySurf:
	call .CheckSurfPerms
	ld [wWalkingIntoLand], a
	jr c, .surf_bump

	call .CheckNPC
	ld [wWalkingIntoNPC], a
	and a
	jr z, .surf_bump
	cp 2
	jr z, .surf_bump

	ld a, [wWalkingIntoLand]
	and a
	jr nz, .ExitWater

	call .DoMountStep
	scf
	ret

.ExitWater:
	call .GetOutOfWater
	call PlayMapMusic
	ld a, STEP_WALK
	call .DoStep
	ld a, PLAYERMOVEMENT_EXIT_WATER
	scf
	ret

.surf_bump
	xor a
	ret

.TryLeaveCliff:
; On foot, cliffs can't be climbed, but the player may have landed on one, or on the
; plateau behind it. Blocks at the edge have ground at the bottom of the cliff, but not at
; the top. So if the cliff ahead is in another block, the player is on top. Two blocks always have
; the same height where they meet: a step from a cliff to ground in another block leads neither up nor down,
; and must not become a jump onto the next terrace.
	ld a, [wPlayerTileCollision]
	ld b, a
	ld a, [wWalkingTileCollision]
	cp COLL_CLIFF
	jr z, .check_block
	ld a, b
	cp COLL_CLIFF
	jr nz, .stay
	call .IsSameBlock
	jr z, .TryCliff
.stay
	xor a
	ret

.check_block
	cp b
	jr z, .TryCliff
	call .IsSameBlock
	jr nz, .TryCliff
	xor a
	ret

.IsSameBlock:
; Return z if the tile ahead is in the block that the player is on.
	ld hl, wXCoord
	ld a, [wWalkingX]
	add [hl]
	xor [hl]
	ld b, a
	ld hl, wYCoord
	ld a, [wWalkingY]
	add [hl]
	xor [hl]
	or b
	and ~1
	ret

.TryCliff:
; Jump up or down a cliff's edge, or walk around on top. Return no carry when neither
; this tile nor the next one is a cliff.
	ld a, [wWalkingDirection]
	cp STANDING
	jr z, .no_cliff
	ld a, [wPlayerTileCollision]
	ld b, a
	ld a, [wWalkingTileCollision]
	ld c, a
	cp COLL_CLIFF
	jr z, .cliff_ahead
	ld a, b
	cp COLL_CLIFF
	jr nz, .no_cliff
	ld a, c
	call .CheckWalkable
	jr nc, .cliff
.no_cliff
	xor a
	ret

.cliff_ahead
	ld a, b
	cp c
	jr z, .walk_on_cliff
.cliff
	call .CheckNPC
	dec a
	jr nz, .no_cliff
; The Pokemon may stand in water or quicksand, and comes out of it as a whole.
	ld a, [wPlayerTileCollision]
	cp COLL_SHALLOW_WATER
	jr z, .leave_water
	cp COLL_QUICKSAND
.leave_water
	call z, UpdatePlayerSprite
	call .CanLand
	jp nc, .bike_or_walk ; there's only room to climb
	ld de, SFX_JUMP_OVER_LEDGE
	call PlaySFX
	ld a, STEP_LEDGE
	call .DoStep
	ld a, PLAYERMOVEMENT_JUMP
	scf
	ret

.walk_on_cliff
	call .CheckNPC
	dec a
	jr nz, .no_cliff
	jp .bike_or_walk

.CanLand:
; Return carry if the player can jump two tiles ahead.
; Leaving the area takes one step at a time.
	ld a, [wXCoord]
	ld hl, wWalkingX
	add [hl]
	cp WILDS_AREA_SIZE * 2
	ret nc
	ld a, [wYCoord]
	ld hl, wWalkingY
	add [hl]
	cp WILDS_AREA_SIZE * 2
	ret nc
	call .GetLandingCoord
	call GetCoordTileCollision
	cp COLL_CLIFF
	jr z, .free_tile
	cp COLL_FLOOR
	jr z, .free_tile
	cp COLL_TALL_GRASS
	jr z, .free_tile
	cp COLL_QUICKSAND
	jr z, .free_tile
	cp COLL_SHALLOW_WATER
	jr z, .free_tile
	cp COLL_LAVA
	jr z, .free_tile
	and a
	ret
.free_tile
	call .GetLandingCoord
	xor a
	ldh [hMapObjectIndex], a
	farcall IsNPCAtCoord
	jr c, .not_free
	farcall WildIsCampfireAt
.not_free
	ccf
	ret

.GetLandingCoord:
	ld a, [wWalkingX]
	add a
	ld d, a
	ld a, [wPlayerMapX]
	add d
	ld d, a
	ld a, [wWalkingY]
	add a
	ld e, a
	ld a, [wPlayerMapY]
	add e
	ld e, a
	ret

.TryJump:
	ld a, [wPlayerTileCollision]
	ld e, a
	and $f0
	cp HI_NYBBLE_LEDGES
	jr nz, .DontJump

	ld a, e
	and 7
	ld e, a
	ld d, 0
	ld hl, .ledge_table
	add hl, de
	ld a, [wFacingDirection]
	and [hl]
	jr z, .DontJump

	ld de, SFX_JUMP_OVER_LEDGE
	call PlaySFX
	ld a, STEP_LEDGE
	call .DoStep
	ld a, PLAYERMOVEMENT_JUMP
	scf
	ret

.DontJump:
	xor a
	ret

.ledge_table
	db FACE_RIGHT             ; COLL_HOP_RIGHT
	db FACE_LEFT              ; COLL_HOP_LEFT
	db FACE_UP                ; COLL_HOP_UP
	db FACE_DOWN              ; COLL_HOP_DOWN
	db FACE_RIGHT | FACE_DOWN ; COLL_HOP_DOWN_RIGHT
	db FACE_DOWN | FACE_LEFT  ; COLL_HOP_DOWN_LEFT
	db FACE_UP | FACE_RIGHT   ; COLL_HOP_UP_RIGHT
	db FACE_UP | FACE_LEFT    ; COLL_HOP_UP_LEFT

.CheckWarp:
; BUG: No bump noise if standing on tile $3E (see docs/bugs_and_glitches.md)

	ld a, [wWalkingDirection]
	ld e, a
	ld d, 0
	ld hl, .EdgeWarps
	add hl, de
	ld a, [wPlayerTileCollision]
	cp [hl]
	jr nz, .not_warp

	ld a, TRUE
	ld [wWalkingIntoEdgeWarp], a
	ld a, [wWalkingDirection]
	cp STANDING
	jr z, .not_warp

	ld e, a
	ld a, [wPlayerDirection]
	rrca
	rrca
	maskbits NUM_DIRECTIONS
	cp e
	jr nz, .not_warp
	call WarpCheck
	jr nc, .not_warp

	call .StandInPlace
	scf
	ld a, PLAYERMOVEMENT_WARP
	ret

.not_warp
	xor a ; PLAYERMOVEMENT_NORMAL
	ret

.EdgeWarps:
	db COLL_WARP_CARPET_DOWN
	db COLL_WARP_CARPET_UP
	db COLL_WARP_CARPET_LEFT
	db COLL_WARP_CARPET_RIGHT

.DoMountStep:
	farcall WildGetMountStep
	ld a, e
	; fallthrough

.DoStep:
	ld e, a
	ld d, 0
	ld hl, .Steps
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a

	ld a, [wWalkingDirection]
	ld e, a
	cp STANDING
	jp z, .StandInPlace

	add hl, de
	ld a, [hl]
	ld [wMovementAnimation], a

	ld hl, .FinishFacing
	add hl, de
	ld a, [hl]
	ld [wPlayerTurningDirection], a

	ld a, PLAYERMOVEMENT_FINISH
	ret

.Steps:
; entries correspond to STEP_* constants (see constants/map_object_constants.asm)
	table_width 2
	dw .SlowStep
	dw .NormalStep
	dw .FastStep
	dw .JumpStep
	dw .SlideStep
	dw .TurningStep
	dw .BackJumpStep
	dw .FinishFacing
	dw .MountStep
	assert_table_length NUM_STEPS

.SlowStep:
	slow_step DOWN
	slow_step UP
	slow_step LEFT
	slow_step RIGHT
.NormalStep:
	step DOWN
	step UP
	step LEFT
	step RIGHT
.FastStep:
	big_step DOWN
	big_step UP
	big_step LEFT
	big_step RIGHT
.MountStep:
	mount_step DOWN
	mount_step UP
	mount_step LEFT
	mount_step RIGHT
.JumpStep:
	jump_step DOWN
	jump_step UP
	jump_step LEFT
	jump_step RIGHT
.SlideStep:
	fast_slide_step DOWN
	fast_slide_step UP
	fast_slide_step LEFT
	fast_slide_step RIGHT
.BackJumpStep:
	jump_step UP
	jump_step DOWN
	jump_step RIGHT
	jump_step LEFT
.TurningStep:
	turn_step DOWN
	turn_step UP
	turn_step LEFT
	turn_step RIGHT
.FinishFacing:
	db $80 | DOWN
	db $80 | UP
	db $80 | LEFT
	db $80 | RIGHT

.StandInPlace:
	ld a, 0
	ld [wPlayerTurningDirection], a
	ld a, movement_step_sleep
	ld [wMovementAnimation], a
	xor a
	ret

._WalkInPlace:
	ld a, 0
	ld [wPlayerTurningDirection], a
	ld a, movement_step_bump
	ld [wMovementAnimation], a
	xor a
	ret

.CheckForced:
; When sliding on ice, input is forced to remain in the same direction.

	call CheckStandingOnIce
	ret nc

	ld a, [wPlayerTurningDirection]
	cp 0
	ret z

	maskbits NUM_DIRECTIONS
	ld e, a
	ld d, 0
	ld hl, .forced_dpad
	add hl, de
	ld a, [wCurInput]
	and PAD_BUTTONS
	or [hl]
	ld [wCurInput], a
	ret

.forced_dpad
	db PAD_DOWN, PAD_UP, PAD_LEFT, PAD_RIGHT

.GetAction:
; Poll player input and update movement info.

	ld hl, .action_table
	ld de, .action_table_1_end - .action_table_1
	ld a, [wCurInput]
	bit B_PAD_DOWN, a
	jr nz, .d_down
	bit B_PAD_UP, a
	jr nz, .d_up
	bit B_PAD_LEFT, a
	jr nz, .d_left
	bit B_PAD_RIGHT, a
	jr nz, .d_right
; Standing
	jr .update

.d_down
	add hl, de
.d_up
	add hl, de
.d_left
	add hl, de
.d_right
	add hl, de
.update
	ld a, [hli]
	ld [wWalkingDirection], a
	ld a, [hli]
	ld [wFacingDirection], a
	ld a, [hli]
	ld [wWalkingX], a
	ld a, [hli]
	ld [wWalkingY], a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [hl]
	cp COLL_GATE
	jr nz, .not_gate
	ld a, COLL_FLOOR
.not_gate
	ld [wWalkingTileCollision], a
	ret

MACRO player_action
; walk direction, facing, x movement, y movement, tile collision pointer
	db \1, \2, \3, \4
	dw \5
ENDM

.action_table:
.action_table_1
	player_action STANDING, FACE_CURRENT, 0,  0, wPlayerTileCollision
.action_table_1_end
	player_action RIGHT,    FACE_RIGHT,   1,  0, wTileRight
	player_action LEFT,     FACE_LEFT,   -1,  0, wTileLeft
	player_action UP,       FACE_UP,      0, -1, wTileUp
	player_action DOWN,     FACE_DOWN,    0,  1, wTileDown

.CheckNPC:
; Returns 0 if there is an NPC in front that you can't move
; Returns 1 if there is no NPC in front
; Returns 2 if there is a movable NPC in front. The game actually treats
; this the same as an NPC in front (bump).
	ld a, 0
	ldh [hMapObjectIndex], a
; Load the next X coordinate into d
	ld a, [wPlayerMapX]
	ld d, a
	ld a, [wWalkingX]
	add d
	ld d, a
; Load the next Y coordinate into e
	ld a, [wPlayerMapY]
	ld e, a
	ld a, [wWalkingY]
	add e
	ld e, a
; Find an object struct with coordinates equal to d,e
	ld bc, wObjectStructs ; redundant
	farcall IsNPCAtCoord
	jr nc, .check_campfire
; The player can change places with a Pokemon that follows.
	ld hl, OBJECT_MOVEMENT_TYPE
	add hl, bc
	ld a, [hl]
	cp SPRITEMOVEDATA_FOLLOWER
	jr z, .check_campfire
	call .CheckStrengthBoulder
	jr c, .no_bump

.campfire
	xor a ; bump
	ret

.check_campfire
	farcall WildIsCampfireAt
	jr c, .campfire
	ld a, 1
	ret

.no_bump
	ld a, 2
	ret

.CheckStrengthBoulder:
	ld hl, wBikeFlags
	bit BIKEFLAGS_STRENGTH_ACTIVE_F, [hl]
	jr z, .not_boulder

	ld hl, OBJECT_WALKING
	add hl, bc
	ld a, [hl]
	cp STANDING
	jr nz, .not_boulder

	ld hl, OBJECT_PALETTE
	add hl, bc
	bit STRENGTH_BOULDER_F, [hl]
	jr z, .not_boulder

	ld hl, OBJECT_FLAGS2
	add hl, bc
	set BOULDER_MOVING_F, [hl]

	ld a, [wWalkingDirection]
	ld d, a
	ld hl, OBJECT_RANGE
	add hl, bc
	ld a, [hl]
	and %11111100
	or d
	ld [hl], a

	scf
	ret

.not_boulder
	xor a
	ret

.CheckLandPerms:
; Return 0 if walking onto land and tile permissions allow it.
; Otherwise, return carry.

	ld a, [wTilePermissions]
	ld d, a
	ld a, [wFacingDirection]
	and d
	jr nz, .NotWalkable

	ld a, [wWalkingTileCollision]
	call .CheckWalkable
	jr c, .NotWalkable

	xor a
	ret

.NotWalkable:
	scf
	ret

.CheckSurfPerms:
; Return 0 if moving in water, or 1 if moving onto land.
; Otherwise, return carry.

	ld a, [wTilePermissions]
	ld d, a
	ld a, [wFacingDirection]
	and d
	jr nz, .NotSurfable

	ld a, [wWalkingTileCollision]
	call .CheckSurfable
	jr c, .NotSurfable

	and a
	ret

.NotSurfable:
	scf
	ret

.BikeCheck:
	ld a, [wPlayerState]
	cp PLAYER_BIKE
	ret z
	cp PLAYER_RIDE
	ret z
	cp PLAYER_DIVE
	ret z
	cp PLAYER_SKATE
	ret

.CheckWalkable:
; Return 0 if tile a is land. Otherwise, return carry.

	call GetTilePermission
	and a ; LAND_TILE
	ret z
	scf
	ret

.CheckSurfable:
; Return 0 if tile a is water, or 1 if land.
; Otherwise, return carry.

	call GetTilePermission
	cp WATER_TILE
	jr z, .Water

; Can walk back onto land from water.
	and a ; LAND_TILE
	jr z, .Land

	jr .Neither

.Water:
	xor a
	ret

.Land:
	ld a, 1
	and a
	ret

.Neither:
	scf
	ret

.BumpSound:
	call CheckSFX
	ret c
	ld de, SFX_BUMP
	call PlaySFX
	ret

.GetOutOfWater:
	push bc
	ld a, PLAYER_NORMAL
	ld [wPlayerState], a
	call UpdatePlayerSprite ; UpdateSprites
	pop bc
	ret

CheckStandingOnIce::
	ld a, [wPlayerTurningDirection]
	cp 0
	jr z, .not_ice
	cp $f0
	jr z, .not_ice
	ld a, [wPlayerTileCollision]
	call CheckIceTile
	jr nc, .yep
	ld a, [wPlayerState]
	cp PLAYER_SKATE
	jr nz, .not_ice

.yep
	scf
	ret

.not_ice
	and a
	ret

StopPlayerForEvent::
	ld hl, wPlayerNextMovement
	ld a, movement_step_sleep
	cp [hl]
	ret z

	ld [hl], a
	ld a, 0
	ld [wPlayerTurningDirection], a
	ret
