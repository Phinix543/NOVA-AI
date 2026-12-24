# NOVA AI — Master Feature Delivery Checklist

This document is the authoritative scope for the NOVA AI Android and Windows 11 applications. Items are **planned until implemented and verified**. A UI placeholder does not count as a completed feature.

## Product principles
- NOVA is an AI Agent, not merely a chat screen.
- Long-term direction: advanced intelligence / ASI aspiration. Never claim ASI-level capability unless independently demonstrated; current deliverables must be described accurately.
- Hybrid Intelligence: cloud reasoning for complex tasks; local inference/logic for fast interaction, limited offline capability, privacy-sensitive operations and device integration.
- User approval is required before sensitive or consequential actions. Memory must be user-controlled.
- Android and Windows 11 should have feature parity where platform APIs permit; document platform-specific limitations.
- Visual identity: original dark futuristic gaming interface, emerald/neon green and cyan/teal accents. Mora/RedMagic/ReyLand references are inspiration for layout/interaction only, not assets or copied proprietary implementation.

## 1. Foundation and release quality
- [ ] Stable shared application architecture and navigation.
- [ ] Responsive Android phone UI and Windows 11 desktop UI.
- [ ] Persistent settings and robust error/loading/empty states.
- [ ] Permission, privacy, accessibility and offline/error handling.
- [ ] Automated unit/widget/integration tests for core flows.
- [ ] CI builds Android APK and Windows 11 artifact from the same release commit.
- [ ] Verify artifacts can be downloaded and launched; publish release notes and checksums.
- [ ] Do not mark a feature complete until tests and platform verification pass.

## 2. NOVA Intelligence / AI Agent
- [ ] Hybrid cloud + local routing with capability/availability-aware task selection.
- [ ] Chat interface with streaming responses, cancellation and retry.
- [ ] Agent task planning, decomposition, progress, results and recovery.
- [ ] Tool/action execution with explicit user approval for sensitive actions.
- [ ] System Mode and Interactive Mode, with clear behavior differences.
- [ ] User-controlled long-term memory: inspect, edit, pause and clear.
- [ ] Contextual personalization with transparent controls.
- [ ] Limited offline assistant behavior and graceful cloud-unavailable fallback.
- [ ] Security boundaries for prompts, tools, files and external content.

## 3. Character, animation, Dress Up and voice
- [ ] Official 2D anime NOVA character as the primary in-app character (not a 3D replacement).
- [ ] Idle animation, expressions, tap/click reactions and speech mouth-sync.
- [ ] Natural character voice; avoid robotic delivery. Support language/voice settings.
- [ ] Dress Up screen and optional skins; preserve the official base skin.
- [ ] Outfit-specific rig/weights or compatible independent clothing rig for every outfit.
- [ ] Validate outfit deformation against body/idle/talk/movement animations.
- [ ] Optional skin A: long silver/white hair fading mint/emerald/cyan, green/cyan accessories, white/black futuristic outfit with teal details.
- [ ] Optional skin B: short dark emerald bob with teal highlights, white/black futuristic outfit with cyan details.
- [ ] Asset licensing and attribution review for all bundled character/audio assets.

## 4. Dynamic Island / Notch / Dock
- [ ] Android Dynamic Island/Notch companion and Windows desktop companion equivalent.
- [ ] Chibi NOVA only in the compact/overlay island; main app character remains non-chibi.
- [ ] Compact head-only and expanded upper-body states.
- [ ] Floating Dynamic style and flush Notch style.
- [ ] Auto-hide in fullscreen and optional bottom Dock.
- [ ] Pull-down/open interaction; landscape placement support.
- [ ] Configurable layout; requested compact arrangement: chibi on the left, battery and clock on the right (clock to the right of battery).
- [ ] Touch interactions on Android and hover/click/scroll/drag interactions on desktop where supported.
- [ ] Media controls/lyrics when available, Bluetooth earbud status, reminders, weather, calendar/to-do, timer/Pomodoro, focus, clipboard/transfers/downloads, privacy/connectivity status.
- [ ] Screenshot/recording integrations only through supported OS APIs and explicit permissions.
- [ ] Respect Android background execution, overlay permissions, Windows startup and notification policies.

## 5. Companion modules
- [ ] Care: reminders, routines, hydration and eye-rest prompts.
- [ ] Technology: technology information and permitted device controls.
- [ ] Live: current/live information with source and freshness indicators.
- [ ] Game Assistant: companion utilities and optional cosmetic FPS crosshair only; no gameplay automation or anti-cheat evasion.
- [ ] NOVA Dock and complete settings.
- [ ] In-app NOVA conversation/notification thread for reminders, task progress, alerts and updates.
- [ ] Notification category controls: mute, pause and configure.
- [ ] Android live wallpaper mode (optional and permission-aware).
- [ ] Windows desktop wallpaper/companion mode, separately adapted to desktop behavior.

## 6. Android ↔ Windows pairing
- [ ] Windows app displays a short-lived, single-use pairing QR code.
- [ ] Android phone scans the laptop QR code to initiate pairing.
- [ ] Secure authenticated pairing, confirmation on both devices, revocation and device list.
- [ ] Encrypted transport and least-privilege permissions.
- [ ] User-approved clipboard, notification and file/transfer synchronization.
- [ ] Cross-device status and optional notification when the other device becomes inactive/unreachable.
- [ ] Reconnect, timeout, duplicate pairing and offline recovery tests.

## 7. Visual and interaction requirements
- [ ] Home composition: NOVA centered, Dress Up on the right, navigation on the left, feature shortcuts at the bottom, Sound and Settings top-right.
- [ ] Adapt the supplied Mora-like layout structure without copying its assets or proprietary design.
- [ ] Dark futuristic room/space-window background with cyan/teal neon accents where supplied assets are available.
- [ ] Android portrait splash and separate 16:9 Windows landscape splash.
- [ ] Keep the interface clean, readable and not overcrowded.

## 8. Definition of done
A feature is complete only when:
1. Real behavior is implemented (not just a button, mock screen or TODO).
2. Relevant automated tests pass.
3. It is manually verified on its target platform, or the limitation is explicitly documented.
4. Permissions, privacy, failure and offline cases are handled.
5. Android/Windows parity is checked and exceptions are documented.

## Delivery sequence
1. Foundation, CI and release reliability.
2. AI Agent core, hybrid routing, memory and chat.
3. Character runtime, rigging, Dress Up and voice.
4. Companion modules and NOVA notification thread.
5. Dynamic Island/Notch and Dock on both platforms.
6. Secure Android–Windows pairing and synchronization.
7. Live wallpaper/desktop companion, polish and full release verification.

## Current verified baseline (update as work is proven)
- Task Board / local task persistence has been added in the foundation branch.
- A prior CI run was still in progress when this checklist was created; do not infer build success.
- The remaining items above are not claimed complete.
