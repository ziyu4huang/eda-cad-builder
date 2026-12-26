# @local/llm-doctor

Gate-by-gate verification of the DSH ↔ LM Studio LLM stack, built for the user and the
agent: a sidebar page (every gate as a card with observed/expected/why/hint/evidence and
the config file it cites), the `llm_doctor` agent tool, the `/llm-doctor` command, and a
persistent verdict log. See [docs/DETAIL.md](docs/DETAIL.md) for the gate list.

```
dsh-plugins/llm-doctor/
  index.js          Host: run() + tool + command + authenticated Fetch routes
  client.js         Browser: `llm-doctor` main panel + sidebar.panellist icon
  lib/facts.js      collectors (DSH composed config, credentials, LM Studio HTTP, probes, death scan)
  lib/gates.js      pure gate definitions
  lib/report.js     verdict-log store + text summary
  lib/files.js      whitelisted config-file viewers
  lib/selftest.mjs  node lib/selftest.mjs [deep] — runs the gates outside DSH against the live server
```

Install: Plugins → Add plugin → this directory (or `plugin_manager install_bundle`), then
open **LLM stack doctor** in the sidebar. Row config and limitations: `docs/DETAIL.md`.
