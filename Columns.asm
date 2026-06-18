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
.define VoiceFlag5 5 ; bit 5 = disable vibrato/detune?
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
vibratoControl        db  ; +6 0 -> no vibrato, $80 -> use vibrato data from vibratoDataPtr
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
vibratoDelayFrames  db  ; +20 Frames before vibrato starts
vibratoFramesPerStep  db  ; +21 Counts modulation frames before vibratoDelta is advanced
vibratoDeltaStep    db  ; +22 Signed amount added to vibratoDelta when vibratoFramesPerStep expires
vibratoDirectionChangeFrames db  ; +23 Counts frames before vibratoDeltaStep is negated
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
_RAM_DD02_SpeedControlValue db ; Accessed from the game to speed up music. A one-frame delay is inserted every n frames, so lower values = slower music.
_RAM_DD03_SoundTrigger db ; Values >=$80 will trigger music
_RAM_DD04_SoundTriggerCandidates dsb 3 ; Values >=$80 written here will be written to _RAM_DD03_SoundTrigger according to their priority.
.ende

.enum $DD07 export
_RAM_DD07_ConditionalJumpControlBackup db ; Backup of following byte, if the music data asks for it. Never used
_RAM_DD08_ConditionalJumpControl db ; Conditional jumps take the first target when non-zero, second when zero
_RAM_DD09_GlobalTranspose db ; Tone offset that _LABEL_6897_SoundRoutineE2_getGlobalTranspose will set
_RAM_DD0A_StereoMask db ; GG stereo register value 
_RAM_DD0B_HighestPriority db ; Used when resolving priorities in _RAM_DD04_SoundTriggerCandidates
.ende

.enum $DD0E export
_RAM_DD0E_FadeOutControl1  ; State control for fade out
_RAM_DD0F_FadeOutControl2 db
_RAM_DD10_MuteAfterFrames db ; Control to stop sound with a delay? Unused
_RAM_DD11_SpecialAttenuation db ; Control for tracks using this feature, affects channel volume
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

.bank 0 slot 0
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
  ; Process three bytes from _RAM_DD04_SoundTriggerCandidates
	ld de, _RAM_DD04_SoundTriggerCandidates
	call +
	call +
+:
	ld a, (de)
	and $7F
	jr z, ++
  ; Value is not $00 or $80
	dec a
	ld hl, _DATA_69FB_MusicAndSFXPriorities ; Maps indices to priorities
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
	ld hl, _DATA_6a48_SFXDataPointers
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

_LABEL_64A7_resetVibrato:
  ; If vibrato is not enabled, do nothing
	bit 7, (ix+Voice.vibratoControl)
	ret z
  ; If the hold bit is set, do nothing
	bit VoiceFlagHoldEnvelope, (ix+Voice.flags)
	ret nz
  ; Load data pointer
	ld e, (ix+Voice.vibratoDataPtr+0)
	ld d, (ix+Voice.vibratoDataPtr+1)
  ; Copy first three bytes to vibratoDelayFrames..vibratoDeltaStep
	push ix
	pop hl
	ld b, $00
	ld c, Voice.vibratoDelayFrames ; +20
	add hl, bc
	ex de, hl
	ldi ; Read three bytes from ptr to 20..22
	ldi
	ldi
	ld a, (hl) ; Fourth byte is divided by 2, so the first time we only go halfway -> the triangle is centred on the true frequency
	srl a
	ld (de), a ; Then loaded to vibratoDirectionChangeFrames
  ; reset vibratoDelta to 0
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

; How vibrato works:
; 1. There is no effect for vibratoDelayFrames frames.
; 2. After that, the tone is stepped up (or down) by vibratoDeltaStep every vibratoFramesPerStep frames
; 3. Every vibratoDirectionChangeFrames, vibratoDeltaStep is negated, so the direction changes
; It is required that vibratoDirectionChangeFrames is a multiple of vibratoFramesPerStep.
; The first "phase" has half the usual length, so that the triangle modulation is centred on the base frequency.
; Example:
; 16, 3, 1, 6
; -> wait 16 frames
; -> then move up by 3 every frame for 6/3 frames
; -> then move down by 3 every frame for 6 frames
; -> then move up by 3 every frame for 6 frames
; -> repeat last two
;                   /╲          /╲
;                  ╱  ╲        ╱  ╲
; ________________╱    ╲      ╱    ╲      ╱
;                       ╲    ╱      ╲    ╱
;                        ╲  ╱        ╲  ╱
;                         ╲╱          ╲╱

_LABEL_64EF_GetPSGTone:
	ld l, (ix+Voice.psgTone+0) ; +11
	ld h, (ix+Voice.psgTone+1) ; +12
	ld a, (ix+Voice.vibratoControl)
	or a
	ret z ; If no vibrato, we are done
  ; Decrement the delay counter until it is 0
	dec (ix+Voice.vibratoDelayFrames)
	ret nz
  ; Then increment it again so it will keep hitting 0 from now on
	inc (ix+Voice.vibratoDelayFrames)
	push hl ; Save PSG value while we compute the delta
    ; Read the current delta
    ld l, (ix+Voice.vibratoDelta+0) ; Read a word from here
    ld h, (ix+Voice.vibratoDelta+1)
    ; We update it every vibratoFramesPerStep frames
    dec (ix+Voice.vibratoFramesPerStep)
    jr nz, +
    ; Then we get the data pointer into iy
    ld e, (ix+Voice.vibratoDataPtr+0)
    ld d, (ix+Voice.vibratoDataPtr+1)
    push de
    pop iy
    ; ...so we can read the reset value for that counter
    ld a, (iy+1)
    ld (ix+Voice.vibratoFramesPerStep), a
    ; Now apply the step. Load it to C
    ld a, (ix+Voice.vibratoDeltaStep)
    ld c, a
    ; Sign extend through B
    and $80
    rlca
    neg
    ld b, a
    ; Add it on and save it for next time
    add hl, bc
    ld (ix+Voice.vibratoDelta+0), l
    ld (ix+Voice.vibratoDelta+1), h
+:pop bc
  ; Add it on
	add hl, bc
  ; Now check how many times we've stepped
	dec (ix+Voice.vibratoDirectionChangeFrames)
	ret nz
  ; If that hit 0, we reload the counter and negate the step.
  ; Note that iy is not always correct here - but it is when  vibratoDirectionChangeFrames is a multiple of vibratoFramesPerStep. vibratoFramesPerStep is usually 1 anyway.
	ld a, (iy+3)
	ld (ix+Voice.vibratoDirectionChangeFrames), a
	ld a, (ix+Voice.vibratoDeltaStep)
	neg
	ld (ix+Voice.vibratoDeltaStep), a
	ret

; How envelopes work:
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
; ╲                    /
;  ╲                  /
;   ╲                / Release
;    ╲      ________/
;     ╲    / Sustain
;      ╲  /
;       ╲/ Decay
; Attack 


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
	bit VoiceFlag6, (ix+Voice.flags)
	jr nz, +
	res VoiceFlag5, (ix+Voice.flags)
+:
  ; reset key off delay
	ld a, (ix+Voice.keyOffDelay)
	ld (ix+Voice.keyOffCounter), a
  ; zero vibrato hold counter
	xor a
	ld (ix+Voice.vibratoFramesPerStep), a
	bit EnvelopeActiveFlag, (ix+Voice.envelopeControl)
	ret nz
	ld (ix+Voice.envelopeLevel), a
	ret

_LABEL_666B_Value80:
	call _LABEL_65DF_MessWith29
	jr _LABEL_662B_

_LABEL_6670_RawTonesMode:
  ; We are in "raw PSG" mode
  ; Each data is 3 bytes:
  ; $xx $yy $tt
  ; If $xxyy = 0:
  ;   Set PSG tone to 0
  ; Else:
  ;   Set PSG tone to $xxyy + 
  ; Then:
  ;   Wait t frames
	ld h, a ; Continue reading to hl + toneOffset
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
    ld (_RAM_DD0A_StereoMask), a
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
.dw $0356 ; $81 = C3 +2.3 ; Can't actually be used?
.dw $0326 ; $82 = C♯3 +2.4
.dw $02F9 ; $83 = D3 +1.9
.dw $02CE ; $84 = D♯3 +2.6
.dw $02A5 ; $85 = E3 +4.4
.dw $0280 ; $86 = F3 +1.7
.dw $025C ; $87 = F♯3 +1.9
.dw $023A ; $88 = G3 +2.2
.dw $021A ; $89 = G♯3 +2.2
.dw $01FB ; $8a = A3 +5.0
.dw $01DF ; $8b = A♯3 +3.3
.dw $01C4 ; $8c = B3 +3.8
.dw $01AB ; $8d = C4 +2.3
.dw $0193 ; $8e = C♯4 +2.4
.dw $017D ; $8f = D4 -0.4
.dw $0167 ; $90 = D♯4 +2.6
.dw $0153 ; $91 = E4 +1.8
.dw $0140 ; $92 = F4 +1.7
.dw $012E ; $93 = F♯4 +1.9
.dw $011D ; $94 = G4 +2.2
.dw $010D ; $95 = G♯4 +2.2
.dw $00FE ; $96 = A4 +1.6
.dw $00EF ; $97 = A♯4 +6.9
.dw $00E2 ; $98 = B4 +3.8
.dw $00D6 ; $99 = C4 -1.8
.dw $00C9 ; $9a = C♯5 +6.7
.dw $00BE ; $9b = D5 +4.2
.dw $00B4 ; $9c = D♯5 -2.2
.dw $00A9 ; $9d = E5 +6.9
.dw $00A0 ; $9e = F5 +1.7
.dw $0097 ; $9f = F♯5 +1.9
.dw $008F ; $a0 = G5 -3.9
.dw $0087 ; $a1 = G♯5 -4.2
.dw $007F ; $a2 = A5 +1.6
.dw $0078 ; $a3 = A♯5 -0.3
.dw $0071 ; $a4 = B5 +3.8
.dw $006B ; $a5 = C5 -1.8
.dw $0065 ; $a6 = C♯6 -1.9
.dw $005F ; $a7 = D6 +4.2
.dw $005A ; $a8 = D♯6 -2.2
.dw $0055 ; $a9 = E6 -3.3
.dw $0050 ; $aa = F6 +1.7
.dw $004B ; $ab = F♯6 +13.4
.dw $0047 ; $ac = G6 +8.3
.dw $0043 ; $ad = G♯6 +8.7
.dw $0040 ; $ae = A6 -12.0
.dw $003C ; $af = A♯6 -0.3
.dw $0039 ; $b0 = B6 -11.5
.dw $0036 ; $b1 = C6 -17.9
.dw $0033 ; $b2 = C♯7 -18.9
.dw $0030 ; $b3 = D7 -14.0
.dw $002D ; $b4 = D♯7 -2.2
.dw $002B ; $b5 = E7 -23.5
.dw $0028 ; $b6 = F7 +1.7
.dw $0026 ; $b7 = F♯7 -9.5
.dw $0024 ; $b8 = G7 -15.9
.dw $0022 ; $b9 = G♯7 -17.0
.dw $0020 ; $ba = A7 -12.0
.dw $001F ; $bb = A7 +42.9
.dw $001D ; $bc = B7 -41.6
.dw $001B ; $bd = C7 -17.9
.dw $001A ; $be = C8 +47.5
.dw $0018 ; $bf = D8 -14.0
.dw $0017 ; $c0 = D♯8 -40.3
.dw $0016 ; $c1 = D♯8 +36.7
.dw $0015 ; $c2 = E8 +17.2
.dw $0013 ; $c3 = F♯8 -9.5
.dw $0012 ; $c4 = G8 -15.9
.dw $0011 ; $c5 = G♯8 -17.0
.dw $0000 ; $c6 = Not a note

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
	call _LABEL_64A7_resetVibrato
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
	jr z, +++
++:
	call _LABEL_64EF_GetPSGTone ; with vibrato applied
	bit VoiceFlagOverridden, (ix+Voice.flags)
	ret nz
	bit VoiceFlag6, (ix+Voice.flags)
	ret nz
	bit VoiceFlag5, (ix+Voice.flags)
	jr nz, +++
  ; Apply detune
  ; Extend detune to 16 bits
	ld d, $00
	ld a, (ix+Voice.detune)
	or a
	jp p, +
	dec d
+:ld e, a
  ; Add to tone value
	add hl, de
	ld a, (ix+Voice.commandHighBits)
	cp PSG3 ; $E0
	jr nz, +
  ; If ch3, change to ch2
	ld a, PSG2 ; $C0
