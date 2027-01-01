; Teleport pads: the player can build a few of them, give each a name, and go from any to any other if
; there's a Pokemon in the party that can use TELEPORT.
;
; A pad is a piece in sWildBuilds, like a fence. Its name is in sWildPads, which is a working copy like
; that one.

WildOpenPads:
	push af
	ld a, BANK(sWildPads)
	call OpenSRAM
	pop af
	ret

WildClearPads::
	call WildOpenPads
	ld hl, sWildPads
	ld bc, NUM_WILD_PADS * WILD_PAD_LENGTH
	xor a
	call ByteFill
	jp CloseSRAM

WildSavePads::
	call WildGetPadsCheck
	call WildOpenPads
	ld a, c
	ld [sSavedWildPadsCheck], a
	ld a, b
	ld [sSavedWildPadsCheck + 1], a
	ld hl, sWildPads
	ld de, sSavedWildPads
.copy
	ld bc, NUM_WILD_PADS * WILD_PAD_LENGTH
	call CopyBytes
	jp CloseSRAM

WildLoadPads::
; Called by WildLoadBuilds, which has cleared them. Saves from older versions don't have any.
	call WildGetPadsCheck
	call WildOpenPads
	ld a, [sSavedWildPadsCheck]
	cp c
	jp nz, CloseSRAM
	ld a, [sSavedWildPadsCheck + 1]
	cp b
	jp nz, CloseSRAM
	ld hl, sSavedWildPads
	ld de, sWildPads
	jr WildSavePads.copy

WildGetPadsCheck:
; Return in bc what should be in sSavedWildPadsCheck. It depends on the player, like the one for builds.
	ld a, [wPlayerID]
	xor LOW(WILD_PADS_CHECK_VALUE)
	ld c, a
	ld a, [wPlayerID + 1]
	xor HIGH(WILD_PADS_CHECK_VALUE)
	ld b, a
	ret

WildGetPadEntry:
; Return the address of pad a (from 1 up) in hl. Preserves the other registers but a.
	push bc
	ld hl, sWildPads - WILD_PAD_LENGTH
	ld bc, WILD_PAD_LENGTH
	call AddNTimes
	pop bc
	ret

WildGetPadCell:
; Return WILD_PAD_CELL for cell c (bits 0 and 1) of block d, e in a. Preserves the other registers.
	push bc
	call WildGetBlockPage
	add a
	add a
	ld b, a
	ld a, c
	and %11
	or b
	or 1 << 7
	pop bc
	ret

WildFindPadAt:
; Return carry if there's a pad in cell c (bits 0 and 1) of block d, e, with its number (from 1 up) in a and
; its address in hl. SRAM has to be open. Preserves bc and de.
	call WildGetPadCell
	push bc
	ld c, a
	ld b, 1
.loop
	ld a, b
	call WildGetPadEntry
	ld a, [hli]
	assert WILD_PAD_X == WILD_PAD_CELL + 1 && WILD_PAD_Y == WILD_PAD_X + 1
	cp c
	jr nz, .next
	ld a, [hli]
	cp d
	jr nz, .next
	ld a, [hld]
	cp e
	jr nz, .next
	dec hl
	ld a, b
	pop bc
	scf
	ret

.next
	inc b
	ld a, b
	cp NUM_WILD_PADS + 1
	jr nz, .loop
	pop bc
	and a
	ret

WildFindFreePad:
; Return carry if there's room for another pad, with its number in b and its address in hl. SRAM has to be
; open. Preserves c and de.
	ld b, 1
.loop
	ld a, b
	call WildGetPadEntry
	ld a, [hl]
	and a
	scf
	ret z
	inc b
	ld a, b
	cp NUM_WILD_PADS + 1
	jr nz, .loop
	and a
	ret

WildHasPadRoom::
; Return carry if the player can build another pad.
	call WildOpenPads
	call WildFindFreePad
	jp CloseSRAM ; preserves af

WildRemovePad::
; The pad in cell c (bits 0 and 1) of block d, e was removed.
	call WildOpenPads
	call WildFindPadAt
	jp nc, CloseSRAM
	ld [hl], 0
	jp CloseSRAM

