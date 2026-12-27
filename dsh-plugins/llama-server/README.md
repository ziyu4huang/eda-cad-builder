# @local/llama-server — managed local llama-server backend for DSH

Replaces LM Studio + nohup'ed llama-server with a supervised backend and a gated tuning loop.
See `docs/DETAIL.md` for the architecture and results.

```
bin/install.sh          launchd agent com.dsh.llama-srvd (lib/srvd.mjs): proxy :1235 -> llama-server :1236, control :1237
bin/build-bar.sh        macOS menu bar app (bar/main.swift -> ~/Applications/llama-bar.app, login item)
bin/llama-srvd          CLI over the control port: status|start|stop|wake|pin|reload|events|log|flags
config/server.conf.default   -> ~/.config/llama-srvd/server.conf (EXTRA_FLAGS = the promoted flag set)
config/com.dsh.llama-srvd.plist.template
bench/bench.mjs         fair A/B benchmark + gates + ledger (_builds/llama-tuning/{runs,ledger.tsv})
index.js / client.js    DSH Host + Client plugin (tool llama_server, /llama-server, sidebar page + status pill)
```

Daily loop:

```bash
node bench/bench.mjs run <name> --goal tg32k --flags "$(grep ^EXTRA_FLAGS ~/.config/llama-srvd/server.conf | cut -d= -f2-) <new flag>" --reps 3
node bench/bench.mjs gate  _builds/llama-tuning/runs/<ts>-<name>.json          # --base runs/BASELINE.json
node bench/bench.mjs promote _builds/llama-tuning/runs/<ts>-<name>.json --goal <metric>   # PASS only
node bench/bench.mjs ledger --md
```
