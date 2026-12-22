# NOVA AI
## Cross-Platform Personal AI Agent

NOVA AI is an original personal AI agent ecosystem for Android and Windows 11. Both platforms share core capabilities and visual identity while using platform-appropriate integrations.

## 1. Core features

- AI Agent, chat, voice, and user-controlled memory
- System Mode and Interactive Mode
- Animated 2D NOVA character, expressions, and reactions
- Dress Up: outfit and hairstyle variations
- Dynamic Island-style companion
- Live wallpaper, NOVA Care, NOVA Technology, NOVA Live
- Cosmetic Game Assistant, NOVA Dock, and settings
- Secure Android/Windows device pairing

## 2. Visual identity

- Black/dark foundation with emerald, neon green, cyan, and turquoise accents.
- Futuristic gaming/control-room environment with a space-window background.
- Clean, uncluttered composition.
- Home layout keeps NOVA as the visual focus, with navigation and feature controls arranged around the character.
- Android portrait/landscape and Windows desktop layouts are designed intentionally, not simply scaled versions of one another.
- Keep the approved NOVA design consistent; do not substitute generic icons or unrelated character art.

## 3. NOVA character

**NOVA is an animated 2D anime companion, not a 3D model.**

The current primary visual reference is the emerald-haired bob character sheet with teal highlights and futuristic black/white/cyan outfit direction. The white-haired sheet is an alternate design reference and does not replace the primary character without user approval.

The character runtime must support:
- idle breathing/blinking and subtle hair/accessory motion
- greeting, listening, thinking, and speaking states
- mouth movement driven by speech timing when available
- happy, confused, surprised, and other approved expressions
- tap/click reactions with cooldowns
- interruption and safe return to idle

Prefer a layered 2D rig when the user supplies a suitable rigged source. Support sprite/PNG-sequence animation as a fallback. Static multi-view character sheets are design references, not rigged assets. Do not claim animation is complete until the final artwork and animation source are integrated and tested.

Detailed requirements: [NOVA Character Animation](NOVA_CHARACTER_ANIMATION.md).

## 4. AI Agent and operating modes

NOVA should understand goals, plan tasks, execute permitted actions, monitor progress, and report verified outcomes. Sensitive actions require user approval.

### System Mode
Prioritizes agent tasks, system information, and task management. The character may be minimized or shown as a compact companion.

### Interactive Mode
Shows NOVA prominently and enables character reactions, expressions, voice, and touch/click interaction.

Both modes retain the same core AI Agent capabilities.

## 5. Device pairing

Android and Windows devices can pair using a QR code or one-time pairing code.

- Show paired status and last-seen information.
- Sync only user-approved notifications, task status, handoff data, and selected settings.
- Queue eligible events securely while offline and synchronize after reconnection.
- Provide pause, unpair, category controls, and clear-data controls.
- Never imply a powered-off device can receive live messages.

## 6. Platform support

### Android
- Installable APK and Android-specific system integrations.
- In-app character first; optional Dynamic Island-style overlay only with explicit permission and compatibility checks.
- Android live wallpaper where supported.

### Windows 11
- Desktop companion and user-controlled floating/always-on-top presentation.
- Windows-specific dock, wallpaper, and system integrations.
- Same core agent, chat, voice, memory, and character capabilities as Android.

## 7. Privacy and safety

- Explicit permission controls and user approval for sensitive actions.
- Secure, revocable device pairing.
- No unrestricted remote control.
- User-controlled memory and data management.
- Game Assistant is limited to cosmetic display tools; no gameplay automation.

## 8. Development roadmap

1. Foundation and shared architecture.
2. Home redesign and responsive navigation.
3. Animated 2D character runtime and final asset integration.
4. Dress Up and expression system.
5. Chat and voice.
6. AI provider integration and agent task execution.
7. Memory and privacy controls.
8. Dynamic Island / Windows desktop companion.
9. NOVA Care, Technology, Live, and Dock.
10. Game Assistant and approved platform integrations.
11. Secure Android/Windows pairing.
12. Cross-platform testing, packaging, and release.
