# Nudge

Nudge shows the plans your AI assistant writes, on iPhone and Android: a drawn cover on Home and an interactive page behind it. A plan can be a workout, a recipe, a course, a packing list, a savings goal, a quiz or a score for two.

This plugin connects Claude to Nudge's remote MCP server (`https://nudge.lipsum.fun/mcp`) and bundles the `nudge-plans` skill, which says how to work on a plan: read first, ask, choose, check and repair. The server's own guide says how a plan is written.

## How to use

1. Add the marketplace and install the plugin in Claude Code:

   ```text
   /plugin marketplace add lipsumhq/nudge-plugins
   /plugin install nudge-plans@nudge-plugins
   ```

2. Sign in via OAuth when prompted to connect your Nudge account on `https://nudge.lipsum.fun/mcp`.

3. Ask Claude to build, update, or review your plans. For example:
   - "Make a three-day strength plan in Nudge that works out today's weights from last time."
   - "Make a Spanish quiz in Nudge that brings back the words I miss."
   - "Check what I logged in Nudge and adjust Friday's leg day."

Plans arrive in the Nudge app. There you can use them offline, tick things off, run timed steps and log numbers and notes. What you do syncs with your account, so Claude can start from it.

## Data and privacy

When you use this plugin, Claude exchanges plan data with your Nudge account at `https://nudge.lipsum.fun` over HTTPS: plan pages, titles, summaries, categories, covers, times, layouts for Home, widgets and the Live Activity, completion ticks, logged entries, and what a plan's page remembers.

A plan's page runs in a sandbox on your phone. It can't make requests or submit forms. It can load images, styles, fonts and media over https, and script libraries from cdnjs, jsDelivr or unpkg.

- Privacy Policy: https://lipsum.fun/apps/nudge/legal/privacy
- Terms of Service: https://lipsum.fun/apps/nudge/legal/terms
- Support & Homepage: https://lipsum.fun/apps/nudge
- Source Repository: https://github.com/lipsumhq/nudge-plugins

## License

MIT — Copyright 2026 Lipsum.
