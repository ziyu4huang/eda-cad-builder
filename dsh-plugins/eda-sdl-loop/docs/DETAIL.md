# EDA SDL loop

The DSH side of the eda-cad-builder self-develop loop (SDL). The loop's
orchestrator dispatches one benchmark task per subagent; the worker reads
`BRIEF.md` in a prepared work directory, writes RTL and its own testbench, and
reports. The 2026-12-22..26 SDL5 run showed what that cost: every dispatch
repeated a ~2.6 KB block of hard rules, the rules were broken anyway (one web
search, one `git status`, stray files at the repo root — 16 deviation rows in
the ledger), and every worker request carried the full `standard` catalog of
65 tools (about 21.7 K tokens of tool schema) of which a worker needs eleven.

This bundle fixes that structurally, in two additive rows:

## `sdl-worker` preset

A sealed worker composition:

- **Persona** (`@deepseek-ai/dsh-persona`): the worker contract — one task per
  request, BRIEF.md is the contract, write only inside the work directory, no
  git, never read `tools/agentbench/taskpack/` or sweep `tools/agentbench/`, no
  network, the `bash -c 'source builder/common.sh; …'` shell rule, write-to-file-
  then-grep judging, selfcheck-only feedback (≤ 20 calls), pacing, spec-name and
  starter-name fidelity, the three-line DONE and the ≤ 10-line reply. It rides
  in the system prompt (a cacheable prefix) instead of every dispatch prompt.
- **Tool mask** (`@local/eda-sdl-loop`, entry `worker-seal.js`): for every
  agent composed under the preset, an agent-scope allow-list keeps only the
  preset's own tools — `bash`, `read`, `write`, `edit`, `apply_patch`,
  `read_image`, `glob`, `grep`, `job_*`, `skill` — and removes everything
  else the agent inherits from the Host: `web_search` / `web_fetch`, the 18
  OpenViking memory MCP tools, `glm_quota`, the `eda_*` tools, team task
  tools, `load_workspace_dependencies`, `sdl_dispatch` itself, and anything
  added later. A guard denies the agent-own tools a mask cannot reach
  (`cua_run_code`, any `mcp__*`, delegation tools).
  The restriction is filed in the **agent** scope on `agent/created`, not in
  the preset scope: a mask keeps "its own scope's registrations" visible only
  for the scope it is filed in, and from a worker's scope the preset's tools
  are inherited too — a preset-scope `allow: []` also removed bash and the
  file tools (caught by the first live probe).
- Also mounted: `agent-instructions` (the repo AGENTS.md), `time-context`
  (pacing), `skill-filesystem` + `tool-skill` (the workspace `.agents/skills/`
  catalog, e.g. `eda-sim-tb`), and the compaction group.
- Not mounted: plan mode, todo, goal, schedule, ask-user, delegation and
  workflow tools, present, document tools, cordis inspection, plugin manager.

Net effect per worker request: roughly 2.4 K tokens of tool schema instead of
21.7 K, and the "no web tools / no delegation / no outside tools" rules can no
longer be broken by calling a tool.

## `sdl_dispatch` (Host-level `@deepseek-ai/dsh-tool-subagent` instance)

The delegation tool the orchestrator calls: `provider: spawn`, default
`agentPreset: sdl-worker`, `allowedAgentPresets: [sdl-worker, standard]`,
model selection enabled. Each call returns the child's name; the completion
notice carries the worker's ≤ 10-line reply. `subagent` / `subagent_fork` from
the standard preset remain available for unsealed work. The row is additive —
the shipped `standard` preset is not overridden, and the tool appears in every
session of the profile.

## `eda_sdl_loop_status` (Host-level, read-only)

Reports whether the seal is live: `armed` once the seal plugin is mounted in
the preset, `applied` with the number of agents sealed after the first worker
composed, `failed` with the error if a seal attempt threw. Run one probe
dispatch and read it before a sweep; a silent seal failure would otherwise
produce workers that still see the full catalog.

## Editing the bundle

The seal plugin runs inside the preset's own loader tree, which the Harness
 HMR does not manage: a change to `worker-seal.js` or `lib/seal-state.js`
reports `restart-required` (`unmanaged-plugin`) and keeps the previous code
until DSH restarts. Rename the changed entry (and point `exports["."]` at it)
and reinstall the bundle to load the new code without a restart.

## How to run a sweep with it

1. `eda_sdl5_stage` (round `a1` or `a2`) — prepares workdirs + BRIEF via the repo runner.
2. `eda_sdl5_dispatch_log` — records the dispatch rows.
3. `sdl_dispatch` with the task message: task name, work directory, repo root,
   "read BRIEF.md first". No rule block — the persona carries it.
4. On the completion notice: `eda_sdl5_collect` for that task (hidden-test
   verdict, leak audit, feedback, ledger row).
5. `eda_sdl5_status` between steps; after a QUOTA/429 stop read its quota line
   before the single probe dispatch.

## Limits

- The mask is tool-level, not an OS sandbox: `curl` or `git` typed into `bash`
  are still possible; the repo's collect-time leak audit and overrun check
  remain the verdict on those.
- Switching a worker to the sealed preset changes its system prompt and tool
  catalog, so results are not token-for-token comparable with sweeps run under
  `standard`. Start a new sweep (or a new round label) when adopting it.
- The preset is declared by id; `sdl_dispatch` resolves it at call time and
  errors if the preset fails to activate (see the Plugins page row).
- A bundle upgrade of DSH may rename preset packages; this bundle names only
  shipped `@deepseek-ai/dsh-*` packages and declares `engines.dsh`.
