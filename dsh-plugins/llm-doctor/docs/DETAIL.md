# LLM stack doctor

Gate-by-gate verification of the DSH ↔ LM Studio LLM stack, for the user **and** the agent.

## Where it appears

- **Sidebar → LLM stack doctor** (global panel, beside Plugins): every gate as a card — observed value, expected value, why it matters, how to handle a bad value, the raw evidence, and a button that opens the config file the gate cites. Tabs: *Gates*, *Verdict log* (every run, load any past report), *Config files* (whitelisted, bounded, read-only).
- **Agent tool `llm_doctor`** — `action: run | latest | history | config` (`deep: true` adds the slow probes). Returns the same verdict as bounded text: counts, then every non-pass gate with its hint, then the report path.
- **Slash command `/llm-doctor [deep]`** — the same verdict in the conversation.

## What is verified

| Area | Gates |
|---|---|
| DSH (live composed config) | config readable · `lmstudio` route declared (baseURL, models) · per-model `maxTokens` bounded (8192–32768) · every `reasoningEfforts` spelling accepted by the server · route default reasoning vs. worker needs · `defaultModel` resolvable · allowlist entries resolvable · `maxActiveSubagents` ≤ loaded `parallel` · every `apiKeyEnv` configured · no recent subagent death by `max-tokens` |
| LM Studio (live server + files) | reachable · route model loaded with context ≥ DSH contextWindow and TTL shown · tool-use advertised · tool-call probe at the route's effort · `off` probe (0 reasoning tokens, tool call still works) · concurrency probe · per-model default parameters include an anti-repetition setting · per-model load defaults (context length, speculative decoding) · JIT loading · embedding model stays loaded · *(deep)* thinking-budget honor test |

Every gate names the config file it reads: the DSH profile patch (`cordis.patch.yml`), LM Studio's `http-server-config.json`, the per-model default file under `~/.lmstudio/.internal/user-concrete-model-default-config/`, the latest report and the verdict log. Credentials are never read or shown — only whether each reference is configured.

## Reports

Each run writes `<dataDir>/reports/<id>.json`, refreshes `<dataDir>/latest.json` and appends one line to `<dataDir>/verdicts.jsonl` (default `dataDir` = `$DSH_HOME/llm-doctor`). The report stores the facts the gates evaluated, so a stored verdict can be re-read without the host.

## Row config

| Field | Default | Meaning |
|---|---|---|
| `dataDir` | `$DSH_HOME/llm-doctor` | where reports are written |
| `lmstudioRoute` | `lmstudio` | the pi-ai route key to verify |
| `lmstudioBaseUrl` | the route's `baseURL` | override for the live probes |
| `embeddingModelId` | `text-embedding-bge-m3` | the embedding model that must stay loaded |
| `probeTimeoutMs` | `20000` | per-probe timeout |
| `deathScanHours` | `24` | window for the subagent-death scan |

## Limitations

- Gate text (titles, explanations, hints) is English; the page labels follow the UI locale.
- The death scan reads the last 40 modified session logs and needs the `zstd` CLI; without it the gate is skipped.
- Cloud routes served by other provider plugins (for example `zai-coding-plan`) are reported as "other plugin", not probed.
- The doctor never changes a setting; every fix is a hint for you or the agent to apply.
