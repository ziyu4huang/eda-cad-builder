# Knowledge base

The pitfall knowledge base that lives in DSH instead of in a chat: every record is **symptom → root cause → fix**, with evidence pointers, tags, an optional workspace, and an optional **detect pattern** that turns the record into an automatic reminder.

## Where it appears

- **Sidebar → Knowledge base**: every record as a card (search box, scope filter); expand for symptom, root cause, fix, tags, evidence and the detect rule.
- **Agent tool `dsh_knowledge`** — `action: search | get | add | check | list | stats`. Agents consult it before changing settings, and add a record whenever they diagnose a new pitfall.
- **System prompt digest** — the newest records that apply to this workspace (`project` = the directory basename, or `*`) as one-line `title → fix` entries, so the knowledge reaches the agent without a search.
- **Automatic advisory** — when a `bash` command matches a record's detect pattern, the fix is appended to that tool's result (the call is never blocked).
- **Slash command `/knowledge <query>`** — the same search in the conversation; no argument prints counts and the store path.

## Store

`$DSH_HOME/knowledge/pitfalls.jsonl` (one JSON object per line, only ever grown through `add`; malformed lines are skipped, never rewritten). The first activation seeds the store from `lib/seed.json` (DSH/LM Studio/qwen4/shell/git pitfalls from the 2026-12-26 session). Set `seed: false` to start empty.

Record fields: `id` (K0001…), `at`, `scope` (`dsh | dsh-plugin | lmstudio | model | shell | git | eda | other`), `project` (`*` or a workspace basename), `title`, `symptom`, `rootCause`, `fix`, `evidence[]`, `tags[]`, `detect? { tool, pattern, advice }`.

## Row config

| Field | Default | Meaning |
|---|---|---|
| `storePath` | `$DSH_HOME/knowledge/pitfalls.jsonl` | the store file |
| `seed` | `true` | seed an empty store from `lib/seed.json` |
| `digestMax` | `8` | records in the system-prompt digest; `0` disables the digest |
| `advisory` | `true` | append detect-pattern advice to bash results |
| `searchLimit` | `8` | default number of search hits |

## Limitations

- Search is weighted keyword matching (title, tags, scope, symptom, root cause, fix); no embeddings.
- Detect patterns apply to the `bash` tool's command text only; `add` goes through the agent tool or command, not the page.
- The digest costs a few hundred prompt tokens per step; lower `digestMax` or keep workspace-specific records under their `project` to limit it.

Verify outside DSH: `node lib/selftest.mjs` (store, tool, command, advisory, digest, routes with stubbed Host seams).
