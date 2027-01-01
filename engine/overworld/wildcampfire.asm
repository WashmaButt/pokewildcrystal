; Campfires, like in PokeWilds. A Fire-type Pokemon can light one on open ground, and it stays
; there until the player puts it out or lights another. It gives light at night (see
; wildlight.asm), and the player can sleep next to it: until the morning if it's night, or
; until the night if it's not.
; It can also be in the underground, in caves and above the clouds. There's only one in all of
; these places.

WildCampfireFunction::
; Called from the party menu.
	call WildCheckCampfireSpot
	jr nc, .failed
	ld hl, .Script
	call QueueScript
	farcall GetPartyNickname
	ld a, TRUE
	ld [wFieldMoveSucceeded], a
	ret

.failed
; checking the spot changes hl
	ld hl, .NotHereText
	call MenuTextboxBackup
	xor a
	ld [wFieldMoveSucceeded], a
	ret

.Script:
	refreshmap
	special UpdateTimePals
	callasm WildCheckFastMoves
	iftrue .Fast
	writetext .LitText
	waitbutton
.Fast:
	closetext
	playsound SFX_EMBER
	callasm WildLightCampfire
	callasm WildCampfireEffect
	end

.LitText:
	text_ram wStringBuffer3
	text " lit"
	line "a campfire!"
	done

.NotHereText:
	text "There's no room"
	line "for a campfire"
	cont "here."
	prompt

WildCheckCampfireSpot:
; Return carry if there can be a campfire in front of the player.
	call WildGetCampfireLayer
	ret nc
	ld a, [wPlayerState]
	and a
	assert PLAYER_NORMAL == 0
	jr z, .got_state
	cp PLAYER_RIDE
	jr nz, .no
.got_state
	call GetFacingTileCoord
	cp COLL_FLOOR
	jr z, .free
	cp COLL_TALL_GRASS
	jr nz, .no
.free
	xor a
	ldh [hMapObjectIndex], a
	farcall IsNPCAtCoord
	jr c, .no
	call WildIsCampfireAt
	ccf
	ret

.no
	and a
	ret

WildGetCampfireLayer::
; Return which part of the world the player is in, as bits of wWildCampfireFlags, in a. Return
; carry if there can be a campfire there. Preserves bc and de.
	call CheckWilds
	ret nc
	ld a, [wMapTileset]
	cp TILESET_WILDS_UG_ROCK
	jr nc, .underground
	cp TILESET_WILDS
	jr z, .surface
	cp TILESET_WILDS_SKY
	jr z, .sky
	cp TILESET_WILDS_PAVILION
	jr z, .sky
	cp TILESET_WILDS_SKY_JUNGLE
	jr nc, .sky
; Everything else but caves is under water, or can only be reached from there.
	assert TILESET_WILDS_CAVE < TILESET_WILDS_ICE_CAVE && TILESET_WILDS_ICE_CAVE < TILESET_WILDS_LAVA_CAVE
	assert TILESET_WILDS_LAVA_CAVE + 1 == TILESET_WILDS_RUINS
	cp TILESET_WILDS_RUINS
	ret nc
	cp TILESET_WILDS_CAVE
	ccf
	ret nc
; each floor
	ld a, [wWildDungeonFloor]
	and %11
	swap a
	or WILD_CAMPFIRE_CAVE
	scf
	ret

.surface
	ld a, WILD_CAMPFIRE_SURFACE
	scf
	ret

.underground
	ld a, WILD_CAMPFIRE_UNDERGROUND
	scf
	ret

.sky
	ld a, WILD_CAMPFIRE_SKY
	scf
	ret

WildLightCampfire:
; Put the campfire in front of the player.
	farcall WildGetHarvestOrigin
	push bc
	call GetFacingTileCoord
	pop bc
	push bc
	ld a, b
	ld b, d
	call .GetBlock
	ld [wWildCampfireX], a
	pop bc
	ld a, c
	ld b, e
	call .GetBlock
	ld [wWildCampfireY], a
; the cell within that block
	ld a, d
	and 1
	ld b, a
	ld a, e
	and 1
	add a
	or b
	set WILD_CAMPFIRE_LIT_F, a
	ld b, a
	call WildGetCampfireLayer
	or b
	ld [wWildCampfireFlags], a
	ld a, [wWildCampfireX]
	ld d, a
	ld a, [wWildCampfireY]
	ld e, a
	call WildGetBlockPage
	ld [wWildCampfirePage], a
	farcall WildLoadMonPals
	farcall ApplyWildMonPals
	ret

