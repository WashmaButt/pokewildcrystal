NewPokedexEntry:
	ldh a, [hMapAnims]
	push af
	xor a
	ldh [hMapAnims], a
	call LowVolume
	call ClearTilemap
	call UpdateSprites
	ldh a, [hSCX]
	push af
	ldh a, [hInMenu]
	push af
	ld a, TRUE
	ldh [hInMenu], a
	farcall DexNotebook_ShowNewEntry
	pop af
	ldh [hInMenu], a
	call MaxVolume
	call RotateThreePalettesRight
	pop af
	ldh [hSCX], a
	call ClearSprites
	call .ReturnFromDexRegistration
	pop af
	ldh [hMapAnims], a
	ret

.ReturnFromDexRegistration:
	call ClearTilemap
	call LoadFontsExtra
	call LoadStandardFont
	farcall Pokedex_PlaceFrontpicTopLeftCorner
	call WaitBGMap2
	farcall GetEnemyMonDVs
	ld a, [hli]
	ld [wTempMonDVs], a
	ld a, [hl]
	ld [wTempMonDVs + 1], a
	ld b, SCGB_TRAINER_OR_MON_FRONTPIC_PALS
	call GetSGBLayout
	call SetDefaultBGPAndOBP
	ret
