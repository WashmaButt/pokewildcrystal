GetPartyMonIconPalette::
; Return in e the palette for the icon of the party Pokemon numbered [hObjectStructIndex].
	ldh a, [hObjectStructIndex]
	ld e, a
	ld d, 0
	ld hl, wPartySpecies
	add hl, de
	ld e, [hl]
	push de
	ldh a, [hObjectStructIndex]
	ld hl, wPartyMon1DVs
	call GetPartyLocation
	pop de
	jr GetIconPalette

GetNamedMonIconPalette::
; The same, for [wTempIconSpecies], which just went to the party or to the box.
	ld a, [wMonType]
	and a
	jr z, GetCurPartyMonIconPalette
	ld a, BANK(sBoxMon1DVs)
	call OpenSRAM
	ld hl, sBoxMon1DVs
	ld a, [wTempIconSpecies]
	ld e, a
	call GetIconPalette
	jp CloseSRAM

GetCurPartyMonIconPalette::
; The same, for [wTempIconSpecies] at position [wCurPartyMon].
	ld a, MON_DVS
	call GetPartyParamLocation
	ld a, [wTempIconSpecies]
	ld e, a
	; fallthrough

GetIconPalette:
; e = species, hl = address of its DVs
	push de
	ld b, h
	ld c, l
	farcall CheckShininess
	pop de
	ld d, 0
	ld hl, MonMenuIconPals - 1
	add hl, de
	ld a, [hl]
	jr c, .shiny
	swap a
.shiny
	and $f
	ld e, a
	ret

INCLUDE "data/pokemon/menu_icon_pals.asm"
