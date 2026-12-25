; Pages in the style of the notebook of the Pokedex, for other menus. Graphics are in gfx/notebook/.

; party menu: tiles in VRAM bank 1
DEF PARTY_BAR_LEFT_TILE  EQU 11
DEF PARTY_BAR_TILES      EQU 12 ; 0 to 8 pixels
DEF PARTY_BAR_RIGHT_TILE EQU 21

NotebookUI_LoadPartyGFX::
; The second row of each Pokemon uses a font with a rule under it, in VRAM bank 1.
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	ld hl, vTiles2
	ld de, PartyPageGFX
	lb bc, BANK(PartyPageGFX), (PartyPageGFX.End - PartyPageGFX) / TILE_SIZE
	call Get2bppViaHDMA
	ld hl, vTiles2 tile ' '
	ld de, RuledFontGFX
	lb bc, BANK(RuledFontGFX), 1
	call Get2bppViaHDMA
FOR n, 4
	ld hl, vTiles1 tile (n * 32)
	ld de, RuledFontGFX + (1 + n * 32) tiles
	lb bc, BANK(RuledFontGFX), 32
	call Get2bppViaHDMA
ENDR
	pop af
	ldh [rVBK], a
	ret

NotebookUI_PlacePartyPage::
	ld hl, PartyPageTilemap
	ld de, PartyPageAttrmap
	; fallthrough

NotebookUI_PlacePage:
; Load tilemap hl and attrmap de.
	push de
	decoord 0, 0
	ld bc, SCREEN_AREA
	call CopyBytes
	pop hl
	decoord 0, 0, wAttrmap
	ld bc, SCREEN_AREA
	jp CopyBytes

NotebookUI_LoadPartyPalettes::
	ld hl, PartyPagePals
	ld de, wBGPals1
	ld bc, 8 palettes
	ld a, BANK(wBGPals1)
	jp FarCopyWRAM

NotebookUI_DrawHPBar::
; Draw an HP bar with c pixels at tilemap address de, and set its palette.
	ld h, d
	ld l, e
	ld [hl], PARTY_BAR_LEFT_TILE
	inc hl
	ld b, HP_BAR_LENGTH
	push de
	ld e, c
.loop
	ld a, c
	sub TILE_WIDTH
	jr nc, .full
; the rest is empty
	ld a, c
	ld c, 0
	jr .got_pixels
.full
	ld c, a
	ld a, TILE_WIDTH
.got_pixels
	add PARTY_BAR_TILES
	ld [hli], a
	dec b
	jr nz, .loop
	ld [hl], PARTY_BAR_RIGHT_TILE
	call GetHPPal
	ld a, d
	inc a
	or 1 << 3 ; VRAM bank
	pop hl
	ld de, wAttrmap - wTilemap
	add hl, de
	ld bc, HP_BAR_LENGTH + 2
	jp ByteFill

PartyPageTilemap:
INCBIN "gfx/notebook/party.tilemap"
PartyPageAttrmap:
INCBIN "gfx/notebook/party.attrmap"

PartyPagePals:
INCLUDE "gfx/notebook/party.pal"

PartyPageGFX:
INCBIN "gfx/notebook/party.2bpp"
.End

RuledFontGFX: ; a space, then the font
INCBIN "gfx/notebook/ruled_font.2bpp"