+:ld c, a
  ; And emit the tone value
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
+++:
  ; Get the attenuation level from the envelope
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
.dw _LABEL_6897_SoundRoutineE2_getGlobalTranspose ; $e2()
.dw _LABEL_689F_SoundRoutineE3_conditionalJumpWithBackup ; $e3(ptrIfZero, ptrIfNonZero)
.dw _LABEL_69A4_SoundRoutineE4_consumeByte ; $e4(dummy) (unused)
.dw _LABEL_6855_SoundRoutineE5_setSpecialAttenuation ; $e5(mode)
.dw _LABEL_68AF_SoundRoutineE6_addAttenuation ; $e6(delta)
.dw _LABEL_699A_SoundRoutineE7_holdEnvelope ; $e7()
.dw _LABEL_6982_SoundRoutineE8_setKeyOffDelay ; $e8(delay) (unused)
.dw _LABEL_69A5_SoundRoutineE0_loadEnvelope ; $e9 = e0 (unused)
.dw _LABEL_69A4_SoundRoutineE4_consumeByte ; $ea(dummy) (unused)
.dw _LABEL_69A4_SoundRoutineE4_consumeByte ; $eb(dummy) (unused)
.dw _LABEL_69A4_SoundRoutineE4_consumeByte ; $ec(dummy) (unused)
.dw _LABEL_69A4_SoundRoutineE4_consumeByte ; $ed(dummy) (unused)
.dw _LABEL_69A4_SoundRoutineE4_consumeByte ; $ee(dummy) (unused)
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
; Sets this voice's attenuation from _RAM_DD11_SpecialAttenuation
; mode == 0 -> use (_RAM_DD11_SpecialAttenuation)
; mode != 0 -> use 5 - (_RAM_DD11_SpecialAttenuation)
_LABEL_6855_SoundRoutineE5_setSpecialAttenuation:
	ld hl, _RAM_DD11_SpecialAttenuation
	or a
	ld a, (hl)
	jr z, +
	neg
	add a, 5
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
	ld hl, _RAM_DD0A_StereoMask
	ld a, (hl)
	or b
	and c
	ld (hl), a
	ret z
	out (Port_Stereo), a
	ret

; $E2
; Resets the voice tone offset from the global tone offset byte. No parameter.
; This is used to allow the game to adjust the music pitch,
; but it only takes effect when the music reaches this control byte.
_LABEL_6897_SoundRoutineE2_getGlobalTranspose:
	ld a, (_RAM_DD09_GlobalTranspose)
	ld (ix+Voice.toneOffset), a ; +5
	dec de
	ret

; $E3 ptrIfZero, ptrIfNonZero
; Latches DD08 into DD07, then uses the same conditional jump logic as $FE.
_LABEL_689F_SoundRoutineE3_conditionalJumpWithBackup:
	ld a, (_RAM_DD08_ConditionalJumpControl)
	ld (_RAM_DD07_ConditionalJumpControlBackup), a ; Never used
  ; Fall through
  
; $FE ptrIfZero, ptrIfNonZero
; Jumps to the first pointer if DD08 is zero, otherwise to the second pointer.
_LABEL_68A5_SoundRoutineFE_conditionalJump:
	ld a, (_RAM_DD08_ConditionalJumpControl)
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

+:set VoiceFlag6, (ix+Voice.flags)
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
	bit VoiceFlag6, (ix+Voice.flags) ; flag
	jr nz, +
	ld hl, MusicChannels.3.flags ; flags
	res VoiceFlagOverridden, (hl)
	res VoiceFlag6, (hl)
	set VoiceFlagStop, (hl)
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
; No idea what this data is :)
; Looks like a manual envelope?
.db $02, $01, $00, $01, $02, $02, $03, $03, $04, $04, $81, $05, $02, $00, $00, $01
.db $01, $02, $02, $02, $02, $03, $03, $03, $03, $04, $04, $04, $04, $05, $05, $05
.db $05, $06, $06, $06, $06, $07, $07, $07, $08, $81

_DATA_69FB_MusicAndSFXPriorities:
.dsb 15, $78 ; All the same for music $81..$8f
; Actual SFX
.db $48, $50, $40, $70, $60, $30, $60
; SFX 90 at different priorities
.db $60, $80
; No SFX here, unused data
.db $80, $80, $80, $80, $80, $80, $80, $70, $80, $80, $80, $80, $80, $70, $70, $70

; Byte per music for speed control
; 4 for in-game plus (unused?) Boy Wonder
; 0 for the rest
; No data for music $88+
_DATA_6A23_MusicStartingSpeeds:
	.db $00, $00, $04, $04, $00, $04, $04

; Word per music
_DATA_6A2A_MusicDataPointers:
.dw Song81_6A5A, Song82_6B81, Song83_6BD6, Song84_7079
.dw Song85_7182, Song86_71FE, Song87_76E0
; Higher indices point at the $81 data, but are missing data above
.dsw 8, Song81_6A5A

_DATA_6a48_SFXDataPointers:
.dw SFX90_7E76, SFX91_7EBA, SFX92_7EDE, SFX93_7F06
.dw SFX94_7F34, SFX95_7F5C, SFX96_7F6C, SFX90_7F8E
.dw SFX90_7E76

Song81_6A5A:
.db 3 ; channels
  ChannelHeader $80, PSG0, 3, MusicData_6a76, -24, $00, 6, 2
  ChannelHeader $80, PSG1, 3, MusicData_6acf, -24, $00, 6, 4
  ChannelHeader $80, PSG2, 3, MusicData_6b2a, -24, $00, 6, 4

MusicData_6a76:
  SoundSetVibrato(16, 1, 1, 6) ; Delay, delta, delta frames, flip frames
  SoundEnvelope(64, 4, 64, 1, 8) ; Attack rate, decay rate, sustain level, sustain rate, release rate
.db 🎵A7, 6, 6, 6, 🎵E7, 3, 🎵F♯7, 🎵G7, 12, 3, 🎵F♯7, 🎵E7, 🎵D7, 🎵C♯7, 6, 6, 6, 3, 🎵D7, 🎵E7, 12
  SoundKeyUp()
.db 🎵F♯7, 6, 6, 6, 3, 🎵G7, 🎵A7, 12, 🎵A7, 3, 🎵A7, 🎵G7, 🎵F♯7, 🎵E7, 12, 🎵A7, 🎵F♯7, 24, 🎵G7, 6, 6, 3, 🎵F♯7, 🎵E7, 🎵A7, 🎵F♯7, 12, 🎵D7, 🎵C♯7, 6, 6, 6, 3, 🎵D7, 🎵E7, 12, 🎵G7, 6, 🎵F♯7, 🎵E7, 12, 🎵A7, 🎵F♯7, 🎵G7, 3, 🎵F♯7, 🎵E7, 🎵D7, 🎵C♯7, 18, 🎵D7, 6, 24
  SoundJump(MusicData_6a81)
; data ends at $6ace

MusicData_6acf:
  SoundSetVibrato(16, 3, 1, 6) ; Delay, delta, delta frames, flip frames
  SoundEnvelope(64, 4, 96, 2, 16) ; Attack rate, decay rate, sustain level, sustain rate, release rate
.db 🎵C♯7, 3, 3, 🎵A6, 6, 🎵E6, 🎵A6, 🎵B6, 3, 3, 🎵G6, 6, 🎵D6, 🎵G6
  SoundSustain()
.db 6, 🎵A6, 3, 6, 🎵C♯7, 3, 🎵A6, 6, 🎵B6, 🎵G6, 🎵E6, 12
  SoundSustain()
.db 6, 🎵F♯6, 3, 6, 🎵D6, 3, 🎵F♯6, 6, 🎵A6, 🎵A6, 🎵F♯6, 🎵D6, 🎵A6, 12, 🎵E6, 🎵D6, 24, 🎵B6, 6, 6, 🎵G6, 🎵B6, 🎵A6, 12, 🎵F♯6, 6, 🎵A6, 🎵E6, 🎵F♯6, 🎵G6, 🎵A6, 🎵C♯6, 24, 🎵E6, 12, 🎵A6, 6, 🎵E6, 🎵F♯6, 12, 🎵D6, 6, 🎵F♯6, 🎵A6, 🎵E6, 🎵A6, 🎵E6, 🎵D6, 24
  SoundJump(MusicData_6ada)
; data ends at $6b29

MusicData_6b2a:
  SoundSetVibrato(16, 3, 1, 6) ; Delay, delta, delta frames, flip frames
  SoundEnvelope(64, 4, 64, 5, 16) ; Attack rate, decay rate, sustain level, sustain rate, release rate
.db 🎵E7, 3, 9, 🎵C♯7, 6, 🎵E7, 🎵D7, 3, 9, 🎵B6, 6, 🎵D7
  SoundSustain()
.db 6, 🎵E7, 3, 6, 🎵F♯7, 3, 🎵E7, 6
  SoundKeyUp()
.db 12, 🎵A6, 🎵D7, 6, 6, 6, 3, 🎵E7, 🎵F♯7, 12, 🎵G7, 3, 🎵F♯7, 🎵E7, 🎵D7, 🎵C♯7, 12, 12, 🎵A6, 24, 🎵B7, 6, 6, 3, 🎵A7, 🎵B7, 🎵C8, 🎵D8, 12, 🎵A7, 🎵E7, 6, 🎵A7, 🎵G7, 🎵B7, 🎵A7, 24, 12, 🎵B7, 6, 🎵C8, 🎵D8, 12, 🎵C8, 6, 🎵B7, 🎵A7, 18, 🎵F♯7, 6, 24
  SoundJump(MusicData_6b35)
; data ends at $6b80


Song82_6B81:
.db 3 ; channels
  ChannelHeader $80, PSG0, 3, MusicData_6b9d, -24, $00, 6, 2
  ChannelHeader $80, PSG1, 3, MusicData_6bb0, -24, $00, 6, 2
  ChannelHeader $80, PSG2, 3, MusicData_6bc3, -24, $00, 6, 2

MusicData_6b9d:
  SoundEnvelope(224, 30, 32, 2, 16) ; Attack rate, decay rate, sustain level, sustain rate, release rate
.db 🎵A6, 4, 🎵G6, 🎵A6, 🎵E7, 24, 🎵G7, 12, 🎵F♯7, 🎵D7, 🎵E7, 48
  SoundEnd
; data ends at $6baf

MusicData_6bb0:
  SoundEnvelope(224, 30, 32, 2, 16) ; Attack rate, decay rate, sustain level, sustain rate, release rate
.db 🎵E6, 4, 🎵D6, 🎵E6, 🎵A6, 24, 🎵D7, 12, 12, 🎵A6, 🎵C♯7, 48
  SoundEnd
; data ends at $6bc2

MusicData_6bc3:
  SoundEnvelope(224, 30, 32, 2, 16) ; Attack rate, decay rate, sustain level, sustain rate, release rate
.db 🎵C♯7, 4, 🎵B6, 🎵C♯7, 🎵C♯7, 24, 🎵B6, 12, 🎵A6, 🎵F♯6, 🎵A6, 48
  SoundEnd
; data ends at $6bd5


Song83_6BD6:
.db 3 ; channels
  ChannelHeader $80, PSG0, 2, MusicData_6bf2, -36, $00, 5, 2
  ChannelHeader $80, PSG1, 2, MusicData_6e01, -24, $00, 11, 3
  ChannelHeader $80, PSG2, 2, MusicData_6fa5, -24, $00, 8, 3

MusicData_6bf2:
  SoundEnvelope(96, 8, 50, 8, 7) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(10, 3, 1, 6) ; Delay, delta, delta frames, flip frames
  SoundCall(MusicData_6d06)
.db 🎵D7, 🎵A7, 🎵E7, 🎵C7, 🎵E7, 🎵B7, 🎵E7, 🎵G7, 🎵E7, 🎵G♯7, 🎵E7, 🎵B7, 🎵E7, 🎵D8, 🎵E7, 🎵C7, 🎵B7, 🎵G7, 🎵D7, 🎵G7, 🎵A7, 🎵B7, 🎵A7, 🎵G7, 🎵A7, 🎵F♯7, 🎵G7, 🎵A7, 🎵F♯7, 🎵D7, 🎵E7, 🎵F♯7, 🎵D7, 🎵A7, 🎵E7, 🎵A7, 🎵C7, 🎵B7, 🎵G♯7, 🎵D8, 🎵B7, 🎵D8, 🎵B7, 🎵G♯7, 🎵E7, 🎵G♯7, 🎵B7, 🎵D8, 🎵B7, 🎵G7, 🎵A7, 🎵B7, 🎵E7, 🎵A7, 🎵B7, 🎵C7, 🎵A7, 🎵F♯7, 🎵G7, 🎵A7, 🎵D7, 🎵B7, 🎵A7, 🎵G7, 🎵A7, 🎵G7, 48
  SoundJumpConditional1(MusicData_6c48, MusicData_6cf2)
; data ends at $6c47

MusicData_6c48:
.db 🎵B7, 6, 🎵C7, 🎵D8, 🎵G♯7, 🎵A7, 🎵B7, 🎵C7, 🎵F♯7, 🎵B7, 🎵G7, 🎵E7, 🎵A7, 🎵G7, 12, 🎵F♯7, 🎵E7, 6, 🎵A7, 🎵F♯7, 🎵D7, 🎵E7, 🎵A7, 🎵F♯7, 🎵D7, 🎵B7, 🎵G7, 🎵A7, 🎵G7, 🎵F♯7, 24, 🎵B7, 6, 🎵C7, 🎵D8, 🎵G♯7, 🎵A7, 🎵B7, 🎵C7, 🎵F♯7, 🎵G7, 🎵B7, 🎵A7, 🎵G7, 🎵F♯7, 🎵A7, 🎵G7, 🎵F♯7, 🎵E7, 🎵A7, 🎵F♯7, 🎵D7, 🎵E7, 🎵A7, 🎵F♯7, 🎵D7, 🎵E7, 🎵A7, 🎵F♯7, 🎵D7, 🎵E7, 24, 🎵A7, 6, 🎵B7, 🎵C7, 🎵F7, 42
  SoundKeyUp()
