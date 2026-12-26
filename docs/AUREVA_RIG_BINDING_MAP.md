# AUREVA 2D Outfit Rig Binding Map

Status: source sheets inspected and mapped; runtime mesh rig is NOT yet complete.

This document records the user's existing source artwork. Do not ask the user to re-upload these files.

## Source artwork

| Library asset | Intended outfit family | Confirmed parts |
|---|---|---|
| `18348.png` | GT / dark teal signature outfit | face base and facial variants; back hair, bangs and locks; neck, torso, arms, hands and legs; top front/back; jacket panels and sleeves; skirt front/back; shoes and accessories |
| `18346.png` | White-mint / forest fantasy outfit | face and eye variants; bangs, back hair, side hair and strands; neck, torso, upper arms, forearms, hands, thighs and shins; top/corset front/back; skirt front/back; sleeves, gloves, coat-tail panels; stockings, boots and ornaments |
| `18345.png` | Emerald GT outfit | face base, eyes, brows, mouth and ears; back hair, bangs, side locks and ponytail parts; neck, torso, upper arms, forearms, hands and legs; bodysuit front/back and side panel; GT accessories |
| `PILOT_LAYER_CONTACT_SHEET.jpg` | Pilot layer naming reference | 16 named groups: face base; eyes/brows/mouth; front bangs; left side hair; back hair; right side hair/pony; hair accessory; body base; jacket front; jacket back; skirt; gloves/hands; legwear; shoes; tail-cloth panels; ornaments |

These are organized source sheets, not Cubism model files. Individual art parts still need to be exported as transparent layers, aligned to a shared neutral pose, and assigned pivots/meshes/weights.

## Shared rig hierarchy

- Root: root, body center, spine, chest, neck, head
- Face: face base, eye whites L/R, irises L/R, pupils L/R, upper/lower lids, brows L/R, mouth variants, ears L/R
- Hair: back hair, bangs, side hair L/R, hair strands, ponytail/accessories where present
- Body: torso, upper arms L/R, forearms L/R, hands L/R, thighs L/R, shins L/R
- Clothing per outfit: top/front and back, sleeves L/R, jacket front/back, skirt front/back, coat-tail panels, straps, gloves, stockings, boots, ornaments

## Outfit-specific motion groups

- GT dark teal (18348): shoulder cloth L/R, jacket hem L/R, skirt front/back, belt straps, hair side locks.
- White-mint fantasy (18346): sleeve puff L/R, skirt panels L/R, coat-tail outer L/R, coat-tail inner L/R, long hair strands, ornament sway.
- Emerald GT (18345): bodysuit front/back/side panels, ponytail, side locks, hair strands, accessory sway.

## Required binding and acceptance work

1. Crop/export each named component to its own transparent PNG; retain original proportions and do not redraw the reference.
2. Align layers to the same neutral body pose. Keep the body rig independent from each clothing rig.
3. Define pivots and mesh topology; bind clothing to the corresponding shared body joints.
4. Weight-test shoulders, elbows, wrists, hips and knees. Test skirt, sleeve, jacket, hair and coat-tail secondary motion separately.
5. Export the final Live2D Cubism model/project and runtime assets (for example model3 JSON, moc3 and physics3 JSON), or document an equivalent supported runtime.
6. Verify skin switching does not detach clothing, clip through the body, or alter the underlying body rig. Verify Android and Windows previews.

Until those model/runtime exports and deformation tests exist, the outfit rig must be described as mapped/prepared, not finished or installed.
