# NOVA Character Runtime — Animated 2D Companion

## Product decision

NOVA's on-screen character is a **2D anime character with animation and interaction**, not a 3D model. The approved emerald-haired character sheet is the current visual direction. The white-haired character sheet is an alternate outfit/character reference only; it does not silently replace the main identity.

The final character artwork and layered animation source will be supplied by the user later. Until then, do not substitute a generic face icon, emoji, unrelated stock character, or invented character art and present it as NOVA.

## Required character presentation

- Front-facing full/three-quarter character presentation on Home, sized as the visual focus.
- Preserve the approved face, emerald bob hairstyle, teal highlights/eyes, and black/white/cyan futuristic outfit direction from the current primary reference.
- Transparent character artwork over the app's own futuristic control-room background.
- Character remains a 2D asset; depth/parallax effects are optional visual effects and must not turn it into a 3D model.
- Support portrait and landscape layouts, plus a desktop companion presentation on Windows.

## Animation system

Build the runtime around named animation states so final artwork can be connected without redesigning screens:

| State | Expected behavior |
|---|---|
| idle | subtle breathing, blinking, hair/accessory sway |
| greeting | short welcoming gesture/expression |
| listening | attentive expression while voice input is active |
| thinking | restrained thinking expression/loop |
| speaking | mouth/lip-sync frames or parameter animation driven by speech |
| happy | positive reaction |
| confused | questioning expression |
| surprised | brief surprised reaction |
| touch_reaction | reacts to a user tap/click, with cooldown |
| sleeping / hidden | calm resting state or character hidden in System Mode |

Animations must be subtle, interruptible, and return to idle when complete. Avoid rapid looping, excessive movement, and battery-intensive continuous effects.

## Asset contract

Prefer a layered 2D rig source (for example, a Live2D-compatible model) when the user supplies one. Also support a sprite/PNG-sequence fallback so the project is not locked to one vendor/runtime.

Expected logical layers/parameters where available:
- face/head, eyes/blinks, eyebrows, mouth/visemes
- front/back hair and hair accessories
- torso/outfit, sleeves, hands, legs/boots
- expression and pose variants

Do not fabricate missing layers from the reference sheet and claim they are production-ready. The four-view character sheet is a design reference, not a rigged animation asset.

## Interaction contract

- Tap/click: play a brief approved reaction; repeated input is rate-limited.
- Voice listening: switch to listening state.
- Speech output: animate mouth using available audio timing/viseme data; if unavailable, use a restrained speaking loop.
- Agent status: map task states to neutral character expressions without implying actions were completed when they were not.
- System Mode: prioritize agent/system workspace; character may be minimized or shown as a compact companion.
- Interactive Mode: show the character prominently and enable touch/click, expression, voice, and greeting reactions.

## Cross-platform architecture

Share the character state model, animation names, asset manifest, and interaction rules across Android and Windows. Use platform-appropriate presentation:
- Android: in-app companion first; optional floating/Dynamic Island presentation only after explicit overlay permission and compatibility checks.
- Windows: desktop companion/window presentation with optional always-on-top behavior controlled by the user.

Both platforms must use the same NOVA identity and behavior. Do not treat Windows as a scaled phone screen.

## Acceptance criteria before calling the character feature complete

1. The approved user-supplied final character asset is integrated; no generic placeholder remains.
2. Idle, blink, greeting, listening, thinking, speaking, and touch/click reactions are demonstrated.
3. Animation can be interrupted and returns to idle safely.
4. Character remains visually consistent in portrait, landscape, and Windows layouts.
5. Performance and memory use are checked on the target Android phone and a Windows build.
6. Tests verify state transitions and missing-asset fallback behavior.
7. The user reviews the visual result before it is called final.

## Current limitation

The supplied character sheets are static multi-view references. They do not contain separated layers, rig parameters, or animation frames. The final animated character cannot honestly be completed until a rigged source or suitable layered/sprite assets are supplied. Development can prepare the runtime and screens now, but must not pretend the character is animated before those assets exist.
