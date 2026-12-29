; The Pokemon that the player surfs on. Its sprite and the player's are drawn like those of the
; other field moves, so it's in [wWildMount] too.

WildSurfOnMon::
; The player starts surfing on Pokemon [wCurPartyMon] of the party. PLAYER_SURF_PIKA has a sprite
; of its own.
	ld a, [wPlayerState]
	cp PLAYER_SURF
	ret nz
	call WildSetSurfMount
	; fallthrough

WildShowSurfMount:
	farcall WildLoadMonPals
	farcall ApplyWildMonPals
	ret

WildSetSurfMount:
	ld a, [wCurPartyMon]
	ld e, a
	ld d, 0
	ld hl, wPartySpecies
	add hl, de
	ld a, [hl]
.got_species
	ld [wWildMount], a
	ld a, TRUE
	ld [wWildSurfing], a
	ret

WildCheckSurfMount::
; Call this before loading the player's sprite. If the player has started to surf without choosing
; a Pokemon, by landing on water for example, find the one that they surf on.
	ld a, [wPlayerState]
	cp PLAYER_SURF
	jr z, .surfing
	xor a
	ld [wWildSurfing], a
	ret

.surfing
	ld a, [wWildSurfing]
	and a
	ret nz
	ld a, [wCurPartyMon]
	push af
	ld a, [wCurPartySpecies]
	push af
	ld a, [wPutativeTMHMMove]
	push af
	farcall FindSurfingMon
	jr c, .none
	call WildSetSurfMount
	jr .got_mon
.none
; It may have left the party.
	ld a, LAPRAS
	call WildSetSurfMount.got_species
.got_mon
	pop af
	ld [wPutativeTMHMMove], a
	pop af
	ld [wCurPartySpecies], a
	pop af
	ld [wCurPartyMon], a
	farcall WildLoadMonPals
	ret

WildFindDivingMon::
; Set wWildNextMount to a Pokemon of the party that can dive, and return carry if there's one.
; The one that the player surfs on goes first.
	ld a, [wCurPartySpecies]
	push af
	ld a, [wWildSurfing]
	and a
	jr z, .party
	ld a, [wWildMount]
	call .CanDive
	jr nz, .found
.party
	ld hl, wPartySpecies
.loop
	ld a, [hli]
	cp -1
	jr z, .none
	push hl
	call .CanDive
	pop hl
	jr z, .loop
.found
	pop af
	ld [wCurPartySpecies], a
	scf
	ret

.none
	pop af
	ld [wCurPartySpecies], a
	and a
	ret

.CanDive:
; Return nz if species a can.
	ld [wWildNextMount], a
	cp EGG
	ret z
	ld [wCurPartySpecies], a
	farcall WildGetFieldMoves
	bit WILD_DIVE_F, e
	ret
