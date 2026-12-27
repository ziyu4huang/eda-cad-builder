# EDA run monitor & SDL5 loop

Turns the eda-cad-builder long-run operating experience (AGENTS.md 動線 + the
2026-12-22..26 SDL session reflections) into eight agent tools: four read-only
long-run monitors, and the SDL5 self-develop loop — a read-only status snapshot,
a read-only wave tally, and three loop steps that invoke the repo runner scripts.
An agent no longer needs ad-hoc `sleep N; tail _builds/*.log` poll loops,
hand-rolled `tmux ls + ledger` resume checks, or the
`collect …; sdl5-status.sh | awk …; dispatch-log …; prep …` bash pipelines to
babysit a baseline, full build, Linux docker test, or the SDL5 agent sweep.

## Long-run monitoring

### `eda_runs_status`

One-shot snapshot of every long run:

- live tmux sessions, each `eda-*` session paired with its newest matching log
- every `_builds/*.log` touched within the last 2 hours (configurable `freshSec`):
  idle age, whether an `EXIT=<n>` completion marker is present, last 3 lines, and
  an explicit `running` / `stalled` / `finished-ok` / `finished-fail` verdict
  (`stallSec` threshold, default 300 s)
- running docker containers (Linux runs live in docker)
- launch ledger `_builds/ledger.tsv`: recent rows plus every START row without a
  FINISH row, classified with the `tools/eda-resume.sh` rule:
  - `RUNNING` — tmux session alive
  - `ENDED` — EXIT line present, FINISH row lost (tmux died before ledger write)
  - `INTERRUPTED` — no EXIT line → crashed or killed; never blindly relaunch
- regression progress: per-suite log count and newest suite log age
- `anyRunning` boolean to decide "keep waiting" vs "go read the result"

### `eda_run_log`

Bounded tail (1–200 lines, default 40) of one log: `_builds/<name>.log`
(`area: main`), `_builds/regression-work/logs/<name>.log` (`area: regression`),
or the most recently modified log in the chosen area (`name: "newest"`).
Basenames only — the tool refuses paths.

### `eda_run_wait`

Bounded read-only wait for the `EXIT=` marker of one log, polling in-process
(`pollSec`, default 5 s; `maxWaitSec` default 240 s, cap 600). Returns as soon as
the marker appears, or with the current idle/bytes-grown state when the budget
elapses. Replaces the hand-rolled `for i in …; do grep EXIT; sleep 5; done` bash
loops; the name is resolved at call start (supports `newest`).

## SDL5 self-develop loop

### `eda_sdl5_status`

Read-only snapshot of the SDL5 agent sweep (`_builds/sdl5/`):

- verdict aggregate from `ledger.tsv`: PASS / FAIL split by class
  (validity / compile-error / tb-fail / timeout / harness-error), LEAK count
- death counts: ratelimit split into quota-window vs concurrent 429
  (two different remedies — L0069), stall, transport-fail
- in-flight attempt workdirs split into **dispatched** (with solution files,
  files the agent wrote since BRIEF.md, selfcheck count, and idle time since the
  agent's last write — the reliable death signal, because the harness may report
  an agent death much later, L0070) and **staged only** (prepped, never
  dispatched; their age is not a death signal)
- **ready to collect**: workdirs with a `DONE` marker and no terminal ledger row
- a2 feedback-round tally: flipped (a1 FAIL → a2 PASS) / still FAIL / in flight /
  awaiting dispatch, plus the next a2 candidates
- next a1 tasks to dispatch (no PASS/FAIL row, not in flight) with `[staged]` /
  `[dead=N]` annotations
- quota gate: how long ago the last QUOTA/429 stop was noted and whether the
  3-hour wait before a single probe dispatch has elapsed (`quotaWaitMin`)

### `eda_sdl5_wave_stats`

Read-only per-wave tally from `waves.tsv` + `ledger.tsv`: tasks dispatched,
collected, PASS / FAIL by class, deaths and attempts still in flight — the
numbers behind the per-wave report table. With `wave`, the PASS, FAIL (class)
and non-terminal task lists of that wave. A task redispatched in several waves
is counted in each under its latest ledger row.

### `eda_sdl5_collect`

Runs the repo verifier `tools/agentbench/agent-collect.sh` for one `task` /
`attempt`, or (without `task`) for up to `maxTasks` workdirs that are DONE
without a verdict row: hidden-test verification, strict leak audit, a
`feedback.md` pack on FAIL, and the ledger row — the agent's own report is
never the verdict. Ends with the repo-overrun check (stray edits outside the
runner scripts and the `_builds/sdl5/user-wip.txt` whitelist). Refuses attempts
that are still running (no DONE), already collected, or dead on 429/transport.

### `eda_sdl5_dispatch_log`