.GetBlock:
; Return the block of map coordinate b in the world. a = that of the current area.
	ld c, a
	ld a, b
	sub 4
	sra a
	add c
	ret

WildPutOutCampfire:
	xor a
	ld [wWildCampfireFlags], a
	inc a ; TRUE
	ld [wWildTreeBerryChanged], a
	ret

WildNeedsCampfireColors::
; Return carry if the campfire or ripe crops are on the map.
	call WildGetCampfire
	ret c
	ldh a, [rWBK]
	push af
	ld a, BANK(wWildRipeCropCount)
	ldh [rWBK], a
	ld a, [wWildRipeCropCount]
	ld b, a
	pop af
	ldh [rWBK], a
	ld a, b
	cp 1
	ccf
	ret

WildIsCampfireInLayer::
; Return carry if the campfire is lit, and in this part of the world. Preserves bc and de.
	ld hl, wWildCampfireFlags
	bit WILD_CAMPFIRE_LIT_F, [hl]
	jr z, .no
	call WildGetCampfireLayer
	ret nc
	xor [hl]
	and WILD_CAMPFIRE_LAYER_MASK
	jr nz, .no
	scf
	ret

.no
	and a
	ret

WildGetCampfire:
; Return the map coordinates of the campfire in d, e, and carry if it's lit and in the current
; area or close to it. Preserves bc.
	call WildIsCampfireInLayer
	ret nc
	ld a, [wWildCampfireX]
	ld d, a
	ld a, [wWildCampfireY]
	ld e, a
	ld a, [wWildCampfirePage]
	call WildIsBlockNear
	jr nz, .other_page
	push bc
	farcall WildGetHarvestOrigin
	call .GetCoords
	pop bc
	ret

.other_page
	and a
	ret

.GetCoords:
	ld a, [wWildCampfireX]
	sub b
	call .GetCoord
	ret nc
	ld d, a
	ld a, [wWildCampfireY]
	sub c
	call .GetCoord
	ret nc
	ld e, a
	ld a, [wWildCampfireFlags]
	and 1
	add d
	ld d, a
	ld a, [wWildCampfireFlags]
	and 1 << 1
	rrca
	add e
	ld e, a
	scf
	ret

.GetCoord:
; Turn block a of the area into a map coordinate. Return carry if it's not too far.
	add MAP_CONNECTION_PADDING_WIDTH
	cp WILDS_BUFFER_SIZE
	ret nc
	add a
	add 4 - 2 * MAP_CONNECTION_PADDING_WIDTH
	scf
	ret

WildIsCampfireAt::
; Return carry if the campfire is at map coordinates d, e. Preserves bc and de.
	push de
	call WildGetCampfire
	ld h, d
	ld l, e
	pop de
	ret nc
	ld a, h
	cp d
	jr nz, .no
	ld a, l
	cp e
	scf
	ret z
.no
	and a
	ret

WildGetCampfireOnScreen:
; Return the coordinates of the campfire on the screen in d, e: 4, 4 is where the player is or
; is walking to. Return carry if it's near the screen.
	call WildGetCampfire
	ret nc
	ld a, [wPlayerMapX]
	ld b, a
	ld a, d
	sub b
	add 4
	ld d, a
	ld a, [wPlayerMapY]
	ld b, a
	ld a, e
	sub b
	add 4
	ld e, a
	add 4
	cp 4 + SCREEN_HEIGHT / 2 + 4
	ret nc
	ld a, d
	add 4
	cp 4 + SCREEN_WIDTH / 2 + 4
	ret

WildGetCampfireTile::
; Return the tile in the middle of the campfire on the background map, d, e. Return carry if
; it's near the screen. If there's no campfire or c is the last light, use one of the lamps.
	push bc
	call WildGetCampfireOnScreen
	pop bc
	ld b, WILD_LAMP_NEAREST
	jr c, .campfire
	ld b, WILD_LAMP_LAST
	ld a, c
	cp NUM_WILD_LIGHTS - 1
	jr nz, .lamp
	ld b, WILD_LAMP_FIRST
	jr .lamp
