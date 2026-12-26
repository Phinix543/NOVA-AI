# AUREVA AI — Master Feature Delivery Checklist

This document is the authoritative scope for the AUREVA AI Android and Windows 11 applications. Items are **planned until implemented and verified**. A UI placeholder does not count as a completed feature.

## Product principles
- AUREVA is an AI Agent, not merely a chat screen.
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

## 2. AUREVA Intelligence / AI Agent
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
- [ ] Official 2D anime AUREVA character as the primary in-app character (not a 3D replacement).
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
- [ ] Chibi AUREVA only in the compact/overlay island; main app character remains non-chibi.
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
- [ ] AUREVA Dock and complete settings.
- [ ] In-app AUREVA conversation/notification thread for reminders, task progress, alerts and updates.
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
- [ ] Home composition: AUREVA centered, Dress Up on the right, navigation on the left, feature shortcuts at the bottom, Sound and Settings top-right.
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

## Parallel implementation workstreams
Workstreams are developed concurrently behind shared contracts. Integrate and test at each merge boundary; platform-specific dependencies may still require staged integration.

- [ ] **Track A — Agent intelligence:** provider abstraction, hybrid routing, chat streaming, task planning/execution approvals, offline fallback and security.
- [ ] **Track B — Memory and user experience:** persistent user-controlled memory, settings, conversation history, AUREVA notification thread and notification controls.
- [ ] **Track C — Live2D character:** Live2D runtime integration, model/texture/motion assets, expressions, physics, lip-sync, Dress Up, outfit-specific rig validation and optional skins.
- [ ] **Track D — Companion UI and OS features:** responsive Home, Dynamic Island/Notch, Dock, Care, Technology, Live and Game Assistant modules.
- [ ] **Track E — Cross-device and desktop:** Windows companion, laptop QR display, Android QR scanner, secure pairing, device status and approved synchronization.
- [ ] **Track F — Platform delivery and QA:** Android/Windows CI, permissions, accessibility, automated tests, artifact checks, launch verification and release packaging.

## Integration gates
1. Shared interfaces and data contracts agreed across tracks.
2. Each track supplies working code and tests; no UI-only placeholder counts.
3. Cross-track integration tests cover agent↔memory, character↔voice, overlay↔OS, and pairing↔sync.
4. Android and Windows builds run from the same commit; artifacts and checksums are recorded.
5. Release is complete only after both platforms are launched and manually verified.

## Current verified baseline (update as work is proven)
- Task Board / local task persistence has been added in the foundation branch.
- Local memory service and its tests have been added.
- CI run `51549804550` for commit `39df5ea40435c39705b2333144a17158a8ff8af1` completed successfully: Android APK and Windows artifacts were uploaded; both jobs ran `flutter test` and the respective release build.
- This verifies the current foundation build only. The feature checkboxes above remain unverified until their real implementations, tests and platform checks are complete.

## 9. ReyLand functional-parity target (original AUREVA implementation)

Reference scope: public ReyLand feature catalogue. This section defines functional inspiration only; AUREVA must use its own UI, code, branding, character and interaction design. Each item remains planned until real behavior, tests and platform checks are complete.

### Dynamic Island and desktop dock
- [ ] Compact island with hover/tap expansion, tab switching, drag/position controls and fullscreen auto-hide.
- [ ] Optional Windows bottom dock with pinned apps, folders, running-app indicators, previews and configurable appearance.
- [ ] Status capsule for Wi-Fi, Bluetooth, volume, battery, clock, brightness and Caps Lock where supported.
- [ ] Smooth media progress ring and notification attention animations.

### Media and connected accessories
- [ ] Detect active Windows/Android media sessions and show title, artist, artwork and playback controls.
- [ ] Synchronized lyrics with seek adjustment and correction/report controls where a lawful lyrics source is available.
- [ ] Optional compact lyrics overlay for borderless fullscreen games.
- [ ] Bluetooth earbuds connection and battery status when exposed by the OS.

### Daily life, health reminders and productivity
- [ ] Calendar, agenda, public holidays and editable to-do list.
- [ ] Offline prayer-time calculations with selectable supported calculation method and manually selected city; optional adhan reminder/audio.
- [ ] Timer, stopwatch, movable timer pill and Pomodoro/focus sessions.
- [ ] Hydration and eye-rest reminders with user-configurable intervals and quiet hours.
- [ ] Weather and near-term rain alerts using a documented weather provider and user-selected location.

