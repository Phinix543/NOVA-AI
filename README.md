# NOVA AI

Cross-platform personal AI Agent foundation for Android and Windows 11.

## Current foundation

- Responsive Flutter application shell for phone and desktop layouts.
- Dark futuristic visual theme using emerald and cyan accents.
- Home, Agent, Chat, Live, Devices and Settings navigation.
- System Mode and Interactive Mode selector.
- NOVA Chat interface with a local in-session message list. It clearly indicates that a real AI service is not connected yet.
- GitHub Actions workflow intended to build an Android APK and Windows release package.

## Build status

The source foundation and CI workflow are in progress. Do not treat an APK or Windows installer as released until a successful GitHub Actions run produces its artifacts.

## Planned modules

The staged roadmap includes the approved NOVA character and expressions, Dress Up, AI provider integration, voice, agent task execution with approvals, memory controls, Dynamic Island-style interfaces, platform integrations, and secure Android/Windows device pairing.

## Privacy and safety

Sensitive actions must require user approval. Device pairing must be explicit, revocable, and limited to user-selected data. The Game Assistant is limited to cosmetic display tools; it must not automate gameplay.


## Cloud AI connection (0.2.3)

NOVA Chat now has an OpenRouter provider integration using the OpenAI-compatible chat completions endpoint.

1. Open **Settings → AI Provider** inside NOVA.
2. Enter an OpenRouter API key in the app. The key is stored using the platform secure-storage plugin and is not committed to this repository.
3. Chat requests are sent to the configured external provider. Do not send passwords, one-time codes, or confidential information.
4. The default model is `nvidia/nemotron-3-ultra-550b-a55b:free`. Free endpoints can be rate-limited or temporarily unavailable; provider availability is not guaranteed.

The cloud provider currently handles text conversation, complex reasoning and summarization. Device actions remain unsupported by this provider and must not execute without explicit user approval. Voice, image understanding, streaming, persistent chat history and complete agent tool execution are still pending.
