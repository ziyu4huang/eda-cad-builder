# llama-server backend

The local llama.cpp model (`llamacpp / qwen4-gguf`) as a **managed backend** instead of an ad-hoc
`nohup llama-server`: supervised, memory-frugal, controllable from DSH and from the macOS menu bar,
and improved by a gated benchmark loop.

## Where it appears

- **Sidebar → llama-server backend** (global panel): live state, RAM, generation / prompt speed,
  last context size, cold-start time, idle policy, flags; buttons *Load now*, *Stop & release
  memory*, *Keep loaded*, *Wake automatically on a request*, *Reload config & restart*, and the
  idle-timeout selector. Tabs: *Daemon events* and the **Tuning ledger** (every benchmark candidate
  with its verdict).
- **Sidebar foot status pill** (`sidebar.footer.action`): `● 35G · 82t/s` while loaded, `⏳` while
  loading, `💤` when unloaded (auto-wake armed), `⏸` when stopped by hand.
- **macOS menu bar → 🧠 llama-bar** (`~/Applications/llama-bar.app`, login item): the same status
  and the same controls, independent of the DSH window.
- **Agent tool `llama_server`** — `action: status | start | stop | wake | pin | config | reload |
  ledger | events`. `/llama-server` prints the status summary in the conversation.

## How the server is run (`lib/srvd.mjs`, launchd agent `com.dsh.llama-srvd`)

```
DSH route ──► 127.0.0.1:1235 (transparent TCP proxy, SSE-safe) ──► 127.0.0.1:1236 llama-server
menu bar / DSH plugin / curl ──► 127.0.0.1:1237 control API (GET /status, POST /start /stop /config /reload)
```

- **On-demand cold start**: the first connection after an unload is held open while the model
  loads (~3 s with the GGUF in page cache), then piped through — the client never sees a refusal.
- **Idle memory release**: no request for `IDLE_MIN` (30 by default; `IDLE_MIN_PRESSURED` = 5 when
  system free memory is low), nothing in flight, not pinned → llama-server is stopped and its
  tens of GB return to the system.
- **Manual stop is honoured**: *Stop* sets `hold`; requests then receive a 503 instead of waking the
  model, until *Load* / `/start`.
- **Tuning loop**: `EXTRA_FLAGS` in `~/.config/llama-srvd/server.conf` is the single place a
  promoted flag set lands; `POST /reload` re-reads it and restarts the server.

Install / upgrade: `bin/install.sh` (daemon, login item), `bin/build-bar.sh` (menu bar app).
CLI: `bin/llama-srvd status|start|stop|wake|pin on|off|reload|events|log|flags "<flags>"`.

## The gated self-improvement loop (`bench/bench.mjs`)

`run <name> --flags "<flags>" --goal <metric>` holds the production daemon (GPU/RAM exclusive),
starts an isolated llama-server with the candidate flags, and measures with deterministic prompts,
temperature 0, thinking off, a warm-up and per-metric repetitions (medians): short-context decode
`tg256`, decode at ~32K depth `tg32k`, prefill at 8K and 32K (`pp8k`, `pp32k`), cache-reuse latency
(`reuseMs`, tokens re-evaluated on a shared prefix), two-stream aggregate `par2`, a 30-task
exact-answer **quality probe**, a **repetition probe**, and RSS.

`gate` compares against the ledgered baseline (`_builds/llama-tuning/runs/BASELINE.json`): the goal
metric must gain ≥ 5 %, no speed metric may regress > 2 %, reuse may not worsen > 10 %, quality may
not drop, repetition may not get worse. `promote` refuses anything but PASS, writes `EXTRA_FLAGS`,
reloads the daemon, appends the ledger row and advances the baseline. Every candidate — promoted or
not — is a ledger row, so a later "obvious" idea that already failed cannot quietly return.

## Results so far (M5 Max 128 GB, Qwen4-35B-A3B Q4_K_M, llama.cpp 1.2.0)

| candidate | verdict | evidence |
|---|---|---|
| `-fa on` (flash attention) | **promoted** | tg256 +16.5 %, pp +4 %, all guards green; llama-bench: +13 % decode at 262K depth |
| MTP speculative decoding (model's own head, depth 2–4, ± ngram) | refused | draft acceptance 20–40 %, mean accepted length 1.8 → decode −15 % to −20 % |
| `-b 2048 -ub 1024` | refused | pp32k +1 %, cache-reuse +91 % (re-evaluates 1037 instead of 525 tokens) |
| `--kv-unified --cache-ram 32768` | neutral | no metric moved; the same-slot reuse path does not exercise idle-slot swapping |
| drop `--mmproj` | refused | RSS identical (mmproj is lazily resident); keeps image input |
| KV cache q8_0 | refused | decode at depth 51 ± 7 vs 57 ± 1 t/s; only saves ~6 GB that idle-unload already frees |

Facts the loop established: decode speed falls with **real context depth** (77.6 → 67.7 → 50.2 t/s
at 0 / 64K / 262K, `llama-bench -d`), the Homebrew bottle already carries LTO/Accelerate and the
Metal 4 tensor path (a local M5 build is expected at ≈ 0 %), and single-shot timings on this
desktop drift ±8 % while OrbStack / other sessions run — which is why the gate uses medians,
guards and the in-process `llama-bench` cross-check.