.db 12, 🎵G7, 12, 🎵F7, 🎵E7, 48
  SoundSustain()
.db 48
  SoundChangeVolume(-1)
.db 🎵A7, 6, 🎵B7, 🎵C7, 🎵F7, 24
  SoundKeyUp()
.db 6, 🎵D8, 12, 🎵C7, 🎵B7, 24
  SoundSustain()
.db 48
  SoundChangeVolume(+1)
.db 🎵D♯8, 6, 🎵C7, 🎵D8, 🎵B7, 🎵C7, 🎵A7, 🎵G♯7, 🎵A7, 🎵B7, 48, 🎵G♯7, 6, 🎵A7, 🎵B7, 🎵G♯7, 🎵A7, 🎵B7, 🎵G♯7, 🎵A7, 🎵A7, 🎵B7, 🎵C7, 🎵A7, 🎵B7, 🎵C7, 🎵A7, 🎵B7, 🎵B7, 🎵C7, 🎵D8, 🎵B7, 🎵C7, 🎵D8, 🎵B7, 🎵C7, 🎵D8, 🎵D♯8, 🎵C7, 🎵D8, 🎵B7, 🎵C7, 🎵A7, 🎵B7, 🎵G♯7, 🎵A7, 🎵B7, 🎵G♯7, 🎵A7, 🎵B7, 🎵G♯7, 🎵A7, 🎵A7, 🎵B7, 🎵C7, 🎵A7, 🎵B7, 🎵C7, 🎵A7, 🎵B7, 🎵D♯8, 🎵C7, 🎵D8, 🎵B7, 🎵G♯7, 18, 🎵A7, 6, 48
  SoundJumpConditional1(MusicData_6bfd, MusicData_6cf2)
; data ends at $6cf1

MusicData_6cf2:
  SoundChangeVolume(+1)
  SoundCall(MusicData_6d47)
.db 🎵A7
  SoundChangeVolume(-1)
  SoundJumpConditional1(MusicData_6cff, MusicData_6cf2)
; data ends at $6cfe

MusicData_6cff:
  SoundCall(MusicData_6dd8)
.db 24
  SoundJump(MusicData_6bf2)
; data ends at $6d05

MusicData_6d06:
.db 🎵A7, 6, 🎵E7, 🎵C7, 🎵E7, 🎵B7, 🎵E7, 🎵A7, 🎵E7, 🎵G♯7, 🎵E7, 🎵B7, 🎵E7, 🎵A7, 🎵E7, 🎵G♯7, 🎵E7, 🎵G7, 🎵D7, 🎵B7, 🎵D7, 🎵A7, 🎵D7, 🎵G7, 🎵D7, 🎵F♯7, 🎵D7, 🎵G7, 🎵D7, 🎵A7, 🎵D7, 🎵G7, 🎵D7, 🎵A7, 🎵E7, 🎵C7, 🎵E7, 🎵B7, 🎵E7, 🎵A7, 🎵E7, 🎵D8, 🎵E7, 🎵B7, 🎵E7, 🎵G♯7, 🎵E7, 🎵B7, 🎵E7, 🎵G7, 🎵D7, 🎵B7, 🎵D7, 🎵A7, 🎵D7, 🎵C7, 🎵D7, 🎵B7, 🎵D7, 🎵G7, 🎵D7, 🎵F♯7, 🎵D7, 🎵G7
  SoundReturn
; data ends at $6d46

MusicData_6d47:
.db 🎵D♯8, 4, 🎵C7, 🎵A7, 🎵D♯8, 🎵C7, 🎵A7, 🎵D♯8, 🎵C7, 🎵A7, 🎵D♯8, 🎵C7, 🎵A7, 🎵D8, 🎵B7, 🎵G7, 🎵D8, 🎵B7, 🎵G7, 🎵D8, 🎵B7, 🎵G7, 🎵D8, 🎵B7, 🎵G7, 🎵C7, 🎵A7, 🎵F7, 🎵C7, 🎵A7, 🎵F7, 🎵B7, 🎵G7, 🎵E7, 🎵E7, 🎵G7, 🎵B7, 🎵D7, 🎵F7, 🎵A7, 🎵C7, 🎵A7, 🎵C7, 🎵E7, 🎵A7, 🎵C7, 🎵D♯8, 🎵C7, 🎵A7, 🎵D♯8, 🎵C7, 🎵A7, 🎵D♯8, 🎵C7, 🎵A7, 🎵D♯8, 🎵C7, 🎵A7, 🎵D♯8, 🎵C7, 🎵A7, 🎵D8, 🎵B7, 🎵G7, 🎵D8, 🎵B7, 🎵G7, 🎵D8, 🎵B7, 🎵G7, 🎵D8, 🎵B7, 🎵G7, 🎵F7, 🎵A7, 🎵C7, 🎵D♯8, 🎵D8, 🎵C7, 🎵B7, 🎵C7, 🎵B7, 🎵A7, 🎵B7, 🎵C7, 🎵B7, 🎵C7, 🎵D8, 🎵D♯8, 🎵D8, 🎵C7, 🎵B7, 🎵C7, 🎵B7, 🎵A7, 🎵G7, 🎵F7, 🎵E7, 🎵G7, 🎵B7, 🎵E7, 🎵G7, 🎵B7, 🎵E7, 🎵G7, 🎵B7, 🎵E7, 🎵G7, 🎵B7, 🎵D7, 🎵F♯7, 🎵A7, 🎵D7, 🎵F♯7, 🎵A7, 🎵D7, 🎵F♯7, 🎵A7, 🎵D7, 🎵F♯7, 🎵A7, 🎵F♯7, 🎵A7, 🎵C7, 🎵F♯7, 🎵A7, 🎵C7, 🎵F♯7, 🎵A7, 🎵C7, 🎵F♯7, 🎵A7, 🎵C7, 🎵E7, 🎵G7, 🎵B7, 🎵E7, 🎵G7, 🎵B7, 🎵E7, 🎵G7, 🎵B7, 🎵C7, 🎵B7
  SoundReturn
; data ends at $6dd7

MusicData_6dd8:
.db 🎵D♯8, 🎵C7, 🎵A7, 🎵D♯8, 🎵C7, 🎵A7, 🎵D♯8, 🎵C7, 🎵A7, 🎵D♯8, 🎵C7, 🎵A7, 🎵D8, 🎵B7, 🎵G7, 🎵D8, 🎵B7, 🎵G7, 🎵D8, 🎵B7, 🎵G7, 🎵D8, 🎵B7, 🎵G7, 🎵A7, 🎵F7, 🎵A7, 🎵C7, 🎵A7, 🎵C7, 🎵D8, 🎵C7, 🎵B7, 🎵A7, 🎵B7, 🎵A7, 🎵G♯7, 18, 🎵A7, 6
  SoundReturn
; data ends at $6e00

