# NOVA Modular 2D Rig Architecture

## Product decision

NOVA uses a modular 2D character rig. The body, face, hair, outfit, and accessories are separate rig modules. Hair and outfit do not share the body skeleton as one merged rig. They receive selected body/head motion as inputs and preserve their own local rig parameters and secondary-motion simulation.

## Module ownership

| Module | Owns | Follows |
|---|---|---|
| Body | torso, pelvis, arms, hands, legs, body pose | character pose controller |
| Face | eyes, blink, brows, mouth/visemes, expressions | head anchor |
| Hair | fringe, side/back hair sections, ties/clips | head/neck motion, then its own secondary motion |
| Outfit | jacket, sleeves, skirt/panels, loose fabric | torso/shoulder/pelvis anchors, then its own secondary motion |
| Accessories | hair clips, ribbons, dangling details | selected head/body anchor, own secondary motion where appropriate |

## Motion flow

1. The character controller produces a normalized body pose (head, torso, shoulder, pelvis).
2. The modular rig coordinator sends each module only its configured anchor motion and follow weights.
3. Each module applies its own local rig deformation.
4. The renderer runs independent secondary motion for hair and outfit. Their spring/physics state is not shared.
5. The renderer composites the modules in authored draw order and applies face/expression parameters.
6. When the body stops, each module settles independently before returning to idle.

A head turn can move the hair anchor while hair tips lag and settle. A torso turn can move outfit anchors while loose sleeves or skirt panels react independently. The follow relationship is input synchronization, not skeleton inheritance.

## Required asset package

The final character artist/model source should provide:
- body base and named body anchors;
- face layers and expression/mouth shapes;
- hair separated into front, side, back, and independently movable locks;
- outfit separated into torso, sleeves, skirt/panels, and details that need independent motion;
- accessories as separate layers when they sway;
- masks/occlusion artwork and draw order;
- per-module rig source and parameter names;
- neutral pose and matching alignment/pivot metadata.

Do not auto-cut a single flattened character sheet and call it a production rig. That can create inaccurate hidden areas and broken deformation. The final artwork must be prepared as layered assets or a rigged source.

## Runtime contract

The file lib/features/character/nova_modular_rig.dart defines platform-neutral module bindings and pose frames. It does not draw the character or simulate physics. A renderer adapter must connect these contracts to the chosen 2D runtime (for example, a compatible Live2D runtime, Rive, or a sprite/mesh renderer).

Each module must support independent:
- local transforms and deformation;
- secondary motion settings (stiffness/damping or equivalent);
- enable/disable and outfit/hairstyle replacement;
- reset/settle behavior after interruption;
- asset validation and graceful missing-module fallback.

## Acceptance tests for final delivery

- Head turns drive the hair anchor, while hair tips show independent delayed motion.
- Torso/shoulder/pelvis movement drives outfit anchors, while loose clothing sections react independently.
- Changing outfit does not reset the body or face rig.
- Changing hairstyle does not reset the body or outfit rig.
- Body pose can be interrupted; each module settles without snapping.
- Face expressions and mouth motion remain aligned with the head.
- Portrait, landscape, and Windows layouts preserve module alignment.
- Performance and memory are tested on the target Infinix phone and a Windows build.

## Current implementation boundary

The coordinator is a renderer-neutral foundation only. Actual mesh deformation, physics simulation, visual playback, and the final character cannot be marked complete until a renderer adapter and the user's layered/rigged final artwork are integrated and tested.