.campfire
	ld a, c
	cp NUM_WILD_LIGHTS - 1
	jr nz, .got_cell
.lamp
	farcall WildGetLampOnScreen
	ret nc
.got_cell
	ld hl, wBGMapAnchor
	ld a, [hli]
	ld h, [hl]
	ld l, a
	and TILEMAP_WIDTH - 1
	add d
	add d
	inc a
	and TILEMAP_WIDTH - 1
	ld d, a
	add hl, hl
	add hl, hl
	add hl, hl
	ld a, h
	add e
	add e
	inc a
	and TILEMAP_HEIGHT - 1
	ld e, a
	scf
	ret

WildDrawCampfire::
	call WildGetCampfireOnScreen
	ret nc
	call WildGetSpritePlace

; The other frame is the same one, flipped.
	ld hl, WildDrawSprites.Sprites
	ldh a, [hVBlankCounter]
	bit 3, a
	jr z, WildDrawSprites
	ld hl, WildDrawSprites.FlippedSprites
	jr WildDrawSprites

WildGetSpritePlace::
; Turn cell d, e on the screen into OAM coordinates.
	ld a, [wBGMapAnchor]
	and TILEMAP_WIDTH - 1
	add a
	add a
	add a
	ld b, a
	ld a, d
	swap a
	and $f0
	add b
	ld hl, hSCX
	sub [hl]
	ld hl, wPlayerStepVectorX ; not added to hSCX yet
	sub [hl]
	add OAM_X_OFS
	ld d, a
	ld hl, wBGMapAnchor
	ld a, [hli]
	ld h, [hl]
	ld l, a
	add hl, hl
	add hl, hl
	add hl, hl
	ld a, h
	add a
	add a
	add a
	ld b, a
	ld a, e
	swap a
	and $f0
	add b
	ld hl, hSCY
	sub [hl]
	ld hl, wPlayerStepVectorY
	sub [hl]
	add OAM_Y_OFS
	ld e, a
	ret

WildDrawSprites:
; Draw the sprites at hl at OAM coordinates d, e.
.loop
	ld a, [hli]
	cp $80
	jr z, .smoke
	add e
	ld b, a
	ld a, [hli]
	add d
	ld c, a
	push de
	push hl
	call WildIsSpriteVisible
	pop hl
	jr nc, .hidden
	ldh a, [hUsedSpriteIndex]
	cp OAM_SIZE
	jr nc, .hidden
	ld e, a
	ld d, HIGH(wShadowOAM)
	ld a, b
	ld [de], a
	inc e
	ld a, c
	ld [de], a
	inc e
	ld a, [hli]
	ld [de], a
	inc e
	ld a, [hld]
	ld [de], a
	inc e
	ld a, e
	ldh [hUsedSpriteIndex], a
.hidden
	inc hl
	inc hl
	pop de
	jr .loop

.smoke
; Two wisps of smoke rise from it, one after the other.
	ldh a, [hVBlankCounter]
	call .DrawSmoke
	ldh a, [hVBlankCounter]
	add 128
.DrawSmoke:
	ld h, a
	srl a
	srl a
	srl a
	ld l, a ; pixels from its top
	cp 24
	jr c, .thick
	ldh a, [hVBlankCounter]
	bit 1, a
	ret nz ; it fades
.thick
	ld a, e
	sub 6
	sub l
	ld b, a
; it drifts a little to both sides
	ld a, h
	swap a
	and %11
	cp 3
	jr nz, .got_side
	ld a, 1
.got_side
	add 3
	add d
	ld c, a
	push de
	call WildIsSpriteVisible
	pop de
	ret nc
	ldh a, [hUsedSpriteIndex]
	cp OAM_SIZE
	ret nc
	ld l, a
	ld h, HIGH(wShadowOAM)
	ld a, b
	ld [hli], a
	ld a, c
	ld [hli], a
	ld a, WILD_SMOKE_TILE
	ld [hli], a
	ld a, PAL_OW_EMOTE
	ld [hli], a
	ld a, l
	ldh [hUsedSpriteIndex], a
	ret

DEF CAMPFIRE_STONES EQU PAL_OW_EMOTE
DEF CAMPFIRE_FLAMES EQU PAL_OW_TREE

