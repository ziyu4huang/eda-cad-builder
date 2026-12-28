# Hand-off brief — eda-cad-builder-rust, iteration 2 (from the core session, 2026-12-28)

> For the **rust session** (owner of the `eda-cad-builder-rust` tree). Nothing here has been applied
> to that tree; every item is a copy-pasteable text plus the adaptation the two layouts need.
> Source plan: [iteration2-plan.md](iteration2-plan.md) §C · family rules (normative):
> [external-repos.md §0b](external-repos.md#L41). Core evidence commits: `ca24e9122` (license),
> `bd58cb545` / `4c3758aea` (submodule-lint, platform-rows), `1fff0cb26` (pdk-ihp integrity).

Facts about the rust tree this brief was written against (read-only check, rust `ac986159`):
`vendor/MANIFEST.txt` = 16 rows in the form `name url ref (sha)` with `#` comment lines; audit
`tools/audit-offline.sh` has A1–A6 (A6 already SKIPs when the tree has no `.git`); no `LICENSE`;
no `vendor/EXTERNAL.txt`; `tools/verify-gates.tsv` exists.

## 1. LICENSE (Apache-2.0) — own code

Add `LICENSE` at the repo root, **byte-identical** to core's `LICENSE`
(`https://www.apache.org/licenses/LICENSE-2.0.txt`, sha256 `cfc7749b…`, 202 lines, 11358 bytes):
own code = `tools/`, `tests/`, `docker/`, `docs/`, `_builds/*.sh` scripts; vendored upstream trees
(`vendor/*`) keep their own licenses. Suggested README section (core's wording, adapted):

> 自有程式碼(`tools/`、`tests/`、`docker/`、`docs/`)= **Apache-2.0**,見 `LICENSE`。`vendor/*` 與
> `vendor/external/*` 是上游來源 / 資料,**各自沿用上游授權**;每個來源的授權與證據檔登記在
> `vendor/LICENSES.tsv`(人工確認;`tools/license-lint.sh` + audit 把關)。

## 2. `vendor/LICENSES.tsv` + `tools/license-lint.sh`

Contract (core's, reuse as-is):

| column | meaning |
|---|---|
| `name` | first field of the MANIFEST row |
| `spdx` | one SPDX-style expression; dual = `A OR B`, exceptions = `WITH …` |
| `evidence` | path of the license file **inside `vendor/<name>/`** (relative), or the literal `upstream` |
| `note` | required when `evidence=upstream` (why the tree has no license file); optional otherwise |

Method that worked on core (104/104 rows, two README claims corrected by the trees' own text):
do **not** write licenses from memory. For each source, open the tree's `LICENSE*` / `COPYING*`
and classify from the text; decide `-only` vs `-or-later` by the presence of "any later version";
watch for the traps core hit: a nested or side file picked instead of the real one
(`LICENSE-BUILDTOOLS`, `CCache/COPYING`, `packaging/License.rtf`), GPLv3 text inside an LGPL file
(match `LESSER` first), and dual licenses (Artistic OR LGPL; BSD OR GPL). RustEDA itself
(`lab-emi/RustEDA`) and its vendored crates each need a row.

Port `tools/license-lint.sh` (core `ca24e9122`): plain bash 3.2 + awk, `--selftest` = 1 positive +
7 negative controls, `--root <dir>` for the selftest's temp tree. **One adaptation needed**: L1 reads
`awk '{print $1}' vendor/MANIFEST.txt`; rust's MANIFEST has `#` comment lines and a trailing
`(sha)` field — filter comments (`$1 !~ /^#/`) so `#` is not treated as a source name. Evidence
paths: core looks under `vendor/src/<name>/`; rust's sources live under `vendor/<name>/` or the
registry dirs — make the base a variable. Call it from audit like core does
(`--selftest` then lint; write to a temp file, then decide; print SKIP-not-FAIL only for the
no-git case, which this lint does not need).

Acceptance: `tools/license-lint.sh` rc 0 on the real tree; `--selftest` 8/8; audit rc 0; one row
per MANIFEST source (fail-closed both directions).

## 3. `docs/offline.md` §1b rule 3 — relaxed wording (owner decision 2026-12-27)

Replace rule 3's first sentence ("Both cores pin the same commit …") with core's wording:

> 3. **Both cores must pin commits whose *consumed data content* is identical** — for every consumed
> path, the same sha256. README/LICENSE-only drift between the two pins is allowed and is recorded in
> the shared repo's README consumers table; a data change still moves every consumer together.

Keep the rest of rule 3 (pin = gitlink; A6 checks gitlink/initialized/checkout/relative url) and add
one sentence: "Cross-core pin equality is **not** audited — it is a documented consequence of equal
content; each consumer's audit checks its own gitlink and content hashes (core: `MANIFEST.sha256` /
`pdk.sha256`; rust: G6/G7)."

Also in the pdk-ihp procedure you reference: `eda-cad-builder-pdk-ihp` README (commit `d16ebbd`)
now lists both consumers and says README-only commits do not force a re-pin. Current pins: core
`d16ebbd` (integrity-only gate), rust `a85b00b` — `pdk/`, `samples/`, `pdk.sha256` byte-identical
between them (GitHub compare: only `LICENSE, README.md`).

Optional parity (core `4c3758aea`), cheap and worth it: (a) `verify-gates.sh platform-rows` — the
registry must carry this platform's row at every platform-conditional gate site (core was red on
Linux for days because only the darwin row had ever been captured); (b) a single verdict line on
non-zero exit (`VERIFY: RED (rc=N) — <first reason>`) so a `pass` summary and the exit code can
never disagree silently; (c) per-suite progress lines to stderr during regression.

## 4. Step 6 — slim rust's pdk-sky130, option 6a (sparse checkout; worktree only)

```bash
git -C vendor/external/pdk-sky130 sparse-checkout set --no-cone rusteda-e7a6777d/
```

Expected: worktree 438 MB → ~50 MB; `.git/modules` stays 361 MB (objects are not removed — accepted;
6b partial clone rejected as offline-breaking, 6c split rejected by the owner).

Requirements:
1. **Survive re-init**: `git submodule deinit -f` drops `.git/modules` and re-clones → put the
   sparse command in the submodule-init path (`tools/submodules.sh` + a line in `docs/offline.md` §1b
   rule 5), and assert in audit A5/A6 that the sparse set is exactly `rusteda-e7a6777d/` (nothing
   silently skipped). Keep A6 and the `verify.sh` uninitialized-submodule guard green (both check
   gitlink/checkout, not tree size; G7 reads only the subdir).
2. `tools/tree-snapshot.sh`-equivalent (whatever carries the tree into the Linux container) must
   still ship the subdir; consumer-side verification after sync.
3. Verify: `tools/verify.sh` 16/16, `tools/audit-offline.sh` rc 0, `du -sh` numbers (before/after,
   worktree and `.git/modules`) in the commit message.

## 5. How core will verify (read-only, after you land)

`LICENSE` present and byte-identical to core's; `tools/license-lint.sh --selftest` 8/8 and rc 0 on
the rust tree; audit rc 0; `docs/offline.md` §1b rule 3 carries the relaxed wording; Step 6 numbers
in the commit; gitlinks == shared-repo heads or README-only behind (allowed).

## 6. Not in this brief

CI for rust (plan §E says: `tools/audit-offline.sh` → `tools/verify-gates.sh count`, ubuntu only, no
build) and the "Sibling repos" README cross-link (Step 7 — the rust session's half; core and rust-cad-suite
already link to rust: core `README.md` "Repo family", rust-cad-suite `README.md` "Sibling repos" at `be2133c`).
Suggested text for rust `README.md`: *Siblings: [`eda-cad-builder`](https://github.com/ziyu4huang/eda-cad-builder) —
the C/C++/Python offline toolchain core of this family (shared PDK data repos, family contract in its
`docs/external-repos.md` §0b); [`rust-cad-suite`](https://github.com/ziyu4huang/rust-cad-suite) — a from-scratch
Rust reimplementation of the oss-cad-suite toolset (not a consumer of RustEDA).* Both one-liners for the rust session;
core's CI lands in this iteration (`.github/workflows/offline-contract.yml` on the core repo).
