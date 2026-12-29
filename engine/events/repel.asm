RepelWoreOffScript::
	opentext
	callasm FindAnotherRepel
	iftrue .offer
	writetext .RepelWoreOffText
	waitbutton
	closetext
	end

.offer
	writetext .UseAnotherRepelText
	yesorno
	iffalse .done
	callasm UseAnotherRepel
.done
	closetext
	end

.RepelWoreOffText:
	text_far _RepelWoreOffText
	text_end

.UseAnotherRepelText:
	text_far _UseAnotherRepelText
	text_end

FindAnotherRepel:
; Look for a Repel in the bag: one like the last that was used if possible, or else the weakest.
; Return TRUE in [wScriptVar] if there is one, with the item in [wCurItem] and its name in
; [wStringBuffer1].
	ld a, [wLastRepel]
	and a
	call nz, .Check
	jr c, .found
	ld a, REPEL
	call .Check
	jr c, .found
	ld a, SUPER_REPEL
	call .Check
	jr c, .found
	ld a, MAX_REPEL
	call .Check
	jr c, .found
	xor a ; FALSE
	ld [wScriptVar], a
	ret

.found
	ld a, [wCurItem]
	ld [wNamedObjectIndex], a
	call GetItemName
	ld a, TRUE
	ld [wScriptVar], a
	ret

.Check:
	ld [wCurItem], a
	ld hl, wNumItems
	jp CheckItem

UseAnotherRepel:
	call GetItemName
	call CopyName1 ; for the text
	jp DoItemEffect