MusicData_6e01:
  SoundEnvelope(224, 4, 32, 8, 7) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(8, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundKeyUp()
.db 48
  SoundKeyUp()
  SoundKeyUp()
  SoundKeyUp()
.db 🎵A6, 12, 🎵E6, 🎵A6, 🎵C6, 🎵B6, 🎵G♯6, 🎵E6, 🎵G♯6, 🎵G6, 🎵B6, 🎵D7, 🎵G6, 🎵B6, 🎵D6, 🎵F♯6, 🎵B6, 🎵A6, 6, 🎵E6, 🎵A6, 🎵B6, 🎵C6, 🎵B6, 🎵A6, 🎵E6, 🎵B6, 🎵A6, 🎵G♯6, 🎵A6, 🎵G♯6, 🎵E6, 🎵D6, 🎵E6, 🎵D7, 🎵F♯7, 🎵D7, 🎵C6, 🎵B6, 🎵A6, 🎵B6, 🎵D7, 🎵A6, 🎵B6, 🎵C6, 🎵A6, 🎵F♯6, 🎵G6, 🎵A6, 🎵F♯6, 🎵A6, 24, 🎵B6, 🎵E6, 🎵G♯6, 🎵G6, 12, 🎵E6, 🎵C6, 🎵A6, 🎵F♯6, 6, 🎵D6, 🎵A6, 🎵F♯6, 🎵B6, 🎵G6, 🎵D6, 🎵G6, 🎵B6, 48
  SoundJumpConditional2(MusicData_6e5d, MusicData_6ee1)
; data ends at $6e5c

MusicData_6e5d:
  SoundKeyUp()
.db 48, 🎵G6, 6, 🎵B6, 🎵G6, 🎵E6, 🎵D6, 12, 12, 🎵A6, 🎵D6, 🎵A6, 🎵D6, 🎵G6, 🎵A6, 🎵A6, 24, 🎵E6, 6, 🎵G♯6, 🎵B6, 🎵E6, 🎵A6, 🎵F♯6, 🎵D6, 🎵F♯6, 🎵E6, 🎵B6, 🎵G6, 🎵E6, 🎵D6, 🎵A6, 🎵F♯6, 🎵D6, 🎵A6, 12, 🎵D6, 🎵A6, 🎵D6, 🎵A6, 🎵D6, 🎵A6, 24, 18, 🎵F6, 42
  SoundKeyUp()
.db 12, 🎵C5, 12, 🎵A♯5, 🎵A5, 48
  SoundSustain()
.db 48, 🎵A6, 12, 6, 🎵F6, 24
  SoundKeyUp()
.db 6
  SoundChangeVolume(-1)
.db 🎵F6, 12, 🎵E6, 🎵G6, 24
  SoundSustain()
.db 48
  SoundChangeVolume(+1)
.db 🎵A6, 12, 🎵G6, 🎵F6, 🎵E6, 🎵E6, 48, 36, 6, 🎵C5, 🎵F6, 36, 6, 🎵D6
  SoundSetVibrato(20, 1, 4, 8) ; Delay, delta, delta frames, flip frames
.db 🎵G6, 36, 6, 🎵E6
  SoundSetVibrato(20, 2, 1, 8) ; Delay, delta, delta frames, flip frames
.db 🎵D7, 🎵B6, 🎵C6, 🎵A6, 🎵B6, 🎵G6, 🎵A6, 🎵F♯6
  SoundSetVibrato(20, 1, 4, 8) ; Delay, delta, delta frames, flip frames
.db 🎵G♯6, 36, 6, 🎵E6, 🎵A6, 48, 12, 🎵G6, 🎵E6, 18, 6, 48
  SoundJumpConditional2(MusicData_6e0c, MusicData_6ee1)
; data ends at $6ee0

MusicData_6ee1:
  SoundChangeVolume(-1)
.db 🎵A6, 4, 🎵E6, 🎵A6, 🎵C6, 🎵A6, 🎵C6, 🎵E7, 🎵C6, 🎵A6, 🎵C6, 🎵A6, 🎵E6, 🎵D7, 🎵B6, 🎵G6, 🎵B5, 🎵D6, 🎵F♯6, 🎵G6, 🎵B6, 🎵G6, 🎵D7, 🎵B6, 🎵G6, 🎵F6, 🎵F6, 🎵F6, 🎵F6, 🎵A5, 🎵C5, 🎵E6, 🎵G6, 🎵B6, 🎵D7, 🎵B6, 🎵G6, 🎵A6, 🎵D7, 🎵C6, 🎵A6, 🎵F6, 🎵D6, 🎵A6, 🎵G6, 🎵E6, 🎵C5, 🎵E6, 🎵A6, 🎵A6, 🎵G6, 🎵A6, 🎵A6, 🎵E6, 🎵A6, 🎵C6, 🎵A6, 🎵C6, 🎵E7, 🎵C6, 🎵E7, 🎵B6, 🎵G7, 🎵F7, 🎵D7, 🎵B6, 🎵G6, 🎵F6, 🎵D6, 🎵F6, 🎵G6, 🎵B6, 🎵D7, 🎵C6, 🎵A6, 🎵F6, 🎵C6, 🎵B6, 🎵A6, 🎵G6, 🎵A6, 🎵G6, 🎵F6, 🎵E6, 🎵A6, 🎵G♯6, 🎵E6, 🎵G♯6, 🎵D7, 🎵C6, 🎵B6, 🎵G6, 🎵D6, 🎵G6, 🎵F6, 🎵C5, 🎵F6, 🎵B6, 🎵G6, 🎵E6, 🎵E6, 🎵G6, 🎵B6, 🎵E7, 12, 4, 🎵D7, 🎵B6, 🎵A6, 🎵F♯6, 🎵D6, 🎵D6, 🎵F♯6, 🎵A6, 🎵D7, 🎵C6, 🎵A6, 🎵A6, 🎵F♯6, 🎵D6, 🎵F♯6, 🎵A6, 🎵C6, 🎵D♯7, 🎵C6, 🎵A6, 🎵F♯6, 🎵A6, 🎵F♯6, 🎵D♯6, 🎵C5, 🎵D♯6, 🎵B6, 🎵G6, 🎵E6, 🎵E6, 🎵G6, 🎵B6, 🎵B6, 🎵C6, 🎵D7, 🎵E7, 🎵D7, 🎵C6
  SoundChangeVolume(+1)
  SoundJumpConditional2(MusicData_6f7a, MusicData_6ee1)
; data ends at $6f79

MusicData_6f7a:
.db 🎵A6, 🎵A6, 🎵B6, 🎵C6, 🎵B6, 🎵A6, 🎵E7, 12, 🎵D7, 4, 🎵C6, 🎵B6, 🎵G6, 🎵G6, 🎵A6, 🎵B6, 🎵A6, 🎵G6, 🎵D7, 12, 4, 🎵C6, 🎵B6, 🎵F6, 🎵A6, 🎵B6, 🎵C6, 🎵D7, 🎵C6, 🎵F♯6, 🎵A6, 🎵B6, 🎵C6, 🎵D7, 🎵C6, 🎵B6, 18, 🎵C6, 6, 24
  SoundJump(MusicData_6e01)
; data ends at $6fa4

MusicData_6fa5:
  SoundEnvelope(224, 4, 32, 2, 7) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(16, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundKeyUp()
.db 1
  SoundCall(MusicData_6d06)
.db 🎵D7, 5, 🎵C7, 36, 6, 🎵D8, 🎵B7, 48
  SoundSetVibrato(20, 1, 4, 8) ; Delay, delta, delta frames, flip frames
.db 🎵D6, 12, 🎵B5, 🎵G5, 🎵B5, 🎵F♯6, 🎵D6, 🎵A5, 🎵D6
  SoundSetVibrato(16, 2, 1, 8) ; Delay, delta, delta frames, flip frames
.db 🎵D♯8, 🎵C7, 6, 🎵D8, 🎵D♯8, 12, 🎵D8, 🎵D♯8, 🎵D8, 🎵B7, 🎵G♯7, 🎵B7, 6, 🎵C7, 🎵D8, 🎵G♯7, 🎵C7, 🎵D8, 🎵D♯8, 🎵C7, 🎵A7, 🎵B7, 🎵C7, 🎵A7, 🎵D8, 🎵C7, 🎵B7, 🎵C7, 🎵D8, 48
  SoundJumpConditional2(MusicData_6ff3, MusicData_7060)
; data ends at $6ff2

MusicData_6ff3:
  SoundKeyUp()
.db 96
  SoundSetVibrato(20, 1, 4, 8) ; Delay, delta, delta frames, flip frames
.db 🎵E6, 12, 🎵F♯6, 🎵E6, 🎵F♯6
  SoundSetVibrato(16, 2, 1, 8) ; Delay, delta, delta frames, flip frames
.db 🎵D8, 6, 🎵B7, 🎵C7, 🎵B7, 🎵A7, 24
  SoundKeyUp()
.db 96
  SoundSetVibrato(20, 1, 4, 8) ; Delay, delta, delta frames, flip frames
.db 🎵E6, 12, 🎵F♯6, 🎵E6, 🎵F♯6, 🎵E6, 🎵F♯6, 🎵A6, 24
  SoundSustain()
  SoundSetVibrato(1, 2, 1, 8) ; Delay, delta, delta frames, flip frames
.db 60
  SoundChangeVolume(-1)
  SoundSetVibrato(16, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundKeyUp()
.db 12, 🎵E7, 12, 🎵D7, 🎵C♯7, 96
  SoundKeyUp()
.db 48, 🎵A7, 12, 🎵G7, 🎵D7, 72
  SoundChangeVolume(+1)
.db 🎵C7, 6, 🎵A7, 🎵B7, 🎵G7, 🎵A7, 🎵E7, 🎵E7, 🎵F7, 🎵G♯7, 48
  SoundKeyUp()
.db 96
  SoundKeyUp()
.db 48, 🎵G8, 6, 🎵rest, 🎵E8, 🎵G8, 🎵D♯8, 🎵E8, 🎵D8, 🎵D♯8
  SoundKeyUp()
.db 96, 🎵C6, 12, 🎵B6, 🎵G♯6, 18, 🎵C6, 6, 48
  SoundJumpConditional2(MusicData_6fb0, MusicData_7060)
; data ends at $705f

MusicData_7060:
  SoundKeyUp()
.db 1
  SoundChangeVolume(+1)
  SoundCall(MusicData_6d47)
.db 🎵A7, 3
  SoundChangeVolume(-1)
  SoundJumpConditional2(MusicData_7070, MusicData_7060)
; data ends at $706f

MusicData_7070:
  SoundKeyUp()
.db 1
  SoundCall(MusicData_6dd8)
.db 23
  SoundJump(MusicData_6fa5)
; data ends at $7078


Song84_7079:
.db 3 ; channels
  ChannelHeader $80, PSG0, 2, MusicData_7095, -24, $00, 11, 2
  ChannelHeader $80, PSG1, 2, MusicData_70e3, -24, $00, 11, 2
  ChannelHeader $80, PSG2, 2, MusicData_7130, -24, $00, 6, 2

MusicData_7095:
  SoundEnvelope(128, 10, 100, 5, 50) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(10, 1, 1, 8) ; Delay, delta, delta frames, flip frames
.db 🎵A7, 12, 🎵F♯7, 🎵A7, 🎵D8, 🎵C8, 24, 🎵F♯7, 🎵A7, 36, 🎵B7, 12, 🎵A7, 48, 🎵E7, 12, 🎵F♯7, 🎵G7, 🎵E7, 🎵C8, 24, 🎵B7, 12, 🎵A7, 🎵F♯7, 48
  SoundKeyUp()
.db 12, 12, 🎵G7, 🎵A7, 🎵B7, 🎵G7, 🎵B7, 🎵D♯8, 🎵D8, 24, 🎵C8, 12, 🎵B7, 🎵A7, 🎵F♯7, 🎵A7, 🎵C8, 🎵B7, 48, 🎵E7, 12, 🎵F♯7, 🎵G7, 🎵E7, 🎵C♯7, 24, 🎵E7
  SoundEnvelope(64, 7, 10, 3, 2) ; Attack rate, decay rate, sustain level, sustain rate, release rate
.db 🎵B6, 48, 🎵B7, 🎵D8
  SoundSustain()
.db 48
  SoundEnd
; data ends at $70e2

MusicData_70e3:
  SoundEnvelope(64, 7, 20, 3, 4) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(10, 1, 1, 8) ; Delay, delta, delta frames, flip frames
.db 🎵D6, 36, 🎵F♯6, 12, 🎵G6, 🎵C♯7, 🎵A6, 🎵F♯6, 🎵A6, 24, 🎵G6, 12, 🎵F♯6, 🎵E6, 🎵G♯6, 🎵A6, 🎵B6, 🎵E6, 24, 🎵B6, 12, 🎵C♯7, 🎵A6, 24, 🎵F♯6, 12, 🎵G6, 🎵D6, 24, 24, 🎵B6, 🎵G6, 🎵G6, 🎵D6, 12, 🎵E6, 🎵B6, 24, 🎵A6, 🎵F♯6, 🎵E6, 🎵D6, 🎵E6, 12, 🎵F♯6, 🎵E6, 24, 🎵G6, 🎵A6, 12, 🎵F♯6, 🎵E6, 24
  SoundEnvelope(64, 7, 10, 3, 2) ; Attack rate, decay rate, sustain level, sustain rate, release rate
.db 🎵B6, 48, 🎵D7, 🎵F♯7
  SoundSustain()
.db 48
  SoundEnd
; data ends at $712f

MusicData_7130:
  SoundEnvelope(128, 10, 100, 5, 50) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(10, 1, 1, 8) ; Delay, delta, delta frames, flip frames
.db 🎵D7, 36, 🎵F♯7, 12, 🎵E7, 🎵G7, 🎵A7, 🎵D7, 🎵E7, 🎵F♯7, 🎵C♯7, 🎵D7, 🎵E7, 24, 🎵C8, 12, 🎵D8, 🎵G7, 🎵B7, 🎵D♯8, 🎵D8, 🎵A7, 🎵G7, 🎵F♯7, 🎵E7, 🎵A7, 🎵C8, 🎵G8, 🎵F♯8, 🎵D♯8, 🎵C8, 🎵D8, 🎵D♯8, 🎵G7, 🎵E7, 🎵D8, 🎵C8, 🎵B7, 24, 🎵A7, 12, 🎵G7, 🎵C♯7, 🎵D7, 🎵F♯7, 🎵A7, 🎵D8, 24, 🎵D♯8, 12, 🎵D8, 🎵G7, 🎵B7, 🎵D♯8, 🎵D8, 🎵C8, 24, 🎵A7
  SoundEnvelope(64, 7, 10, 3, 2) ; Attack rate, decay rate, sustain level, sustain rate, release rate
.db 🎵D7, 48, 🎵G7, 🎵A7
  SoundSustain()
.db 48
  SoundEnd
; data ends at $7181


Song85_7182:
.db 3 ; channels
  ChannelHeader $80, PSG0, 2, MusicData_719e, -24, $00, 6, 2
  ChannelHeader $80, PSG1, 2, MusicData_71bf, -24, $00, 6, 2
  ChannelHeader $80, PSG2, 2, MusicData_71df, -24, $00, 6, 2

MusicData_719e:
  SoundEnvelope(96, 8, 50, 8, 7) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(5, 1, 1, 4) ; Delay, delta, delta frames, flip frames
.db 🎵A6, 12, 🎵C♯7, 🎵E7, 🎵G♯6, 🎵B6, 🎵G♯6
  SoundEnvelope(96, 8, 16, 4, 7) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 1, 2, 4) ; Delay, delta, delta frames, flip frames
.db 2, 🎵A6, 24
  SoundEnd
; data ends at $71be

MusicData_71bf:
  SoundEnvelope(192, 32, 16, 6, 5) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(1, 1, 1, 4) ; Delay, delta, delta frames, flip frames
.db 🎵E6, 12, 🎵A5, 🎵C♯6, 🎵B5, 🎵D6, 🎵F6
  SoundEnvelope(192, 32, 16, 2, 5) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 1, 2, 4) ; Delay, delta, delta frames, flip frames
.db 🎵E6, 24
  SoundEnd
; data ends at $71de

MusicData_71df:
  SoundEnvelope(144, 10, 16, 6, 5) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 1, 2, 4) ; Delay, delta, delta frames, flip frames
.db 🎵C♯7, 24, 🎵A7, 🎵F7, 12, 🎵B7
  SoundEnvelope(144, 16, 16, 6, 5) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 1, 2, 4) ; Delay, delta, delta frames, flip frames
.db 🎵A7, 24
  SoundEnd
; data ends at $71fd


Song86_71FE:
.db 3 ; channels
  ChannelHeader $80, PSG0, 3, MusicData_721a, -24, $00, 5, 2
  ChannelHeader $80, PSG1, 3, MusicData_74ba, -12, $00, 2, 4
  ChannelHeader $80, PSG2, 3, MusicData_72a0, -24, $00, 5, 2

MusicData_721a:
  SoundEnvelope(200, 2, 48, 4, 4) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(24, 1, 2, 8) ; Delay, delta, delta frames, flip frames
  SoundCall(MusicData_7328)
  SoundJumpConditional2(MusicData_722d, MusicData_7260)
; data ends at $722c

MusicData_722d:
.db 🎵D7, 30
  SoundKeyUp()
.db 18
  SoundEnvelope(216, 32, 16, 4, 4) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundCall(MusicData_7394)
  SoundJumpConditional2(MusicData_7244, MusicData_7260)
; data ends at $7243

MusicData_7244:
.db 🎵D7, 24
  SoundEnvelope(200, 8, 24, 3, 4) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundCall(MusicData_73d5)
  SoundJumpConditional2(MusicData_7259, MusicData_725e)
; data ends at $7258

MusicData_7259:
  SoundKeyUp()
.db 6
  SoundJump(MusicData_721a)
; data ends at $725d

