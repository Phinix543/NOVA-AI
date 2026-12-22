# NOVA Voice Identity and Audio Requirements

## Approved voice direction

NOVA's voice should combine the previously discussed Sweet & Natural and Cheerful & Expressive directions, with a cute quality. The result must remain believable and comfortable for extended listening.

- Voice presentation: feminine.
- Language: natural Bahasa Indonesia as the primary language; English may be supported.
- Character: cute, warm, sweet, friendly, cheerful, and expressive.
- Pitch: medium to medium-high, never shrill or exaggerated.
- Delivery: conversational rhythm, varied but restrained intonation, natural phrasing and pauses.
- Serious/helpful moments: calm, clear, and focused.
- Greetings and positive reactions: brighter and more energetic without sounding theatrical.
- Avoid: monotonous delivery, metallic/robotic timbre, over-pronounced syllables, excessive pitch shifts, forced childishness, and generic assistant-style announcements.

## Product decision

Do not use Speechma as the production voice source. Do not treat pitch/speed sliders or post-processing as a substitute for a convincing voice identity. The production voice must be evaluated from actual audio samples before adoption.

## Audio architecture

Keep voice generation behind a provider-neutral interface so the app can use a selected high-quality voice service without coupling UI code to one vendor.

Required capabilities:
- text-to-speech for Indonesian and English;
- streaming or low-latency playback where supported;
- cancellation when the user interrupts;
- controllable speaking rate and expressive style, without extreme pitch shifting;
- safe caching of generated audio with clear cache controls;
- explicit handling of network/provider errors and offline state;
- no fabricated audio or success states when generation fails.

## Character synchronization

- Character enters listening state while microphone input is active.
- Character enters speaking state only while audio is actually playing.
- Use provider timing/viseme data for mouth animation when available.
- If timing data is unavailable, use a subtle speaking loop rather than claiming precise lip-sync.
- Stop mouth animation immediately when playback ends or is interrupted.

## Privacy and consent

- Microphone access must be requested only when the user activates voice input.
- Show a clear listening indicator.
- Do not record or upload audio in the background.
- Explain provider processing and data retention before enabling a cloud voice provider.
- Keep provider credentials out of source code and APK assets; use a secure backend or an appropriate user-configured secret mechanism.

## Acceptance criteria

1. At least one real Indonesian audio sample is reviewed for naturalness before choosing the production voice.
2. A second sample demonstrates the cheerful/cute greeting style without exaggerated pitch.
3. A serious/helpful sample remains calm and intelligible.
4. Playback can be stopped or interrupted reliably.
5. Character speaking animation follows actual playback state.
6. No production voice is labelled final until the user has heard and approved the audio.
