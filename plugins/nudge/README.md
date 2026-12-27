<div align="center">
  <img src="./.claude-plugin/icon.png" alt="Nudge app icon" width="84" height="84" />
  <h1>Nudge</h1>
  <p>Turn conversations with your AI assistant into calm, interactive plans on iPhone and Android.</p>
  <p>
    <a href="https://apps.apple.com/app/id6762180649"><img src="https://img.shields.io/badge/App%20Store-Download%20for%20iPhone-000000?style=for-the-badge&logo=apple&logoColor=white" alt="Download Nudge on the App Store" /></a>
    &nbsp;
    <a href="https://play.google.com/store/apps/details?id=com.jaeyoungcho.nudge"><img src="https://img.shields.io/badge/Google%20Play-Download%20for%20Android-1a73e8?style=for-the-badge&logo=googleplay&logoColor=white" alt="Get Nudge on Google Play" /></a>
  </p>
</div>

Nudge shows the plans your AI assistant writes, on iPhone and Android: a drawn cover on Home and an interactive page behind it. A plan can be a workout, a recipe, a course, a packing list, a savings goal, a quiz, or a score for two.

This plugin connects Claude to Nudge's remote MCP server (`https://nudge.lipsum.fun/mcp`) and bundles the `nudge-plans` skill, which teaches your assistant how to inspect existing plans, make targeted edits instead of starting over, and use every Nudge feature that fits.

## How to use

1. Download **Nudge** on [iPhone (App Store)](https://apps.apple.com/app/id6762180649) or [Android (Google Play)](https://play.google.com/store/apps/details?id=com.jaeyoungcho.nudge) and sign in.

2. Add the marketplace and install the plugin in Claude Code:

   ```text
   /plugin marketplace add lipsumhq/nudge-plugins
   /plugin install nudge-plans@nudge-plugins
   ```

3. Sign in via OAuth when prompted (using the same email or Sign in with Apple account as your phone) to connect `https://nudge.lipsum.fun/mcp`.

4. Ask Claude to build, update, or review your plans. For example:
   - "Make a three-day strength plan in Nudge with tabs that works out today's weights from last time."
   - "Make a Spanish quiz in Nudge that brings back the words I miss."
   - "Check what I logged in Nudge and adjust Friday's leg day."

Plans arrive in the Nudge app. There you can use them offline, tick things off, run timed steps, and log numbers and notes. What you do syncs with your account, so Claude can start from it.

## Data and privacy

When you use this plugin, Claude exchanges plan data with your Nudge account at `https://nudge.lipsum.fun` over HTTPS: plan pages, titles, summaries, categories, covers, schedules, layouts for Home, widgets and Live Activities, completion ticks, logged entries, and what a plan's page remembers.

A plan's page runs in a sandbox on your phone. It can't make requests or submit forms. It can load images, styles, fonts and media over https, and script libraries from cdnjs, jsDelivr or unpkg.

- App Store: https://apps.apple.com/app/id6762180649
- Google Play: https://play.google.com/store/apps/details?id=com.jaeyoungcho.nudge
- Privacy Policy: https://lipsum.fun/apps/nudge/legal/privacy
- Terms of Service: https://lipsum.fun/apps/nudge/legal/terms
- Support & Homepage: https://lipsum.fun/apps/nudge
- Source Repository: https://github.com/lipsumhq/nudge-plugins

## License

MIT — Copyright 2026 Lipsum.
