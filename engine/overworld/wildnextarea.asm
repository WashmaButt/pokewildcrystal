; The generator prepares the area that the player will probably walk into next, while the overworld waits
; for the next frame (see home/wild_next_area.asm). When the player gets there, WildGenerateMap only has
; to copy it and to add what can change, such as what has been harvested.
;
; The blocks go to wWildNextBlocks and their hashes to wWildNextHashes. The generator has other variables
; that the overworld uses as well, or that tell where the player is. While it's paused, its values
; are in wWildNextVariables, and WildSwapNextArea exchanges them.
;
; Scripts, and so also menus and battles, cancel everything (see ScriptEvents).

DEF WILD_NEXT_DISTANCE EQU 20 ; steps from the edge of the area
DEF WILD_NEXT_AHEAD    EQU 4  ; the edge in front of the player counts as this much closer
DEF WILD_NEXT_BEHIND   EQU 6  ; the one behind them as this much farther
DEF WILD_NEXT_CHOSEN   EQU 2  ; and the last choice as this much closer

WildPlanNextArea::
; Start with an area if there's a better choice than the current one.
	ld a, [wScriptRunning]
	and a
	ret nz
	call CheckWilds
	ret nc
	ld a, [wWildDungeonFloor]
	and a
	jr z, .has_connections
	cp UNDERGROUND_FLOOR
	ret nz
	ld a, [wWildDungeonType]
	cp DUNGEON_RUINS
	ret z
.has_connections
	ld a, [wXCoord]
	cp WILDS_AREA_SIZE * 2
	ret nc
	ld d, a
	ld a, [wYCoord]
	cp WILDS_AREA_SIZE * 2
	ret nc
	ld e, a

; b = direction, c = the best one, h = its score, l = its distance
	lb bc, RIGHT, -1
	ld h, 255
.direction_loop
	call .GetDistance
	push de
	ld d, a
	add WILD_NEXT_AHEAD + WILD_NEXT_CHOSEN
	ld e, a
	ld a, [wPlayerDirection]
	rrca
	rrca
	and %11
	cp b
	ld a, e
	jr nz, .not_ahead
	sub WILD_NEXT_AHEAD
	ld e, a
.not_ahead
	ld a, [wPlayerDirection]
	rrca
	rrca
	and %11
	xor 1 ; the opposite one
	assert DOWN ^ 1 == UP && LEFT ^ 1 == RIGHT
	cp b
	ld a, e
	jr nz, .not_behind
	add WILD_NEXT_BEHIND
	ld e, a
.not_behind
	ld a, [wWildNextState]
	and a
	jr z, .not_chosen
	ld a, [wWildNextDirection]
	and WILD_NEXT_DIRECTION_MASK
	cp b
	jr nz, .not_chosen
	dec e
	dec e
	assert WILD_NEXT_CHOSEN == 2
.not_chosen
	ld a, e
	cp h
	jr nc, .next_direction
	ld h, a
	ld l, d
	ld c, b
.next_direction
	pop de
	dec b
	bit 7, b
	jr z, .direction_loop

	ld a, l
	cp WILD_NEXT_DISTANCE + 1
	ret nc
	ld hl, wWildNextDirection
	ld a, [wWildNextState]
	and a
	jr z, .start
	ld a, [hl]
	and WILD_NEXT_DIRECTION_MASK
	cp c
	ret z
.start
	push bc
	farcall WildCancelNextArea
	pop bc
	ld hl, wWildNextDirection
	ld [hl], c

; Where it is
	ld a, [wWildOriginX]
	ld d, a
	ld a, [wWildOriginY]
	ld e, a
	ld a, c
	call .GetNeighbor
	ld hl, wWildNextPlace
	ld a, d
	ld [hli], a
	ld a, e
	ld [hli], a
	call WildGetBlockPage
	ld [hli], a
	or d
	or e
	ld a, MAP_WILDS_CAMP
	jr z, .got_map
	ld a, MAP_WILDS
.got_map
	ld [hli], a
	ld a, [wMapTileset]
	ld [hl], a

; What WildResumeNextArea needs to start
	ld hl, .Stack
	ld de, wWildNextStackBottom - (.StackEnd - .Stack)
	ld a, e
	ld [wWildNextSP], a
	ld a, d
	ld [wWildNextSP + 1], a
	ld bc, .StackEnd - .Stack
	call CopyBytes
	ld a, WILD_NEXT_PAUSED
	ld [wWildNextState], a
	ret

