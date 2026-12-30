; The music of the generated world: each biome has one for the day and one for the night. The music of
; caves is in engine/overworld/wildunderground.asm.
;
; Biomes have ragged borders, so the player has to stay in one for a while before its music starts.

WildGetMusic::
; Return the music of the surface or the sky in de.
	ld de, MUSIC_NATIONAL_PARK
	ld a, [wWildSky]
	and a
	ret nz
	call .GetBiomeMusic
	ld a, [wMapMusic]
	cp e
	ret z
; If it isn't playing because the player comes from somewhere else, there's no need to wait. It may
; also just be the wrong one for the time of day.
	call WildIsBiomeMusic
	jr c, .GetBiomeMusic
	farcall WildUpdateBiome
	ld a, [wWildBiome]
	ld [wWildMusicBiome], a
	xor a
	ld [wWildMusicDelay], a
	; fallthrough

.GetBiomeMusic:
	ld a, [wWildMusicBiome]
	cp NUM_BIOMES
	jr c, .got_biome
	xor a ; BIOME_GRASSLAND
.got_biome
	add a
	ld e, a
	ld d, 0
	ld hl, WildBiomeMusic
	add hl, de
	ld a, [wTimeOfDay]
	cp NITE_F
	jr c, .got_time
	inc hl
.got_time
	ld e, [hl]
	ret

WildIsBiomeMusic:
; Return carry if music a is in WildBiomeMusic.
	ld hl, WildBiomeMusic
	ld b, NUM_BIOMES * 2
.loop
	cp [hl]
	scf
	ret z
	inc hl
	dec b
	jr nz, .loop
	and a
	ret

WildUpdateMusic::
; Change the music if the player has been in another biome for a while, or if night falls or ends.
; Called every 16 overworld updates.
	ld a, [wScriptRunning]
	and a
	ret nz
	ld a, [wWildDungeonFloor]
	ld hl, wWildSky
	or [hl]
	ret nz
	farcall WildUpdateBiome
	ld hl, wWildMusicDelay
	ld a, [wWildMusicBiome]
	ld b, a
	ld a, [wWildBiome]
	cp b
	jr z, .same_biome
	inc [hl]
	ld a, [hl]
	cp WILD_MUSIC_DELAY
	jr c, .update
	ld a, [wWildBiome]
	ld [wWildMusicBiome], a
.same_biome
	ld [hl], 0
.update
	jp FadeToMapMusic
