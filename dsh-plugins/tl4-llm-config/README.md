# Toolloop agent routes

Configuration-only DSH bundle used by the toolloop-4 benchmark run:

- `subagent-model-selection-settings`: enables explicit child model selection
  with the single allowed route `zai/glm-5.4` (protocol: thought level high).
- `llm-pi-ai`: declares `reasoningEfforts: { high: high }` for the `zai/glm-5.4`
  model so `reasoning_effort: high` maps through to the provider.

Remove this bundle after the experiment to restore the previous selection policy.