.Stack:
	db 0, BANK("WRAM 1") ; af: rWBK
	dw 0 ; wFarCallBC
	db 0, 0 ; af: hTempBank
	db 0, BANK(WildMakeNextArea) ; af
	dw 0, 0, 0, 0 ; hl, de, bc, af
	dw WildMakeNextArea
	dw WildFinishNextArea
.StackEnd:

.GetDistance:
; Return the steps from d, e to the edge in direction b in a.
	ld a, b
	and a ; DOWN
	jr z, .down
	dec a ; UP
	ld a, e
	ret z
	ld a, b
	cp LEFT
	ld a, d
	ret z
	jr .far_side
.down
	ld a, e
.far_side
	cpl
	add WILDS_AREA_SIZE * 2 ; WILDS_AREA_SIZE * 2 - 1 - a
	ret

.GetNeighbor:
; Turn the origin d, e into the one of the area in direction a.
	and a ; DOWN
	jr z, .south
	dec a ; UP
	jr z, .north
	dec a ; LEFT
	ld a, d
	jr z, .west
	add WILDS_AREA_SIZE
	ld d, a
	ret
.west
	sub WILDS_AREA_SIZE
	ld d, a
	ret
.south
	ld a, e
	add WILDS_AREA_SIZE
	ld e, a
	ret
.north
	ld a, e
	sub WILDS_AREA_SIZE
	ld e, a
	ret

WildMakeNextArea:
	ld a, [wWildDungeonFloor]
	and a
	jr nz, .underground
	farcall WildPrepareSurface
	farcall WildLoadNextArea
	ret

.underground
	farcall WildPrepareUnderground
	ret

WildTakeNextArea::
; The player has entered an area. If it's the prepared one, finish it, and set wWildNextState to
; WILD_NEXT_TAKEN. If not, forget it.
	ld a, [wWildNextState]
	cp WILD_NEXT_PAUSED
	jr z, .check
	cp WILD_NEXT_READY
	jr nz, .no
.check
	ldh a, [hMapEntryMethod]
	cp MAPSETUP_CONNECTION
	jr nz, .no
	ld hl, wWildNextPlace
	ld a, [wWildOriginX]
	cp [hl]
	jr nz, .no
	inc hl
	ld a, [wWildOriginY]
	cp [hl]
	jr nz, .no
	inc hl
	ld a, [wWildPage]
	cp [hl]
	jr nz, .no
	ld a, [wWildNextState]
	cp WILD_NEXT_PAUSED
	ld a, WILD_NEXT_FINISHING
	call z, WildResumeNextArea
	ld a, WILD_NEXT_TAKEN
	ld [wWildNextState], a
	ret

.no
	farcall WildCancelNextArea
	ret

WildSwapNextArea::
; Exchange the variables of the generator with those of the overworld.
	ld hl, wWildOriginX
	ld de, wWildNextPlace
	assert wWildOriginX + 1 == wWildOriginY
	ld c, 2
	call WildSwapBytes
	ld hl, wWildPage
	ld c, 1
	call WildSwapBytes
	ld hl, wMapNumber
	ld c, 1
	call WildSwapBytes
	ld hl, wMapTileset
	ld c, 1
	call WildSwapBytes
	call WildSwapNextPalettes
	; fallthrough

WildSwapNextVariables::
; Only exchange what doesn't tell where the player is.
	ld hl, wUnusedMapBuffer
	ld de, wWildNextVariables
	ld c, wUnusedMapBufferEnd - wUnusedMapBuffer
	call WildSwapBytes
	ld a, [wWildDungeonFloor]
	and a
	ret z
	ld hl, wUndergroundVariables
	assert wWildNextVariables + (wUnusedMapBufferEnd - wUnusedMapBuffer) == wWildNextUndergroundVariables
	ld c, wUndergroundVariablesEnd - wUndergroundVariables
	jr WildSwapBytes

WildSwapNextPalettes::
; Once both areas share the tables, what the palettes are for is different, too.
	ld a, [wWildNextDirection]
	bit WILD_NEXT_SHARED_F, a
	ret z
	ld hl, wWildVolcanoColors
	ld de, wWildNextColors
	ld c, 1
	call WildSwapBytes
	assert wWildNextColors + 1 == wWildNextExtraPalettes
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildExtraPalettes)
	ldh [rWBK], a
	ld hl, wWildExtraPalettes
	ld c, 8
	call WildSwapBytes
	pop af
	ldh [rWBK], a
	ret

WildSwapBytes:
; Exchange c bytes of hl and de. Return their ends.
	ld b, [hl]
	ld a, [de]
	ld [hli], a
	ld a, b
	ld [de], a
	inc de
	dec c
	jr nz, WildSwapBytes
	ret