WildAddPad:
; The player has built a pad in front of them. It's "PAD" and its number until it has another name.
	farcall WildGetFacingCell
	call WildOpenPads
	call WildFindFreePad
	jp nc, CloseSRAM
	ld a, b
	ld [wWildPad], a
	call WildGetPadCell
	ld [hli], a
	ld a, d
	ld [hli], a
	ld a, e
	ld [hli], a
	assert WILD_PAD_NAME == WILD_PAD_Y + 1
	push hl
	ld hl, wWildPadName
	ld a, '@'
	ld bc, NAME_LENGTH
	call ByteFill
	ld hl, .Name
	ld de, wWildPadName
	ld bc, .NameEnd - .Name
	call CopyBytes
	ld h, d
	ld l, e
	ld a, [wWildPad]
	cp 10
	jr c, .got_digit
	ld [hl], '1'
	inc hl
	sub 10
.got_digit
	add '0'
	ld [hl], a
	pop de
	; fallthrough

WildStorePadName:
; Copy wWildPadName to de, and close SRAM.
	ld hl, wWildPadName
	ld bc, NAME_LENGTH
	call CopyBytes
	jp CloseSRAM

WildAddPad.Name:
	db "PAD "
WildAddPad.NameEnd:

WildLoadPadName:
; Copy the name of pad [wWildPad] to wWildPadName.
	ld a, [wWildPad]
	call WildOpenPads
	call WildGetPadEntry
	ld bc, WILD_PAD_NAME
	add hl, bc
	ld de, wWildPadName
	ld bc, NAME_LENGTH
	call CopyBytes
	jp CloseSRAM

WildNamePad:
; Let the player change the name of pad [wWildPad]. If they enter nothing, it stays the same.
	ld b, NAME_PAD
	ld de, wWildPadName
	farcall _NamingScreen
	ld a, [wWildPad]
	call WildOpenPads
	call WildGetPadEntry
	ld bc, WILD_PAD_NAME
	add hl, bc
	push hl
	ld d, h
	ld e, l
	ld hl, wWildPadName
	call InitName
	pop de
	jp WildStorePadName

WildFindPadBelow:
; Like WildFindPadAt, for the place where the player stands.
	ld a, [wXCoord]
	add 4
	ld d, a
	ld a, [wYCoord]
	add 4
	ld e, a
	farcall WildGetCell
	jp WildFindPadAt

WildTryPadBelow::
; Called when the player presses A, and nothing but perhaps a plant is in front of them.
; Return carry if they're on a pad.
	call CheckWilds
	ret nc
	ld a, [wMapTileset]
	cp TILESET_WILDS
	jr nz, .no
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr z, .no
	call WildOpenPads
	call WildFindPadBelow
	call CloseSRAM ; preserves af
	ret nc
	ld a, BANK(WildPadScript)
	ld hl, WildPadScript
	call CallScript
	scf
	ret
.no
	and a
	ret

WildFindUsedPad:
; Set wWildPad and wWildPadName for the pad in front of the player, or else the one below them.
	farcall WildGetFacingCell
	call WildOpenPads
	call WildFindPadAt
	call nc, WildFindPadBelow
	call CloseSRAM ; preserves af
	ld [wWildPad], a
	jp WildLoadPadName

WildIsOnUsedPad:
; Set wScriptVar if the player stands on pad [wWildPad].
	call WildOpenPads
	call WildFindPadBelow
	call CloseSRAM ; preserves af
	ld b, a
	ld a, FALSE
	jr nc, .done
	ld a, [wWildPad]
	cp b
	ld a, FALSE
	jr nz, .done
	inc a
.done
	ld [wScriptVar], a
	ret

WildFindTeleporter:
; Set wScriptVar if a Pokemon in the party can use TELEPORT, and get its nickname in wStringBuffer3. It has to
; know the move, or be one of those that learn it: they may have forgotten it.
	ld a, [wPartyCount]
	ld c, a
	ld b, 0
.loop
	ld a, b
	cp c
	jr z, .none
	ld e, b
	ld d, 0
	ld hl, wPartySpecies
	add hl, de
	ld a, [hl]
	cp EGG
	jr z, .next
	ld hl, .Species
	ld d, a
