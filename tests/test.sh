#!/bin/sh
# Run: sh tests/test.sh   (uses dash if available, to catch bash-isms)
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
SH=$(command -v dash || echo sh)
L() { $SH "$ROOT/skills/later/scripts/later" "$@"; }
pass=0; fail=0
ok()   { pass=$((pass+1)); }
bad()  { fail=$((fail+1)); printf 'FAIL: %s\n  got: %s\n' "$1" "$2"; }
eq()   { [ "$2" = "$3" ] && ok || bad "$1 (want '$3')" "$2"; }
has()  { case "$2" in *"$3"*) ok ;; *) bad "$1 (want to contain '$3')" "$2" ;; esac; }
hasnt(){ case "$2" in *"$3"*) bad "$1 (must not contain '$3')" "$2" ;; *) ok ;; esac; }

T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home" LATER_HOME="$T/home/.later" LATER_TODAY=2026-12-16
unset LATER_JOURNAL || true
mkdir -p "$HOME" "$T/proj/sub" "$T/other"
git -C "$T/proj" init -q

# dates
eq "iso"       "$(L date 2026-12-26)" 2026-12-26
eq "10 days"   "$(L date 10 days)"    2026-12-26
eq "+3d"       "$(L date +3d)"        2026-12-19
eq "1w"        "$(L date 1w)"         2026-12-23
eq "in 2 weeks" "$(L date in 2 weeks)" 2026-12-30
eq "1m"        "$(L date 1m)"         2027-01-16
eq "tomorrow"  "$(L date tomorrow)"   2026-12-17
eq "monday"    "$(L date monday)"     2026-12-21   # 2026-12-16 is a Wednesday
eq "wed=next"  "$(L date wed)"        2026-12-23
eq "leap"      "$(LATER_TODAY=2028-01-31 L date 1m)" 2028-02-29
L date 2026-02-30 >/dev/null 2>&1 && bad "invalid date rejected" ok || ok
L date soonish   >/dev/null 2>&1 && bad "garbage rejected" ok || ok

# journal resolution: private per project, keyed by git root
cd "$T/proj/sub"
has "private journal" "$(L where)" "$LATER_HOME/projects/"
has "keyed by git root" "$(L where)" "proj/journal"
L add --due 1w --tags "idx_jobs_old, Jobs Index" "Check idx_jobs_old scans = 0 | then drop it" >/dev/null
L add --due 2026-12-10 "Check outreach campaign results" >/dev/null
L add --due today "Rotate key" >/dev/null
J=$(L where | head -n1 | sed 's/   (.*//')
eq "3 lines + header" "$(wc -l < "$J" | tr -d ' ')" 4
has "pipe in text kept" "$(L list)" "scans = 0 | then drop it"
has "tags lowercased" "$(cat "$J")" "idx_jobs_old,jobs index"
eq "due shows 2" "$(L due | wc -l | tr -d ' ')" 2
has "overdue flag" "$(L due)" "#2  due 2026-12-10 — overdue"
has "today flag" "$(L due)" "due today"

# other project sees nothing (isolation)
cd "$T/other"; eq "other project empty" "$(L list)" ""
cd "$T/proj"

# snooze / done
L snooze 2 3d >/dev/null
has "snoozed" "$(L list)" "#2  due 2026-12-19 (snoozed)"
eq "due now 1" "$(L due | wc -l | tr -d ' ')" 1
L done 3 >/dev/null
hasnt "done removed" "$(L list)" "Rotate key"
has "missing id warns" "$(L done 99 2>&1)" "no item #99"
id=$(L add --due 1d x | sed 's/later: #\([0-9]*\).*/\1/')
eq "next id" "$id" 3
L done "$id" >/dev/null