.Sprites:
; y, x, tile, attributes; the logs and stones are in front of the flames
	db  0, 0, WILD_CAMPFIRE_TILE + 6, CAMPFIRE_STONES
	db  0, 8, WILD_CAMPFIRE_TILE + 7, CAMPFIRE_STONES
	db  8, 0, WILD_CAMPFIRE_TILE + 8, CAMPFIRE_STONES
	db  8, 8, WILD_CAMPFIRE_TILE + 9, CAMPFIRE_STONES
	db -8, 0, WILD_CAMPFIRE_TILE + 0, CAMPFIRE_FLAMES
	db -8, 8, WILD_CAMPFIRE_TILE + 1, CAMPFIRE_FLAMES
	db  0, 0, WILD_CAMPFIRE_TILE + 2, CAMPFIRE_FLAMES
	db  0, 8, WILD_CAMPFIRE_TILE + 3, CAMPFIRE_FLAMES
	db  8, 0, WILD_CAMPFIRE_TILE + 4, CAMPFIRE_FLAMES
	db  8, 8, WILD_CAMPFIRE_TILE + 5, CAMPFIRE_FLAMES
	db $80

.FlippedSprites:
	db  0, 0, WILD_CAMPFIRE_TILE + 7, CAMPFIRE_STONES | OAM_XFLIP
	db  0, 8, WILD_CAMPFIRE_TILE + 6, CAMPFIRE_STONES | OAM_XFLIP
	db  8, 0, WILD_CAMPFIRE_TILE + 9, CAMPFIRE_STONES | OAM_XFLIP
	db  8, 8, WILD_CAMPFIRE_TILE + 8, CAMPFIRE_STONES | OAM_XFLIP
	db -8, 0, WILD_CAMPFIRE_TILE + 1, CAMPFIRE_FLAMES | OAM_XFLIP
	db -8, 8, WILD_CAMPFIRE_TILE + 0, CAMPFIRE_FLAMES | OAM_XFLIP
	db  0, 0, WILD_CAMPFIRE_TILE + 3, CAMPFIRE_FLAMES | OAM_XFLIP
	db  0, 8, WILD_CAMPFIRE_TILE + 2, CAMPFIRE_FLAMES | OAM_XFLIP
	db  8, 0, WILD_CAMPFIRE_TILE + 5, CAMPFIRE_FLAMES | OAM_XFLIP
	db  8, 8, WILD_CAMPFIRE_TILE + 4, CAMPFIRE_FLAMES | OAM_XFLIP
	db $80

WildIsSpriteVisible::
; Return carry if the sprite at OAM coordinates b (y), c (x) is on the screen, and not on a menu
; or a text box. Preserves bc.
	ld a, c
	dec a
	cp SCREEN_WIDTH_PX + OAM_X_OFS - 1
	ret nc
	ld a, b
	sub OAM_Y_OFS - TILE_HEIGHT + 1
	cp SCREEN_HEIGHT_PX + TILE_HEIGHT - 1
	ret nc
	ld a, [wStateFlags]
	bit TEXT_STATE_F, a
	scf
	ret z
; The screen doesn't scroll now. Check opposite corners.
	push bc
	call .CheckCorner
	jr nc, .got_corners
	ld a, TILE_WIDTH - 1
	add b
	ld b, a
	ld a, TILE_WIDTH - 1
	add c
	ld c, a
	call .CheckCorner
.got_corners
	pop bc
	ret

.CheckCorner:
; Return no carry if pixel b, c (in OAM coordinates) is on a menu or a text box. These use tiles
; from FIRST_REGULAR_TEXT_CHAR up, like parts of the map, but with their own palette.
	ld a, c
	sub OAM_X_OFS
	jr c, .yes
	cp SCREEN_WIDTH_PX
	jr nc, .yes
	srl a
	srl a
	srl a
	ld e, a
	ld d, 0
	ld a, b
	sub OAM_Y_OFS
	jr c, .yes
	cp SCREEN_HEIGHT_PX
	jr nc, .yes
	srl a
	srl a
	srl a
	push bc
	ld bc, SCREEN_WIDTH
	hlcoord 0, 0
	add hl, de
	call AddNTimes
	ld a, [hl]
	ld bc, wAttrmap - wTilemap
	add hl, bc
	pop bc
	cp FIRST_REGULAR_TEXT_CHAR
	ret c
	ld a, [hl]
	and BG_PALETTE | BG_BANK1 ; plants in swamps have that palette, too
	cp PAL_BG_TEXT
	ret