.species_loop
	ld a, [hli]
	cp d
	jr z, .found
	cp -1
	jr nz, .species_loop
	push bc
	ld a, b
	ld hl, wPartyMon1Moves
	call GetPartyLocation
	pop bc
	ld d, NUM_MOVES
.move_loop
	ld a, [hli]
	cp TELEPORT
	jr z, .found
	dec d
	jr nz, .move_loop
.next
	inc b
	jr .loop

.found
	ld a, b
	ld [wCurPartyMon], a
	farcall GetPartyNickname
	ld a, TRUE
	ld [wScriptVar], a
	ret

.none
	xor a
	ld [wScriptVar], a
	ret

.Species:
	db ABRA
	db KADABRA
	db ALAKAZAM
	db NATU
	db XATU
	db -1

WildPlayTeleporterCry:
	ld a, [wCurPartyMon]
	ld c, a
	ld b, 0
	ld hl, wPartySpecies
	add hl, bc
	ld a, [hl]
	jp PlayMonCry

WildListPads:
; Put all pads but [wWildPad] in wCurMartCount, as a list for ScrollingMenu. Set wScriptVar to how many there
; are.
	call WildOpenPads
	ld de, wCurMartCount + 1
	lb bc, 1, 0 ; b = pad, c = length
.loop
	ld a, [wWildPad]
	cp b
	jr z, .next
	ld a, b
	call WildGetPadEntry
	ld a, [hl]
	and a
	jr z, .next
	ld a, b
	ld [de], a
	inc de
	inc c
.next
	inc b
	ld a, b
	cp NUM_WILD_PADS + 1
	jr nz, .loop
	ld a, -1
	ld [de], a
	ld a, c
	ld [wCurMartCount], a
	ld [wScriptVar], a
	jp CloseSRAM

WildChoosePad:
; Let the player choose one of the list. Set wScriptVar to it, or 0.
	hlcoord 0, 0
	lb bc, 10, 18
	call Textbox
	ld hl, .MenuHeader
	call CopyMenuHeader
	ld a, 1
	ld [wMenuCursorPosition], a
	xor a
	ld [wMenuScrollPosition], a
	call UpdateSprites ; hides them behind the text
	call ScrollingMenu
	ld a, [wMenuJoypad]
	cp PAD_A
	ld a, [wMenuSelection]
	jr nz, .cancel
	cp -1
	jr nz, .got_pad
.cancel
	xor a
.got_pad
	ld [wScriptVar], a
	ret

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 1, 1, 18, TEXTBOX_Y - 2
	dw .MenuData
	db 1 ; default option

.MenuData:
	db SCROLLINGMENU_DISPLAY_ARROWS ; flags
	db 5, 0 ; rows, columns
	db SCROLLINGMENU_ITEMS_NORMAL ; item format
	dbw 0, wCurMartCount
	dba .PrintName
	dba NULL
	dba NULL

.PrintName:
	push de
	ld a, [wMenuSelection]
	call WildOpenPads
	call WildGetPadEntry
	ld bc, WILD_PAD_NAME
	add hl, bc
	ld de, wStringBuffer1
	ld bc, NAME_LENGTH
	call CopyBytes
	call CloseSRAM
	ld de, wStringBuffer1
	pop hl
	jp PlaceString

WildGoToPad:
; Set the map and the player's coordinates to those of pad [wWildPad], for MAPSETUP_TELEPORT.
	ld a, [wWildPad]
	call WildOpenPads
	call WildGetPadEntry
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld d, a
	ld e, [hl]
	call CloseSRAM
	ld a, b
	rrca
	rrca
	and WILDS_PAGE_MASK
	ld [wWildPage], a
	ld a, d
	and -WILDS_AREA_SIZE
	ld [wWildOriginX], a
	ld a, e
	and -WILDS_AREA_SIZE
	ld [wWildOriginY], a
	ld a, d
	call .GetCoord
	ld [wXCoord], a
	ld a, e
	call .GetCoord
	ld [wYCoord], a
	xor a
	ld [wWildDungeonType], a
	ld a, SPAWN_N_A ; stay with these coordinates
	ld [wDefaultSpawnpoint], a
	ld a, GROUP_WILDS
	ld [wMapGroup], a
	assert GROUP_WILDS == GROUP_WILDS_CAMP
	ld a, [wWildOriginX]
	ld hl, wWildOriginY
	or [hl]
	ld hl, wWildPage
	or [hl]
	ld a, MAP_WILDS
	jr nz, .got_map
	ld a, MAP_WILDS_CAMP
