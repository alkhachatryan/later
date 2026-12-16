<div align="center">

<img src=".claude-plugin/icon.png" width="96" alt="later icon">

# later

**Follow-ups and agent reminders for Claude Code, Codex & other AI coding agents.**

Tell your agent *“check X in 10 days”*. Ten days later, it brings it up — first thing.

[![License: MIT](https://img.shields.io/badge/license-MIT-e08a66.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-0.1.0-1c1917.svg)](.claude-plugin/plugin.json)
[![Claude Code plugin](https://img.shields.io/badge/Claude_Code-plugin-d97757.svg)](#install)
[![Agent Skill](https://img.shields.io/badge/Agent_Skill-SKILL.md-8fc98a.svg)](skills/later/SKILL.md)
[![Zero deps](https://img.shields.io/badge/deps-POSIX_sh_+_awk-9ab8e6.svg)](skills/later/scripts/later)

<img src="assets/demo.svg" alt="Day 1: ask the agent to remind you in a week. A week later, the agent opens with the due follow-up." width="820">

</div>

---

## Why

Some work can’t be finished today: *drop the old index once the new one proves itself*, *check the email campaign after 10 days*, *remove the feature flag after the rollout*.
A calendar reminder fires in the wrong place. Agent memory doesn’t know about dates.
**`later` puts the follow-up where the work happens: your next agent session in that project.**

- 🗓️ **Dated, not just remembered** — due items surface at session start, before anything else.
- 📁 **One journal per project** — `api` follow-ups never show up in `blog`.
- 🪶 **Zero tokens when nothing is due** — the hook filters with `awk`; only due lines reach the model.
- 🔎 **Nudges before it’s due** — mention `idx_jobs_old` while working, and the agent recalls the pending follow-up.
- 🔁 **Works across machines and teams** — move the journal into the repo and commit it.
- 🧩 **Any agent** — Claude Code plugin, plus a standard `SKILL.md` for Codex, Cursor, Copilot, OpenCode, Deep Code…

## Install

**Claude Code** (skill + hooks, recommended)

```sh
claude plugin install later --marketplace alkhachatryan/later
```

Or inside Claude Code: `/plugin marketplace add alkhachatryan/later`, then `/plugin install later@later`.
Restart Claude Code once so the hooks load. That’s it — just talk to it.

<details>
<summary><b>Codex, Cursor, Copilot, OpenCode, Deep Code and others</b></summary>

```sh
npx skills add alkhachatryan/later        # skill only, via skills.sh
# or, skill + `later` command on your PATH:
git clone https://github.com/alkhachatryan/later && sh later/install.sh --codex
```

- **Codex**: add [`integrations/codex/hooks.json`](integrations/codex/hooks.json) to `~/.codex/hooks.json`, then trust it with `/hooks`.
- **No hooks?** Add [this snippet](integrations/agents-md/AGENTS.snippet.md) to your `AGENTS.md` — the agent runs `later due` at the start of each session.

</details>

## Use it

Just ask, in your own words:

| You say | What happens |
|---|---|
| “Remind me in a week to drop `idx_jobs_old` if it’s unused” | Adds a self-contained follow-up, due in 7 days, tagged `idx_jobs_old` |
| “Check the outreach campaign results on the 26th” | Due `2026-12-26` |
| “What follow-ups do we have?” | `later list` |
| “Snooze that till Monday” / “Done” | Moves the date / removes the line |
| “Keep this project’s follow-ups in the repo” | `later init --repo` → `.later/journal`, commit it |

The agent writes each follow-up so it can be acted on **cold**, weeks later:

```diff
- check index
+ Check idx_jobs_old has 0 scans since 2026-12-16 (pg_stat_user_indexes); if so DROP INDEX CONCURRENTLY idx_jobs_old — idx_jobs_new replaced it
```

## How it works

```mermaid
flowchart LR
    A["You: remind me in 7 days…"] -->|later add| J[("journal<br/>(this project)")]
    S(["Session start"]) -->|hook: later due| J
    J -->|nothing due| Q["silent · 0 tokens"]
    J -->|due| N["📅 banner + agent raises it first"]
    P(["Your next message"]) -->|tags match? new day?| J
```

**Which journal?** First match wins — nothing else is ever read automatically:

1. `$LATER_JOURNAL`, if set
2. `.later/journal` in the repo (searched up to the git root) — commit it to share
3. `~/.later/projects/<project-path>/journal` — private, the default

**When you get reminded**

| Trigger | Shows |
|---|---|
| Session start / resume | 📅 banner + the agent raises due items first, every session until done or snoozed |
| `/clear` or compaction | No banner; the agent is quietly re-briefed |
| First message of a new day (long sessions) | Items that became due since |
| Your message mentions a tag | One-time nudge about that pending follow-up, even before it’s due |

**The journal** is plain text, one line per follow-up. Done items are deleted, not archived:

```text
# later journal — id | created | due | status | tags | what
2 | 2026-12-16 | 2026-12-23 | open    | idx_jobs_old | Check idx_jobs_old has 0 scans since 2026-12-16…
3 | 2026-12-16 | 2026-12-26 | snoozed | outreach     | Check outreach campaign results in the admin → Campaigns
```

<details>
<summary><b>CLI reference</b></summary>

```text
later add --due <when> [--tags a,b] <what>   add a follow-up
later list [--due | --upcoming [days]]       show follow-ups (soonest first)
later done <id> [id...]                      remove finished items
later snooze <id> <when>                     move the due date
later where                                  which journal is in use, and why
later init [--repo]                          create the journal (--repo: in the repo, to commit)
later scan [dir]                             due counts for every project under dir — only when asked

<when>: 2026-12-26 · today · tomorrow · 3d · 2w · 1m · "10 days" · monday · next fri
```

</details>

<details>
<summary><b>FAQ</b></summary>

**Isn’t this what agent memory is for?** Memory is *what you know*; `later` is *what you owe*. Memory has no dates and gets loaded whole. `later` loads only what’s due, only for this project, and deletes items once done.

**Does a big journal cost tokens?** No. The hook reads the file with `awk`; only due lines are sent. 5,000 future items cost the same as zero.

**I start the agent in a parent folder like `~/Projects`.** That folder gets its own journal. Other projects are never scanned unless you ask (`later scan`).

**Two computers?** `later init --repo` and commit `.later/journal`, or point `LATER_JOURNAL` at a synced folder.

**What do the hooks run? Does anything leave my machine?** Both hooks run one local shell script ([`scripts/later`](skills/later/scripts/later)) that reads your journal and prints due items. No network, no telemetry.

**How is this different from `/schedule` or `/loop`?** Those run an agent on a timer. `later` waits for *you*: the reminder appears in the next session you open in that project, with the agent ready to act on it.

**Dependencies?** None: POSIX `sh` + `awk`. Linux, macOS, Windows (Git Bash / WSL).

</details>

## Contributing

Issues and PRs welcome. Run the tests with `sh tests/test.sh`.

<div align="center"><sub>MIT © <a href="https://github.com/alkhachatryan">alkhachatryan</a></sub></div>