Runs `tools/agentbench/sdl5-dispatch-log.sh` for up to 20 tasks right before the
`subagent` calls: one `waves.tsv` row and one non-terminal `redispatch` ledger
row each, which is what makes an attempt show as in-flight. Refuses a task that
is not in `tasks.txt`, has no `BRIEF.md` yet, or whose latest row is already a
dispatch/stall row (double dispatch).

**SDL8 escalation gate** (2026-12-27): the script also refuses a task whose
ledger already holds two or more `transport-fail` rows that look like max-tokens
deaths (note mentions max-tokens / out of room / reasoning spiral / text-loop) —
exit 3, nothing written. Pass `escalated: true` only when the dispatch really
uses a stronger model than the one that died; quota/transport deaths never count.

### `eda_sdl5_triage`

Runs `tools/agentbench/sdl5-triage.sh` (SDL8 death triage). It reads recent DSH
subagent session logs (`~/.dsh/sessions/*/session.v4.jsonl.zstd`), classifies each
ending — `max-tokens` as reasoning-spiral / text-loop / output-cap /
context-overflow, HTTP 429 as quota (→ `ratelimit` row with QUOTA), other errors as
transport-fail, no `turn/end` as in-flight or stalled (→ `stall` note) — maps each
session to `<task>/<attempt>` from the work directory in its task message (never
from the free-text label), and, with `apply: true`, writes the death row through
`sdl5-ledger-row.sh` for attempts the ledger still shows in flight, collects landed
files with `ALLOW_UNFIN=1` (max-tokens deaths only), and prints a tier / route
suggestion per task (≥ 2 max-tokens deaths → T2: escalate, never the same model).
Read-only by default (exit 1 = rows pending); idempotent once rows exist; a JSON
report lands in `_builds/sdl5/triage/<ts>.json`.

### `eda_sdl5_stage`

Runs `tools/agentbench/agent-prep.sh` for up to 20 workdirs: public-only copy,
empty `solution/`, and the BRIEF. Without `tasks` it picks the next candidates:
round **a1** = tasks with no verdict that are not in flight; round **a2** = a1
FAILs whose `feedback.md` exists and that have no a2 row (the a1 solution is
seeded into `prev/` and the feedback appended to the BRIEF). It never wipes a
workdir that holds agent files without a death row, a DONE marker, or a
dispatch/collected ledger row; only workdirs that are merely staged are
re-prepped (so they carry the current BRIEF), and dead attempts are wiped
deliberately (`[wiped dead attempt]`).

## How agents should use them

- Open with `eda_runs_status`: it answers both "is anything running" and "did an
  earlier run die unnoticed" (INTERRUPTED ledger rows) in one call.
- When `eda_sdl5_status` shows an in-flight attempt with a large `idle_min` (SUSPECT)
  or the doctor reports max-tokens deaths, run `eda_sdl5_triage` (read-only first,
  then `apply: true`) instead of hand-writing ledger rows; take its tier line as
  the route for the redispatch and pass `escalated: true` to `eda_sdl5_dispatch_log`
  when it says ESCALATE.
- While a run is mid-flight, wait with `eda_run_wait` (≤ 300 s budgets) instead
  of bash sleep loops; check the overall picture with `eda_runs_status` again
  only when the wait returns without an EXIT line.
- `EXIT=0` = finished clean, `EXIT=1+` = failed; no EXIT line + low idle =
  progressing; no EXIT line + high idle = stalled → inspect with `eda_run_log`.
- During the SDL5 sweep, drive one loop step per finished agent:
  `eda_sdl5_collect` (verify the DONE workdir) → `eda_sdl5_dispatch_log`
  (record the back-fill) → `subagent` → `eda_sdl5_stage` when the staged queue
  runs dry. `eda_sdl5_status` is the snapshot between steps; never parse
  `sdl5-status.sh` text with awk.
- After a QUOTA/429 stop, read the quota line of `eda_sdl5_status` before
  dispatching: probe only once the wait has elapsed, then keep ≤ 3 in flight.

## Limits

- `eda_runs_status`, `eda_run_log`, `eda_run_wait`, `eda_sdl5_status` and
  `eda_sdl5_wave_stats` are read-only. `eda_sdl5_collect`,
  `eda_sdl5_dispatch_log` and `eda_sdl5_stage` write ledger/waves rows and
  workdirs **only through the repo runner scripts** — the scripts stay the
  source of truth for verification, audit, BRIEF text and the ledger format.
- The default repo root is `/Users/huangziyu/proj/eda-cad-builder`; pass `repo`
  to inspect another tree.
- Log content is whitespace-collapsed and line-clipped for model-friendly output.
- The status/tally tools mirror the logic of the repo status script; if the
  ledger or waves schema evolves, update both.
- A death (agent killed by 429 or a transport failure) is not recorded
  automatically: append the `ratelimit` / `transport-fail` row yourself.
- Tool parameter schemas accept only the Harness value-schema vocabulary
  (`type`, `items`, `properties`, `enum`, `description`); list bounds are
  enforced in code and stated on the parameters.
