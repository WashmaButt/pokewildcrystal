; What the player's Pokemon do when they're talked to outside of their balls. Like in PokeWilds,
; they show how they feel, which depends on their types and on where they are. If they like it
; there, they have a gift from time to time.

; conditions for a line in WildTalkLines
	const_def
	const TALK_ALWAYS   ; -
	const TALK_TYPE     ; type
	const TALK_BIOME    ; BIOME_*
	const TALK_COMFORT  ; WILD_COMFORT_*
	const TALK_WEATHER  ; WILD_WEATHER_*
	const TALK_TIME     ; *_F
	const TALK_HAPPY    ; at least this happiness
	const TALK_UNHAPPY  ; less than this happiness
	const TALK_LOW_HP   ; -; only the follower
	const TALK_STATUS   ; mask; only the follower
	const TALK_CAMPFIRE ; -
	const TALK_PAIR     ; -; only Pokemon that can have an egg
	const TALK_STOP     ; -; ignore the rest if there was already a line

	const_def
	const WILD_COMFORT_NONE ; 0: neither type likes it here
	const WILD_COMFORT_SOME ; 1: one of the two does
	const WILD_COMFORT_FULL ; 2

WildTalkToResident::
; Return carry if the Pokemon in slot [wWildMonSlot] is one of the player's, and talk to it.
	ld a, [wWildMonSlot]
	ld c, a
	call WildIsResident
	ret nc
	ld hl, WildEggScript
	ld a, c
	and a ; WILD_EGG_SLOT
	jr z, .got_script
	ld hl, WildFollowerTalkScript
	cp WILD_FOLLOWER_SLOT
	jr z, .got_script
	ld hl, WildHomeTalkScript
.got_script
	ld a, BANK(WildEggScript)
	call CallScript
	scf
	ret

WildFollowerTalkScript:
	scall WildMoodScript
	callasm WildCheckGift
	iffalse .Done
	scall WildGiftScript
.Done:
	closetext
	end

WildHomeTalkScript:
	scall WildMoodScript
	callasm WildCheckGift
	iffalse .NoGift
	scall WildGiftScript
.NoGift:
	callasm WildCopyHomeNickname ; the name of the pocket may be in its place
	writetext WildTakeBackText
	yesorno
	iffalse .Done
	callasm WildTakeBack
	ifequal 1, .PartyIsFull
	ifequal 2, .HasEgg
	writetext WildCameBackText
	playsound SFX_BALL_POOF
	waitbutton
.Done:
	closetext
	end

.PartyIsFull:
	writetext WildPartyIsFullText
	waitbutton
	closetext
	end

.HasEgg:
	writetext WildWontLeaveEggText
	waitbutton
	closetext
	end

WildMoodScript:
; Leaves the text box open.
	faceplayer
	callasm WildPrepareTalk
	cry 0
	callasm WildChooseLine
; showemote can't take an emote from wScriptVar.
	loademote EMOTE_FROM_MEM
	applymovementlasttalked .ShowEmote
	pause 25
	applymovementlasttalked .HideEmote
	opentext
	callasm WildPrintLine
	promptbutton
	end

.ShowEmote:
	show_emote
	step_sleep 1
	step_end

.HideEmote:
	hide_emote
	step_sleep 1
	step_end

WildGiftScript:
	writetext WildHasGiftText
	promptbutton
	verbosegiveitem ITEM_FROM_MEM
	end

WildEggScript:
	opentext
	writetext WildEggText
	yesorno
	iffalse .Done
	callasm WildTakeEgg
	iffalse .PartyIsFull
	writetext WildTookEggText
	playsound SFX_GET_EGG
	waitsfx
	waitbutton
.Done:
	closetext
	end

.PartyIsFull:
	writetext WildPartyIsFullText
	waitbutton
	closetext
	end

