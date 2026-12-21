---
name: nudge-plans
description: Create, update, polish, or review interactive HTML plans in the Nudge iOS app via its remote MCP server. Load this skill whenever the user asks to build, edit, redesign, check, or coach from a workout, routine, meal prep, recipe, study guide, packing list, checklist, or habit tracker in Nudge, or wants to read logged entries or progress from Nudge.
---

# Nudge Plans

Nudge renders assistant-authored HTML plans as full-screen, offline-capable, two-way synced micro-apps on iPhone and across both halves of an open iPhone Duo.

## Workflow

1. **Read before editing**: Call `list_plans` and `get_plan` before modifying any existing plan so you inspect its current markup, repeat mode, and `data-nudge-*` IDs.
2. **Choose the right write tool**:
   - `create_plan`: New plans (its tool description and `nudge://guide/plan` carry the full guide).
   - `edit_plan`: Targeted text/HTML diffs on an existing plan.
   - `update_plan`: Full redesigns or structural rewrites.
   - `archive_plan`: Shelve a plan the user is done with (reminders are cleaned up automatically).
3. **Preserve IDs**: Keep existing `data-nudge-*` IDs verbatim when editing—progress and logged history are keyed by ID.
4. **Pick the right `repeat` mode**:
   - `"fresh"`: Daily or repeating routines that start unticked each round (`round` is `"YYYY-MM-DD"`).
   - `"kept"`: One-off checklists, courses, trips, or ongoing projects (`round` is `""`).
5. **Coach from real data**: Call `get_entries` and `get_progress` to reference actual logged numbers (and use `log_entry` when the user asks you to record an entry for them). For health, food, and money plans, make no medical or financial claims and suggest a professional when appropriate.
6. **Notifications**: Keep notification copy to one short sentence naming the first action, using past numbers when available (e.g., `"Squats first: you did 18 reps last time."`). Never guilt.

## Markup & Validation Contract

### IDs, limits, and `<head>` metadata
- All `data-nudge-*` IDs must match `^[A-Za-z0-9_-]{1,64}$`, unique per namespace (sections, items, targets).
- Limits: **50** sections, **500** items, **100** targets, **12** fields per target, **1,000,000** chars HTML.
- Head tags:
  - `<title>` — default plan title.
  - `<meta name="description" content="...">` — fallback summary.
  - `<meta name="theme-color" content="#rrggbb">` — plan accent color.
  - `<meta name="nudge:spread" content="yes">` — enables 2-column open iPhone Duo spread on custom-CSS pages.

### Attributes
- `data-nudge-section="<id>"`: Groups content; the first heading inside names the section.
- `data-nudge-item="<id>"` / `data-nudge-step="<id>"`: Never put both on the same element. Non-interactive elements become tappable checkboxes automatically; a nested `<input type="checkbox">` syncs automatically. The bridge toggles `[data-nudge-done]` and `[data-nudge-current]`.
- `data-nudge-duration="<dur>"` on a step: Accepts `1s`–`24h` (e.g., `"45 s"`, `"5 min"`, `"1:30"`, `"1h 30m"`). **Avoid bare `"5m"`, which parses as metres.** Timed steps run in Nudge's in-app session bar; use `window.nudge.notify.schedule(...)` for background or Lock Screen alerts.
- `data-nudge-start="<sectionId>"` (or `""` for the whole plan): Starts a guided session.
- `<progress data-nudge-progress="all | <sectionId>">`: Tracks completion automatically.
- `data-nudge-track="<id>"`: Container of named inputs to persist and return via `get_entries`.
  - Every field `name` must be lowercase `snake_case`, 1–32 chars matching `^[a-z][a-z0-9_]{0,31}$`, unique per target, and never `__proto__`, `constructor`, or `prototype`.
  - **Supported controls**: `<input type="text|email|tel|url|search|number|checkbox|range|date|time">`, `<textarea>`, `<select>` (2–12 `<option>`s; add `multiple` for multichoice).
  - **Rejected (fails `create_plan`)**: `radio`, `hidden`, `file`, `password`, `color`, `datetime-local`, `month`, `week`, `submit`, `image`, `button`, `reset`, or unnamed controls inside `data-nudge-track`. Use `<select>` or `<input type="range">` instead of radio buttons.
