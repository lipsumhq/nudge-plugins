# Nudge Plugins

Official assistant plugins, skills, and MCP connectors for **[Nudge](https://lipsum.fun/apps/nudge)** by Lipsum.

Nudge shows the plans your AI assistant writes, on iPhone (iOS 26 or later, including iPhone Duo) and Android (12 or later: phones, foldables and tablets). Each plan has a drawn cover and an interactive page that works offline, remembers what you do and syncs with your account. Your assistant can also shape what shows outside the page, such as widgets.

## Install in Claude Code

```text
/plugin marketplace add lipsumhq/nudge-plugins
/plugin install nudge-plans@nudge-plugins
```

Sign in with your Nudge account when prompted over OAuth (`https://nudge.lipsum.fun/mcp`).

## Connect in Other Assistants (MCP)

Add Nudge's remote MCP server (Streamable HTTP + OAuth 2.1):

```text
https://nudge.lipsum.fun/mcp
```

The server carries its own guide to writing plans, so it works without this plugin too.

## OpenAI ChatGPT / Codex Package

The portable Agent Plugins package for the OpenAI directory lives in `openai/nudge-plans/` (the same `nudge-plans` skill and `https://nudge.lipsum.fun/mcp` server, with OAuth 2.1 DCR).

Build and verify the reproducible submission ZIP:

```bash
./scripts/build-openai-zip.sh
```

This writes `dist/nudge-chatgpt-plugin.zip` (git-ignored) and verifies schema fields, character limits, test case counts, asset paths, and archive hygiene. It also stops if the two `SKILL.md` files differ.

## Links

- Homepage & Support: https://lipsum.fun/apps/nudge
- Privacy Policy: https://lipsum.fun/apps/nudge/legal/privacy
- Terms of Service: https://lipsum.fun/apps/nudge/legal/terms

## License

MIT — Copyright 2026 Lipsum.
