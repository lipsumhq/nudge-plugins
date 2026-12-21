# Nudge

Nudge turns assistant-crafted HTML plans—workouts, daily routines, recipes, meal prep, study guides, packing lists, checklists, and habit trackers—into live, offline-capable, two-way synced micro-apps on iPhone and iPhone Duo.

This plugin connects Claude to Nudge's remote MCP server (`https://nudge.lipsum.fun/mcp`) and bundles the `nudge-plans` skill so every plan Claude writes or edits follows Nudge's markup validation rules, Graphite Light/Dark design craft, iPhone Duo layout hooks, and native `window.nudge` micro-app SDK.

## How to use

1. Add the marketplace and install the plugin in Claude Code:

   ```text
   /plugin marketplace add lipsumhq/nudge-plugins
   /plugin install nudge-plans@nudge-plugins
   ```

2. Sign in via OAuth when prompted to connect your personal Nudge account on `https://nudge.lipsum.fun/mcp`.

3. Ask Claude to build, update, or review your plans—for example:
   - "Create a three-day strength workout plan in Nudge with timed rest intervals and a History tab."
   - "Update my Sunday meal prep plan in Nudge with a batch scaler and shopping checklist."
   - "Check my recent logged entries in Nudge and adjust Friday's leg day weights."

Once saved, plans arrive directly in the Nudge iOS app where you can tick off items offline, run timed sessions, log numbers and notes, and schedule local reminders.

## Data and privacy

When you use this plugin, Claude sends plan data to your personal Nudge account at `https://nudge.lipsum.fun` over HTTPS. This includes plan HTML, titles, summaries, categories, completion ticks, and tracked entries you ask Claude to create, update, or read. Plan pages themselves run in a sandboxed offline web view with no network access.

- Privacy Policy: https://lipsum.fun/apps/nudge/legal/privacy
- Terms of Service: https://lipsum.fun/apps/nudge/legal/terms
- Support & Homepage: https://lipsum.fun/apps/nudge
- Source Repository: https://github.com/lipsumhq/nudge-plugins

## License

MIT — Copyright 2026 Lipsum.