WildPrepareTalk:
; Set wScriptVar to the species of the Pokemon in slot [wWildMonSlot], wStringBuffer3 to its
; nickname, and find out how it likes this place.
	ld a, [wWildMonSlot]
	ld c, a
	cp WILD_FOLLOWER_SLOT
	jr nz, .home
	call WildFindFollower
	ld a, e
	ld [wCurPartyMon], a
	push hl
	farcall GetPartyNickname
	pop hl
	jr .got_name
.home
	call WildCopyHomeNickname
	call WildGetResidentMonStruct
.got_name
	ld a, l
	ld [wWildTalkStruct], a
	ld a, h
	ld [wWildTalkStruct + 1], a
	ld a, [hl]
	ld [wScriptVar], a
	ld [wCurSpecies], a
	call GetBaseData

	call WildGetHabitat
	ld [wWildTalkBiome], a
	ld a, [wBaseType1]
	call WildLikesPlace
	push af
	ld a, [wBaseType2]
	call WildLikesPlace
	ld b, WILD_COMFORT_NONE
	jr nc, .second
	inc b
.second
	pop af
	jr nc, .first
	inc b
.first
	ld a, b
	ld [wWildTalkComfort], a
	ret

WildCopyHomeNickname:
; Copy the nickname of the Pokemon at home in slot [wWildMonSlot] to wStringBuffer3, and return
; the slot in c.
	ld a, [wWildMonSlot]
	ld c, a
	ld hl, wBreedMon1Nickname
	cp WILD_HOME_1_SLOT
	jr z, .got_nickname
	ld hl, wBreedMon2Nickname
.got_nickname
	push bc
	ld de, wStringBuffer3
	ld bc, MON_NAME_LENGTH
	call CopyBytes
	pop bc
	ret

WildGetHabitat:
; Return where the player is in a, as a BIOME_*.
	ld a, [wWildDungeonFloor]
	and a
	jr z, .outside
	ld a, [wWildDungeonType]
	add BIOME_CAVE
	ret
.outside
	ld a, [wPlayerState]
	cp PLAYER_DIVE
	ld a, BIOME_SEA
	ret z
	ld a, [wWildBiome]
	ret

WildLikesPlace:
; Return carry if type a likes [wWildTalkBiome], or the weather.
	cp WATER
	jr nz, .not_water
	call WildIsNearWater
	ret c
	ld a, [wWildWeather]
	cp WILD_WEATHER_RAIN
	scf
	ret z
	ld a, WATER
.not_water
	cp UNUSED_TYPES
	jr c, .got_type
	sub UNUSED_TYPES_END - UNUSED_TYPES
.got_type
	ld c, a
	ld b, 0
	ld hl, WildTypeHabitats
	add hl, bc
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	ld a, [hl]
	ld h, a
	ld a, [wWildTalkBiome]
	inc a
.loop
	srl h
	rr b
	rr c
	dec a
	jr nz, .loop
	ret

WildIsNearWater:
; Return carry if there's water up to two steps from the player.
	ld hl, .Offsets
	ld b, 8
.loop
	ld a, [wPlayerMapX]
	add [hl]
	ld d, a
	inc hl
	ld a, [wPlayerMapY]
	add [hl]
	ld e, a
	inc hl
	push bc
	push hl
	call GetCoordTileCollision
	pop hl
	pop bc
	cp COLL_WATER
	scf
	ret z
	dec b
	jr nz, .loop
	and a
	ret

.Offsets:
	db 1, 0, 2, 0, -1, 0, -2, 0, 0, 1, 0, 2, 0, -1, 0, -2

WildChooseLine:
; Choose a random line that fits, and set wScriptVar to its emote.
	xor a
	ld [wWildTalkCount], a
	ld hl, WildTalkLines
.loop
	ld a, [hl]
	cp -1
	jr z, .done
	cp TALK_STOP
	jr nz, .check
	ld a, [wWildTalkCount]
	and a
	jr nz, .done
	jr .next
.check
	push hl
	call .Fits
	pop hl
	jr nc, .next
