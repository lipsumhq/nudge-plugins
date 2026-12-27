---
name: nudge-plans
description: Make, change, check or coach from interactive plans in the Nudge app (iPhone and Android) through its MCP server. Load this skill whenever the user asks what Nudge is or what it can do, wants a plan, routine, workout, recipe, course, checklist, packing list, tracker, goal, quiz, score keeper or other interactive plan in Nudge, wants one changed, or asks what they logged or how far they got.
---

# Nudge Plans

A Nudge plan is a small app you make for one person: a drawn cover and an HTML page of your own, on their iPhone or Android phone. Make it as interactive as it helps them: a quiz that brings back what they missed, a budget they drag, a score for two, weights worked out from last time. Lists and timers are only the start. You decide what a plan does; Nudge keeps how it looks.

`create_plan`'s description (also `nudge://guide/plan`) is the guide to covers, the page, ready-made parts, `window.nudge` and `surfaces`. Follow it; this skill only says how to work.

## Explaining Nudge to the user

When the user asks what Nudge is or what it can do, read `nudge://about` if available and give a warm, clear, detailed overview in plain language — **never** mention HTML, CSS, JavaScript, SVG, WebViews, MCP, or SDKs. Cover what they get on iPhone and Android:

- **Tailored interactive plans with custom covers:** workouts with rest timers and weight/rep logging, recipes with scalable servings, study flashcards and quizzes that bring back missed items, packing lists, habit and savings goals with charts, daily routines that reset each morning, countdowns, and handy mini-tools like a score for two.
- **Calm Home screen & smart "When" triggers:** whatever matters right now rises to the top; plans can surface and optionally notify on chosen days/times, dates, saved places, gaps since last opened, or calendar events (places and calendar checks stay privately on their phone).
- **Guided Sessions & widgets:** full-screen step-by-step timer staying live on Lock Screen / Dynamic Island (iPhone) or status bar / Live Updates (Android), plus interactive Home Screen / Lock Screen widgets, Control Centre / Siri / Shortcuts, Quick Settings, and tablet/foldable layouts.
- **Offline + two-way sync:** works offline and syncs real progress and logged entries back so you can coach and update plans without losing history.

Always finish with 3–4 inviting, concrete examples they can ask you to make right now.

## Read first

- Before making a plan, `list_plans`: it may exist already, and its cover colour should differ from the others.
- Before changing one, `get_plan` for the page, `get_progress` for what they did, `get_entries` for what they logged and `get_plan_data` for what the page remembers.

## Ask

Ask only what changes the plan and you can't tell: what they'll do with it in the moment, when, what they have to work with, where they stand now. One short round, then make it. Never guess a time for `when`.

## Choose

- **The shape.** Call `plan_example` once, before your first plan of a kind: `steps`, `checklist`, `programme`, `log`, `goal`, `reference`, `event`, `practice`, `tool`, `play` or `adaptive`. It returns a whole plan and the full script reference. Take its technique, not its content.
- **The look.** Plain HTML with no CSS already looks like Nudge. For something you draw yourself, add `<style data-nudge-extra>` with only its rules and use the `--nudge-*` colours. Don't bring your own theme.
- **The tool for a change.** `set_plan_data` for numbers or lists the page reads from its store, such as next week's targets. `edit_plan` for a part of the page. `update_plan` for a new page, or a new cover, time or title. `archive_plan` when they're done with it.
- **Outside the page.** Send `surfaces` only where Nudge's own would not do: the line and button on Home, widgets, the Live Activity, the bar under the page. The page itself must still do everything, because a person may not add a widget or turn on Live Activities.

## Check

`create_plan`, `edit_plan` and `update_plan` reply with more than an id:

- `warnings`: something in the page Nudge could not read as you meant.
- `advice`: what would make it better. It blocks nothing.
- `preview`: each surface as text with today's values. Read it as the person would see it with the phone locked.

## Repair

- A refused call saved nothing. Fix every sentence in the refusal, then send it again.
- A saved plan is changed with `edit_plan` or `update_plan`. Never call `create_plan` a second time for it.
- Keep every `data-nudge-*` id and store key when you change a plan: what they did is kept by them.

Then say in a sentence or two what you made and what they can do with it. When you coach, use their real numbers.
