# @local/dsh-knowledge

Pitfall knowledge base inside DSH — symptom → root cause → fix records with evidence and
optional detect patterns, reached by agents through the `dsh_knowledge` tool, a system-prompt
digest for the workspace, an advisory appended to matching `bash` results, a sidebar page and
the `/knowledge` command. Store: `$DSH_HOME/knowledge/pitfalls.jsonl`. See
[docs/DETAIL.md](docs/DETAIL.md).

```
dsh-plugins/knowledge/
  index.js          Host: store + tool + command + post-execute advisory + prompt digest + routes
  client.js         Browser: `knowledge` main panel + sidebar.panellist icon
  lib/store.js      JSONL store, weighted search, detect matching
  lib/seed.json     first-activation seed (2026-12-26 session pitfalls)
  lib/selftest.mjs  node lib/selftest.mjs — everything with stubbed Host seams
```
