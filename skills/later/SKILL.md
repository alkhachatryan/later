---
name: later
description: Follow-ups and agent reminders. Use when the user asks to remember, remind, follow up on, check back on, or revisit something at a later date ("remind me in 10 days to check the email campaign", "check index A next week before dropping it", "follow up on this after the deploy"), when they ask what follow-ups are pending or due, and when a later hook reports due items. Stores dated follow-ups in a small per-project journal, outside the agent's memory.
argument-hint: "[what to do] [when, e.g. in 7 days | 2026-12-26 | monday]"
license: MIT
compatibility: Due items surface automatically via hooks in Claude Code and Codex; elsewhere run `later due` at session start.
---

# later — reminders for your AI agent

`later` keeps dated follow-ups in a per-project journal file, one line each. A
session-start hook shows what is due; nothing is loaded when nothing is due.
It is **not** memory: never copy follow-ups into memory or AGENTS.md/CLAUDE.md.

## Running it

Run the `later` command with your shell tool. If `later` is not on PATH, run
the script in this skill's folder: `sh <this skill dir>/scripts/later …`
(in Claude Code: `sh "${CLAUDE_SKILL_DIR}/scripts/later" …`).

```
later add --due <when> [--tags a,b] <what>   # add; prints the id and resolved date
later add --global --due <when> <what>       # global: shown in every project (ids g1, g2…)
later list [--due | --upcoming [days]]       # soonest first
later done <id> [id...]                      # removes the line (no history kept)
later snooze <id> <when>                     # new due date, status → snoozed
later where                                  # which journal is used, and why
later init --repo                            # put this project's journal in the repo
later scan [dir]                             # due counts per project under dir
```

`<when>`: `YYYY-MM-DD`, `today`, `tomorrow`, `3d`, `2w`, `1m`, `"10 days"`,
`monday`, `next fri`. Use `later date <when>` to check a date without saving.

## Adding a follow-up

1. Pick the date. If the user gave a vague time ("after the deploy", "when
   traffic settles"), propose a concrete date and say so.
2. Write `what` so it can be acted on cold, weeks later, by someone with no
   context: the object (exact name, table, URL, campaign), the check or command,
   and the decision it unlocks.
   - Bad: `check index`
   - Good: `Check idx_jobs_old has 0 scans since 2026-12-16 (pg_stat_user_indexes); if so drop it, idx_jobs_new replaced it`
3. Add 1–3 `--tags`: distinctive words the user would likely type when working
   on this again (`idx_jobs_old`, `outreach`). They trigger a one-time nudge if
   the topic comes up before the due date. Avoid generic words (`db`, `fix`).
4. Run `later add …`, then confirm in one line: `#7 due 2026-12-23 — Check idx_jobs_old …`.

## Local or global

- **Local** (default): tied to this project; shown only when the agent runs here.
- **Global** (`--global`): shown in every project. Use it when the user says
  "global", "everywhere", "in any project", or the reminder isn't about this
  project (personal tasks, launches, things across repos). If unclear, ask.
  Global ids start with `g` (`later done g1`, `later snooze g1 friday`).

## When items are due

The hook gives you the due list at session start (and once a day in long
sessions). Raise it **first**, before the user's request, briefly:

> 📅 Due: #7 Check idx_jobs_old has 0 scans → drop it. Do it now, snooze, or mark done?

- **Do it now**: first re-check the current state (the follow-up was written days ago and things may have changed), then do the work; once the user confirms it's finished, `later done <id>`.
- **Snooze**: `later snooze <id> <when>`. If an item has been snoozed before
  (status `snoozed`), ask whether it's still needed rather than snoozing again.
- **Done**: only on the user's say-so. Never mark items done on your own.

If the hook reports a related (not yet due) follow-up, mention it in one line only
when it matters to the current task (e.g. they're about to touch that index).

## Rules

- One journal per project. Never read other projects' journals unless the user
  explicitly asks for a cross-project review; then use `later scan <dir>` and
  open only the journals they want. Never scan automatically: it costs tokens.
- Don't read or list the whole journal unprompted; `later list --due` is enough.
- To share follow-ups across machines or with a team: `later init --repo` creates
  `.later/journal` in the repo (moving existing items) for the user to commit.
  To keep it local instead, they can add `.later/` to `.gitignore`.
- Edit the journal only through `later`, unless fixing a malformed line.
- Journal format (if you must read it): `id | created | due | status | tags | what`.