.yes
	scf
	ret

; Clouds with an opening above cast a shadow on the ground. There's one in each area, at a place
; that depends on the seed. It can't be seen from other areas.
DEF SHADOW_WIDTH  EQU 5 ; tiles
DEF SHADOW_HEIGHT EQU 3

WildGetCloudShadow:
; Return the map coordinates of the shadow's upper left corner in d, e, or nc if there's none.
	call CheckWilds
	ret nc
	ld a, [wPlayerState]
	cp PLAYER_DIVE
	jr z, .no
	ld a, [wWildDungeonFloor]
	ld hl, wWildSky
	or [hl]
	jr nz, .no
	ld a, [wWildOriginX]
	swap a
	ld hl, wWildOriginY
	or [hl]
	ld hl, wWildSeed
	xor [hl]
	inc hl
	ld b, a
	add a
	add a
	add b
	add [hl]
	inc hl
	swap a
	xor [hl]
	inc hl
	ld b, a
	add a
	add a
	add a
	add b
	rrca
	xor [hl]
	ld b, a
	and %1110
	add 4 * 2 + 4 ; map coordinates have 4 cells before the first block
	ld d, a
	ld a, b
	swap a
	and %1110
	add 4 * 2 + 4
	ld e, a
	scf
	ret
.no
	and a
	ret

WildIsInCloudShadow::
; Return carry if the player is over the shadow of a cloud, or almost.
	call WildGetCloudShadow
	ret nc
	ld a, [wPlayerMapX]
	inc a
	sub d
	cp SHADOW_WIDTH / 2 + 3
	ret nc
	ld a, [wPlayerMapY]
	inc a
	sub e
	cp SHADOW_HEIGHT / 2 + 3
	ret

WildDrawCloudShadow::
	call WildGetCloudShadow
	ret nc
; Is it on the screen? The player is in column and row 4.
	ld a, [wPlayerMapX]
	sub 4
	ld b, a
	ld a, d
	sub b
	ld d, a
	add SHADOW_WIDTH / 2 + 2
	cp SCREEN_WIDTH / 2 + SHADOW_WIDTH / 2 + 3
	ret nc
	ld a, [wPlayerMapY]
	sub 4
	ld b, a
	ld a, e
	sub b
	ld e, a
	add SHADOW_HEIGHT / 2 + 2
	cp SCREEN_HEIGHT / 2 + SHADOW_HEIGHT / 2 + 3
	ret nc
	call WildGetSpritePlace
	ld hl, .Sprites
	jp WildDrawSprites

.Sprites:
; y, x, tile, attributes
	db  0,  8, WILD_SHADOW_TILE + 0, PAL_OW_EMOTE
	db  0, 16, WILD_SHADOW_TILE + 1, PAL_OW_EMOTE
	db  0, 24, WILD_SHADOW_TILE + 2, PAL_OW_EMOTE
	db  8,  0, WILD_SHADOW_TILE + 3, PAL_OW_EMOTE
	db  8,  8, WILD_SHADOW_TILE + 4, PAL_OW_EMOTE
	db  8, 16, WILD_SHADOW_TILE + 4, PAL_OW_EMOTE
	db  8, 24, WILD_SHADOW_TILE + 4, PAL_OW_EMOTE
	db  8, 32, WILD_SHADOW_TILE + 5, PAL_OW_EMOTE
	db 16,  0, WILD_SHADOW_TILE + 6, PAL_OW_EMOTE
	db 16,  8, WILD_SHADOW_TILE + 7, PAL_OW_EMOTE
	db 16, 16, WILD_SHADOW_TILE + 7, PAL_OW_EMOTE
	db 16, 24, WILD_SHADOW_TILE + 7, PAL_OW_EMOTE
	db 16, 32, WILD_SHADOW_TILE + 8, PAL_OW_EMOTE
	db $80

WildLoadCampfireGFX::
	ld de, WildCampfireGFX
	ld hl, vTiles0 tile WILD_CAMPFIRE_TILE
	lb bc, BANK(WildCampfireGFX), (WildCampfireGFX.End - WildCampfireGFX) / TILE_SIZE
	call Get2bpp
	farcall WildLoadSmokeGFX
	ret

