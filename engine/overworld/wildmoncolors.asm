; Colors of the overworld sprites of Pokemon.

WildLoadMonColors::
; Copy the two colors of species c to de. de ends up after them.
	ld hl, WildMonColors
	jr WildCopyMonColors

WildLoadShinyColors::
; Likewise, for a shiny Pokemon. Shiny Unown are I, whose colors are in the table, or V.
	ld a, c
	cp UNOWN
	jr nz, .got_species
	ld a, [wUnownLetter]
	cp UNOWN_V
	jr nz, .got_species
	ld c, CELEBI + 1 ; the entry of V
.got_species
	ld hl, WildMonColors + 2 * COLOR_SIZE
	; fallthrough
WildCopyMonColors:
	dec c
	ld b, 0
	assert 4 * COLOR_SIZE == 8
rept 3
	sla c
	rl b
endr
	add hl, bc
	ld bc, 2 * COLOR_SIZE
	ld a, BANK(wOBPals1)
	jp FarCopyWRAM

INCLUDE "data/wild/mon_colors.asm"
