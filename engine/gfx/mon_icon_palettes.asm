; In the party menu, object palette N + 1 has the colors of party Pokemon N, and palette 0 (from
; gfx/stats/party_menu_ob.pal) is for held items. The naming screen uses the last palette.
; For Unown, the functions below also set wUnownLetter, which chooses the icon.

LoadPartyIconPalettes::
; Load the colors of every party Pokemon.
	ld a, [wPartyCount]
	and a
	ret z
	ld d, a
.loop
	push de
	ld a, d
	dec a
	call LoadPartyIconPalette
	pop de
	dec d
	jr nz, .loop
	ret

GetPartyMonIconPalette::
; Return in e the palette for the icon of the party Pokemon numbered [hObjectStructIndex].
	ldh a, [hObjectStructIndex]
	jr LoadPartyIconPalette

GetCurPartyMonIconPalette::
; The same, for the one numbered [wCurPartyMon].
	ld a, [wCurPartyMon]
	; fallthrough

LoadPartyIconPalette:
; Load the colors of party Pokemon a, and return their palette in e.
	ld e, a
	ld d, 0
	ld hl, wPartySpecies
	add hl, de
	ld d, a
	inc d ; palette
	ld e, [hl] ; species
	ld hl, wPartyMon1DVs
	call GetPartyLocation
	jr LoadIconPalette

GetNamedMonIconPalette::
; The same, for [wTempIconSpecies], which just went to the party or to the box.
	ld a, [wTempIconSpecies]
	ld e, a
	ld d, NAMED_MON_ICON_PAL
	ld a, [wMonType]
	and a
	jr z, .party
	ld a, BANK(sBoxMon1DVs)
	call OpenSRAM
	ld hl, sBoxMon1DVs
	call LoadIconPalette
	jp CloseSRAM

.party
	ld a, MON_DVS
	call GetPartyParamLocation
	; fallthrough

LoadIconPalette:
; Load the colors of species e with the DVs at hl to palette d, and return e = d.
	ld a, e
	cp UNOWN
	jr nz, .got_letter
	push de
	push hl
	predef GetUnownLetter
	pop hl
	pop de
.got_letter
	ld b, h
	ld c, l
	push de
	farcall CopyMonIconPalette
	pop de
	ld e, d
	ret