### Files, capture and cross-device
- [ ] File shelf: temporarily collect, preview and move user-selected files using supported OS file APIs.
- [ ] Screenshot: full-screen and selected-area capture, with save-location controls.
- [ ] Screen recording with explicit start/stop and microphone permission controls.
- [ ] Clipboard history for text/images, optional and user-controlled; exclude one-time codes and sensitive fields.
- [ ] Browser download progress for supported browsers where public OS/browser integration permits.
- [ ] Secure laptop-to-phone pairing: laptop displays short-lived QR; phone scans; both devices confirm; revoke pairing at any time.
- [ ] Send selected files and text both directions over the local network with authenticated, encrypted transport.

### Notifications, meetings and privacy indicators
- [ ] Notification summaries with source-app identity, expandable message text, copy action and open-source-app action where supported.
- [ ] One-time codes must be handled transiently and must never be retained in clipboard history or logs.
- [ ] Meeting mode for supported conferencing apps, with clear mic state and a user-confirmed mute action only when OS integration allows it.
- [ ] Camera/microphone use indicators based on supported OS privacy APIs; never record or intercept those streams.
- [ ] Internet connectivity lost/restored notices.
- [ ] Notification controls: pause, mute categories, quiet hours and per-app settings.

### AUREVA companion and personalization
- [ ] Original Nemi/AUREVA companion reactions driven by media, idle state and permitted device status; cosmetic only.
- [ ] Theme and accent customization using AUREVA's emerald/cyan identity.
- [ ] Indonesian and English language switching without restart.
- [ ] Settings for island size, dynamic/notch layout, monitor placement, auto-hide and optional dock.

### Mandatory Android + Windows feature-parity matrix

The following is a release requirement: every user-facing ReyLand-inspired feature must have an Android implementation and a Windows 11 implementation wherever the platform exposes a supported API. A feature must not be marked complete based solely on one platform.

| Feature family | Android target | Windows 11 target |
|---|---|---|
| Companion / island / dock | Compact overlay, expanded companion, notifications, supported status | Desktop companion, configurable dock, hover/click/drag, supported status |
| Media / lyrics | Android media-session metadata and controls; lawful lyrics source | Windows media-session metadata and controls; lawful lyrics source |
| Calendar / tasks / timer | Local agenda, tasks, timer, Pomodoro, reminders | Local agenda, tasks, timer, Pomodoro, reminders |
| Notifications / privacy | Notification listener only with explicit user grant; supported privacy indicators | Windows notifications and supported camera/mic privacy indicators |
| Clipboard / file shelf | User-approved clipboard and file sharing using Android APIs | User-approved clipboard history and file shelf using Windows APIs |
| Screenshot / recording | MediaProjection consent flow; screenshot via supported Android APIs | Windows Graphics Capture / supported capture APIs with clear consent |
| QR pairing / transfer | Scan laptop QR, confirm pairing, send/receive selected files | Display short-lived QR, confirm pairing, send/receive selected files |
| Weather / prayer / care | Provider-backed weather, offline prayer calculations, configurable reminders | Same data and settings, desktop notifications and reminders |
| Bluetooth / connectivity | Android Bluetooth and connectivity APIs with permissions | Windows Bluetooth and network APIs with permissions |

Parity acceptance:
- [ ] Each feature family has a real Android implementation and tests.
- [ ] Each feature family has a real Windows 11 implementation and tests.
- [ ] Shared data models, settings, localization and permission explanations are consistent.
- [ ] Platform-specific API gaps are documented with a safe equivalent; never silently omit a platform.
- [ ] Android and Windows Release artifacts are built from the same commit.
- [ ] Manual smoke tests are recorded for both platforms before a release is called complete.

### Platform delivery rules
- Windows 11 is the primary target for dock, desktop notifications, media sessions, downloads, screen capture and window previews.
- Android receives equivalent functions only where Android APIs and permissions support them; use Android-native notifications, media sessions, sharing and QR pairing rather than pretending Windows-only APIs exist.
- Never silently request broad permissions. Explain each permission, request it only when the feature is enabled, and provide an off switch.
- Do not claim feature parity where an OS limitation prevents it. Record the limitation and offer the closest supported alternative.
- Deliver in vertical slices: (1) calendar/to-do/timer and island navigation, (2) media and notifications, (3) shelf/capture/clipboard, (4) QR pairing and file transfer, (5) weather/prayer/health reminders, (6) desktop dock and advanced status integrations.