; from PokeWilds (https://github.com/sheerst/pokewilds)
WildCampfireGFX:
INCBIN "gfx/overworld/wild_campfire.2bpp"
	assert WILD_SHADOW_TILE == WILD_CAMPFIRE_TILE + 10
INCBIN "gfx/overworld/cloud_shadow.2bpp"
.End

WildTryCampfire::
; Called when the player presses A. Return carry if there's a campfire in front of them, or
; something to harvest.
	call GetFacingTileCoord
	call WildIsCampfireAt
	jr c, .campfire
	farcall WildUseBuild
	ret c
	farcall WildTryShrine
	ret c
	farcall WildTryGiantFlower
	ret c
	farcall WildTryPadBelow ; before the plants, as those around a pad would often be in the way
	ret c
	farcall WildTryHarvest
	ret

.campfire
	ld a, [wPlayerState]
	cp PLAYER_FLY
	jr z, .no
	ld a, BANK(.Script)
	ld hl, .Script
	call CallScript
	scf
	ret

.no
	and a
	ret

.Script:
	opentext
	callasm .CheckNight
	iftrue .Night
	writetext .SleepUntilNightText
	yesorno
	iftrue .Sleep
	sjump .Stay

.Night:
	writetext .SleepUntilMorningText
	yesorno
	iftrue .Sleep
.Stay:
	writetext .PutOutText
	yesorno
	closetext
	iffalse .End
	playsound SFX_BURN
	callasm WildPutOutCampfire
.End:
	end

.Sleep:
	closetext
	special FadeOutToBlack
	playmusic MUSIC_HEAL
	special HealParty
	callasm WildSleep
	pause 60
	special FadeInFromBlack
	special RestartMapMusic
	opentext
	callasm .CheckNight
	iftrue .GoodEvening
	writetext .GoodMorningText
	waitbutton
	closetext
	end

.GoodEvening:
	writetext .GoodEveningText
	waitbutton
	closetext
	end

.CheckNight:
	ld a, [wTimeOfDay]
	cp NITE_F
	ld a, TRUE
	jr z, .got_time
	xor a
.got_time
	ld [wScriptVar], a
	ret

.SleepUntilNightText:
	text "The campfire is"
	line "nice and warm."

	para "Sleep until the"
	line "night?"
	done

.SleepUntilMorningText:
	text "The campfire is"
	line "nice and warm."

	para "Sleep until the"
	line "morning?"
	done

.PutOutText:
	text "Put out the"
	line "campfire?"
	done

.GoodMorningText:
	text "Good morning!"

	para "Your #MON are"
	line "full of energy."
	done

.GoodEveningText:
	text "It's dark already."

	para "Your #MON are"
	line "full of energy."
	done

WildBedScript::
; for the beds the player can build (see engine/overworld/wildbuild.asm)
	opentext
	callasm WildTryCampfire.CheckNight
	iftrue .Night
	writetext .SleepUntilNightText
	sjump .Ask

.Night:
	writetext .SleepUntilMorningText
.Ask:
	yesorno
	iftrue WildTryCampfire.Sleep
	closetext
	end

.SleepUntilNightText:
	text "Your bed!"
	line "Sleep until the"
	cont "night?"
	done

.SleepUntilMorningText:
	text "Your bed!"
	line "Sleep until the"
	cont "morning?"
	done

WildSleep:
; Set the time to the next morning or night, and load the palettes for it.
	call UpdateTime
	ld a, [wCurDay]
	ld c, a
	ldh a, [hHours]
	ld b, WILD_WAKE_UP_HOUR
	cp MORN_HOUR
	jr c, .got_hour
	cp NITE_HOUR
	ld b, NITE_HOUR
	jr c, .got_hour
	ld b, WILD_WAKE_UP_HOUR
	inc c ; the next day
	ld a, c
	cp CLOCK_DAY_CYCLE
	jr c, .got_hour
	ld c, 0
.got_hour
	ld hl, wStringBuffer2
	ld a, c
	ld [hli], a
	ld a, b
	ld [hli], a
	xor a
	ld [hli], a
	ld [hl], a
	call InitTime
	farcall UpdateTimeOfDayPal
	ld b, SCGB_MAPPALS
	call GetSGBLayout
	ld a, WILD_MON_BATTLE_COOLDOWN
	ld [wWildMonCooldown], a
	ret