- Field/target modifiers: `data-nudge-per-set`, `data-nudge-unit="..."` (max 12 chars), `data-nudge-target="<positive number>"` (on `number`/`count`/`duration`), `data-nudge-kind="count|duration"` (on `type="number"`), plus `min`/`max`/`step`.
- `data-nudge-log="<targetId>"`: Button that gathers controls in `data-nudge-track="<targetId>"` and logs an entry.
- `data-nudge-entries="<targetId>"`: Auto-renders current entries and `"Last time"`.

## Graphite v6 Light/Dark Design Craft

Plain semantic HTML receives Nudge's Graphite v6 Light & Dark stylesheet automatically. When writing custom `<style>`, treat the plan as a calm, bespoke micro-app:

1. **Edge-to-edge canvas**: Set `html, body { background: var(--ground); }` so iOS paints the ground under translucent chrome and iPhone Duo rails.
   - Default Light: `#ffffff` ground, `#f4f4f6` card, `#eaeaee` well, `#0e0f12` ink, `#5a5c66` muted.
   - Default Dark: `#000000` ground, `#18191d` card, `#242529` well, `#f3f4f6` ink, `#a5a7b0` muted.
   - You may shift `--ground` subtly to a warm or cool domain tint with high contrast. Use one restrained accent (default `#0e0f12` / `#d6f24b` citron; avoid neon-on-neon), 1px hairline inset borders, and no heavy shadows.
2. **Required 4-part theme block** (Nudge sets `data-nudge-scheme` on `<html>`):

```css
:root { color-scheme: light dark; /* light tokens */ }
@media (prefers-color-scheme: dark) {
  :root:not([data-nudge-scheme="light"]) { /* dark tokens */ }
}
:root[data-nudge-scheme="dark"] { color-scheme: dark; /* dark tokens */ }
:root[data-nudge-scheme="light"] { color-scheme: light; }
```

3. **Typography & controls**: Use `ui-rounded`/system/serif in `rem` so text follows Dynamic Type, `tabular-nums` for numbers/timers, 44px+ tap targets, pill progress bars and CTAs, pure-CSS checkboxes/inputs, and quiet ink on `[data-nudge-done]` (no strikethrough). Honour `prefers-reduced-motion`.
4. **iOS safe areas**: On iOS `WKWebView`, `--nudge-inset-top` is `0px` (native safe-area insets handle top chrome), so always apply a floor:

```css
padding-top: max(16px, var(--nudge-inset-top));
padding-bottom: max(24px, var(--nudge-inset-bottom));
```

5. **iPhone Duo spread hooks**: Add `<meta name="nudge:spread" content="yes">` and keep content clear of the hinge using `--nudge-hinge-x`, `--nudge-hinge-y`, `--nudge-hinge-width`, `--nudge-hinge-height`, `--nudge-segments-h`, `--nudge-segments-v`, `html.nudge-folded`, `html.nudge-spread`, `html.nudge-laptop`, and `html[data-nudge-fold="vertical"]`.

## Native Micro-App SDK (`window.nudge`)

All action and query methods return Promises and reject with a readable message if refused. `on()` returns a synchronous unsubscribe function.

- **State & Environment**:
  - `window.nudge.state`: `{ round, done: string[], entries, lastRound, session: { sectionId, currentId, endsAt? } | null, store }`.
  - `window.nudge.env`: `{ scheme, textScale, posture, segments: { h, v }, hinge, spread, laptop, insetTop, insetBottom }`.
  - `const off = window.nudge.on('change', state => ...)`.
- **Core actions**:
  - `nudge.tick(id, done)`
  - `nudge.log(targetId, values)` / `nudge.unlog(entryId)`
  - `nudge.session.start(sectionId?)` / `nudge.session.next()` / `nudge.session.end()`
  - `nudge.store.get(key)` / `nudge.store.set(key, value)` — 64 KB UTF-8 JSON cap; local UI state only (active tab, filter, batch scale). Always record real user logs via `data-nudge-track` / `nudge.log()` so they sync two-way with MCP.
  - `nudge.open(url)` — `https:` / `mailto:` only.