.got_map
	ld [wMapNumber], a
	ret

.GetCoord:
; Turn the block a and the lowest bit of b into a map coordinate, and move on to the next bit.
	and WILDS_AREA_SIZE - 1
	srl b
	rla
	ret

WildTooManyPadsScript:
	playsound SFX_WRONG
	opentext
	writetext .Text
	waitbutton
	closetext
	callasm WildLoadBuildCursor
	end

.Text:
	text "You already have"
	line "{d:NUM_WILD_PADS} TELEPORT PADS."
	done

WildNewPadScript:
	callasm WildAddPad
	opentext
	writetext .Text
	yesorno
	iffalse .Done
	callasm WildNamePad
.Done:
	closetext
	callasm WildLoadBuildCursor
	end

.Text:
	text "Give this pad"
	line "a name?"
	done

WildPadScript:
	callasm WildFindUsedPad
	opentext
	writetext .PadText
	loadmenu .MenuHeader
	verticalmenu
	closewindow
	ifequal 1, .Teleport
	ifequal 2, .Rename
	closetext
	end

.Rename:
	callasm WildNamePad
	writetext .RenamedText
	waitbutton
	closetext
	end

.Teleport:
	callasm WildFindTeleporter
	iffalse .NoTeleporter
	callasm WildListPads
	iffalse .NoOtherPad
	writetext .WhereText
	callasm WildChoosePad
	iffalse .Cancel
	callasm .KeepDestination
	writetext .TeleportText
	callasm WildPlayTeleporterCry
	waitsfx
	pause 30
	closetext
	callasm WildIsOnUsedPad
	iftrue .OnPad
	readvar VAR_FACING
	ifequal UP, .Up
	ifequal LEFT, .Left
	ifequal RIGHT, .Right
	applymovement PLAYER, .StepDown
	sjump .OnPad
.Up:
	applymovement PLAYER, .StepUp
	sjump .OnPad
.Left:
	applymovement PLAYER, .StepLeft
	sjump .OnPad
.Right:
	applymovement PLAYER, .StepRight
.OnPad:
	playsound SFX_WARP_TO
	applymovement PLAYER, .TeleportFrom
	loadvar VAR_MOVEMENT, PLAYER_NORMAL
	callasm .GoToDestination
	newloadmap MAPSETUP_TELEPORT
	playsound SFX_WARP_FROM
	applymovement PLAYER, .TeleportTo
	end

.Cancel:
	closetext
	end

.NoTeleporter:
	writetext .NoTeleporterText
	waitbutton
	closetext
	end

.NoOtherPad:
	writetext .NoOtherPadText
	waitbutton
	closetext
	end

.KeepDestination:
	ld a, [wScriptVar]
	ld [wWildPadDestination], a
	ret

.GoToDestination:
	ld a, [wWildPadDestination]
	ld [wWildPad], a
	jp WildGoToPad

.StepDown:
	step DOWN
	step_end
.StepUp:
	step UP
	step_end
.StepLeft:
	step LEFT
	step_end
.StepRight:
	step RIGHT
	step_end

.TeleportFrom:
	teleport_from
	step_end

.TeleportTo:
	teleport_to
	step_end

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 3, 11, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR ; flags
	db 3 ; items
	db "TELEPORT@"
	db "RENAME@"
	db "CANCEL@"

.PadText:
	text "This is"
	line "@"
	text_ram wWildPadName
	text "."
	done

.RenamedText:
	text "Its name is now"
	line "@"
	text_ram wWildPadName
	text "."
	done

.WhereText:
	text "Teleport to which"
	line "pad?"
	done

.TeleportText:
	text_ram wStringBuffer3
	text " used"
	line "TELEPORT!"
	done

.NoTeleporterText:
	text "It takes a #MON"
	line "that can use"
	cont "TELEPORT."

	para "ABRA and NATU can"
	line "learn it."
	done

.NoOtherPadText:
	text "There's no other"
	line "TELEPORT PAD yet."
	done
