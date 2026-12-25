# EDA run monitor

Turns the eda-cad-builder long-run operating experience (AGENTS.md 動線 + the
2026-12-22..25 SDL session reflection) into four read-only agent tools, so an
agent no longer needs ad-hoc `sleep N; tail _builds/*.log` poll loops, hand-rolled
`tmux ls + ledger` resume checks, or the repo status script to babysit a baseline,
full build, Linux docker test, or the SDL5 agent sweep.

## Tools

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

### `eda_sdl5_status`

Read-only snapshot of the SDL5 agent sweep (`_builds/sdl5/`):

- verdict aggregate from `ledger.tsv`: PASS / FAIL split by class
  (validity / compile-error / tb-fail / timeout / harness-error), LEAK count
- death counts: ratelimit split into quota-window vs concurrent 429
  (two different remedies — L0069), stall, transport-fail
- in-flight attempt workdirs: dispatched vs staged, solution files, files the
  agent wrote since BRIEF.md, selfcheck count, and idle time since the agent's
  last write — the reliable death signal, because the harness may report an
  agent death much later (L0070)
- next tasks to dispatch (no PASS/FAIL row, not in flight) with `[staged]` /
  `[dead=N]` annotations, and FAIL tasks whose round-2 `feedback.md` is ready

Collecting a DONE workdir (verification, verdict rows, leak audit) mutates state
and stays in the repo: `tools/agentbench/sdl5-status.sh collect`.

## How agents should use them

- Open with `eda_runs_status`: it answers both "is anything running" and "did an
  earlier run die unnoticed" (INTERRUPTED ledger rows) in one call.
- While a run is mid-flight, wait with `eda_run_wait` (≤ 300 s budgets) instead
  of bash sleep loops; check the overall picture with `eda_runs_status` again
  only when the wait returns without an EXIT line.
- `EXIT=0` = finished clean, `EXIT=1+` = failed; no `EXIT` line + low idle =
  progressing; no `EXIT` line + high idle = stalled → inspect with `eda_run_log`.
- During the SDL5 sweep, call `eda_sdl5_status` once per wave instead of running
  the repo status script through bash; collect with the repo script only.

## Limits

- Read-only: the tools never start, stop, or write anything.
- The default repo root is `/Users/huangziyu/proj/eda-cad-builder`; pass `repo`
  to inspect another tree.
- Log content is whitespace-collapsed and line-clipped for model-friendly output.
- `eda_sdl5_status` mirrors the status-mode logic of the repo script; if the
  ledger schema evolves, update both.
