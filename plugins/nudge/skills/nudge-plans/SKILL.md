---
name: nudge-plans
description: Make, change, check or coach from interactive plans in the Nudge app (iPhone and Android) through its MCP server. Load this skill whenever the user asks what Nudge is or what it can do, wants a plan, routine, workout, recipe, course, checklist, packing list, tracker, goal, quiz, score keeper or other interactive plan in Nudge, wants one changed, or asks what they logged or how far they got.
---

# Nudge Plans

A Nudge plan is a small app you make for one person: a drawn cover and an HTML page of your own, on their iPhone or Android phone. Use every Nudge capability that genuinely fits the request: a custom SVG cover, `data-nudge-tabs` when a plan splits cleanly into days/phases/views, ready-made parts (charts, goals, servings, timers, countdowns, flashcards, one-tap logs), `window.nudge` scripts with synced `store` (quizzes that bring back misses, budgets you drag, scores for two, weights worked out from last time), `when` triggers if timing was given, and tailored `surfaces` for Home, widgets, Live Activity and the bar. You decide what a plan does; Nudge keeps how it looks.

`create_plan`'s description (also `nudge://guide/plan`) is the guide to covers, the page, ready-made parts, `window.nudge` and `surfaces`. Follow it; this skill only says how to work.

## Explaining Nudge to the user

When the user asks what Nudge is or what it can do, read `nudge://about` if available and give a warm, clear, detailed overview in plain language — **never** mention HTML, CSS, JavaScript, SVG, WebViews, MCP, or SDKs. Cover what they get on iPhone and Android:

- **Tailored interactive plans with custom covers:** workouts with rest timers and weight/rep logging, recipes with scalable servings, study flashcards and quizzes that bring back missed items, packing lists, habit and savings goals with charts, daily routines that reset each morning, countdowns, and handy mini-tools like a score for two.
- **Calm Home screen & smart "When" triggers:** whatever matters right now rises to the top; plans can surface and optionally notify on chosen days/times, dates, saved places, gaps since last opened, or calendar events (places and calendar checks stay privately on their phone).
- **Guided Sessions & widgets:** full-screen step-by-step timer staying live on Lock Screen / Dynamic Island (iPhone) or status bar / Live Updates (Android), plus interactive Home Screen / Lock Screen widgets, Control Centre / Siri / Shortcuts, Quick Settings, and tablet/foldable layouts.
- **Offline + two-way sync:** works offline and syncs real progress and logged entries back so you can coach and update plans without losing history.

Always finish with 3–4 inviting, concrete examples they can ask you to make right now.

## Read first

- **Always call `list_plans` first** — even when the request sounds new — to check whether a matching plan already exists and to pick a distinct cover colour.
- **Edit-first rule:** If the user is refining, extending, or fixing an existing plan, **never** recreate it with `create_plan`. Inspect it with `get_plan` (page), `get_progress` (what they did), `get_entries` (what they logged), and `get_plan_data` (what the page remembers), then apply targeted updates with `edit_plan`, `set_plan_data`, or `update_plan`, preserving every `data-nudge-*` id and store key.

## Ask

Ask only what changes the plan and you can't tell: what they'll do with it in the moment, when, what they have to work with, where they stand now. One short round, then make it. Never guess a time for `when`.

## Choose

- **The shape.** Call `plan_example` once, before your first plan of a kind: `steps`, `checklist`, `programme`, `log`, `goal`, `reference`, `event`, `practice`, `tool`, `play` or `adaptive`. It returns a whole plan and the full script reference. Take its technique, not its content.
- **Every fitting feature.** Combine the Nudge parts that genuinely help: a distinctive SVG cover, `data-nudge-tabs` for multi-day, multi-phase, or multi-view plans (with `data-nudge-tab-default` for the opening view), ready-made parts for charts/goals/servings/timers/countdowns/flashcards/one-tap logs, `window.nudge` scripts + synced `store` when state adapts or calculates, and `when` triggers whenever the user gave a schedule or date.
- **The look.** Plain HTML with no CSS already looks like Nudge. For something you draw yourself, add `<style data-nudge-extra>` with only its rules and use the `--nudge-*` colours. Don't bring your own theme.
- **The tool for a change.** Always prefer targeted edits over recreating: `set_plan_data` for numbers or lists the page reads from its store (such as next week's targets), `edit_plan` for changes inside the page, `update_plan` for a full page replacement or a new cover, time or title, and `archive_plan` when they're done with it.
- **Outside the page.** Tailor `surfaces` whenever Home, widgets, the Live Activity, or the bottom bar can show useful live state or one-tap actions beyond Nudge's defaults. The page itself must still do everything, because a person may not add a widget or turn on Live Activities.

## Check

`create_plan`, `edit_plan` and `update_plan` reply with more than an id:

- `warnings`: something in the page Nudge could not read as you meant.
- `advice`: what would make it better. It blocks nothing.
- `preview`: each surface as text with today's values. Read it as the person would see it with the phone locked.

## Repair

- A refused call saved nothing. Fix every sentence in the refusal, then send it again.
- A saved plan is changed with `edit_plan`, `set_plan_data`, or `update_plan`. Never call `create_plan` a second time for it.
- Keep every `data-nudge-*` id and store key when you change a plan: what they did is kept by them.

Then say in a sentence or two what you made and what they can do with it. When you coach, use their real numbers.
