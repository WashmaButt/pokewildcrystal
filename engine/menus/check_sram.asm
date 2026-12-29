CheckSRAMSize::
; The save file has NUM_SRAM_BANKS banks. With only 4 of them, writes to the others may end up in the
; first ones and destroy what's there. If this is the case, say so and don't go on.
	ld c, NUM_SRAM_BANKS
.write_loop
	dec c
	ld a, c
	call OpenSRAM
	ld a, c
	ld [SRAM_CHECK_ADDRESS], a
	and a
	jr nz, .write_loop

.read_loop
	ld a, c
	call OpenSRAM
	ld a, [SRAM_CHECK_ADDRESS]
	cp c
	jr nz, .too_small
	inc c
	ld a, c
	cp NUM_SRAM_BANKS
	jr nz, .read_loop
	jp CloseSRAM

.too_small
	call CloseSRAM
	farcall BlankScreen
	ld b, SCGB_DIPLOMA
	call GetSGBLayout
	call LoadStandardFont
	call LoadFontsExtra
	ld hl, .Text
	call PrintText
.forever
	call DelayFrame
	jr .forever

.Text:
	text "This emulator or"
	line "cartridge can't"
	cont "save this game."

	para "It needs MBC30"
	line "support, for 64 KB"
	cont "of save data."

	para "Your save file"
	line "wasn't changed."
	done
