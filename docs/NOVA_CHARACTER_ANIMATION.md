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

## Modular rig architecture

Hair and outfit must have **their own independent rigs**. They follow selected head/body motion through anchor bindings, but do not become children of one shared body skeleton. Their local deformation parameters and secondary-motion/physics state remain independent.

- Body rig owns the main body pose and anchor transforms.
- Face rig owns eye, blink, brow, mouth/viseme, and expression parameters.
- Hair rig owns separate fringe, side/back locks, and accessories.
- Outfit rig owns torso clothing, sleeves, skirt/panels, and loose fabric details.
- Each module receives configured motion inputs, then applies its own deformation and secondary motion.
- Changing a hairstyle must not reset body/outfit/face state; changing an outfit must not reset body/hair/face state.
- Hair and loose clothing must settle independently after body motion stops.

Implementation contract: see [NOVA Modular 2D Rig Architecture](NOVA_MODULAR_RIG.md) and the renderer-neutral coordinator at lib/features/character/nova_modular_rig.dart.

## Asset contract

Prefer a layered 2D rig source (for example, a Live2D-compatible model) when the user supplies one. Also support a sprite/PNG-sequence fallback so the project is not locked to one vendor/runtime.

Expected logical layers/parameters where available:
- face/head, eyes/blinks, eyebrows, mouth/visemes
- front/back hair and hair accessories, separated into independently movable locks
- torso/outfit, sleeves, hands, legs/boots, skirt/fabric panels
- expression and pose variants
- module pivots, masks/occlusion, and draw order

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
3. Hair and outfit rigs follow body motion while retaining independent secondary motion.
4. Outfit/hairstyle replacement does not reset unrelated rig modules.
5. Animation can be interrupted and returns to idle safely.
6. Character remains visually consistent in portrait, landscape, and Windows layouts.
7. Performance and memory use are checked on the target Android phone and a Windows build.
8. Tests verify state transitions and missing-asset fallback behavior.
9. The user reviews the visual result before it is called final.

## Current limitation

The supplied character sheets are static multi-view references. They do not contain separated layers, rig parameters, or animation frames. The modular coordinator is a renderer-neutral foundation, not a visual rig player. The final animated character cannot honestly be completed until a renderer adapter and the user's layered/rigged final artwork are integrated and tested.
