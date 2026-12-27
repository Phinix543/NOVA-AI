# AUREVA Cross-Platform Dynamic Island Feature Specification

Status: approved product scope / implementation not yet verified.
Target platforms: Android phone and Windows 11 desktop/laptop.
Reference: user-provided ReyLand feature inventory. ReyLand is a feature reference only; AUREVA must retain its own original interaction design, visual identity, and character assets.

## Product requirements

- Include the complete feature inventory below in both Android and Windows editions.
- Aim for feature parity. Where an operating-system API differs or is unavailable, implement the closest native equivalent and document the limitation; do not silently omit the feature.
- Shared AUREVA account/device pairing and settings should keep supported data consistent across phone and PC.
- Keep the AUREVA visual language: dark surfaces, emerald/neon green and cyan accents, clean compact layout, AUREVA character and Nemi companion.
- Support Indonesian and English, switchable without restarting where the platform permits.
- Distinguish planned, implemented, built, and device-tested states. A successful build alone does not prove a feature works.
- Request permissions transparently and provide per-feature controls, especially for microphone, camera, notifications, overlay, screen capture, clipboard, and background operation.

## Feature inventory — required on Android and Windows

### 1. Music and audio
- Integrate supported music players and media sessions, including Spotify, YouTube where platform/API rules permit, and other system media players.
- Show synchronized, scrollable lyrics where licensed/available; allow per-track timing adjustment and user correction reports.
- Provide compact lyrics overlay while gaming/fullscreen where the OS allows it, without blocking controls.
- Gestures: scroll for volume and double-click for play/pause, configurable and discoverable.
- Detect Bluetooth earbuds/headsets connection and expose battery status when the OS/device provides it.
- Show playback ring/status in the optional desktop dock.

### 2. Prayer, wellbeing, and weather
- Offline prayer schedules using configurable calculation criteria, with Indonesia Kemenag method and coverage for supported Indonesian regencies/cities; include Malaysia city data if maintained and validated.
- Prayer countdown and configurable adhan audio; optionally pause/resume media around prayer time.
- Hydration reminders with editable target and schedule.
- Eye-rest reminders on configurable 20–60 minute intervals, with AUREVA/Nemi guided animation.
- Weather and rain alerts, including forecast-based notification for rain expected within approximately one hour when a reliable provider is available. Clearly show stale/offline data.

### 3. Productivity
- Today view: calendar, agenda, national holidays, and to-do items.
- Timer and stopwatch; allow multiple independent timer pills and repositioning where supported.
- Focus/Pomodoro mode (25-minute default, configurable) with optional notification suppression using platform-supported controls.
- Shelf: temporarily hold files and drag/drop them back out where supported.
- Screenshot capture for selected area or full screen and screen recording, using Android system capture consent and Windows capture APIs.
- Phone ↔ laptop pairing by QR for local Wi-Fi transfer of files and text.
- Optional clipboard history for text/images, with clear opt-in, retention controls, and sensitive-content exclusions.
- Download progress from supported browsers (Chrome, Edge, Firefox) through available extension/native integration; disclose unsupported cases.

### 4. Notifications and system status
- Interactive notification summaries with action to open the originating app where supported.
- OTP one-tap copy only with explicit user permission; OTP must never be added to clipboard history.
- Meeting mode for supported Zoom, Meet, and Teams clients; expose mute action only where integration/API permits.
- Camera/microphone privacy indicators reflecting OS-provided state; do not claim visibility beyond OS permissions.
- Internet disconnect/reconnect alerts.
- Caps Lock, volume, and brightness status indicators.

### 5. Character, appearance, and shell
- AUREVA/Nemi animated reactions to music and device context (sleepy/idle, excited to music, and device-load/battery states), using available telemetry and non-alarming wording.
- Themes: Matcha, Senja, Neon, plus customizable accent and robot eye colors.
- Optional Windows dock with magnifying icons, playback ring, and window previews.
- Dynamic Island and notch-style modes, configurable scale (75–130%), position on supported displays/monitors, and per-monitor behavior.
- Auto-collapse/auto-hide and hide while fullscreen/gaming when possible.
- Indonesian and English language switching without app restart where supported.
- Voice wake phrase support: “Hey AUREVA” and “Hey EUREVA” as aliases, with explicit opt-in, visible microphone state, pause/disable control, and local wake-word detection where feasible.

## Platform implementation notes

### Android
Use native Android capabilities for notification access, media sessions, Bluetooth status, overlay (where allowed), foreground/background work, screen capture consent, clipboard, and device status. Respect Android restrictions on background microphone and overlay use. Provide Android-specific permission explanations and settings shortcuts.

### Windows
Use Windows-native APIs for media sessions, notifications, screen capture/recording, audio endpoints, keyboard/system indicators, window previews, multi-monitor placement, and startup/background behavior. Use explicit supported integrations for browser download progress and meeting-app mute controls; do not promise universal support without a working integration.

### Cross-device services
Use QR pairing for trusted device enrollment and encrypted local-network transfer. Provide pairing revocation, device list, transfer confirmation, and clear status when devices are offline. Synchronize only user-approved settings/data.

## Acceptance checklist

- [ ] Feature matrix records Android and Windows implementation separately for every bullet above.
- [ ] Android build compiles and relevant tests pass; install and test on a physical Android device.
- [ ] Windows build compiles and relevant tests pass; install and test on Windows 11.
- [ ] Cross-device QR pairing and file/text transfer tested in both directions.
- [ ] Permission-denied, offline, unsupported-provider, and fullscreen cases have graceful fallbacks.
- [ ] Accessibility, keyboard/touch interaction, localization, and privacy controls reviewed.
- [ ] Release notes label each feature accurately as implemented and tested, partially supported, or planned.

This document defines the requested scope. It does not assert that any listed feature is already implemented or active.