# session-start hook
eq "nothing due -> silent" "$(echo '{}' | L hook session-start)" ""
out=$(echo '{"session_id":"s1","source":"startup"}' | LATER_TODAY=2026-12-23 L hook session-start)
has "banner" "$out" '"systemMessage":"⏰ later: 2 reminders due — Check outreach'
has "context" "$out" '"additionalContext":"later: reminders due'
has "event name" "$out" '"hookEventName":"SessionStart"'
out=$(echo '{"session_id":"s2","source":"clear"}' | LATER_TODAY=2026-12-23 L hook session-start)
hasnt "no banner after clear" "$out" systemMessage
has "but context after clear" "$out" additionalContext
command -v python3 >/dev/null && { printf '%s' "$out" | python3 -c 'import json,sys; json.load(sys.stdin)' && ok || bad "valid json" "$out"; }

# prompt hook: day rollover once per session
eq "same day silent" "$(echo '{"session_id":"s1","prompt":"hi"}' | LATER_TODAY=2026-12-23 L hook prompt)" ""
out=$(echo '{"session_id":"s1","prompt":"hi"}' | LATER_TODAY=2026-12-24 L hook prompt)
has "rollover fires" "$out" "reminders due"
eq "rollover once" "$(echo '{"session_id":"s1","prompt":"hi"}' | LATER_TODAY=2026-12-24 L hook prompt)" ""

# prompt hook: related-work nudge (not yet due)
L add --due 2w --tags "jobs index" "Drop old jobs index" >/dev/null
out=$(echo '{"session_id":"s3","cwd":"/x/jobs index","prompt":"let us add a Jobs Index \"now\""}' | L hook prompt)
has "nudge" "$out" "touches saved reminders"
has "nudge item" "$out" "Drop old jobs index"
eq "nudge once per session" "$(echo '{"session_id":"s3","prompt":"jobs index again"}' | L hook prompt)" ""
eq "no false match on cwd" "$(echo '{"session_id":"s3","cwd":"/drop old jobs index","prompt":"hello"}' | L hook prompt)" ""
has "gemini event" "$(echo '{"session_id":"s5","prompt":"jobs index"}' | L hook prompt --format gemini)" '"BeforeAgent"'
has "text format" "$(echo '{"session_id":"s6","prompt":"jobs index"}' | L hook prompt --format text)" "Drop old jobs index"

# repo journal: init --repo moves private items in; found from subdirs
L init --repo >/dev/null
has "repo journal" "$(cd sub && L where)" "$T/proj/.later/journal"
has "items moved" "$(L list)" "Drop old jobs index"
[ -d "$LATER_HOME/projects/$(printf '%s' "$T/proj" | sed 's|[^A-Za-z0-9._]|-|g')" ] && bad "private dir removed" exists || ok

# LATER_JOURNAL wins
eq "env wins" "$(LATER_JOURNAL=$T/x.j L where | head -n1)" "$T/x.j   (\$LATER_JOURNAL)"

# scan is explicit and covers both kinds
cd "$T/other"; L add --due today "other thing" >/dev/null
s=$(L scan "$T")
has "scan repo" "$s" "$T/proj: 0 due, 3 open"
has "scan private" "$s" "$T/other: 1 due, 1 open"

# global reminders: visible from every project, ids g1…
cd "$T/proj"
has "add global" "$(L add --global --due 2026-12-30 --tags launch "Post later to HN")" "#g1 due 2026-12-30 (global"
cd "$T/other"
has "global listed elsewhere" "$(L list)" "#g1  due 2026-12-30  🌐 global  Post later to HN"
out=$(echo '{"session_id":"g1s","source":"startup"}' | LATER_TODAY=2026-12-30 L hook session-start)
has "global due banner in other project" "$out" "Post later to HN"
has "global in list --global" "$(L list --global)" "#g1"
has "global nudge" "$(echo '{"session_id":"g2s","prompt":"the launch plan"}' | L hook prompt)" "Post later to HN"
L snooze g1 2027-01-05 >/dev/null
has "global snooze" "$(L list)" "#g1  due 2027-01-05 (snoozed)  🌐 global"
L done g1 >/dev/null
hasnt "global done" "$(L list)" "Post later to HN"
has "project item untouched" "$(L list)" "other thing"

printf '%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
