# EDA run monitor

Turns the eda-cad-builder long-run operating experience (AGENTS.md 動線) into two read-only agent tools, so an agent no longer needs ad-hoc `sleep N; tail _builds/*.log` poll loops to babysit a baseline, full build, or Linux docker test.

## Tools

### `eda_runs_status`

One-shot snapshot of every long run:

- live tmux sessions (name, windows, creation time)
- every `_builds/*.log` touched within the last 2 hours (configurable `freshSec`): idle age, whether an `EXIT=<n>` completion marker is present, last 3 lines
- regression progress: per-suite log count and newest suite log age
- `anyRunning` boolean to decide "keep waiting" vs "go read the result"

### `eda_run_log`

Bounded tail (1–200 lines, default 40) of one log: `_builds/<name>.log` (`area: main`) or `_builds/regression-work/logs/<name>.log` (`area: regression`). Basenames only — the tool refuses paths.

## How agents should use them

- Check status with `eda_runs_status` instead of poll loops; while `anyRunning` is true, wait with a single `sleep` (240–300 s) in bash, then call again.
- `EXIT=0` = finished clean, `EXIT=1+` = failed; no `EXIT` line + small idle age = still progressing; no `EXIT` line + large idle age = likely stuck → inspect with `eda_run_log`.

## Limits

- Read-only: the tools never start, stop, or write anything.
- The default repo root is `/Users/huangziyu/proj/eda-cad-builder`; pass `repo` to inspect another tree.
- Log content is whitespace-collapsed and line-clipped for model-friendly output.