; Each of n lines gets a chance of 1/n.
	ld a, [wWildTalkCount]
	inc a
	ld [wWildTalkCount], a
	push hl
	call RandomRange
	pop hl
	and a
	jr nz, .next
	ld a, l
	ld [wWildTalkLine], a
	ld a, h
	ld [wWildTalkLine + 1], a
.next
	ld bc, WILD_TALK_LENGTH
	add hl, bc
	jr .loop

.done
	call WildGetTalkLine
	inc hl
	inc hl
	ld a, [hl]
	ld [wScriptVar], a
	ret

.Fits:
; Return carry if the condition of line hl is true.
	ld a, [hli]
	ld c, [hl]
	ld hl, .Conditions
	rst JumpTable
	ret

.Conditions:
	table_width 2
	dw .Always
	dw .Type
	dw .Biome
	dw .Comfort
	dw .Weather
	dw .Time
	dw .Happy
	dw .Unhappy
	dw .LowHP
	dw .Status
	dw .Campfire
	dw .Pair
	assert_table_length TALK_STOP

.Type:
	ld a, [wBaseType1]
	cp c
	jr z, .Always
	ld a, [wBaseType2]
	jr .Equal

.Biome:
	ld a, [wWildTalkBiome]
	jr .Equal

.Comfort:
	ld a, [wWildTalkComfort]
	jr .Equal

.Weather:
	call WildCheckOutdoors
	ret nc
	ld a, [wWildWeather]
	jr .Equal

.Time:
	ld a, [wTimeOfDay]
.Equal:
	cp c
	jr nz, .no
.Always:
	scf
	ret

.Happy:
	call .Unhappy
	ccf
	ret

.Unhappy:
	push bc
	ld bc, MON_HAPPINESS
	call .GetStructMember
	pop bc
	ld a, [hl]
	cp c
	ret

.LowHP:
	call .IsFollower
	ret nc
	ld bc, MON_HP
	call .GetStructMember
; Is a quarter of the maximum more than its HP?
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld l, [hl]
	ld h, a
	srl h
	rr l
	srl h
	rr l
	ld a, c
	sub l
	ld a, b
	sbc h
	ret

.Status:
	call .IsFollower
	ret nc
	push bc
	ld bc, MON_STATUS
	call .GetStructMember
	pop bc
	ld a, [hl]
	and c
	ret z
	scf
	ret

.Campfire:
	ld a, [wPlayerMapX]
	ld d, a
	ld a, [wPlayerMapY]
	ld e, a
	ld b, d
	ld c, e
; Look at the 5x5 tiles around the player.
	ld e, c
	dec e
	dec e
	ld h, 5
.row
	ld d, b
	dec d
	dec d
	ld l, 5
.column
	push hl
	farcall WildIsCampfireAt
	pop hl
	ret c
	inc d
	dec l
	jr nz, .column
	inc e
	dec h
	jr nz, .row
.no
	and a
	ret

.Pair:
	call .IsFollower
	ccf
	ret nc
	ld a, [wDayCareMan]
	and 1 << DAYCAREMAN_MONS_COMPATIBLE_F
	ret z
; Whom does it like?
	ld a, [wWildMonSlot]
	cp WILD_HOME_1_SLOT
	ld hl, wBreedMon2Nickname
	jr z, .got_mate
	ld hl, wBreedMon1Nickname
.got_mate
	ld de, wStringBuffer4
	ld bc, MON_NAME_LENGTH
	call CopyBytes
	scf
	ret

.IsFollower:
	ld a, [wWildMonSlot]
	cp WILD_FOLLOWER_SLOT
	scf
	ret z
	and a
	ret

.GetStructMember:
	ld hl, wWildTalkStruct
	ld a, [hli]
	ld h, [hl]
	ld l, a
	add hl, bc
	ret

WildGetTalkLine:
	ld hl, wWildTalkLine
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

WildPrintLine:
	call WildGetTalkLine
	inc hl
	inc hl
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld b, BANK(@)
	jp MapTextbox

