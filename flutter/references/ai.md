# AI: agent tooling and AI features in apps

Primary reference: [docs.flutter.dev/ai](https://docs.flutter.dev/ai/get-started) (overview at
[flutter.dev/ai](https://flutter.dev/ai)). Exact install commands change per agent and release:
copy them from the docs, not from here.

## Coding with an agent

- **Dart and Flutter MCP server** ships with the Dart SDK (`dart mcp-server`). It gives the agent
  analyzer diagnostics and fixes, symbol lookup, runtime introspection of a running app, pub.dev
  search and `pubspec.yaml` edits, and test and format runs. Prefer it over guessing APIs.
  Generic MCP client config:

  ```json
  { "mcpServers": { "dart": { "command": "dart", "args": ["mcp-server"] } } }
  ```

  Details and per-client flags:
  [dart_mcp_server](https://github.com/dart-lang/ai/tree/main/pkgs/dart_mcp_server).

- **Agent plugin** ("Dart and Flutter") bundles the MCP server, agent skills, rules and
  specialized agents (for example an accessibility audit agent) for Claude Code, Codex, Cursor and
  Antigravity. Other agents: configure the MCP server, then install skills into `.agents/skills`.
- **Official skills**: [flutter/agent-plugins](https://github.com/flutter/agent-plugins)
  (widgets, navigation, responsive design, state), [dart-lang/skills](https://github.com/dart-lang/skills)
  (tests, dependency resolution, analysis fixes), [firebase/agent-skills](https://github.com/firebase/agent-skills).
  Packages can also ship their own skills ([package skills](https://dart.dev/ai/package-skills)).
- **Rules files**: copy what you need from
  [flutter/agent-plugins/rules](https://github.com/flutter/agent-plugins/tree/main/rules) into the
  agent's instruction file (`CLAUDE.md`, `AGENTS.md`, `.github/copilot-instructions.md`, ...).
  The Claude Code and Codex plugins don't add rules for you.

## AI features in an app

| Need                                                     | Use                                                                                                |
| -------------------------------------------------------- | -------------------------------------------------------------------------------------------------- |
| Call Gemini from the client, no backend of your own      | [Firebase AI Logic](https://firebase.google.com/docs/ai-logic/get-started?platform=flutter)        |
| Server-side flows, many model providers, dev UI          | [Genkit Dart](https://genkit.dev/docs/dart/overview)                                               |
| On-device ML (vision, audio, text) on mobile/desktop/web | [MediaPipe Tasks](https://developers.google.com/edge/mediapipe/solutions) (`mediapipe_*` packages) |
| Model-generated UI built from your own widgets           | [GenUI SDK](https://docs.flutter.dev/ai/genui)                                                     |
| Ready-made chat UI with pluggable LLM providers          | [Flutter AI Toolkit](https://docs.flutter.dev/ai/ai-toolkit)                                       |

Rules that still apply: model calls belong in a service/repository, not a widget
([architecture.md](architecture.md)); never ship a raw API key in the app, use Firebase AI Logic
with App Check or a backend; stream responses, handle errors and offline state, and see the
[AI best practices](https://docs.flutter.dev/ai/best-practices).

Samples: [GenUI chat](https://github.com/flutter/genui/tree/main/examples/simple_chat),
[Firebase AI Logic showcase](https://github.com/flutter/demos/tree/main/firebase_ai_logic_showcase),
[MediaPipe gallery](https://google.github.io/flutter-mediapipe/).
