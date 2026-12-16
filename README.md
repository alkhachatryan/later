<div align="center">

<img src=".claude-plugin/icon.png" width="96" alt="later icon">

# later

### Reminders for your AI coding agent

Say *“remind me in 10 days to check the campaign”*.<br>
In 10 days, when you open your agent, **it reminds you first thing.**

[![License: MIT](https://img.shields.io/badge/license-MIT-e08a66.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-0.2.0-1c1917.svg)](.claude-plugin/plugin.json)
[![Claude Code plugin](https://img.shields.io/badge/Claude_Code-plugin-d97757.svg)](#install)
[![Agent Skill](https://img.shields.io/badge/Agent_Skill-Codex_·_Cursor_·_Copilot-8fc98a.svg)](#install)
[![No dependencies](https://img.shields.io/badge/dependencies-none-9ab8e6.svg)](skills/later/scripts/later)

<img src="assets/demo.svg" alt="Dec 16: ask the agent to remind you in 10 days. Dec 26: the agent opens with the reminder." width="820">

</div>

## Why

Some tasks can only be done later: *check the email campaign in 10 days*, *delete the old page after a week*, *turn off the test mode after the launch*.
A phone reminder pops up at the wrong moment. Your agent's memory doesn't know dates.
**`later` gives your agent a simple dated reminder list — and it tells you when the day comes.**

- ⏰ **Reminds you first thing** — when a reminder is due, your agent brings it up before anything else.
- 📁 **One journal per project** — reminders for your shop never show up in your blog.
- 🌐 **Or global** — a reminder that shows up in every project you open.
- 🪶 **Free when nothing is due** — no tokens spent; only due reminders reach the agent.
- 💡 **Remembers by topic** — mention the campaign while working, and the agent recalls the reminder early.
- 💻 **Works on all your computers** — put the journal in your repo and commit it.
- 🧩 **Works with many agents** — Claude Code, Codex, Cursor, Copilot, OpenCode, Deep Code…

## Install

**Claude Code** — one command:

```sh
claude plugin install later --marketplace alkhachatryan/later
```

Then restart Claude Code. Done — just talk to it.

<details>
<summary><b>Codex, Cursor, Copilot, OpenCode, Deep Code and others</b></summary>

```sh
npx skills add alkhachatryan/later        # the skill, via skills.sh
# or the skill + the `later` command:
git clone https://github.com/alkhachatryan/later && sh later/install.sh --codex
```

- **Codex**: add [`integrations/codex/hooks.json`](integrations/codex/hooks.json) to `~/.codex/hooks.json`, then trust it with `/hooks`.
- **Agent without hooks?** Add [this snippet](integrations/agents-md/AGENTS.snippet.md) to your `AGENTS.md`.

</details>

## Use it

Just talk normally:

| You say | What happens |
|---|---|
| “Remind me in 10 days to check the email campaign” | Saved for Dec 26 |
| “Remind me next Monday to delete the old login page” | Saved for Monday |
| “What reminders do we have?” | Shows the list |
| “Move it to Friday” · “Done” | Changes the date · deletes it |
| “Remind me globally on Dec 30 to post the launch” | 🌐 Shows in every project |
| “Keep the reminders in the repo” | Creates `.later/journal` — commit it to share |

The agent writes each reminder so it still makes sense weeks later:

```diff
- check campaign
+ Check "Winter sale" email campaign results: opens, clicks, sales. Send a 2nd email if opens < 20%
```

## How it works

<p align="center"><img src="assets/how-it-works.svg" alt="1. You ask. 2. It's saved as one line in the project's journal. 3. On that day, your agent reminds you first." width="820"></p>

**The journal** is a plain text file, one line per reminder. Done reminders are deleted:

```text
# id | created    | due        | status  | tags     | what
1    | 2026-12-16 | 2026-12-26 | open    | campaign | Check "Winter sale" email campaign results: opens, clicks, sales
2    | 2026-12-16 | 2026-12-21 | snoozed | login    | Delete the old login page /login-old if nobody visits it
```

**Local or global?**

| | Shows | Say |
|---|---|---|
| 📁 **Local** (default) | only in this project | “remind me in a week to…” |
| 🌐 **Global** | in **every** project you open | “remind me **globally** on Dec 30 to…” |

Global reminders live in `~/.later/global/journal` (ids `g1`, `g2`…).

**Where is the project journal?** The first one found is used — nothing else is ever read:

1. `$LATER_JOURNAL`, if you set it
2. `.later/journal` inside your repo — commit it to share between computers or with your team
3. `~/.later/projects/<your-project>/journal` — private, the default

**When does it remind you?**

| When | What you see |
|---|---|
| You open the agent | ⏰ a reminder line, and the agent brings it up first — every time, until it's done or moved |
| A new day starts in a long session | Reminders that became due today |
| You mention a reminder's topic | A one-time hint, even before the date |

<details>
<summary><b>Commands</b> (the agent runs these for you)</summary>

```text
later add --due <when> [--tags a,b] <what>   add a reminder
later add --global --due <when> <what>       add a reminder shown in every project
later list [--due | --upcoming [days]]       show reminders, soonest first
later done <id> [id...]                      delete finished reminders
later snooze <id> <when>                     move to another date
later where                                  which journal is used, and why
later init [--repo]                          create the journal (--repo: inside the repo)
later scan [dir]                             reminders of all projects in a folder — only when you ask

<when>: 2026-12-26 · today · tomorrow · 3d · 2w · 1m · "10 days" · monday · next fri
```

</details>

<details>
<summary><b>Questions</b></summary>

**Isn't this what agent memory is for?** Memory is *what the agent knows*. `later` is *what you need to do, and when*. It loads only what's due today, only for this project.

**Does a big journal cost tokens?** No. A tiny script reads the file; only due reminders reach the agent.

**What runs on my computer? Does anything go online?** One small local shell script ([`scripts/later`](skills/later/scripts/later)). No network, no tracking.

**How is it different from `/schedule` or `/loop`?** Those run an agent on a timer. `later` waits for *you* and reminds you in the next session in that project.

**Two computers?** Keep the journal in the repo (`later init --repo`) and commit it.

**What do I need?** Nothing extra — plain `sh` and `awk`. Linux, macOS, Windows (Git Bash or WSL).

</details>

---

<div align="center"><sub>Also known as: agent reminders · follow-ups · tickler file for Claude Code and AI agents.<br>MIT © <a href="https://github.com/alkhachatryan">alkhachatryan</a> · Tests: <code>sh tests/test.sh</code></sub></div>
