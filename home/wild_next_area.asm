; While the player walks, the game waits for the next frame most of the time. The generator uses that
; time to prepare the area that the player is walking to (see engine/overworld/wildnextarea.asm).
;
; It has its own stack, wWildNextStack. It starts in NextOverworldFrame, and when the overworld has to go
; on, VBlank switches back to the main stack. The next NextOverworldFrame continues from there.

WildPrepareNextArea::
; Work on the next area until wOverworldDelay is 0, or until it's done.
	farcall WildPlanNextArea
	ld a, [wWildNextState]
	cp WILD_NEXT_PAUSED
	ret nz
	ld a, WILD_NEXT_WORKING
	; fallthrough

WildResumeNextArea::
; Continue in state a: either WILD_NEXT_WORKING, or WILD_NEXT_FINISHING to go on until it's done.
	push af
	farcall WildSwapNextArea
	pop bc
	di
	ld a, b
	cp WILD_NEXT_WORKING
	jr nz, .continue
	ld a, [wOverworldDelay]
	and a
	jr z, .too_late
.continue
	ld a, b
	ld [wWildNextState], a
	ldh a, [hROMBank]
	push af
	ld [wWildNextMainSP], sp
	ld hl, wWildNextSP
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld sp, hl
; This is what WildPauseNextArea has pushed.
	pop af
	ldh [rWBK], a
	pop bc
	ld a, c
	ld [wFarCallBC], a
	ld a, b
	ld [wFarCallBC + 1], a
	pop af
	ldh [hTempBank], a
	pop af
	rst Bankswitch
	pop hl
	pop de
	pop bc
	pop af
	reti

.too_late
	ei
	farcall WildSwapNextArea
	ret

WildPauseNextArea::
; VBlank jumps here at its end if it has interrupted the generator and wOverworldDelay is 0.
	ldh a, [hROMBank]
	push af
	ldh a, [hTempBank]
	push af
	ld a, [wFarCallBC]
	ld c, a
	ld a, [wFarCallBC + 1]
	ld b, a
	push bc
	ldh a, [rWBK]
	push af
	ld [wWildNextSP], sp
	ld a, WILD_NEXT_PAUSED
	jr WildLeaveNextArea

WildFinishNextArea::
; The generator returns here.
	di
	ld a, WILD_NEXT_READY
	; fallthrough

WildLeaveNextArea:
; Go back to what called WildResumeNextArea.
	ld [wWildNextState], a
	ld hl, wWildNextMainSP
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld sp, hl
	ld a, BANK("WRAM 1")
	ldh [rWBK], a
	pop af
	rst Bankswitch
	ei
	farcall WildSwapNextArea
	ret

WildRestartNextArea::
; Something else needs wWildGenRows. That's no problem if the area is done.
	ld a, [wWildNextState]
	cp WILD_NEXT_PAUSED
	ret nz
	; fallthrough

WildCancelNextArea::
	xor a ; WILD_NEXT_NONE
	ld [wWildNextState], a
	ret
