<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./openai/nudge-plans/assets/icon-dark.png" />
    <source media="(prefers-color-scheme: light)" srcset="./openai/nudge-plans/assets/icon.png" />
    <img src="./openai/nudge-plans/assets/icon.png" alt="Nudge app icon" width="96" height="96" />
  </picture>

  <h1>Nudge</h1>

  <p><strong>Turn conversations with your AI assistant into calm, interactive plans on your phone.</strong></p>

  <p>
    <a href="https://apps.apple.com/app/id6762180649"><img src="https://img.shields.io/badge/App%20Store-Download%20for%20iPhone-000000?style=for-the-badge&logo=apple&logoColor=white" alt="Download Nudge on the App Store" /></a>
    &nbsp;
    <a href="https://play.google.com/store/apps/details?id=com.jaeyoungcho.nudge"><img src="https://img.shields.io/badge/Google%20Play-Download%20for%20Android-1a73e8?style=for-the-badge&logo=googleplay&logoColor=white" alt="Get Nudge on Google Play" /></a>
  </p>

  <p>
    <a href="https://lipsum.fun/apps/nudge">Website</a>
    &nbsp;·&nbsp;
    <a href="#connect-in-claude-code">Claude Code</a>
    &nbsp;·&nbsp;
    <a href="#connect-in-any-assistant">Other Assistants</a>
    &nbsp;·&nbsp;
    <a href="https://lipsum.fun/apps/nudge/legal/privacy">Privacy</a>
    &nbsp;·&nbsp;
    <a href="https://lipsum.fun/apps/nudge/legal/terms">Terms</a>
  </p>
</div>

---

Official assistant plugins, skills, and remote connector metadata for **[Nudge](https://lipsum.fun/apps/nudge)** — available on **iPhone** (iOS 26+, including iPhone Duo) and **Android** (Android 12+, phones, foldables, and tablets).

## What Nudge does

Ask your AI assistant to build a workout split, a recipe with scaled servings and timers, a multi-day trip itinerary, a language drill, a savings tracker, or a study plan — and it arrives straight on your phone:

- **Drawn covers & interactive pages** — checklists, tabs, timed sessions, logs, progress charts, flashcards, and custom controls built for each plan.
- **Offline-first & synced** — tick items off, run timers, and log numbers anywhere; your assistant reads your real progress next time you check in and updates your existing plan instead of starting over.
- **Right on time** — optional schedules, dates, places, calendar triggers, Home widgets, and Live Activities keep today's plan one tap away.

---

## Connect in Claude Code

```text
/plugin marketplace add lipsumhq/nudge-plugins
/plugin install nudge-plans@nudge-plugins
```

Sign in with the same email (or Sign in with Apple) you use in the Nudge app when prompted over OAuth (`https://nudge.lipsum.fun/mcp`).

## Connect in Any Assistant

Add Nudge's remote MCP connector (Streamable HTTP + OAuth 2.1):

```text
https://nudge.lipsum.fun/mcp
```

Works in **Claude**, **ChatGPT**, **Gemini**, **Grok**, and any assistant supporting remote MCP over OAuth. The server ships its own built-in authoring guide, so it works out of the box even without installing this plugin.

## Things to Try Asking

> *"Make a three-day Push / Pull / Legs workout in Nudge with tabs, rest timers, and weight logging that remembers last week."*

> *"Send a Kyoto 5-day trip plan to Nudge with Itinerary, Packing, and Phrases tabs."*

> *"Check what I logged in Nudge this week and adjust Friday's leg day."*

---

## Repository Structure

| Path | Description |
| --- | --- |
| `plugins/nudge/` | Claude Code plugin & `nudge-plans` skill |
| `openai/nudge-plans/` | Portable OpenAI ChatGPT / Codex plugin package |
| `server.json` | Official MCP Registry manifest (`io.github.lipsumhq/nudge`) |
| `.claude-plugin/marketplace.json` | Claude Code marketplace catalog |
| `scripts/validate-all.sh` | Cross-manifest, skill-parity, and archive verification |

### Build & Verify the OpenAI Package

```bash
./scripts/build-openai-zip.sh
./scripts/validate-all.sh
```

This builds `dist/nudge-chatgpt-plugin.zip` (git-ignored) and verifies schema fields, icon references, character limits, archive hygiene, and byte-for-byte parity between the Claude and OpenAI `SKILL.md` files.

---

## Links

- **iPhone (App Store):** https://apps.apple.com/app/id6762180649
- **Android (Google Play):** https://play.google.com/store/apps/details?id=com.jaeyoungcho.nudge
- **Homepage & Support:** https://lipsum.fun/apps/nudge
- **Privacy Policy:** https://lipsum.fun/apps/nudge/legal/privacy
- **Terms of Service:** https://lipsum.fun/apps/nudge/legal/terms

## License

MIT — Copyright 2026 Lipsum.
