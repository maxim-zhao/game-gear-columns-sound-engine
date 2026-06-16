; This disassembly was created using Emulicious (https://www.emulicious.net)
.MEMORYMAP
SLOTSIZE $7FF0
SLOT 0 $0000
SLOTSIZE $10
SLOT 1 $7FF0
SLOTSIZE $4000
SLOT 2 $8000
DEFAULTSLOT 2
.ENDME
.ROMBANKMAP
BANKSTOTAL 2
BANKSIZE $7FF0
BANKS 1
BANKSIZE $10
BANKS 1
.ENDRO


.define PSG0 0x80|0<<5 ; $80
.define PSG1 0x80|1<<5 ; $a0
.define PSG2 0x80|2<<5 ; $c0
.define PSG3 0x80|3<<5 ; $e0

.struct Channel
; first 9 bytes of Voice...
.endst

.define VoiceFlagHoldEnvelope 1 ; bit 1 set -> disable envelope/key off
.define VoiceFlagOverridden 2 ; bit 2 set -> run voice but don't output
.define VoiceFlagRawPSGTones 3 ; bit 3 set -> data is raw PSG tones, not notes. Tone offset is now PSG values, not notes.
.define VoiceFlagStop 4 ; bit 4 set -> run voice to the end of the current note and then do nothing
,define VoiceFlag6 6 ; bit 6 = ?
.define VoiceFlagActive 7 ; bit 7 set -> voice is active. 0 implies no data

; Other bits = ?
.define EnvelopeBit3Flag   3 ; ?
.define EnvelopeAttackFlag 4 ; bit 4 set -> apply EnvelopeAttackRate. Priority over bits 5, 6
.define EnvelopeDecayFlag  5 ; bit 5 set -> apply envelopeDecayRate. Priority over bit 6
.define EnvelopeSustainFlag 6 ; bit 6 set -> apply envelopeSustainRate
.define EnvelopeActiveFlag 7 ; bit 7 set -> active, 0 -> inactive

.STRUCT Voice
flags               db  ; +0
commandHighBits     db  ; +1 High 3 bits of a channel write, i.e. n << 6 | 1 << 7
durationMultiplier  db ; +2 Multiplier applied to all note lengths
dataPtr             dw  ; +3-4 Pointer to data
toneOffset          db  ; +5 = tone offset, in semitones
vibratoControl        db  ; +6 0 -> no pitch modulation, $80 -> use modulation data from vibratoDataPtr
envelopeControl     db  ; +7 0 -> no envelope, bit 7 -> envelope active. Other values are confusing.
attenuation         db  ; +8 overall attenuation of track, typically 0
stackOffset         db  ; +9 Index into stack for call/return
durCounter          db  ; +10 Counter for note duration
psgTone             dw ; +11-12
duration            db ; +13 Duration counter reset value ; _envCounter          db  ; +13 ; index into current envelope
keyOffCounter       db  ; +14 Counts down from keyOffDelay after a new note; on zero starts envelope release
keyOffDelay         db  ; +15 Delay before key-off/release handling
vibratoDataPtr      dw  ; +16-17 Pointer to pitch modulation data
vibratoDelta        dw  ; +18-19 Signed tone delta applied by pitch modulation
vibratoStepCounter  db  ; +20 Gate for pitch modulation updates; normally kept at 1
vibratoHoldCounter    db  ; +21 Counts modulation frames before vibratoDelta is advanced
vibratoDeltaStep      db  ; +22 Signed amount added to vibratoDelta when vibratoHoldCounter expires
pitchFlipCounter    db  ; +23 Counts frames before vibratoDeltaStep is negated
_reserved24         db  ; +24 Unused/unknown in the code traced so far
_reserved25         db  ; +25 Unused/unknown in the code traced so far
_reserved26         db  ; +26 Unused/unknown in the code traced so far
_reserved27         db  ; +27 Unused/unknown in the code traced so far
_reserved28         db  ; +28 Unused/unknown in the code traced so far
envelopeFlags       db  ; +29 Envelope phase/state flags
envelopeBaseFlags   db  ; +30 Extra envelope flags ORed into envelopeFlags when an envelope starts
envelopeLevel       db  ; +31 Current envelope level before conversion to PSG attenuation. 0 = full loudness, 255 = silent
EnvelopeAttackRate  db  ; +32 Amount subtracted while envelopeFlags bit 4 is set. This acts to increase the volume (attack)
envelopeDecayRate   db  ; +33 Amount added while envelopeFlags bit 5 is set. This acts to decrease the volume (decay)
envelopeSustainLevel db  ; +34 Target level for envelopeFlags bit 5. This is the decay target.
envelopeSustainRate db  ; +35 Amount added while envelopeFlags bit 6 is set. This is the sustain decay rate?
envelopeReleaseRate db  ; +36 Amount added during final release. Should be 0 or negative. This is the release rate.
detune              db  ; +37 Signed PSG tone offset applied after note lookup/modulation
stereoMask          db  ; +38 Last stereo command mask for this channel
workStack           dsb 9 ; +39..47 Loop counters and call stack; stackOffset starts at 48 and grows downward
.ENDST


.enum $DD01 export
_RAM_DD01_SpeedControlCounter db
_RAM_DD02_SpeedControlValue db
_RAM_DD03_SoundTrigger db
_RAM_DD04_MusicTrigger2 db
_RAM_DD05_MusicTrigger3 db
.ende

.enum $DD07 export
_RAM_DD07_ db
_RAM_DD08_ db
_RAM_DD09_ToneOffset db
_RAM_DD0A_ db
_RAM_DD0B_HighestPriority db
.ende

.enum $DD0E export
_RAM_DD0E_FadeOutControl1 db
_RAM_DD0F_FadeOutControl2 db
_RAM_DD10_MuteAfterFrames db
_RAM_DD11_ db
.ende

.enum $DD40 export
MusicChannels instanceof Voice 7
.ende

; Old names
.enum $DD40 export
_RAM_DD40_MusicChannel0 db
.ende

.enum $DD70 export
_RAM_DD70_MusicChannel1 db
.ende

.enum $DDA0 export
_RAM_DDA0_MusicChannel2 db
.ende

.enum $DDD0 export
_RAM_DDD0_MusicChannel3 db
.ende

.enum $DE00 export
_RAM_DE00_MusicChannel4 db
.ende

.enum $DE30 export
_RAM_DE30_MusicChannel5 db
.ende

.enum $DE60 export
_RAM_DE60_SoundChannel6 db
.ende

; Ports
.define Port_Stereo $06
.define Port_PSG $7F

.bank 1 slot 1
.orga $62dc

_LABEL_62DC_SoundUpdate:
	ld hl, _RAM_DD10_MuteAfterFrames
	ld a, (hl)
	or a
	jr z, +
	ret p
	dec (hl)
	jp _LABEL_66A1_MutePSG

+:
	call _LABEL_635B_ProcessMusicTriggers
	call _LABEL_6342_ProcessSpeedControl
	call _LABEL_6382_ProcessFadeOut
	call _LABEL_63E8_CheckMusicTrigger
	ld ix, MusicChannels.1
	bit VoiceFlagActive, (ix+Voice.flags)
	call nz, _LABEL_676D_UpdateVoice
	ld ix, MusicChannels.2
	bit VoiceFlagActive, (ix+Voice.flags)
	call nz, _LABEL_676D_UpdateVoice
	ld ix, MusicChannels.3
	bit VoiceFlagActive, (ix+Voice.flags)
	call nz, _LABEL_676D_UpdateVoice
	ld ix, MusicChannels.4
	bit VoiceFlagActive, (ix+Voice.flags)
	call nz, _LABEL_67FC_ProcessChannel_DoNothing
	ld ix, MusicChannels.5
	bit VoiceFlagActive, (ix+Voice.flags)
	call nz, _LABEL_676D_UpdateVoice
	ld ix, MusicChannels.6
	bit VoiceFlagActive, (ix+Voice.flags)
	call nz, _LABEL_676D_UpdateVoice
	ld ix, MusicChannels.7
	bit VoiceFlagActive, (ix+Voice.flags)
	call nz, _LABEL_676D_UpdateVoice
	ret

_LABEL_6342_ProcessSpeedControl:
	ld hl, _RAM_DD01_SpeedControlCounter ; Decrement this
	ld a, (hl)
	or a
	ret z
	dec (hl)
	ret nz ; Return when non-zero -> extend note length every nth tick
	ld a, (_RAM_DD02_SpeedControlValue) ; Then reset to this
	ld (hl), a
	ld hl, MusicChannels.1.duration ; Duration counter, counts down
	ld de, _sizeof_Voice ; $0030 ; Size of one channel
	ld b, $04 ; channel count
-:
	inc (hl) ; And increment this in the music channels
	add hl, de
	djnz -
	ret

_LABEL_635B_ProcessMusicTriggers:
  ; Process three bytes from _RAM_DD04_MusicTrigger2
	ld de, _RAM_DD04_MusicTrigger2
	call +
	call +
+:
	ld a, (de)
	and $7F
	jr z, ++
  ; Value is not $00 or $80
	dec a
	ld hl, _DATA_69FB_MusicPriorities ; Maps indices to priorities
	ld c, a
	call _LABEL_66D2_AddCToHL
	ld hl, _RAM_DD0B_HighestPriority
	cp (hl)
	jr c, +
	and $7F
	ld (hl), a
	ld a, (de)
	ld (_RAM_DD03_SoundTrigger), a ; Copy to the real trigger if it's the highest priority so far
+:xor a
	ld (de), a
++:
	inc de
	ret

_LABEL_6382_ProcessFadeOut:
	ld a, (_RAM_DD0E_FadeOutControl1)
	or a
	ret z
	ld a, (_RAM_DD0F_FadeOutControl2)
	dec a
	jr z, +
	ld (_RAM_DD0F_FadeOutControl2), a
	ret

+:ld a, $12 ; Frames between steps
	ld (_RAM_DD0F_FadeOutControl2), a
	ld a, (_RAM_DD0E_FadeOutControl1)
	dec a
	ld (_RAM_DD0E_FadeOutControl1), a
	jp z, _LABEL_668E_ResetMusic
	ld hl, MusicChannels.1.attenuation ; +8 = attenuation
	ld de, _sizeof_Voice ; $0030
	ld b, $04
-:ld a, (hl) ; Increment, until $10
	inc a
	cp $10
	jr nc, +
	ld (hl), a
+:add hl, de
	djnz -
	ret

; 1st entry of Jump Table from 6406 (indexed by _RAM_DD03_SoundTrigger)
_LABEL_63B3_FadeOut:
	ld a, $0C ; Steps to take - should be more?
	ld (_RAM_DD0E_FadeOutControl1), a
	ld a, $12 ; Frames between steps
	ld (_RAM_DD0F_FadeOutControl2), a
	jp _LABEL_6431_TriggerDone

_LABEL_63C0_: ; Unused?
	xor a
	ld (_RAM_DD0B_HighestPriority), a
	ld (_RAM_DE00_MusicChannel4), a
	ld (_RAM_DE30_MusicChannel5), a
	ld (_RAM_DE60_SoundChannel6), a
	ld hl, MusicChannels.2
	res 2, (hl)
	ld hl, MusicChannels.3
	res 2, (hl)
	ld hl, MusicChannels.4
	res 2, (hl)
	ld hl, _DATA_66BD_PSGMuteCh123
	ld c, Port_PSG
	ld b, $03
	otir
	jp _LABEL_6431_TriggerDone

_LABEL_63E8_CheckMusicTrigger:
	ld a, (_RAM_DD03_SoundTrigger)
	bit 7, a
	jp z, _LABEL_668E_ResetMusic ; 0..7f -> reset
	cp $90
	jr c, _LABEL_640A_NewMusic ; 80..8f -> new track
	cp $A0
	jr c, _LABEL_6437_NewSFX ; 90..9f -> SFX
	cp $A8
	jp nc, _LABEL_668E_ResetMusic ; a8..ff -> reset
	sub $A0
	ld hl, _DATA_6406_MusicEffects ; a0..a7 -> effect. a0= fade out, a1 = stop, a2..a7 -> crash
	call _LABEL_66C8_LookupTableWord
	jp (hl)

; Jump Table from 6406 to 6409 (2 entries, indexed by _RAM_DD03_SoundTrigger)
_DATA_6406_MusicEffects:
.dw _LABEL_63B3_FadeOut, _LABEL_668E_ResetMusic

_LABEL_640A_NewMusic:
	sub $81
	ret m
	ex af, af'
    call _LABEL_668E_ResetMusic
	ex af, af'
  
  ; read byte from this table to _RAM_DD01_SpeedControlCounter, _RAM_DD02_SpeedControlValue
	ld hl, _DATA_6A23_MusicStartingSpeeds
	ld c, a
	ex af, af'
    call _LABEL_66D2_AddCToHL
    ld (_RAM_DD01_SpeedControlCounter), a
    ld (_RAM_DD02_SpeedControlValue), a
	ex af, af'
  
  ; Look up the data pointer
	ld hl, _DATA_6A2A_MusicDataPointers
	call _LABEL_66C8_LookupTableWord
	ld b, (hl) ; Channel count
	inc hl
	ld de, MusicChannels.1
-:
	call _LABEL_6479_LoadChannelData
	djnz -

_LABEL_6431_TriggerDone:
  ; Clear trigger 
	ld a, $80
	ld (_RAM_DD03_SoundTrigger), a
	ret

_LABEL_6437_NewSFX:
	sub $90
	ld hl, $6A48
	call _LABEL_66C8_LookupTableWord
	ld b, (hl) ; Count of channels
	inc hl
_LABEL_6441_NewSFX_ChannelLoop:
	inc hl
	ld a, (hl) ; Read channel maskto see what channel this is on
	dec hl
	cp PSG1 ; $A0
	jr z, _ch1
	cp PSG2 ; $C0
	jr z, _ch2
  ; PSG3
	ld de, MusicChannels.7
	ld iy, MusicChannels.4
	jr +

_ch2:
	ld de, MusicChannels.6
	ld iy, MusicChannels.3
	jr +

_ch1:
	ld de, MusicChannels.5
	ld iy, MusicChannels.2
+:
	push de
	call _LABEL_6475_
	pop ix
	xor a
	exx
	call _LABEL_6864_SoundRoutineFF_stereo
	exx
	djnz _LABEL_6441_NewSFX_ChannelLoop
	jr _LABEL_6431_TriggerDone

_LABEL_6475_:
	set VoiceFlagOverridden, (iy+Voice.flags) ; suppress tone channel
  ; Fall through
  
_LABEL_6479_LoadChannelData:
	ld c, $39
	push de ; Copy de to ix
	pop ix
  ; Copy 9 bytes = size of a channel header
	ldi
	ldi
	ldi
	ldi
	ldi
	ldi
	ldi
	ldi
	ldi
	ld a, c ; always $30 due to ldi above. Seems a hard way to get it...
	ld (de), a ; set +9 = stack offset
	inc de
  ; Zero these three
	xor a
	ld (ix+Voice.workStack.1), a
	ld (ix+Voice.workStack.2), a
	ld (ix+Voice.workStack.3), a
  ; 1 -> +10 = duration counter, so notes are all due
	inc a
	ld (de), a
  ; Move de on to the end of the slot
	push hl
    ld hl, _sizeof_Voice - 10 ; $0026 ; = $30 - 10 bytes written here
    add hl, de
    ex de, hl
	pop hl
	ret

_LABEL_64A7_resetPitchModulation:
	bit 7, (ix+Voice.vibratoControl)
	ret z
	bit VoiceFlagHoldEnvelope, (ix+Voice.flags)
	ret nz
  ; Load data pointer
	ld e, (ix+Voice.vibratoDataPtr+0)
	ld d, (ix+Voice.vibratoDataPtr+1)
  ; Point hl at 
	push ix
	pop hl
	ld b, $00
	ld c, Voice.vibratoStepCounter ; +20
	add hl, bc
	ex de, hl
	ldi ; Read three bytes from ptr to 20..22
	ldi
	ldi
	ld a, (hl) ; ???
	srl a
	ld (de), a
	xor a
	ld (ix+Voice.vibratoDelta+0), a
	ld (ix+Voice.vibratoDelta+1), a
	ret

_LABEL_64D2_resetEnvelope:
	bit 7, (ix+Voice.envelopeControl)
	ret z
	bit VoiceFlagHoldEnvelope, (ix+Voice.flags)
	ret nz
	bit 7, (ix+Voice.envelopeFlags)
	ret nz
	ld a, $FF
	ld (ix+Voice.envelopeLevel), a
	and $10 ; same as ld a, $10 = EnvelopeAttackFlag
	or (ix+Voice.envelopeBaseFlags)
	ld (ix+Voice.envelopeFlags), a
	ret

_LABEL_64EF_GetPSGTone:
	ld l, (ix+Voice.psgTone+0) ; +11
	ld h, (ix+Voice.psgTone+1) ; +12
	ld a, (ix+Voice.vibratoControl)
	or a
	ret z ; If +6 is 0, we are done
	dec (ix+Voice.vibratoStepCounter) ; Else if this is not 1, we are done
	ret nz
	inc (ix+Voice.vibratoStepCounter) ; Else increment it...
	push hl
    ld l, (ix+Voice.vibratoDelta+0) ; Read a word from here
    ld h, (ix+Voice.vibratoDelta+1)
    dec (ix+Voice.vibratoHoldCounter)
    jr nz, _LABEL_652D_
    ld e, (ix+Voice.vibratoDataPtr+0)
    ld d, (ix+Voice.vibratoDataPtr+1)
    push de
    pop iy
    ld a, (iy+1)
    ld (ix+Voice.vibratoHoldCounter), a
    ld a, (ix+Voice.vibratoDeltaStep)
    ld c, a
    and $80
    rlca
    neg
    ld b, a
    add hl, bc
    ld (ix+Voice.vibratoDelta+0), l
    ld (ix+Voice.vibratoDelta+1), h
_LABEL_652D_:
	pop bc
	add hl, bc
	dec (ix+Voice.pitchFlipCounter)
	ret nz
	ld a, (iy+3)
	ld (ix+Voice.pitchFlipCounter), a
	ld a, (ix+Voice.vibratoDeltaStep)
	neg
	ld (ix+Voice.vibratoDeltaStep), a
	ret

; Envelopes ar ecomputed as follows:
; 1. The envelope level is an 8-bit attenuation: 0 = full volume, 255 = silent
; 2. The envelope starts at 255 (silent)
; 3. When a note starts, it decreases by EnvelopeAttackRate per frame until it gets to 0 (full volume)
; 4. Then it increases by envelopeDecayRate per frame until it gets to envelopeSustainLevel (decay to sustain level)
; 5. Then it increases/decreases by envelopeSustainRate per frame until the end of the note, or 255 (silent) (sustain (decay) rate)
; 6. After the note stops, it will decay at the (higher) envelopeReleaseRate per frame until 255 (silent)
; Example:
; 64, 4, 96, 2, 16
; -> Attack: 255, 191, 127, 63, 0 (5 frames)
; -> Decay: 4, 8, ..., 96 (12 frames)
; -> Sustain: 98, 100, ... (up to 80 frames)
; -> Release: 112, 128, ... (up to 10 frames)

_LABEL_6542_ApplyEnvelope:
	ld a, (ix+Voice.envelopeControl)
	or a
	ret z
  ; Highest priority: EnvelopeAttackFlag
	bit EnvelopeAttackFlag, (ix+Voice.envelopeFlags)
	jr z, ++
  ; Step down
	ld d, (ix+Voice.EnvelopeAttackRate)
	ld a, (ix+Voice.envelopeLevel)
	sub d
	jr nc, +
	xor a
+:
	or a
	ld (ix+Voice.envelopeLevel), a
	jr nz, _LABEL_65D5_EnvelopeDone ; We are done if we hit 0
	ld a, (ix+Voice.envelopeFlags)
	xor %00110000 ; $30 ; Flip bits 4, 5 -> toggle down/up?
	ld (ix+Voice.envelopeFlags), a
	jr _LABEL_65D5_EnvelopeDone

++:
  ; Second priority: EnvelopeDecayFlag
	bit EnvelopeDecayFlag, (ix+Voice.envelopeFlags)
	jr z, +++
  ; Step up active
	ld a, (ix+Voice.envelopeLevel)
	ld d, (ix+Voice.envelopeDecayRate)
	ld e, (ix+Voice.envelopeSustainLevel)
	add a, d ; Add step
	jr c, + ; If we went past 255, apply the max
	cp e ; Else check if we went past the target
	jr c, ++
+:
	ld a, e
++:
	cp e
	ld (ix+Voice.envelopeLevel), a
	jr nz, _LABEL_65D5_EnvelopeDone
  ; If we didn't get to the target yet, toggle state bits
	ld a, (ix+Voice.envelopeFlags)
	bit EnvelopeBit3Flag, (ix+Voice.envelopeFlags)
	jr z, +
	xor %00110000 ; $30 ; Toggle up/down bits
	jr ++
+:
	xor %01010000 ; $60 ; Toggle max/down flags
++:
	ld (ix+Voice.envelopeFlags), a
	jr _LABEL_65D5_EnvelopeDone

+++:
  ; Third priority: EnvelopeSustainFlag
	bit EnvelopeSustainFlag, (ix+Voice.envelopeFlags)
	jr z, ++
  ; Add envelopeSustainRate until we get to 255
	ld a, (ix+Voice.envelopeLevel)
	ld d, (ix+Voice.envelopeSustainRate)
	add a, d
	jr nc, +
	ld a, 255
+:
	cp 255
	ld (ix+Voice.envelopeLevel), a
	jr nz, _LABEL_65D5_EnvelopeDone
  ; If we got to max, clear flags 5..7
	ld a, (ix+Voice.envelopeFlags)
	and %10001111 ; $8F
	ld (ix+Voice.envelopeFlags), a
	jr _LABEL_65D5_EnvelopeDone

++:
  ; No bits set -> release
	ld a, (ix+Voice.envelopeLevel)
	ld d, (ix+Voice.envelopeReleaseRate)
	add a, d
	jr nc, +
  ; We got to the max, 
	ld a, (ix+Voice.envelopeFlags)
	and $0F
	ld (ix+Voice.envelopeFlags), a
	ld a, $FF
	ld (ix+Voice.envelopeLevel), a
	jp _LABEL_67EB_StopChannel

+:
	ld (ix+Voice.envelopeLevel), a
_LABEL_65D5_EnvelopeDone:
  ; Take our 8-bit value and shift down to 4 bits
	ld a, (ix+Voice.envelopeLevel)
	rrca
	rrca
	rrca
	rrca
	and $0F
	ret

_LABEL_65DF_MessWith29:
  ; If envelopes are disabled, do nothing
	bit VoiceFlagHoldEnvelope, (ix+Voice.flags)
	ret nz
  ; If the envelope is inactive, just stop the channel
	bit 7, (ix+Voice.envelopeControl)
	jp z, _LABEL_67EB_StopChannel
  ; Else clear the envelope flags -> 
	ld a, (ix+Voice.envelopeFlags)
	and $0F
	or $80
	ld (ix+Voice.envelopeFlags), a
	ret

_LABEL_65F6_GetNextSoundDataByte:
	res VoiceFlagHoldEnvelope, (ix+Voice.flags)
	res VoiceFlagStop, (ix+Voice.flags)
	ld e, (ix+Voice.dataPtr+0) ; data pointer
	ld d, (ix+Voice.dataPtr+1)
_LABEL_6604_SoundRoutineDone:
	ld a, (de)
	inc de
  ; >=E0 = sound routines
	cp $E0
	jp nc, _LABEL_67FD_DispatchSoundCommand
  ; If in raw tones mode, go there
	bit VoiceFlagRawPSGTones, (ix+Voice.flags) ; check flag
	jp nz, _LABEL_6670_RawTonesMode
  ; Else check if it's a note or duration
  ; <$80 = duration
	cp $80
	jr c, _LABEL_663A_ProcessDurationValue
  ; $80 exactly = ? Probably a rest
	jr z, _LABEL_666B_Value80
  ; Else it's a note ($81..$df)
	ex af, af'
    ; Clear high bit of +29
    ld a, (ix+Voice.envelopeFlags)
    and $7F
    ld (ix+Voice.envelopeFlags), a
	ex af, af'
  ; Look up and store PSG tone
	call _LABEL_66C0_LookUpNote
	ld (ix+Voice.psgTone+0), l ; +11
	ld (ix+Voice.psgTone+1), h ; +12
_LABEL_662B_:
	ld a, (de) ; Read next byte
	inc de
	or a
	jp p, _LABEL_663A_ProcessDurationValue ; If it's a duration, process it
  ; Else re-use the previoous duration
	ld a, (ix+Voice.duration) ; +13
	ld (ix+Voice.durCounter), a ; +10
	dec de ; ...and un-consume that byte
	jr +

_LABEL_663A_ProcessDurationValue:
	call _LABEL_66D7_ApplyDurationMultiplier
	ld (ix+Voice.durCounter), a ; +10
	ld (ix+Voice.duration), a ; +13
+:; Store data pointer back to RAM
	ld (ix+Voice.dataPtr+0), e ; +3
	ld (ix+Voice.dataPtr+1), d ; +4
	bit VoiceFlagHoldEnvelope, (ix+Voice.flags)
	ret nz
	bit 6, (ix+Voice.flags)
	jr nz, _LABEL_6658_
	res 5, (ix+Voice.flags)
_LABEL_6658_:
  ; reset key off delay
	ld a, (ix+Voice.keyOffDelay)
	ld (ix+Voice.keyOffCounter), a
  ; zero pitch hold counter
	xor a
	ld (ix+Voice.vibratoHoldCounter), a
	bit 7, (ix+Voice.envelopeControl)
	ret nz
	ld (ix+Voice.envelopeLevel), a
	ret

_LABEL_666B_Value80:
	call _LABEL_65DF_MessWith29
	jr _LABEL_662B_

_LABEL_6670_RawTonesMode:
  ; We are in "raw PSG" mode
  ; Every note is a PSG value followed by a duration
	ld h, a ; Continue reading to hl
	ld a, (de)
	inc de
	ld l, a
	or h
	jr z, +
  ; If not 0:
	ld b, $00
	ld a, (ix+Voice.toneOffset)
	or a
	ld c, a
	jp p, ++
	dec b
++:
	add hl, bc
+:
	ld (ix+Voice.psgTone+0), l ; Store to here
	ld (ix+Voice.psgTone+1), h
	ld a, (de)
	inc de
	jp _LABEL_663A_ProcessDurationValue

; 2nd entry of Jump Table from 6406 (indexed by _RAM_DD03_SoundTrigger)
_LABEL_668E_ResetMusic:
	push hl
	push bc
	push de
    ld hl, _RAM_DD03_SoundTrigger
    ld de, _RAM_DD03_SoundTrigger + 1
    ld bc, $018C
    ld (hl), $00
    ldir
	pop de
	pop bc
	pop hl
  ; Fall through

_LABEL_66A1_MutePSG:
	push hl
	push bc
    ld hl, _DATA_66B6_PSGMuteData
    ld b, $0A
    ld c, Port_PSG
    otir
    ld a, $FF
    ld (_RAM_DD0A_), a
	pop bc
	pop hl
	jp _LABEL_6431_TriggerDone

; Data from 66B6 to 66BC (7 bytes)
_DATA_66B6_PSGMuteData:
.db $80, $00, $A0, $00, $C0, $00, $9F

; Data from 66BD to 66BF (3 bytes)
_DATA_66BD_PSGMuteCh123:
.db $BF, $DF, $FF

_LABEL_66C0_LookUpNote:
	and $7F ; Ignore high bit -> it's an index
	add a, (ix+Voice.toneOffset) ; +5 ; Add global offset
	ld hl, _DATA_66E1_ToneTable
  ; fall through

; Returns the a'th word from the table at hl, in hl. Trashes bc.
_LABEL_66C8_LookupTableWord:
	ld c, a
	ld b, $00
	add hl, bc
	add hl, bc
	ld c, (hl)
	inc hl
	ld h, (hl)
	ld l, c
	ret

_LABEL_66D2_AddCToHL:
	ld b, $00
	add hl, bc
	ld a, (hl)
	ret

_LABEL_66D7_ApplyDurationMultiplier:
	ld b, (ix+Voice.durationMultiplier) ; +2
	dec b
	ret z ; If 1, nothing to do
	ld c, a
-:add a, c ; Else multiply
	djnz -
	ret

; Data from 66E1 to 676C (140 bytes)
_DATA_66E1_ToneTable:
; Different to Hang On!
.dw $0356 ; C3 +2.3 ; Can't actually be used?
.dw $0326 ; C♯3 +2.4
.dw $02F9 ; D3 +1.9
.dw $02CE ; D♯3 +2.6
.dw $02A5 ; E3 +4.4
.dw $0280 ; F3 +1.7
.dw $025C ; F♯3 +1.9
.dw $023A ; G3 +2.2
.dw $021A ; G♯3 +2.2
.dw $01FB ; A3 +5.0
.dw $01DF ; A♯3 +3.3
.dw $01C4 ; B3 +3.8
.dw $01AB ; C4 +2.3
.dw $0193 ; C♯4 +2.4
.dw $017D ; D4 -0.4
.dw $0167 ; D♯4 +2.6
.dw $0153 ; E4 +1.8
.dw $0140 ; F4 +1.7
.dw $012E ; F♯4 +1.9
.dw $011D ; G4 +2.2
.dw $010D ; G♯4 +2.2
.dw $00FE ; A4 +1.6
.dw $00EF ; A♯4 +6.9
.dw $00E2 ; B4 +3.8
.dw $00D6 ; C4 -1.8
.dw $00C9 ; C♯5 +6.7
.dw $00BE ; D5 +4.2
.dw $00B4 ; D♯5 -2.2
.dw $00A9 ; E5 +6.9
.dw $00A0 ; F5 +1.7
.dw $0097 ; F♯5 +1.9
.dw $008F ; G5 -3.9
.dw $0087 ; G♯5 -4.2
.dw $007F ; A5 +1.6
.dw $0078 ; A♯5 -0.3
.dw $0071 ; B5 +3.8
.dw $006B ; C5 -1.8
.dw $0065 ; C♯6 -1.9
.dw $005F ; D6 +4.2
.dw $005A ; D♯6 -2.2
.dw $0055 ; E6 -3.3
.dw $0050 ; F6 +1.7
.dw $004B ; F♯6 +13.4
.dw $0047 ; G6 +8.3
.dw $0043 ; G♯6 +8.7
.dw $0040 ; A6 -12.0
.dw $003C ; A♯6 -0.3
.dw $0039 ; B6 -11.5
.dw $0036 ; C6 -17.9
.dw $0033 ; C♯7 -18.9
.dw $0030 ; D7 -14.0
.dw $002D ; D♯7 -2.2
.dw $002B ; E7 -23.5
.dw $0028 ; F7 +1.7
.dw $0026 ; F♯7 -9.5
.dw $0024 ; G7 -15.9
.dw $0022 ; G♯7 -17.0
.dw $0020 ; A7 -12.0
.dw $001F ; A7 +42.9
.dw $001D ; B7 -41.6
.dw $001B ; C7 -17.9
.dw $001A ; C8 +47.5
.dw $0018 ; D8 -14.0
.dw $0017 ; D♯8 -40.3
.dw $0016 ; D♯8 +36.7
.dw $0015 ; E8 +17.2
.dw $0013 ; F♯8 -9.5
.dw $0012 ; G8 -15.9
.dw $0011 ; G♯8 -17.0
.dw $0000 ; Not a note

.enum $80
  🎵80SpecialDunno ; not 🎵C3
  🎵C♯3
  🎵D3
  🎵D♯3
  🎵E3
  🎵F3
  🎵F♯3
  🎵G3
  🎵G♯3
  🎵A3
  🎵A♯3
  🎵B3
  🎵C4
  🎵C♯4
  🎵D4
  🎵D♯4
  🎵E4
  🎵F4
  🎵F♯4
  🎵G4
  🎵G♯4
  🎵A4
  🎵A♯4
  🎵B4
  🎵C4
  🎵C♯5
  🎵D5
  🎵D♯5
  🎵E5
  🎵F5
  🎵F♯5
  🎵G5
  🎵G♯5
  🎵A5
  🎵A♯5
  🎵B5
  🎵C5
  🎵C♯6
  🎵D6
  🎵D♯6
  🎵E6
  🎵F6
  🎵F♯6
  🎵G6
  🎵G♯6
  🎵A6
  🎵A♯6
  🎵B6
  🎵C6
  🎵C♯7
  🎵D7
  🎵D♯7
  🎵E7
  🎵F7
  🎵F♯7
  🎵G7
  🎵G♯7
  🎵A7
  🎵A7
  🎵B7
  🎵C7
  🎵C8
  🎵D8
  🎵D♯8
  🎵D♯8
  🎵E8
  🎵F♯8
  🎵G8
  🎵G♯8
  🎵rest
.ende

_LABEL_676D_UpdateVoice:
	dec (ix+Voice.durCounter) ; +10 Decrement duration counter
	jr nz, +
  ; Duration counter got to 0, read next byte
	call _LABEL_65F6_GetNextSoundDataByte
	bit VoiceFlagStop, (ix+Voice.flags)
	ret nz ; Don't proceed if this flag is set
	call _LABEL_64A7_resetPitchModulation
	call _LABEL_64D2_resetEnvelope
	jr ++

+:; Duration counter is not 0
  ld a, (ix+Voice.keyOffCounter)
	or a
	jr z, +
  ; Unknown counter is not 0 yet
	dec (ix+Voice.keyOffCounter)
	call z, _LABEL_65DF_MessWith29
+:
	ld a, (ix+Voice.vibratoControl)
	or a
	jr z, _LABEL_67CD_
++:
	call _LABEL_64EF_GetPSGTone
	bit VoiceFlagOverridden, (ix+Voice.flags)
	ret nz
	bit 6, (ix+Voice.flags)
	ret nz
	bit 5, (ix+Voice.flags)
	jr nz, _LABEL_67CD_
	ld d, $00
	ld a, (ix+Voice.detune)
	or a
	jp p, +
	dec d
+:ld e, a
	add hl, de
	ld a, (ix+Voice.commandHighBits)
	cp PSG3 ; $E0
	jr nz, +
	ld a, PSG2 ; $C0
+:ld c, a
	ld a, l
	and $0F
	or c
	out (Port_PSG), a
	ld a, l
	and $F0
	or h
	rrca
	rrca
	rrca
	rrca
	out (Port_PSG), a
_LABEL_67CD_:
  ; Get the atetnuation level from the envelope
	call _LABEL_6542_ApplyEnvelope
	bit VoiceFlagOverridden, (ix+Voice.flags)
	ret nz
	bit VoiceFlagStop, (ix+Voice.flags)
	ret nz
  ; Add any extra global attenuation
	add a, (ix+Voice.attenuation) ; +8
	bit 4, a ; If >15 then clamp to 15
	jr z, +
	ld a, $0F
+:
	or (ix+Voice.commandHighBits)
	add a, $10 ; Set volume bit
	out (Port_PSG), a
	ret

_LABEL_67EB_StopChannel:
	set VoiceFlagStop, (ix+Voice.flags)
	bit VoiceFlagOverridden, (ix+Voice.flags)
	ret nz
	ld a, $1F ; Full attenuation
	add a, (ix+Voice.commandHighBits)
	out (Port_PSG), a
	ret

_LABEL_67FC_ProcessChannel_DoNothing:
  ; Channel 4, noise?
	ret

_LABEL_67FD_DispatchSoundCommand:
	ld hl, _LABEL_6811_SoundCommandReturnsHere	; Overriding return address
	push hl
	sub $E0
	ld hl, _DATA_6815_SoundRoutineTable
	add a, a
	ld c, a
	ld b, $00
	add hl, bc
	ld c, (hl)
	inc hl
	ld h, (hl)
	ld l, c
	ld a, (de) ; Read extra byte for it to consume
	jp (hl)

_LABEL_6811_SoundCommandReturnsHere:
	inc de
	jp _LABEL_6604_SoundRoutineDone

; Sound command jump table. Commands $E0-$FF index this table after the opcode is consumed.
; The dispatcher preloads A with the byte at DE; handlers with no parameters must dec de
; before returning so _LABEL_6811_SoundCommandReturnsHere does not skip the next command.
_DATA_6815_SoundRoutineTable:
.dw _LABEL_69A5_SoundRoutineE0_loadEnvelope ; $e0(stepDown, stepUp, target, stepToMax, releaseStep)
.dw _LABEL_69A0_SoundRoutineE1_setDetune ; $e1(detune)
.dw _LABEL_6897_SoundRoutineE2_resetToneOffset ; $e2()
.dw _LABEL_689F_SoundRoutineE3_latchConditionAndJump ; $e3(ptrIfZero, ptrIfNonZero)
.dw _LABEL_69A4_SoundRoutineE4_consumeByte ; $e4(dummy)
.dw _LABEL_6855_SoundRoutineE5_setFadeDependentAttenuation ; $e5(mode)
.dw _LABEL_68AF_SoundRoutineE6_addAttenuation ; $e6(delta)
.dw _LABEL_699A_SoundRoutineE7_holdEnvelope ; $e7()
.dw _LABEL_6982_SoundRoutineE8_setKeyOffDelay ; $e8(delay)
.dw _LABEL_69A5_SoundRoutineE0_loadEnvelope ; $e9 = e0
.dw _LABEL_69A4_SoundRoutineE4_consumeByte ; $ea(dummy)
.dw _LABEL_69A4_SoundRoutineE4_consumeByte ; $eb(dummy)
.dw _LABEL_69A4_SoundRoutineE4_consumeByte ; $ec(dummy)
.dw _LABEL_69A4_SoundRoutineE4_consumeByte ; $ed(dummy)
.dw _LABEL_69A4_SoundRoutineE4_consumeByte ; $ee(dummy)
.dw _LABEL_69D1_SoundRoutineEF_invalid ; $ef invalid, jumps into data
.dw _LABEL_698C_SoundRoutineF0_setVibrato ; $f0(data0, data1, data2, data3)
.dw _LABEL_69D1_SoundRoutineEF_invalid ; $f1 invalid, jumps into data
.dw _LABEL_68F0_SoundRoutineF2_stopVoice ; $f2()
.dw _LABEL_68CA_SoundRoutineF3_writePsgByte ; $f3(value)
.dw _LABEL_68E6_SoundRoutineF4_setvibratoControl ; $f4(value)
.dw _LABEL_68E2_SoundRoutineF5_setEnvelopeControl ; $f5(value)
.dw _LABEL_68EA_SoundRoutineF6_jump ; $f6(ptr)
.dw _LABEL_696B_SoundRoutineF7_loopN ; $f7(counterIndex, count, ptr)
.dw _LABEL_693E_SoundRoutineF8_call ; $f8(ptr)
.dw _LABEL_6958_SoundRoutineF9_ret ; $f9()
.dw _LABEL_68CA_SoundRoutineF3_writePsgByte ; $fa = f3
.dw _LABEL_68C3_SoundRoutineFB_transpose ; $fb(offset)
.dw _LABEL_69D0_SoundRoutineFC_consumeByte ; $fc(dummy)
.dw _LABEL_68F0_SoundRoutineF2_stopVoice ; $fd = f2
.dw _LABEL_68A5_SoundRoutineFE_conditionalJump ; $fe(ptrIfZero, ptrIfNonZero)
.dw _LABEL_6864_SoundRoutineFF_stereo ; $ff(mask)

; $E5 mode
; Sets this voice's attenuation from the global fade/effect value at DD11.
; mode == 0 uses DD11 directly; any other mode uses 5 - DD11.
_LABEL_6855_SoundRoutineE5_setFadeDependentAttenuation:
	ld hl, _RAM_DD11_
	or a
	ld a, (hl)
	jr z, +
	neg
	add a, $05
+:ld (ix+Voice.attenuation), a ; +8
	ret

; $FF mask
; Updates the Game Gear stereo control state for this PSG channel. The previous
; per-voice mask is removed and the inverse of the new mask is applied.
_LABEL_6864_SoundRoutineFF_stereo:
	ld b, (ix+Voice.stereoMask)
	ld (ix+Voice.stereoMask), a
	bit 2, (ix+Voice.commandHighBits) ; ???
	ret nz
	cpl
	ld c, a
	ld a, (ix+Voice.commandHighBits)
_LABEL_6874_ApplyStereoMaskForChannel:
	cp PSG0 ; $80
	jr z, _LABEL_688C_WriteStereoMask
	rlc b
	rlc c
	cp PSG1 ; $A0
	jr z, _LABEL_688C_WriteStereoMask
	rlc b
	rlc c
	cp PSG2 ; $C0
	jr z, _LABEL_688C_WriteStereoMask
  ; PSG3
	rlc b
	rlc c
_LABEL_688C_WriteStereoMask:
  ; I think this is using the stereo control port to mute channels?
	ld hl, _RAM_DD0A_
	ld a, (hl)
	or b
	and c
	ld (hl), a
	ret z
	out (Port_Stereo), a
	ret

; $E2
; Resets the voice tone offset from the global tone offset byte. No parameter.
_LABEL_6897_SoundRoutineE2_resetToneOffset:
	ld a, (_RAM_DD09_ToneOffset)
	ld (ix+Voice.toneOffset), a ; +5
	dec de
	ret

; $E3 ptrIfZero, ptrIfNonZero
; Latches DD08 into DD07, then uses the same conditional jump logic as $FE.
_LABEL_689F_SoundRoutineE3_latchConditionAndJump:
	ld a, (_RAM_DD08_)
	ld (_RAM_DD07_), a ; Never used?
  ; Fall through
  
; $FE ptrIfZero, ptrIfNonZero
; Jumps to the first pointer if DD08 is zero, otherwise to the second pointer.
_LABEL_68A5_SoundRoutineFE_conditionalJump:
	ld a, (_RAM_DD08_)
	or a
	jr z, _LABEL_68EA_SoundRoutineF6_jump
	inc de
	inc de
	jr _LABEL_68EA_SoundRoutineF6_jump

; $E6 delta
; Adds a signed-ish attenuation delta to the voice unless a fade-out is active.
; The result is masked to the low nibble rather than saturated.
_LABEL_68AF_SoundRoutineE6_addAttenuation:
	ex af, af'
    ; If fading out, ignore
    ld a, (_RAM_DD0E_FadeOutControl1)
    or a
    ret nz
	ex af, af'
	res VoiceFlagStop, (ix+Voice.flags)
	add a, (ix+Voice.attenuation) ; +8
	and $0F ; Not clamping?
	ld (ix+Voice.attenuation), a ; +8
	ret

; $FB offset
; Adds a signed note offset to the voice transposition.
_LABEL_68C3_SoundRoutineFB_transpose:
	add a, (ix+Voice.toneOffset) ; +5 += a
	ld (ix+Voice.toneOffset), a
	ret

; $F3 value / $FA value
; Writes a raw byte to the PSG. Values ending in %11 mute music channel 2 and
; mark it as overridden; other values mark this voice as doing a raw PSG write.
_LABEL_68CA_SoundRoutineF3_writePsgByte:
	out (Port_PSG), a ; Direct write of data
	or $FC
	inc a
	jr nz, + ; will happen if a != %------11
	ld hl, _RAM_DDA0_MusicChannel2
	set 6, (hl)
	ld a, $DF ; mute ch2
	out (Port_PSG), a
	set 2, (hl)
	ret

+:set 6, (ix+Voice.flags)
	ret

; $F5 value
; Stores the envelope control byte directly.
_LABEL_68E2_SoundRoutineF5_setEnvelopeControl:
	ld (ix+Voice.envelopeControl), a
	ret

; $F4 value
; Stores the pitch modulation control byte directly.
_LABEL_68E6_SoundRoutineF4_setvibratoControl:
	ld (ix+Voice.vibratoControl), a
	ret

; $F6 ptr
; Sets DE to the target stream address. DE is left one byte before the target
; because the shared command return path increments it.
_LABEL_68EA_SoundRoutineF6_jump:
	ex de, hl
	ld e, (hl)
	inc hl
	ld d, (hl)
	dec de
	ret

; $F2 / $FD
; Ends this voice, mutes its PSG channel, clears SFX priority, and releases
; any overridden music voice for the same channel.
_LABEL_68F0_SoundRoutineF2_stopVoice:
	ld a, (ix+Voice.commandHighBits) ; Channel selector
	cp PSG1 ; $A0 ; ch1
	jr z, _f2_ch2
	cp PSG2 ; $C0 ; ch2
	jr z, _f2_ch3
  ; ch3 is different
	bit 6, (ix+Voice.flags) ; flag
	jr nz, +
	ld hl, MusicChannels.3.flags ; flags
	res 2, (hl)
	res 6, (hl)
	set 4, (hl)
	ld hl, MusicChannels.6.flags ; clear flags
	ld (hl), $00
  ; fall through
+:ld hl, MusicChannels.3.flags ; flags
	jr +

_f2_ch3:
	ld hl, MusicChannels.3.flags ; flags
	jr +

_f2_ch2:
	ld hl, MusicChannels.2.flags ; flags
+:res VoiceFlagOverridden, (hl)
	set VoiceFlagStop, (hl)
	or $1F ; Set max attenuation
	out (Port_PSG), a
	xor a
	ld (_RAM_DD0B_HighestPriority), a
	ld (ix+Voice.flags), a
	pop bc ; Escape loop?
	pop bc
	push hl
	pop iy
	ld b, (ix+Voice.stereoMask)
	ld a, (iy+Voice.stereoMask)
	cpl
	ld c, a
	ld a, (iy+Voice.commandHighBits)
	jp _LABEL_6874_ApplyStereoMaskForChannel

; $F8 ptr
; Calls a stream subroutine by pushing the current stream pointer onto the
; voice-local stack, then jumping to ptr.
_LABEL_693E_SoundRoutineF8_call:
	ld c, a ; data is an address
	inc de
	ld a, (de)
	ld b, a
	push bc
    push ix ; Get channel pointer in hl
    pop hl
    dec (ix+Voice.stackOffset) ; move stack down and put de there
    ld c, (ix+Voice.stackOffset)
    dec (ix+Voice.stackOffset)
    ld b, $00
    add hl, bc ; point there
    ld (hl), d
    dec hl
    ld (hl), e
	pop de ; pop new address to de
	dec de ; because it will be incremented later
	ret

; $F9
; Returns from a stream subroutine by popping DE from the voice-local stack.
_LABEL_6958_SoundRoutineF9_ret:
  ; Read from stack to de
	push ix
	pop hl
	ld c, (ix+Voice.stackOffset)
	ld b, $00
	add hl, bc
	ld e, (hl)
	inc hl
	ld d, (hl)
  ; And push the offset up
	inc (ix+Voice.stackOffset)
	inc (ix+Voice.stackOffset)
	ret

; $F7 counterIndex, count, ptr
; Uses a byte in the voice work stack as a loop counter. On first visit the
; counter is initialised from count; while non-zero, jumps to ptr.
_LABEL_696B_SoundRoutineF7_loopN:
	inc de
	add a, $27 ; a + $27 -> bc
	ld c, a
	ld b, $00
	push ix
	pop hl
	add hl, bc ; point at ch+27
	ld a, (hl) ; read byte there
	or a
	jr nz, +
	ld a, (de) ; if zero, read byte and write there
	ld (hl), a
+:
	inc de
	dec (hl)
	jp nz, _LABEL_68EA_SoundRoutineF6_jump
	inc de
	ret

; $E8 delay
; Sets the per-note delay before key-off/release envelope handling starts.
_LABEL_6982_SoundRoutineE8_setKeyOffDelay:
	call _LABEL_66D7_ApplyDurationMultiplier
	ld (ix+Voice.keyOffCounter), a
	ld (ix+Voice.keyOffDelay), a
	ret

; $F0 data0, data1, data2, data3
; Enables vibrato and stores a pointer to this command's parameter
; block. The setup routine later copies/derives vibrato state from it.
_LABEL_698C_SoundRoutineF0_setVibrato:
	ld (ix+Voice.vibratoDataPtr+0), e
	ld (ix+Voice.vibratoDataPtr+1), d
	ld (ix+Voice.vibratoControl), $80 ; Enabled
	inc de
	inc de
	inc de
	ret

; $E7
; Sets voice flag bit 1. Several update paths check this bit to suppress
; envelope/key-off state changes for the current event. No parameter.
_LABEL_699A_SoundRoutineE7_holdEnvelope:
	set VoiceFlagHoldEnvelope, (ix+Voice.flags)
	dec de
	ret

; $E1 detune
; Stores a signed PSG-period offset applied after note lookup and modulation.
_LABEL_69A0_SoundRoutineE1_setDetune:
	ld (ix+Voice.detune), a
	ret

; $E4/$EA-$EE dummy
; Consumes one parameter byte and otherwise does nothing.
_LABEL_69A4_SoundRoutineE4_consumeByte:
	ret

; $E0/$E9 stepDown, stepUp, target, stepToMax, releaseStep
; Enables the volume envelope, resets the envelope level to $FF, and copies the
; five envelope parameter bytes into the voice.
_LABEL_69A5_SoundRoutineE0_loadEnvelope:
	ld (ix+Voice.envelopeControl), $80 ; Enable envelope
	ld (ix+Voice.envelopeLevel), $FF ; Reset to fully off
	push de
    ; Copy 5 bytes to ix+32 = envelope parameters
    push ix
    pop hl
    ld b, $00
    ld c, Voice.EnvelopeAttackRate
    add hl, bc
    ex de, hl
    ldi
    ldi
    ldi
    ldi
    ldi
	pop de
	inc de ; Skip the read bytes (4, 5th done later)
	inc de
	inc de
	inc de
	ret

; Helper, currently only reached if called manually/externally.
; Stores 0 in envelopeBaseFlags for A == 0, otherwise stores bit 3.
_LABEL_69C7_SetEnvelopeBaseFlagsFromA:
	or a
	jr z, _LABEL_69CC_StoreEnvelopeBaseFlags
	ld a, $08
_LABEL_69CC_StoreEnvelopeBaseFlags:
	ld (ix+Voice.envelopeBaseFlags), a
	ret

; $FC dummy
; Consumes one parameter byte and otherwise does nothing.
_LABEL_69D0_SoundRoutineFC_consumeByte:
	ret

; $EF/$F1 invalid
; These command table entries jump into data, so they should never appear in a
; valid stream.
_LABEL_69D1_SoundRoutineEF_invalid:
.db $02, $01, $00, $01, $02, $02, $03, $03, $04, $04, $81, $05, $02, $00, $00, $01
.db $01, $02, $02, $02, $02, $03, $03, $03, $03, $04, $04, $04, $04, $05, $05, $05
.db $05, $06, $06, $06, $06, $07, $07, $07, $08, $81

_DATA_69FB_MusicPriorities:
.dsb 15, $78 ; All the same!
.db $48, $50, $40, $70, $60, $30, $60, $60, $80, $80, $80, $80, $80, $80, $80, $80
.db $70, $80, $80, $80, $80, $80, $70, $70, $70

; Byte per music for speed control
; 4 for in-game plus (unused?) Boy Wonder
; 0 for the rest
_DATA_6A23_MusicStartingSpeeds:
	.db $00, $00, $04, $04, $00, $04, $04

; Word per music
_DATA_6A2A_MusicDataPointers:
.dw Song81_6A5A, Song82_6B81, $6BD6, $7079, $7182, $71FE, $76E0, Song81_6A5A, Song81_6A5A, Song81_6A5A, Song81_6A5A, Song81_6A5A, Song81_6A5A, Song81_6A5A, Song81_6A5A

_DATA_6a48_SFXDataPointers:
.dw $7E76, $7EBA, $7EDE, $7F06, $7F34, $7F5C, $7F6C, $7F8E, $7E76

Song81_6A5A:
.db 3 ; channels
  ChannelHeader $80, PSG0, $03, MusicData_6a76, -24, $00, 6, 2
  ChannelHeader $80, PSG1, $03, MusicData_6acf, -24, $00, 6, 4
  ChannelHeader $80, PSG2, $03, MusicData_6b2a, -24, $00, 6, 4
; followed by
MusicData_6a76:

MusicData_6acf:

MusicData_6b2a:

Song82_6B81:
.db 3 ; channels
  ChannelHeader $80, PSG0, $03, MusicData_6b9d, -24, $00, 6, 2
  ChannelHeader $80, PSG1, $03, MusicData_6bb0, -24, $00, 6, 2
  ChannelHeader $80, PSG2, $03, MusicData_6bc3, -24, $00, 6, 2

MusicData_6b9d:

MusicData_6bb0:

MusicData_6bc3:

  
.BANK 1 SLOT 1
.ORG $0000

; Data from 7FF0 to 7FF7 (8 bytes)
.db "TMR SEGA"

; Data from 7FF8 to 7FF8 (1 bytes)
_DATA_7FF8_:
.db $01

; Data from 7FF9 to 7FFF (7 bytes)
_DATA_7FF9_:
.db $00, $00, $00, $01, $22, $00, $6C