MusicData_725e:
.db 🎵A7, 6
  SoundEnvelope(192, 5, 60, 4, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundCall(MusicData_740c)
  SoundEnvelope(192, 5, 60, 4, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(16, 1, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundCall(MusicData_7432)
  SoundEnvelope(248, 8, 60, 8, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundCall(MusicData_7447)
  SoundJumpConditional2(MusicData_728f, MusicData_727c)
; data ends at $728e

MusicData_7260:
  SoundEnvelope(192, 5, 60, 4, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundCall(MusicData_740c)
  SoundEnvelope(192, 5, 60, 4, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(16, 1, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundCall(MusicData_7432)
  SoundEnvelope(248, 8, 60, 8, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundCall(MusicData_7447)
  SoundJumpConditional2(MusicData_728f, MusicData_727c)
; data ends at $728e

MusicData_728f:
  SoundEnvelope(200, 8, 12, 3, 4) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundCall(MusicData_74a4)
  SoundJump(MusicData_721a)
; data ends at $729f

MusicData_72a0:
  SoundKeyUp()
.db 2
  SoundEnvelope(200, 2, 48, 4, 4) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(24, 1, 2, 8) ; Delay, delta, delta frames, flip frames
  SoundCall(MusicData_7328)
  SoundJumpConditional2(MusicData_72b5, MusicData_72e8)
; data ends at $72b4

MusicData_72b5:
.db 🎵D7, 30
  SoundKeyUp()
.db 18
  SoundEnvelope(216, 32, 16, 4, 4) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundCall(MusicData_7394)
  SoundJumpConditional2(MusicData_72cc, MusicData_72e8)
; data ends at $72cb

MusicData_72cc:
.db 🎵D7, 24
  SoundEnvelope(200, 8, 24, 3, 4) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundCall(MusicData_73d5)
  SoundJumpConditional2(MusicData_72e1, MusicData_72e6)
; data ends at $72e0

MusicData_72e1:
  SoundKeyUp()
.db 6
  SoundJump(MusicData_72a2)
; data ends at $72e5

MusicData_72e6:
.db 🎵A7, 6
  SoundEnvelope(192, 5, 60, 4, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundCall(MusicData_740c)
  SoundEnvelope(192, 5, 60, 4, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(16, 1, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundCall(MusicData_7432)
  SoundEnvelope(248, 8, 60, 8, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundCall(MusicData_7447)
  SoundJumpConditional2(MusicData_7317, MusicData_7304)
; data ends at $7316

MusicData_72e8:
  SoundEnvelope(192, 5, 60, 4, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundCall(MusicData_740c)
  SoundEnvelope(192, 5, 60, 4, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(16, 1, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundCall(MusicData_7432)
  SoundEnvelope(248, 8, 60, 8, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundCall(MusicData_7447)
  SoundJumpConditional2(MusicData_7317, MusicData_7304)
; data ends at $7316

MusicData_7317:
  SoundEnvelope(200, 8, 12, 3, 4) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundCall(MusicData_74a4)
  SoundJump(MusicData_72a2)
; data ends at $7327

MusicData_7328:
.db 🎵A6, 9, 🎵D7, 3, 🎵E7, 🎵G7, 🎵A7, 30, 🎵A6, 9, 🎵D7, 3, 🎵E7, 🎵G7, 🎵A7, 🎵G7, 27, 🎵A6, 9, 🎵D7, 3, 🎵E7, 🎵G7, 🎵A7, 27, 🎵B7, 3, 🎵G7, 🎵A7, 🎵F♯7, 🎵G7, 🎵F♯7, 🎵E7, 🎵D7, 🎵E7, 27, 🎵A6, 12, 🎵D7, 3, 🎵E7, 🎵G7, 🎵A7, 27, 🎵A6, 12, 🎵D7, 3, 🎵E7, 🎵A7, 🎵G7, 27, 🎵A6, 12, 🎵G7, 3, 🎵F♯7, 🎵E7, 🎵D7, 🎵E7, 🎵D7, 🎵G6, 6, 🎵A6, 🎵D7, 🎵E7, 3, 🎵C♯7, 🎵D7, 🎵E7, 6, 🎵D7, 3, 🎵C♯7, 🎵B6, 🎵A6, 24, 6, 🎵G7, 24, 🎵F♯7, 6, 🎵E7, 3, 🎵C♯7, 9, 🎵A7, 18, 🎵G7, 6, 🎵F♯7, 🎵D7, 🎵E7, 🎵C♯7, 🎵D7, 18, 🎵A6, 6, 🎵G6, 3, 🎵A6, 🎵B6, 🎵C♯7, 🎵D7, 🎵A6, 🎵E7, 6
  SoundReturn
; data ends at $7393

MusicData_7394:
.db 🎵G7, 3, 🎵B7, 🎵G7, 🎵E7, 21, 🎵D7, 6, 🎵E7, 🎵G7, 🎵C♯7, 48, 🎵G7, 3, 🎵B7, 🎵G7, 🎵E7, 21, 🎵D7, 6, 🎵E7, 🎵A7, 🎵C8, 48, 🎵G7, 3, 🎵B7, 🎵G7, 🎵E7, 🎵D7, 🎵C♯7, 🎵D7, 🎵E7, 27, 🎵C♯7, 3, 🎵E7, 🎵C♯7, 🎵A6, 🎵F♯6, 🎵E6, 🎵F♯6, 🎵A6, 27, 🎵D7, 3, 🎵E7, 🎵B6, 🎵A7, 6, 🎵G7, 3, 🎵D7, 🎵E7, 🎵F♯7, 12, 🎵E7, 6, 🎵G7, 3, 🎵E7, 🎵C♯7, 6, 🎵A6
  SoundReturn
; data ends at $73d4

MusicData_73d5:
.db 🎵F♯7, 3, 🎵G7, 🎵A7, 🎵A7, 🎵D8, 36, 🎵C7, 6, 🎵A7, 3, 🎵C7, 🎵A7, 36, 🎵E7, 3, 🎵F♯7, 🎵G7, 🎵A7, 🎵A7, 36, 3, 🎵C7, 🎵A7, 🎵G7, 🎵A7, 36, 🎵D7, 3, 🎵E7, 🎵F♯7, 🎵D7, 🎵E7, 18, 🎵F♯7, 6, 🎵G7, 🎵E7, 🎵A7, 🎵A7, 🎵A7, 36
  SoundKeyUp()
.db 12, 🎵A7, 18, 🎵C7, 6, 🎵D8, 🎵A7, 🎵C7, 12, 🎵D♯8, 42
  SoundReturn
; data ends at $740b

MusicData_740c:
.db 🎵D7, 15, 🎵E7, 3, 🎵F♯7, 🎵G7, 🎵A7, 6, 🎵F♯7, 🎵B7, 🎵G7, 🎵F♯7, 18, 🎵G7, 3, 🎵F♯7, 🎵E7, 24, 🎵D7, 15, 🎵E7, 3, 🎵F♯7, 🎵G7, 🎵A7, 6, 🎵F♯7, 🎵B7, 🎵G7, 🎵A7, 12, 🎵B7, 6, 🎵F♯7, 🎵G7, 12, 🎵E7
  SoundReturn
; data ends at $7431

MusicData_7432:
.db 🎵D7, 18, 🎵A7, 3, 🎵G7, 🎵E7, 18, 🎵A7, 3, 🎵G7, 🎵D7, 18, 🎵B7, 3, 🎵G7, 🎵E7, 18, 🎵A7, 3, 🎵G7
  SoundReturn
; data ends at $7446

MusicData_7447:
.db 🎵D7, 6, 🎵F♯7, 3, 🎵G7, 🎵E7, 6, 🎵A7, 3, 🎵G7, 🎵D7, 6, 🎵F♯7, 3, 🎵G7, 🎵E7, 6, 🎵A7, 3, 🎵G7, 🎵D7, 6, 🎵F♯7, 3, 🎵G7, 🎵A7, 6, 🎵B7, 3, 🎵C8, 🎵D7, 6, 🎵F♯7, 3, 🎵G7, 🎵A7, 🎵B7, 🎵C8, 6, 🎵D7, 🎵F♯7, 3, 🎵G7, 🎵A7, 6, 🎵B7, 3, 🎵C8, 🎵D7, 6, 🎵F♯7, 3, 🎵G7, 🎵A7, 🎵B7, 🎵C8, 6, 🎵D8, 🎵A7, 3, 🎵B7, 🎵G7, 6, 🎵A7, 3, 🎵F♯7, 🎵G7, 6, 🎵A7, 3, 🎵F♯7, 🎵D7, 12, 🎵G7, 6, 🎵E7, 3, 🎵C♯7, 🎵C♯7, 6, 🎵E7, 3, 🎵C♯7, 🎵D7, 6, 🎵F♯7, 3, 🎵D7, 🎵B6, 🎵C♯7, 🎵D7, 🎵E7
  SoundReturn
; data ends at $74a3

MusicData_74a4:
.db 🎵D7, 3, 🎵F♯7, 🎵B7, 🎵G7, 🎵E7, 🎵A7, 🎵C8, 🎵A7, 🎵B7, 🎵G7, 🎵C8, 🎵A7, 🎵C8, 🎵D♯8, 🎵F♯8, 🎵D8, 🎵D8, 36
  SoundKeyUp()
.db 12
  SoundReturn
; data ends at $74b9

MusicData_74ba:
  SoundEnvelope(255, 16, 16, 8, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundSustain()
.db 28, 🎵A6, 8, 🎵F♯6, 🎵D6, 4, 🎵C♯6, 🎵A5
  SoundKeyUp()
.db 24, 🎵F♯6, 8, 🎵B6, 🎵D6, 🎵E6, 12
  SoundKeyUp()
.db 🎵D7, 8, 🎵C♯7, 🎵F♯6, 🎵A6, 🎵F♯6, 4, 🎵D6, 🎵E6, 24
  SoundKeyUp()
.db 40, 🎵F♯6, 4, 🎵A6, 🎵C♯7, 🎵E7, 🎵G7, 12
  SoundKeyUp()
.db 🎵A6, 4, 🎵C♯7, 🎵G7, 🎵F♯7, 🎵C♯7, 12, 🎵D7, 6, 🎵B6, 🎵C♯7, 🎵G6, 🎵A6, 🎵C♯7, 🎵A6, 9, 🎵D7, 15, 🎵F♯6, 6
  SoundKeyUp()
.db 18
  SoundSustain()
.db 6, 🎵E7, 24, 🎵D7, 6, 🎵C♯7, 3, 🎵A6, 9, 🎵F♯6, 6, 🎵A6, 12, 🎵G6, 6, 🎵F♯6, 3, 🎵G6, 🎵A6, 6, 🎵B6, 🎵A6, 🎵D6, 18, 🎵F♯6, 6, 🎵E6, 3, 🎵F♯6, 🎵G6, 🎵E6, 🎵C♯6, 🎵E6, 🎵G6, 🎵B6
  SoundJumpConditional2(MusicData_752a, MusicData_75f8)
; data ends at $7529

MusicData_752a:
.db 🎵A6, 48
  SoundEnvelope(232, 16, 32, 8, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(16, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundKeyUp()
.db 24, 🎵G7, 3, 🎵B7, 🎵G7, 🎵E7, 15
  SoundSustain()
.db 6, 🎵A6, 🎵C♯7, 🎵E7, 🎵A7, 24, 🎵E7, 3, 🎵G7, 🎵E7, 🎵C♯7, 21, 🎵F♯6, 6, 🎵A6, 🎵D7, 🎵C♯7, 18, 🎵F♯6, 3, 🎵G6, 🎵A6, 🎵F♯6, 🎵D6, 18, 🎵E7, 3, 🎵D7, 🎵B6, 🎵D7, 🎵B6, 🎵A6, 🎵G♯6, 🎵G6, 12, 🎵C♯6, 3, 🎵E6, 🎵G6, 🎵B6, 6, 🎵E7, 3, 🎵B7, 🎵G7, 🎵E7, 🎵C♯7, 🎵E7, 🎵A7, 🎵G7, 27, 🎵G6, 3, 🎵B6, 🎵D7, 🎵F♯7, 6, 🎵D7, 3, 🎵A7, 6, 🎵F♯7, 12, 🎵C♯7, 6, 🎵E7, 3, 🎵C♯7, 🎵A6, 6, 🎵F♯6
  SoundJumpConditional2(MusicData_758c, MusicData_75f8)
; data ends at $758b

MusicData_758c:
.db 🎵A6, 24
  SoundEnvelope(160, 4, 12, 1, 4) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundKeyUp()
.db 12
  SoundTranspose(-12)
  SoundSustain()
.db 12, 🎵F♯6, 3, 🎵G6, 🎵A6, 🎵B6, 🎵D7, 6
  SoundKeyUp()
.db 18
  SoundSustain()
.db 12, 🎵C♯7, 6, 🎵B6, 3, 🎵C♯7, 🎵A6, 6
  SoundKeyUp()
.db 18
  SoundSustain()
.db 12, 🎵F♯6, 3, 🎵G6, 🎵A6, 🎵E6, 🎵B6, 6
  SoundKeyUp()
.db 18
  SoundSustain()
.db 6, 🎵C♯7, 3, 🎵D7, 🎵C♯7, 🎵A6, 9, 🎵F♯6, 6
  SoundKeyUp()
.db 18, 🎵G6, 6, 🎵G5, 🎵G5, 🎵A♯6, 3, 🎵D7, 🎵C♯7, 5, 🎵A♯6, 7, 🎵E7, 6, 🎵F♯7, 5, 1
  SoundSustain()
.db 6, 🎵A5, 🎵A5, 🎵A7, 🎵F♯7, 🎵D7, 🎵A5, 🎵A5, 🎵D7, 🎵D6, 🎵D6, 🎵G7, 🎵F♯7, 🎵D6, 🎵E7, 🎵E6, 🎵C8, 18, 🎵A5, 6, 12
  SoundKeyUp()
  SoundTranspose(+12)
  SoundJumpConditional2(MusicData_74ba, MusicData_75f8)
; data ends at $75f7

MusicData_75f8:
  SoundEnvelope(200, 8, 60, 8, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundTranspose(-12)
.db 🎵A6, 15, 🎵F♯6, 3, 🎵A6, 🎵B6, 🎵A6, 6, 🎵F♯6, 🎵E7, 🎵C♯7, 🎵B6, 🎵A6, 3, 🎵D6, 🎵C♯6, 6, 🎵A5, 🎵A6, 3, 3, 🎵B6, 🎵B6, 🎵G6, 🎵G6, 🎵A6, 🎵A6, 🎵A6, 15, 🎵E6, 3, 🎵G6, 🎵E6, 🎵C♯6, 6, 🎵E6, 🎵A5, 🎵C♯6, 🎵F♯7, 12, 🎵D7, 6, 🎵G7, 🎵C♯7, 12, 🎵A6
  SoundEnvelope(248, 40, 53, 8, 4) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
.db 🎵F♯6, 6, 🎵D6, 3, 🎵F♯6, 🎵A6, 🎵F♯6, 🎵D7, 🎵C♯7, 🎵B6, 6, 🎵G6, 3, 🎵E6, 🎵D7, 🎵C♯7, 🎵E7, 🎵D7, 🎵A6, 6, 🎵F♯6, 3, 🎵A6, 6, 🎵A5, 3, 🎵C♯6, 🎵E6, 🎵B5, 🎵D6, 🎵G6, 🎵B6, 🎵D7, 🎵C6, 🎵B6, 🎵G6, 🎵A6, 🎵A6, 🎵C♯7, 🎵E7, 🎵C♯7, 🎵C♯7, 🎵D7, 🎵B6, 🎵A6, 🎵A6, 🎵C♯7, 🎵E7, 🎵C♯7, 🎵C♯7, 🎵D7, 🎵B6, 🎵B7, 🎵G7, 🎵A7, 🎵F♯7, 🎵D6, 🎵F♯6, 🎵G6, 🎵A6, 🎵D7, 🎵B6, 🎵C♯7, 🎵A6, 🎵B6, 🎵G6, 🎵F♯6, 🎵A6, 🎵D6, 🎵F♯6, 🎵A6, 🎵F♯6, 🎵D7, 🎵C♯7, 🎵F♯7, 🎵E7, 🎵A7, 🎵F♯7, 🎵D7, 🎵G7, 🎵E7, 🎵C♯7, 🎵E7, 🎵A6, 🎵A7, 6, 🎵D7, 3, 🎵E7, 🎵D7, 6, 🎵F♯6, 3, 🎵A6, 🎵D7, 🎵A6, 🎵D7, 🎵C♯7, 🎵E7, 🎵D7, 🎵C♯7, 🎵D7, 🎵D6, 🎵G6, 🎵B6, 🎵C♯7, 🎵A6, 🎵F♯6, 🎵D6, 🎵F♯6, 🎵F♯6, 🎵A6, 🎵C♯7, 🎵D7, 🎵F♯7, 🎵A7, 🎵B7, 🎵C8
  SoundJumpConditional2(MusicData_76b9, MusicData_7662)
; data ends at $76b8

MusicData_76b9:
  SoundEnvelope(200, 8, 12, 3, 4) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
.db 🎵A6, 3, 🎵F♯6, 🎵G6, 🎵E6, 🎵C♯7, 🎵F♯6, 🎵E7, 🎵C♯7, 🎵E6, 2, 🎵F♯6, 🎵A6, 🎵F♯6, 🎵B6, 🎵D7, 🎵A6, 3, 🎵C♯7, 🎵D7, 🎵B6, 🎵A7, 48
  SoundTranspose(+12)
  SoundJump(MusicData_74ba)
; data ends at $76df

Song87_76E0:
.db 3 ; channels
  ChannelHeader $80, PSG0, 3, MusicData_76fc, -24, $00, 5, 2
  ChannelHeader $80, PSG1, 3, MusicData_79f6, -24, $00, 2, 4
  ChannelHeader $80, PSG2, 3, MusicData_7c6d, -24, $00, 5, 4

MusicData_76fc:
  SoundEnvelope(136, 8, 48, 4, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(10, 1, 1, 6) ; Delay, delta, delta frames, flip frames
.db 🎵C♯7, 6, 6, 6, 3, 🎵D7, 🎵E7, 6, 🎵A6, 🎵A6, 3, 🎵G♯6, 🎵A6, 6, 🎵F♯6, 🎵B6, 🎵B6, 🎵B6, 3, 🎵A6, 🎵G♯6, 6, 3, 🎵B6, 🎵D7, 12, 🎵C♯7, 6, 6, 6, 3, 🎵D7, 🎵E7, 6, 🎵A6, 🎵A6, 3, 🎵G♯6, 🎵A6, 6, 🎵F♯6, 🎵B6, 3, 🎵A6, 🎵G♯6, 6, 🎵E6, 🎵A6, 24, 🎵C♯7, 6, 6, 6, 3, 🎵D7, 🎵E7, 6, 🎵A6, 🎵A6, 3, 🎵G♯6, 🎵A6, 6, 🎵F♯6, 🎵B6, 3, 🎵D7, 🎵C♯7, 6, 🎵B6, 🎵G♯6, 🎵G♯6, 3, 🎵B6, 🎵E6, 12, 🎵F♯6, 6, 6, 🎵D7, 🎵C♯7, 3, 🎵D7, 🎵C♯7, 6, 🎵B6, 3, 🎵C♯7, 🎵A6, 12, 🎵B6, 3, 🎵C♯7, 🎵D7, 🎵G♯6, 🎵B6, 6, 🎵G♯6, 🎵A6, 24
  SoundJumpConditional1(MusicData_7770, MusicData_7901)
; data ends at $776f

MusicData_7770:
  SoundEnvelope(248, 8, 48, 2, 8) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 1, 1, 8) ; Delay, delta, delta frames, flip frames
.db 🎵F♯6, 3, 🎵D7, 🎵B6, 🎵G♯6, 🎵G♯6, 🎵E6, 🎵G♯6, 🎵B6, 🎵E6, 🎵C♯7, 🎵B6, 🎵A6, 🎵G♯6, 🎵A6, 🎵B6, 🎵E6, 🎵C♯7, 🎵A6, 🎵F♯6, 🎵D7, 🎵C♯7, 6, 🎵B6, 🎵B6, 3, 🎵G♯6, 🎵E6, 🎵C♯7, 🎵B6, 6, 🎵A6, 🎵C♯7, 3, 🎵D7, 🎵E7, 🎵A6, 🎵B6, 🎵G7, 🎵F7, 🎵E7, 🎵B6, 🎵G♯6, 🎵B6, 🎵D7, 🎵F♯7, 12, 3, 🎵D7, 🎵B6, 🎵C♯7, 🎵D7, 6, 🎵B6, 3, 🎵G♯6, 🎵A6, 24
  SoundJumpConditional1(MusicData_77ba, MusicData_7901)
; data ends at $77b9

MusicData_77ba:
  SoundEnvelope(200, 24, 32, 4, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 1, 2, 6) ; Delay, delta, delta frames, flip frames
.db 🎵C♯7, 3, 🎵D7, 🎵E7, 6, 6, 3, 🎵F♯7, 🎵E7, 12, 🎵A7, 3, 🎵F♯7, 🎵D7, 🎵C♯7, 🎵B6, 🎵C♯7, 🎵D7, 6, 6, 3, 🎵E7, 🎵D7, 24, 🎵B6, 3, 🎵D7, 🎵F♯7, 6, 6, 3, 🎵G♯7, 🎵A7, 🎵E7, 6, 🎵C♯7, 🎵C♯7, 3, 🎵D7, 🎵E7, 🎵B6, 🎵D7, 🎵F♯7, 6, 🎵C♯7, 3, 🎵E7, 🎵G♯7, 🎵B7, 🎵B7, 🎵G♯7, 🎵E7, 🎵D7, 🎵C♯7, 12, 🎵F♯6, 3, 🎵D7, 🎵B6, 🎵G♯6, 🎵G♯6, 🎵E6, 🎵G♯6, 🎵B6, 🎵E6, 🎵C♯7, 🎵B6, 🎵A6, 🎵G♯6, 🎵A6, 🎵B6, 🎵E6, 🎵C♯7, 🎵G7, 🎵F♯7, 🎵C♯7, 🎵F♯7, 🎵E7, 🎵D7, 🎵C♯7, 🎵B6, 🎵F7, 🎵E7, 🎵B6, 🎵E7, 🎵D7, 🎵C6, 🎵B6
  SoundJumpConditional1(MusicData_7822, MusicData_7901)
; data ends at $7821

MusicData_7822:
  SoundEnvelope(200, 8, 60, 8, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
.db 🎵C6, 3, 🎵A6, 🎵F♯6, 🎵D♯7, 🎵D7, 🎵C6, 🎵A♯6, 🎵A6, 🎵G6, 🎵A6, 🎵A♯6, 🎵G6, 🎵C♯7, 🎵E7, 🎵D♯7, 🎵C♯7
  SoundEnvelope(248, 16, 32, 2, 8) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 1, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundChangeVolume(-1)
.db 🎵F♯7, 🎵A7, 🎵G♯7, 🎵F♯7, 🎵G♯7, 🎵D8, 🎵B7, 🎵G♯7, 🎵A7, 24
  SoundChangeVolume(+1)
  SoundJumpConditional1(MusicData_785c, MusicData_7901)
; data ends at $785b

MusicData_785c:
  SoundEnvelope(64, 8, 32, 2, 4) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(24, 1, 2, 6) ; Delay, delta, delta frames, flip frames
  SoundChangeVolume(-1)
.db 🎵E7, 9
  SoundSetVibrato(16, 1, 2, 6) ; Delay, delta, delta frames, flip frames
.db 3, 🎵F♯7, 🎵E7, 🎵D7, 🎵C♯7, 🎵D7, 🎵B6, 🎵G♯6, 🎵F♯7, 🎵E7, 6, 🎵D7
  SoundSetVibrato(24, 1, 2, 6) ; Delay, delta, delta frames, flip frames
.db 🎵F♯7, 9, 3, 🎵G♯7, 🎵E7, 🎵C♯7, 🎵A7, 🎵G7, 9, 3, 🎵A7, 🎵G7, 🎵D♯7, 🎵C♯7
  SoundSetVibrato(16, 1, 2, 6) ; Delay, delta, delta frames, flip frames
.db 🎵C♯7, 6, 🎵D7, 3, 🎵E7, 🎵G6, 🎵F♯6, 🎵D7, 🎵C♯7, 🎵B6, 6, 🎵D7, 3, 🎵F♯7, 🎵A7, 6, 🎵G♯7, 🎵B6, 3, 🎵E7, 🎵B7, 🎵G♯7, 🎵A7, 🎵F♯7, 🎵E7, 🎵D7, 🎵C♯7, 12, 🎵B6
  SoundSetVibrato(24, 1, 2, 6) ; Delay, delta, delta frames, flip frames
.db 🎵E7, 9
  SoundSetVibrato(16, 1, 2, 6) ; Delay, delta, delta frames, flip frames
.db 3, 🎵F♯7, 🎵E7, 🎵D7, 🎵C♯7, 🎵D7, 6, 🎵B6, 3, 🎵C♯7, 🎵D7, 12
  SoundSetVibrato(24, 1, 2, 6) ; Delay, delta, delta frames, flip frames
.db 🎵F♯7, 9, 🎵D7, 3, 🎵B6, 🎵G♯6, 🎵E7, 🎵E7, 🎵C♯7, 24, 🎵B5, 9, 3, 🎵D6, 🎵G6, 🎵B6, 🎵D7, 🎵C♯7, 🎵A6, 🎵F♯6, 🎵G6
  SoundSetVibrato(16, 1, 2, 6) ; Delay, delta, delta frames, flip frames
.db 🎵A6, 12, 🎵B6, 3, 🎵C♯7, 🎵D7, 🎵A6, 🎵G6, 🎵G6, 🎵B6, 🎵C♯7
  SoundSetVibrato(24, 1, 2, 6) ; Delay, delta, delta frames, flip frames
.db 🎵D7, 24
  SoundChangeVolume(+1)
  SoundJumpConditional1(MusicData_76fc, MusicData_7901)
; data ends at $7900

MusicData_7901:
  SoundEnvelope(200, 8, 60, 4, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(24, 1, 1, 6) ; Delay, delta, delta frames, flip frames
.db 🎵F♯7, 3, 🎵G7, 🎵A7, 6, 🎵F♯7, 3, 🎵D7, 9, 🎵C♯7, 3, 🎵D7, 🎵E7, 6, 🎵C♯7, 3, 🎵A6, 9, 🎵B6, 3, 🎵G6, 🎵B6, 🎵D7, 🎵G7, 🎵F♯7, 🎵D7, 🎵E7, 🎵C6, 🎵D7, 🎵A6, 🎵B6, 🎵A6, 🎵B6, 🎵G6, 6, 🎵F♯7, 3, 🎵G7, 🎵A7, 6, 🎵F♯7, 3, 🎵D7, 9, 🎵C♯7, 3, 🎵D7, 🎵E7, 6, 🎵G7, 3, 🎵F♯7, 9, 🎵A6, 3, 🎵E7, 🎵A7, 🎵G7, 🎵F♯7, 🎵A6, 🎵D7, 🎵E7
  SoundEnvelope(200, 8, 60, 4, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(24, 1, 1, 6) ; Delay, delta, delta frames, flip frames
.db 🎵G6, 3, 🎵C♯7, 🎵D7, 🎵A6, 🎵E7, 🎵D7, 🎵A6, 🎵G7
  SoundSetVibrato(8, 1, 1, 4) ; Delay, delta, delta frames, flip frames
.db 🎵C7, 🎵A7, 🎵F♯7, 🎵D7, 🎵C♯7, 🎵D7, 🎵C7, 🎵A7, 🎵F♯7, 🎵A7, 🎵C7, 🎵A7, 🎵F♯7, 🎵A7, 🎵F♯7, 🎵D7, 🎵C♯7, 🎵A7, 🎵G7, 🎵E7, 🎵F♯7, 🎵D7, 🎵A7, 🎵F♯7, 🎵B6, 🎵E7, 🎵C♯7, 🎵A7, 🎵F♯7, 🎵D7, 🎵G7, 🎵C♯7, 🎵C7, 🎵A7, 🎵F♯7, 🎵D7, 🎵C♯7, 🎵E7, 🎵C7, 🎵A7, 🎵G7, 🎵B7, 🎵G7, 🎵E7, 🎵F♯7, 🎵A7, 🎵F♯7, 🎵D7, 🎵G7, 🎵E7, 🎵B7, 🎵G7, 🎵E7, 🎵A7, 🎵F♯7, 🎵D7
  SoundJumpConditional1(MusicData_79a0, MusicData_794a)
; data ends at $799f

MusicData_79a0:
.db 🎵E7, 🎵G7, 🎵E7, 🎵C♯7, 🎵D7, 12
  SoundEnvelope(240, 8, 32, 3, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(24, 1, 1, 8) ; Delay, delta, delta frames, flip frames
.db 🎵C♯7, 3, 🎵D7, 🎵E7, 6, 🎵C♯7, 3, 🎵A6, 9, 🎵F♯6, 3, 🎵G6, 🎵B6, 6, 🎵A6, 3, 🎵F♯6, 9, 🎵F♯7, 3, 🎵G7, 🎵A7, 6, 3, 🎵B7, 🎵C8, 6, 🎵D8, 3, 🎵C8, 🎵A7, 🎵B7, 🎵G7, 12, 🎵C♯7, 3, 🎵D7, 🎵E7, 6, 🎵C♯7, 3, 🎵A6, 9, 🎵G♯6, 3, 🎵A6, 🎵B6, 6, 🎵A6, 3, 🎵G♯6, 9, 🎵D7, 3, 🎵D8, 🎵B7, 🎵G7, 🎵F♯7, 🎵A7, 🎵C7, 🎵A7, 🎵F♯7, 6, 🎵B7, 🎵G7, 12
  SoundJump(MusicData_76fc)
; data ends at $79f5

MusicData_79f6:
  SoundEnvelope(136, 8, 48, 4, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(10, 1, 1, 6) ; Delay, delta, delta frames, flip frames
.db 🎵E6, 15, 3, 🎵C♯6, 🎵A5, 🎵E6, 6, 🎵D6, 🎵F♯6, 3, 🎵E6, 🎵F♯6, 6, 🎵D6, 🎵F♯6, 🎵B5, 🎵E6, 🎵E6, 🎵E6, 3, 🎵G♯6, 🎵B6, 12, 🎵E6, 15, 3, 🎵C♯6, 🎵A6, 🎵G♯6, 6, 🎵E6, 🎵E6, 🎵C♯6, 🎵D6, 🎵G♯6, 3, 🎵F♯6, 🎵E6, 6, 🎵D6, 🎵E6, 🎵C♯6, 3, 🎵A5, 🎵F♯5, 🎵A5, 🎵E6, 6, 12, 3, 🎵C♯6, 🎵A5, 🎵G6, 🎵F♯6, 6, 🎵E6, 🎵C♯6, 3, 🎵D6, 🎵E6, 6, 🎵D6, 🎵G♯6, 3, 🎵B6, 🎵A6, 6, 🎵F♯6, 🎵E6, 12, 🎵A5, 🎵D6, 🎵A5, 6, 🎵F♯5, 🎵E6, 12, 🎵C♯6, 🎵F♯6, 3, 🎵G♯6, 🎵A6, 🎵E6, 🎵F♯6, 6, 🎵D6, 🎵E6, 12
  SoundKeyUp()
  SoundJumpConditional2(MusicData_7a5f, MusicData_7b95)
; data ends at $7a5e

MusicData_7a5f:
  SoundEnvelope(248, 8, 48, 2, 8) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 1, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundSustain()
.db 12, 🎵G♯5, 3, 🎵C♯6, 🎵B5, 🎵G♯5
  SoundKeyUp()
.db 12, 🎵C♯6, 3, 🎵E6, 🎵C♯6, 🎵A5, 🎵F♯6, 🎵E6, 🎵D6, 🎵E6, 🎵D6, 🎵C♯6, 🎵D6, 🎵B5, 🎵G6, 🎵E6, 🎵C♯6, 🎵G6, 🎵E6, 🎵C♯6, 🎵E6, 🎵E6, 🎵A6, 🎵F♯6, 🎵D6, 🎵E6, 🎵G♯6, 🎵E7, 🎵D7, 🎵C♯7, 🎵G♯6, 🎵E6, 🎵G♯6, 🎵B6, 🎵D7, 12, 🎵A6, 6, 🎵F♯6, 🎵D6, 🎵B5, 🎵E6, 12
  SoundKeyUp()
  SoundJumpConditional2(MusicData_7aa3, MusicData_7b95)
; data ends at $7aa2

MusicData_7aa3:
  SoundEnvelope(200, 3, 60, 4, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(16, 1, 2, 8) ; Delay, delta, delta frames, flip frames
  SoundChangeVolume(+2)
.db 🎵E6, 12, 🎵C♯6, 6, 🎵D6, 🎵E6, 12, 🎵A5, 🎵F♯6, 🎵D6, 6, 🎵E6, 🎵F♯6, 12, 🎵F♯5, 3, 🎵A5, 🎵D6, 🎵F♯6, 🎵E6, 12, 🎵F♯6, 🎵C♯6, 🎵E6, 🎵F♯6, 3, 🎵A6, 🎵D7, 6, 🎵A6, 3, 🎵C♯7, 🎵E7, 🎵G♯7, 🎵G♯7, 🎵E7, 🎵C♯7, 🎵B6, 🎵A6, 12
  SoundChangeVolume(-2)
  SoundEnvelope(200, 24, 60, 4, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
.db 🎵D6, 6, 6, 🎵B5, 12, 🎵C♯6, 6, 6, 🎵A5, 12, 🎵G6, 🎵G6, 3, 🎵F♯6, 🎵E6, 🎵D6, 🎵D6, 6, 🎵B5, 🎵E6, 🎵D6
  SoundJumpConditional2(MusicData_7afa, MusicData_7b95)
; data ends at $7af9

MusicData_7afa:
  SoundEnvelope(200, 8, 60, 8, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
.db 🎵F♯5, 3, 3, 🎵A5, 🎵A5, 🎵C5, 🎵C5, 🎵D♯6, 🎵D♯6, 🎵G5, 🎵G5, 🎵A♯5, 🎵A♯5, 🎵D♯6, 🎵D♯6, 🎵G6, 🎵G6
  SoundChangeVolume(-1)
.db 🎵D7, 6, 🎵B6, 🎵E6, 🎵G♯6
  SoundEnvelope(248, 16, 32, 2, 8) ; Attack rate, decay rate, sustain level, sustain rate, release rate
.db 🎵D7, 24
  SoundChangeVolume(+1)
  SoundJumpConditional2(MusicData_7b2c, MusicData_7b95)
; data ends at $7b2b

MusicData_7b2c:
  SoundEnvelope(40, 12, 48, 3, 6) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundChangeVolume(+1)
.db 🎵E6, 12, 🎵F♯6, 6, 🎵D6, 🎵B5, 12, 🎵E6, 🎵D7, 🎵E7, 3, 🎵C♯7, 🎵A6, 6, 🎵D♯7, 12, 🎵A♯6, 6, 🎵G6, 🎵E6, 🎵C♯6, 🎵C♯6, 3, 🎵D6, 🎵B5, 6, 🎵F♯6, 🎵B6, 3, 🎵D7, 🎵E7, 12, 🎵G♯6, 3, 🎵B6, 🎵G♯7, 🎵E7, 🎵F♯7, 🎵D7, 🎵B6, 🎵G♯6, 🎵E6, 6, 🎵A5, 🎵G♯6, 12, 🎵C♯7, 🎵A6, 6, 🎵E6, 🎵F♯6, 12, 🎵B6, 🎵D7, 9, 🎵B6, 3, 🎵G♯6, 6, 🎵E6, 🎵A6, 3, 🎵E6, 🎵F♯6, 🎵A6, 🎵C♯7, 🎵G7, 9, 🎵E6, 🎵E6, 3, 🎵B6, 6, 🎵G6, 🎵A6, 🎵D6, 🎵F♯6, 12, 🎵G6, 6, 🎵F♯6, 🎵D6, 🎵G6, 🎵A6, 24
  SoundChangeVolume(-1)
  SoundJumpConditional2(MusicData_79f6, MusicData_7b95)
; data ends at $7b94

MusicData_7b95:
  SoundEnvelope(200, 8, 60, 8, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundKeyUp()
.db 48, 🎵G6, 3, 🎵E6, 🎵G6, 🎵B6, 🎵D7, 🎵B6, 🎵G♯6, 🎵B6, 🎵A6, 🎵B6, 🎵F♯6, 🎵G6, 🎵E6, 🎵F♯6, 🎵D6, 6, 3, 🎵E6, 🎵F♯6, 6, 🎵D6, 3, 🎵B5, 9, 🎵A6, 3, 🎵B6, 🎵C♯7, 6, 🎵E7, 3, 🎵D7, 9, 🎵F♯6, 3, 🎵A6, 🎵E6, 🎵C♯6, 🎵D6, 🎵F♯6, 🎵A6, 🎵F♯6
  SoundEnvelope(200, 8, 60, 8, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
.db 🎵B7, 3, 🎵G7, 🎵F♯7, 🎵A7, 🎵B6, 🎵G♯6, 🎵C♯7, 🎵E7, 🎵A6, 🎵C6, 🎵E6, 🎵B6, 🎵F♯6, 🎵A6, 🎵D7, 🎵F♯7, 🎵D7, 🎵F♯7, 🎵B6, 🎵D7, 🎵A6, 🎵C6, 🎵F♯6, 🎵A6, 🎵A6, 🎵C♯7, 🎵E7, 🎵C♯7, 🎵D7, 🎵B6, 🎵F♯7, 🎵D7, 🎵G6, 🎵B6, 🎵A6, 🎵F♯6, 🎵B6, 🎵G♯6, 🎵A6, 🎵E6, 🎵A6, 🎵C6, 🎵D6, 🎵F♯6, 🎵E6, 🎵C♯6, 🎵A6, 🎵C6, 🎵B5, 🎵D6, 🎵E6, 🎵G6, 🎵D6, 🎵F♯6, 🎵A6, 🎵B6, 🎵E6, 🎵G6, 🎵G6, 🎵B6, 🎵D6, 🎵F♯6, 🎵A6, 🎵B6
  SoundJumpConditional2(MusicData_7c1e, MusicData_7bcd)
; data ends at $7c1d

MusicData_7c1e:
.db 🎵G6, 6, 🎵B6, 🎵F♯6, 12
  SoundEnvelope(200, 8, 60, 8, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(22, 1, 1, 8) ; Delay, delta, delta frames, flip frames
.db 🎵C♯6, 3, 🎵D6, 🎵E6, 6, 🎵C♯6, 3, 🎵A5, 9, 🎵D6, 3, 🎵E6, 🎵F♯6, 6, 🎵E6, 3, 🎵D6, 9, 🎵D7, 3, 🎵E7, 🎵F♯7, 6, 3, 🎵G7, 🎵A7, 6, 3, 🎵F♯7, 🎵E7, 🎵F♯7, 🎵E7, 12, 🎵A6, 3, 🎵B6, 🎵C♯7, 6, 🎵A6, 3, 🎵F♯6, 9, 🎵D6, 3, 🎵F♯6, 🎵G♯6, 6, 🎵F♯6, 3, 🎵E6, 9, 🎵D6, 6, 🎵B5, 🎵F♯5, 🎵A5, 🎵D6, 🎵G6, 🎵D6, 12
  SoundJump(MusicData_79f6)
; data ends at $7c6c

MusicData_7c6d:
  SoundEnvelope(136, 8, 48, 4, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(10, 1, 1, 6) ; Delay, delta, delta frames, flip frames
.db 🎵A5, 15, 🎵C♯6, 3, 🎵A5, 🎵F♯5, 🎵C♯6, 6, 🎵B5, 🎵A5, 🎵D6, 🎵D6, 🎵B5, 🎵G♯5, 🎵B5, 🎵B5, 🎵G♯5, 🎵E6, 12, 🎵C♯6, 15, 3, 🎵A5, 🎵C♯6, 🎵E6, 6, 🎵C♯6, 🎵C♯6, 🎵A5, 🎵A5, 12, 🎵B5, 6, 🎵G♯5, 🎵C♯6, 12, 🎵F♯5, 🎵C♯6, 🎵C♯6, 3, 🎵A5, 🎵F♯5, 🎵E6, 🎵C♯6, 12, 🎵A5, 🎵B5, 6, 🎵G♯5, 🎵E6, 🎵D6, 🎵C♯6, 12, 12, 🎵A5, 🎵F♯6, 🎵C♯6, 🎵A5, 🎵E6, 9, 🎵G♯5, 3, 🎵B5, 6, 🎵D6, 🎵C♯6, 24
  SoundJumpConditional2(MusicData_7cc0, MusicData_7dca)
; data ends at $7cbf

MusicData_7cc0:
  SoundEnvelope(248, 8, 48, 2, 8) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 1, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundKeyUp()
.db 48, 🎵A5, 3, 🎵F♯5, 🎵A5, 6, 🎵B5, 🎵G5, 🎵B5, 12, 🎵C♯6, 🎵A5, 6, 🎵F♯5, 🎵D6, 🎵C♯6, 🎵G♯5, 🎵G♯5, 3, 🎵E5, 🎵B5, 12, 🎵F♯6, 6, 🎵D6, 🎵A5, 🎵F♯5, 🎵B5, 24
  SoundJumpConditional2(MusicData_7cee, MusicData_7dca)
; data ends at $7ced

MusicData_7cee:
  SoundEnvelope(200, 3, 60, 4, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundChangeVolume(+2)
.db 🎵A5, 12, 6, 🎵B5, 🎵C♯6, 12, 12, 🎵D6, 🎵B5, 6, 🎵G♯5, 🎵B5, 12, 🎵A5, 3, 🎵D6, 🎵G6, 🎵A6, 🎵B5, 12, 🎵D6, 🎵A5, 🎵G♯5, 🎵A5, 6, 🎵D6, 🎵C♯6, 🎵E6, 🎵E6, 🎵C♯6, 🎵E6, 🎵C♯6, 3, 🎵A5
  SoundChangeVolume(-2)
  SoundEnvelope(200, 8, 60, 4, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
.db 🎵B5, 6, 6, 🎵G♯5, 🎵E6, 🎵E6, 🎵E6, 🎵C♯6, 🎵C♯6, 3, 🎵E6
  SoundEnvelope(200, 8, 60, 4, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
.db 🎵E6, 12, 🎵D6, 3, 🎵C♯6, 🎵B5, 6, 6, 🎵G♯5, 🎵C♯6, 🎵B5
  SoundJumpConditional2(MusicData_7d4b, MusicData_7dca)
; data ends at $7d4a

MusicData_7d4b:
  SoundEnvelope(200, 8, 60, 8, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
.db 🎵A6, 6, 🎵F♯6, 🎵A5, 🎵C5, 🎵A♯5, 🎵C♯6, 🎵G6, 🎵A♯6
  SoundChangeVolume(-1)
.db 🎵A5, 🎵E6, 🎵C♯6, 🎵F♯5
  SoundEnvelope(248, 16, 32, 2, 8) ; Attack rate, decay rate, sustain level, sustain rate, release rate
.db 🎵A5, 24
  SoundChangeVolume(+1)
  SoundJumpConditional2(MusicData_7d74, MusicData_7dca)
; data ends at $7d73

MusicData_7d74:
  SoundEnvelope(136, 20, 32, 4, 4) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 1, 1, 6) ; Delay, delta, delta frames, flip frames
  SoundKeyUp()
.db 24, 🎵G♯5, 6, 🎵F♯5, 🎵C♯6, 12, 🎵A6, 🎵E6, 6, 🎵C♯6, 🎵A♯6, 12, 🎵G6, 6, 🎵D♯6, 🎵A6, 🎵E6, 🎵G6, 🎵D6, 🎵D6, 🎵B5, 🎵A6, 12, 🎵B5, 6, 🎵G♯5, 🎵B5, 🎵E6, 🎵F♯6, 12, 🎵E6, 🎵A6, 6, 🎵A5, 🎵E6, 🎵C♯6, 🎵B5, 🎵G♯5, 🎵E6, 🎵B5, 🎵A5, 9, 🎵B5, 3, 🎵F♯5, 🎵D5, 🎵A5, 6, 🎵E6, 🎵C♯6, 3, 🎵A5, 🎵A6, 🎵C♯7, 9
  SoundKeyUp()
.db 24, 🎵A5, 6, 🎵F♯5, 🎵D6, 12, 🎵E6, 6, 🎵C♯6, 🎵B5, 🎵E6, 🎵F♯6, 24
  SoundJumpConditional2(MusicData_76fc, MusicData_7901)
; data ends at $7dc9

MusicData_7dca:
  SoundEnvelope(200, 8, 60, 8, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundKeyUp()
.db 48, 🎵D6, 3, 🎵B5, 🎵G5, 🎵B5, 🎵G♯5, 🎵B5, 🎵E6, 🎵D6, 🎵C5, 6, 🎵A5, 🎵F♯5, 🎵G5
  SoundKeyUp()
.db 48, 🎵D6, 3, 🎵E6, 🎵C♯6, 🎵A5, 🎵F♯5, 6, 🎵A5
  SoundEnvelope(200, 8, 60, 8, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(12, 2, 1, 8) ; Delay, delta, delta frames, flip frames
.db 🎵B5, 6, 🎵G♯5, 🎵A5, 🎵C♯6, 🎵D6, 3, 🎵E6, 🎵F♯5, 6, 3, 🎵A5, 🎵D6, 🎵F♯6, 🎵A5, 🎵D6, 🎵C♯5, 🎵F♯5, 🎵D6, 🎵A5, 🎵F♯5, 🎵D6, 🎵E6, 🎵C♯6, 🎵A5, 🎵A5, 🎵B5, 🎵G5, 🎵D6, 🎵B5, 🎵E5, 🎵F♯5, 🎵C♯6, 🎵A5, 🎵D5, 🎵F♯5, 🎵C♯6, 🎵G5, 🎵F♯5, 🎵D5, 🎵A5, 🎵A5, 🎵G5, 🎵A5, 🎵E5, 🎵F♯5, 🎵G5, 🎵B5, 🎵G5, 🎵C♯6, 🎵A5, 🎵A5, 🎵F♯5, 🎵F♯5, 🎵C♯6, 🎵B5, 🎵B5, 🎵G5, 🎵A5, 🎵F♯5, 🎵F♯5, 🎵D5
  SoundJumpConditional2(MusicData_7e3d, MusicData_794a)
; data ends at $7e3c

MusicData_7e3d:
.db 🎵E6, 6, 🎵C♯6, 🎵A5, 12
  SoundEnvelope(216, 16, 48, 4, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
  SoundSetVibrato(16, 1, 1, 8) ; Delay, delta, delta frames, flip frames
  SoundKeyUp()
.db 30, 🎵F♯5, 6, 🎵C♯6, 3, 🎵A5, 9, 6, 🎵D5, 🎵B5, 🎵G5, 🎵A5, 3, 🎵D6, 🎵C♯6, 🎵D6, 🎵B5, 12, 🎵E6, 6, 🎵A5, 🎵C♯6, 12, 🎵B5, 6, 🎵D6, 🎵C♯6, 12, 🎵B5, 6, 🎵G5, 🎵A5, 🎵D6, 🎵A5, 🎵D6, 🎵B5, 12
  SoundJump(MusicData_7c6d)
; data ends at $7e75

SFX90_7E76:
.db 2 ; channels
  ChannelHeader $80, PSG1, 1, MusicData_7e90, +0, $00, 1, 1
  ChannelHeader $80, PSG2, 1, MusicData_7e89, +0, $00, 1, 1

MusicData_7e89:
  SoundStereo(10)
  SetFadeDependentAttenuation(1)
  SoundJump(MusicData_7e96)
; data ends at $7e8f

MusicData_7e90:
  SoundDetune(+10)
  SoundStereo(1)
  SetFadeDependentAttenuation(0)
  SoundGetGlobalTranspose()
  SoundEnvelope(255, 1, 255, 0, 0) ; Attack rate, decay rate, sustain level, sustain rate, release rate
.db 🎵D♯8, 3, 🎵F♯8, 🎵G♯8
  SoundChangeVolume(+2)
  SoundTranspose($ff)
  SoundLoop(0, 4, MusicData_7e9d) ; index, count, location
; data ends at $7ea9

; Orphaned/unused?
MusicData_7eaa:
.db 🎵D♯8, 3, 🎵F♯8, 3, 🎵G♯8, 3
  SoundChangeVolume(+2)
  SoundTranspose(+1)
  SoundLoop(0, 2, MusicData_7eaa) ; index, count, location
; data ends at $7eb8

SFX91_7EBA:
.db 1 ; channels
  ChannelHeader $80, PSG3, 1, MusicData_7ec4, +0, $00, 7, 1

MusicData_7ec4:
  SoundRawPSG($e7)
  SoundSetVibrato(1, 1, 253, 111) ; Delay, delta, delta frames, flip frames
  SoundEnvelope(255, 16, 32, 6, 20) ; Attack rate, decay rate, sustain level, sustain rate, release rate
.db 🎵F♯8, 3, 🎵D♯7, 3
  SoundChangeVolume(+2)
  SoundSustain()
  SoundLoop(0, 5, MusicData_7ed3) ; index, count, location
; data ends at $7edc

.db $F2 ; junk?

SFX92_7EDE:
.db 1 ; channels
  ; Flag sets us to raw PSG mode?
  ChannelHeader $88, PSG1, 1, MusicData_7ee8, +0, $00, 0, 0
MusicData_7ee8:
  SoundRawPSG($e3)
  SoundSetVibrato(1, 1, 16, 5) ; $F0 $01 $01 $10 $05
  SoundStereo($01) ; $FF $01
; Now the raw data...
.db $00, $30, $02 ; $030, 2
  SoundStereo($10)
.db $00 $5D $02 ;
  SoundStereo($00)
.db $00 $E3 $03
  SoundChangeVolume(+2)
  SoundLoop(0, 5, MusicData_7efb)
  SoundEnd()

SFX93_7F06:
.db 2 ; channels
  ChannelHeader $80, PSG1, 1, MusicData_7f19, +0, $00, 0, 0
  ChannelHeader $80, PSG2, 1, MusicData_7f19, +0, $00, 0, 0

MusicData_7f19:
  SoundDetune(-1)
  SoundSetVibrato(1, 2, 9, 6) ; Delay, delta, delta frames, flip frames
.db 🎵C5, 4, 🎵D6, 🎵C6, 🎵E6, 🎵F6, 🎵C♯7, 🎵G6, 🎵A6
  SoundSustain()
.db 🎵C6, 2
  SoundChangeVolume(+1)
  SoundLoop(0, 8, MusicData_7f29) ; index, count, location
; data ends at $7f32

SFX94_7F34:
.db 2 ; channels
  ChannelHeader $80, PSG1, 1, MusicData_7f47, +0, $00, 0, 1
  ChannelHeader $80, PSG2, 1, MusicData_7f49, +0, $00, 0, 1

MusicData_7f47:
  SoundDetune(+3)
  SoundSetVibrato(9, 3, 192, 4) ; Delay, delta, delta frames, flip frames
.db 🎵G5, 3, 🎵A5, 5, 🎵D6, 5
  SoundChangeVolume(+2)
  SoundLoop(0, 8, MusicData_7f50) ; index, count, location
; data ends at $7f5a

MusicData_7f49:
  SoundSetVibrato(9, 3, 192, 4) ; Delay, delta, delta frames, flip frames
.db 🎵G5, 3, 🎵A5, 5, 🎵D6, 5
  SoundChangeVolume(+2)
  SoundLoop(0, 8, MusicData_7f50) ; index, count, location
; data ends at $7f5a

SFX95_7F5C:
.db 1 ; channels
  ChannelHeader $88, PSG3, 1, MusicData_7f66, +0, $00, 0, 5

MusicData_7f66:
  SoundRawPSG($e4)
.db 0, 16, 2
  SoundEnd
; data ends at $7f6b

SFX96_7F6C:
.db 1 ; channels
  ChannelHeader $88, PSG3, 1, MusicData_7f76, +0, $00, 0, 0

MusicData_7f76:
  SoundRawPSG($e7)
  SoundSetVibrato(1, 1, 38, 64) ; Delay, delta, delta frames, flip frames
.db 0
  SoundKeyUp()
.db 3, 0, 48, 6, 0, 48, 12
  SoundChangeVolume(+2)
  SoundLoop(0, 6, MusicData_7f83) ; index, count, location
; data ends at $7f8c

SFX90_7F8E:
.db 2 ; channels
  ChannelHeader $80, PSG1, 1, MusicData_7fa1, +0, $00, 0, 0
  ChannelHeader $80, PSG2, 1, MusicData_7fa3, +0, $00, 0, 0

MusicData_7fa1:
  SoundDetune(+1)
  SoundSetVibrato(6, 1, 2, 8) ; Delay, delta, delta frames, flip frames
  SoundEnvelope(180, 6, 20, 10, 30) ; Attack rate, decay rate, sustain level, sustain rate, release rate
.db 🎵D♯8, 10
  SoundStereo(1)
.db 🎵G8, 2
  SoundSustain()
  SoundStereo(10)
.db 2
  SoundSustain()
  SoundStereo(0)
.db 4
  SoundChangeVolume(+2)
  SoundLoop(0, 5, MusicData_7fb0) ; index, count, location
; data ends at $7fc2