- **Local notifications (`window.nudge.notify`)**:
  - `permission()` -> `{ status: 'not_determined' | 'granted' | 'denied' }`
  - `list()` -> `{ items: [{ id, title, body, kind, at?, daily?, weekly? }] }`
  - `schedule({ id, title, body, at | inSeconds | daily: { hour, minute } | weekly: { weekdays: ['mon'..'sun'], hour, minute } })` -> `{ ok: true, id, permission: 'granted' }`
  - `cancel(id)` / `cancelAll()`
  - Limits: **16** reminders/plan, `inSeconds` `5..31536000`, weekdays `'mon'..'sun'`. Tapping a notification opens the plan directly; archiving/deleting cleans up reminders automatically.
  - **Dismissible reminder card pattern**: Show an inline setup card (e.g., `"Remind me Mon/Wed/Fri at 7:00 AM"` + `"Enable reminders"`). On load, call `nudge.notify.list()`: if the reminder ID is already present, hide the card and show a quiet bell pill to view or disable it. On tap, call `schedule(...)`, trigger `nudge.haptic("success")` + `nudge.sound("chime")`, and hide the card. If rejected because OS notifications are disabled, keep the card visible with a calm inline note.
- **Haptics & vibration**:
  - `nudge.haptic('selection' | 'light' | 'medium' | 'heavy' | 'soft' | 'rigid' | 'success' | 'warning' | 'error')`
  - `nudge.vibrate('short' | 'double' | 'triple' | 'pulse' | 'celebrate')`
- **Audio, wake lock, speech, clipboard & share**:
  - `nudge.sound('tick' | 'chime' | 'bell' | 'complete' | 'alert')` (respects hardware mute switch).
  - `nudge.keepAwake(true | false)` -> `{ active: boolean }` (auto-resets on leaving plan or backgrounding).
  - `nudge.speak(text, { lang?, rate?, pitch? })` / `nudge.stopSpeaking()` (ducks background music).
  - `nudge.clipboard.write(text)`
  - `nudge.share({ title?, text?, url? })` (`https://` URLs only).
- **Two-way synced History (`window.nudge.data`)**:
  - `nudge.data.entries({ targetId?, round?, from?, to?, order?, limit?, offset? })` -> `{ entries, total, hasMore, nextOffset }` (each entry: `{ id, targetId, round, values, recordedAt, source }`).
  - `nudge.data.rounds({ from?, to?, limit?, offset? })` -> `{ rounds, total, hasMore, nextOffset }` (each round: `{ round, done, doneCount, totalItems, entryCount, targets, sessions }`).
  - `nudge.data.fields` provides defensive field label/unit metadata.
  - Kept plans use `round: ""` and filter `from`/`to` by local `recordedAt` date; fresh plans use `YYYY-MM-DD`.
  - For multi-session plans (e.g., a Mon–Fri gym split), include a calm segmented control (`Workout | History` or `Plan | Log`) that lazy-loads `nudge.data.*` on tab switch, handles pagination via `hasMore`/`nextOffset`, allows deleting entries via `nudge.unlog(entryId)`, and renders every user value safely with `textContent` (never `innerHTML`).

## Sandbox & CSP Traps

Plan pages run in a non-persistent opaque-origin sandbox (`connect-src 'none'`, `form-action 'none'`, `frame-src 'none'`, `worker-src 'none'`):
- Never use `localStorage` or `sessionStorage` (use `nudge.store` for UI state, `nudge.log()` for synced data).
- Never use `fetch()` or XHR.
- Never allow native `<form>` submissions (use `<button type="button">` or call `e.preventDefault()`).
- Scripts must be inline or loaded from `cdnjs.cloudflare.com`, `cdn.jsdelivr.net`, or `unpkg.com` only; pages must still read cleanly if external assets fail to load.
- Images and fonts over `https:` are allowed.
