# AUREVA AI

**AUREVA's product identity and long-term vision: Artificial Superintelligence (ASI).**

AUREVA is being developed as a cross-platform ASI-vision digital intelligence for Android and Windows 11. It is intended to be more than a chatbot or conventional AI agent: task execution is one capability within the broader vision. This is a product direction, not a claim that the current build has already achieved superintelligence.

The canonical identity, architecture, internet-access requirements, permission model, and implementation-status rules are documented in [AUREVA ASI Identity & Product Specification](docs/AUREVA_PRODUCT_SPEC.md).

## Current foundation

- Responsive Flutter application shell for phone and desktop layouts.
- Dark futuristic visual theme using emerald and cyan accents.
- Home, Agent, Chat, Live, Devices and Settings navigation.
- System Mode and Interactive Mode selector.
- AUREVA Chat interface with a local in-session message list. It clearly indicates that a real AI service is not connected yet.
- GitHub Actions workflow intended to build an Android APK and Windows release package.

## Build status

The source foundation and CI workflow are in progress. Do not treat an APK or Windows installer as released until a successful GitHub Actions run produces its artifacts.

## Planned modules

The staged roadmap includes the approved AUREVA character and expressions, Dress Up, AI provider integration, voice, agent task execution with approvals, memory controls, Dynamic Island-style interfaces, platform integrations, and secure Android/Windows device pairing.

## Privacy and safety

Sensitive actions must require user approval. Device pairing must be explicit, revocable, and limited to user-selected data. The Game Assistant is limited to cosmetic display tools; it must not automate gameplay.

## Cloud AI connection (0.2.3)

AUREVA Chat has an OpenRouter provider integration using the OpenAI-compatible chat completions endpoint.

1. Open **Settings → AI Provider** inside AUREVA.
2. Enter an OpenRouter API key in the app. The key is stored using the platform secure-storage plugin and is not committed to this repository.
3. Chat requests are sent to the configured external provider. Do not send passwords, one-time codes, or confidential information.
4. The configured default model is `nvidia/nemotron-3-ultra-550b-a55b:free`. Free endpoints can be rate-limited or temporarily unavailable; provider availability is not guaranteed.

The cloud provider is intended for text conversation, complex reasoning and summarization. Device actions must not execute without explicit user approval. Voice, image understanding, streaming, persistent chat history and complete agent tool execution remain pending unless separately implemented and verified.
