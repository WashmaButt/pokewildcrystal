; Overworld sprites of the first 151 Pokemon have two colors of their own.

WildLoadKantoMonColors::
; Copy the two colors of species c, below CHIKORITA, to de. de ends up after them.
	ld hl, WildKantoMonColors
	jr WildCopyKantoMonColors

WildLoadKantoShinyColors::
; Likewise, for a shiny Pokemon.
	ld hl, WildKantoMonColors + 2 * COLOR_SIZE
	; fallthrough
WildCopyKantoMonColors:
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

INCLUDE "data/wild/kanto_mon_colors.asm"
