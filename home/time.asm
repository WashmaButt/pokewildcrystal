; The clock of the game. There's none in the cartridge: it's in wClock, which is saved, and only goes
; on while the game is being played. A day takes 24 minutes, so a frame is about a second.

TickClock::
; Called for every frame that counts for the time played, during VBlank.
	ld hl, wClockSeconds
	call .Next
	ret c
	call .Next ; minutes
	ret c
	assert wClockHours == wClockMinutes - 1
	inc [hl]
	ld a, [hl]
	cp 24
	ret c
	ld [hl], 0
	assert wClockDay == wClockHours - 1
	dec hl
	inc [hl]
	ld a, [hl]
	sub CLOCK_DAY_CYCLE
	ret c
	ld [hl], a
	ret

.Next:
; Return carry if the bigger units stay the same. If not, point hl to the next one.
	inc [hl]
	ld a, [hl]
	cp 60
	ret c
	ld [hl], 0
	dec hl
	ret

UpdateTime::
; Copy the clock to wCurDay, hHours, hMinutes and hSeconds, and set wTimeOfDay.
.loop
	ld a, [wClockSeconds]
	ldh [hSeconds], a
	ld c, a
	ld a, [wClockDay]
	ld [wCurDay], a
	ld a, [wClockHours]
	ldh [hHours], a
	ld a, [wClockMinutes]
	ldh [hMinutes], a
; Try again if it went on in the meantime.
	ld a, [wClockSeconds]
	cp c
	jr nz, .loop
	farcall GetTimeOfDay
	ret

InitTimeOfDay::
	xor a
	ld [wStringBuffer2], a
	ld a, 0 ; useless
	ld [wStringBuffer2 + 3], a
	jr InitTime

InitDayOfWeek::
	call UpdateTime
	ldh a, [hHours]
	ld [wStringBuffer2 + 1], a
	ldh a, [hMinutes]
	ld [wStringBuffer2 + 2], a
	ldh a, [hSeconds]
	ld [wStringBuffer2 + 3], a
	jr InitTime ; useless

InitTime::
; Set the clock to the day, hour, minute and second at wStringBuffer2. It starts with the seconds, so
; that it doesn't go on to the next minute before the rest is set.
	ld hl, wStringBuffer2 + 3
	ld de, wClockSeconds
	ld c, 4
.loop
	ld a, [hld]
	ld [de], a
	dec de
	dec c
	jr nz, .loop
	ret

ClearClock::
	xor a
	ld hl, wClock
	ld bc, 4
	jp ByteFill