WildCheckGift:
; Set wScriptVar to an item if the Pokemon has one for the player.
	xor a
	ld [wScriptVar], a
	ld a, [wWildTalkComfort]
	and a ; WILD_COMFORT_NONE
	ret z
	ld a, [wWildMonSlot]
	cp WILD_FOLLOWER_SLOT
	jr nz, .home
	ld hl, wWildFollowerSteps
	ld a, [hl]
	cp WILD_GIFT_STEPS / 4
	ret c
	ld [hl], 0
	jr .gift
.home
; These have one every day.
	ld hl, wWildHome1Day
	cp WILD_HOME_1_SLOT
	jr z, .got_day
	ld hl, wWildHome2Day
.got_day
	ld a, [wCurDay]
	cp [hl]
	ret z
	ld [hl], a
.gift
	call Random
	and 1
	ld a, [wBaseType1]
	jr z, .got_type
	ld a, [wBaseType2]
.got_type
	cp UNUSED_TYPES
	jr c, .got_index
	sub UNUSED_TYPES_END - UNUSED_TYPES
.got_index
	ld c, a
	ld b, 0
	ld hl, WildTypeGifts
	add hl, bc
	add hl, bc
	call Random
	cp WILD_RARE_GIFT_CHANCE
	jr nc, .got_gift
	inc hl
.got_gift
	ld a, [hl]
	ld [wScriptVar], a
	ret

WildTakeBack:
; Put the Pokemon in slot [wWildMonSlot] back in the party. Set wScriptVar to 0, or to why that
; isn't possible.
	ld a, [wDayCareMan]
	bit DAYCAREMAN_HAS_EGG_F, a
	ld a, 2
	jr nz, .done
	ld a, [wPartyCount]
	cp PARTY_LENGTH
	ld a, 1
	jr nc, .done
	ld a, [wWildMonSlot]
	cp WILD_HOME_1_SLOT
	jr nz, .second
	farcall RetrieveMonFromDayCareMan
	ld hl, wDayCareMan
	res DAYCAREMAN_HAS_MON_F, [hl]
	jr .taken
.second
	farcall RetrieveMonFromDayCareLady
	ld hl, wDayCareLady
	res DAYCARELADY_HAS_MON_F, [hl]
.taken
	ld hl, wDayCareMan
	res DAYCAREMAN_MONS_COMPATIBLE_F, [hl]
	call WildRemoveResident
	xor a
.done
	ld [wScriptVar], a
	ret

WildRemoveResident:
	ld a, [wWildMonSlot]
	ld c, a
	call WildSetNotShown
	farcall WildRemoveMon
	ret

WildTakeEgg:
; Set wScriptVar if there was room for the egg.
	xor a
	ld [wScriptVar], a
	ld a, [wPartyCount]
	cp PARTY_LENGTH
	ret nc
	farcall DayCare_GiveEgg
	ld hl, wDayCareMan
	res DAYCAREMAN_HAS_EGG_F, [hl]
	call WildRemoveResident
	call WildCheckPair ; for the next one
	ld a, TRUE
	ld [wScriptVar], a
	ret

INCLUDE "data/wild/wild_talk.asm"

WildHasGiftText:
	text_ram wStringBuffer3
	text " has"
	line "something for you!"
	done

WildTakeBackText:
	text "Take @"
	text_ram wStringBuffer3
	text ""
	line "along?"
	done

WildCameBackText:
	text_ram wStringBuffer3
	text " is"
	line "back in your"
	cont "party!"
	done

WildPartyIsFullText:
	text "Your party is"
	line "full!"
	done

WildWontLeaveEggText:
	text_ram wStringBuffer3
	text " won't"
	line "leave its EGG."
	done

WildEggText:
	text "It's a #MON"
	line "EGG!"

	para "Take it along?"
	done

WildTookEggText:
	text "<PLAYER> took"
	line "the EGG!"
	done
