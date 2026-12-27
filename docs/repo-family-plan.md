# Repo family plan — `eda-cad-builder-*` (2026-12-27, rev 3)

Snapshot of the six GitHub repos under `ziyu4huang`, their relations, review findings
and the ordered plan to fix them. Source of truth for pins = `git submodule status`
in each core; this doc only records the decision.

**Status: executing (owner "go" 2026-12-27) — Steps 0–2 done, see §7.** Owner decisions: own code = Apache-2.0;
pdk-ihp wired into core now (Step 5); Step 6 = option 6a (sparse checkout, worktree only);
R14 relaxed — shared-PDK pins must match in **data content**, README-only drift is allowed
and recorded (§1b rule 3 amended).
Rev 3 merges the work of the parallel rust session (`session-36be9aa9…`, see §0).

## 0. Session split and hand-off (new in rev 3)

Two DSH sessions were planning the same family. Rule adopted (pitfall K0093):
**one session per working tree.**

| Tree | Owner | Status at 12:19 |
|---|---|---|
| `eda-cad-builder` (core) | **this session** | 14 commits ahead + WIP; nothing of the family work done yet |
| `eda-cad-builder-rust` | rust session `36be9aa9` | turn closed 12:19:11, pushed `0e0611a6`; tree clean except `_builds/` |
| `pdk-sky130`, `pdk-ihp` (shared) | whoever changes them **edits the sibling repo directly, pushes, then bumps its consumer**; never commit inside `vendor/external/*` | `94018d0` / `a85b00b` pushed by rust session |

Done by the rust session (verified on GitHub, not assumed):

| Repo | Commit | Content | Effect on this plan |
|---|---|---|---|
| `pdk-sky130` | `94018d0` | README: shared by both cores, consumers/pin table, sync procedure. **Only `README.md` changed vs `b554d5b`** (GitHub compare) | Step 3 target is `94018d0`, not `b554d5b` |
| `pdk-ihp` | `a85b00b` | README: "rust consumer today; eda-cad-builder when needed", update procedure | Superseded by owner decision — core becomes a consumer (Step 5 re-edits it) |
| `eda-cad-builder-rust` | `0e0611a6` | `docs/offline.md` §1b "Shared PDK repos" (6 rules); `audit-offline.sh` **A6** (gitlink 160000, initialized, checkout == pin, **relative URL**); `verify.sh` guard (uninitialized submodule → rc=2 with remedy); gitlinks → `94018d0` / `a85b00b`; 16/16 | Steps 3–4 adopt the same rules in core; Step 6 must not break A6 / the guard |

Handed **to this session** by the rust session (its step D, user-approved): core rename
`sky130 → pdk-sky130`, relative URLs, pin bump, docs, audit, push.
Handed **to the rust session** (recommended, its tree): Step 6 execution; this session
only writes the spec and verifies read-only.

Hand-off checklist (the rust session's closing report, item by item — all accounted for):

| Its request | Status | Where in this plan |
|---|---|---|
| 1. Step 3 target SHA is stale → pin `94018d0` | ✅ | Step 3+4 (read head at execution; today `94018d0`) |
| 2. "Step 5 (pdk-ihp README) done, skip" | ✅ with a delta | The **README-only** variant (rev 1 Step 5 Option B) is done and skipped. The owner has since chosen **Option A: wire pdk-ihp into core**, so Step 5 lives on as 5a/5b/5c and re-edits that README once core is a consumer |
| 3. Step 6 is in its tree → hand it back | ✅ | Step 6: spec here, execution by the rust session |
| Conclusion "submodules are right, keep them" | ✅ adopted | No change to mechanism anywhere in this plan; Steps 3+4/5 only align naming, URLs and pins |
| Six rules in rust `docs/offline.md` §1b | ✅ | §1b names **core's `docs/external-repos.md` §0/§2 as the normative contract** → Step 3+4 must write the shared rules there (today it has no "shared with rust" section); rule 2 fixes the path `vendor/external/<kind>-<name>` (= the rename); rule 3 is R14 |
| Guards A6 + `verify.sh` rc=2 | ✅ | Core audit parity in Step 3+4; Step 6 must keep both green |

## 1. Inventory

| Repo | Role | Size (GitHub) | Head | Consumed by |
|---|---|---|---|---|
| `eda-cad-builder` | core: C/C++/Python toolchain (yosys, OpenROAD, Magic/netgen, sby, cocotb, XLS), verify gates, agentbench harness | 387 MB | 84 pushed + 14 local | — |
| `eda-cad-builder-rust` | core 2: vendored lab-emi RustEDA, 16 gates, receipt-driven scoring | new | `0e0611a6` | — |
| `eda-cad-builder-pdk-sky130` | data: `tarballs/` (volare c6d73a35 + ORFS sky130hd) and `rusteda-e7a6777d/` (open_pdks e7a6777d 11-file fixture) | 360 MB | `94018d0` | both cores |
| `eda-cad-builder-pdk-ihp` | data: IHP SG13G2 11-file fixture + first-chip sample; integrity file `pdk.sha256` | small | `a85b00b` | rust; core to be wired (Step 5) |
| `eda-cad-builder-bench-cvdp-heavy` | data: 35 CVDP heavy context bundles; `MANIFEST.sha256` | 288 MB | `2fb7696` | core |
| `eda-cad-builder-klayout` | binary: KLayout 0.30.14 cp312 wheels × 4 + `install.sh`; `MANIFEST.sha256` | 89 MB | `3b0ca77` | core |

```
eda-cad-builder                        eda-cad-builder-rust
  vendor/external/sky130     -> pdk-sky130 @0469eab4      vendor/external/pdk-sky130 -> pdk-sky130 @94018d0 (rusteda-e7a6777d/ only)
  vendor/external/klayout    -> klayout    @3b0ca77       vendor/external/pdk-ihp    -> pdk-ihp    @a85b00b
  vendor/external/cvdp-heavy -> cvdp-heavy @2fb7696       .gitmodules: relative ../<repo>  (audit A6 enforces)
  .gitmodules: absolute HTTPS URLs       (to become relative, Step 3+4)
```

Sibling, outside the family: `rust-cad-suite` (own Rust reimplementation, rverilator).

## 2. Findings

| # | Finding | Severity | Owner |
|---|---|---|---|
| R1 | No `LICENSE` in any of the six repos. `vendor/MANIFEST.txt` has no license column | high | this session (all six; rust file handed over) |
| R2 | Core pins pdk-sky130 `0469eab4`; head is `94018d0`. `tarballs/`, `VERSION`, `SOURCE.md`, `MANIFEST.sha256` untouched across both bumps (verified by GitHub compare). `docs/external-repos.md` says pin "= main 最新" and duplicates its table | medium | this session |
| R3 | Core path `vendor/external/sky130` vs rust `pdk-sky130`; name is load-bearing in `EXTERNAL.txt` → `audit-offline.sh` / `fetch-external.sh` | medium | this session |
| R4 | Core has no pdk-ihp submodule and no IHP consumer; pdk-ihp README (rev a85b00b) says so accurately — will be re-edited when core is wired | medium | this session |
| R5 | rust's pdk-sky130: worktree 438 MB, objects 361 MB; sparse checkout shrinks worktree only | low | rust session |
| R6 | Two sky130 builds in one data repo (LEF hashes differ) | accepted debt | — |
| R7 | `eda-cad-builder-rust` vs `rust-cad-suite` — no cross-reference | low | this session / rust session (own READMEs) |
| R8 | `dsh-plugins/` + agentbench harness inside the toolchain repo | low, by design | — |
| R9 | No CI in either core; audit/lesson-lint need neither python nor stage | medium | per repo |
| R10 | Core: 14 commits ahead + WIP + untracked (incl. this plan) unpushed | high | this session |
| R11 | Local `vendor/` 7.4 GB vs 387 MB tracked (build output) | info | — |
| R12 | `tools/verify-gates.sh count` = **139**; README/AGENTS say 130 | medium | this session |
| R13 | Core `.gitmodules` absolute URLs vs rust relative (rust A6 fails an absolute URL; family rule §1b says relative) | low | this session |
| R14 | Shared-repo rule "both cores pin the same commit" (rust §1b rule 3) makes every README edit in a PDK repo force a re-pin in both cores | low | **decided: relax** — see Step 3+4 and 5c |

## 3. Plan (ordered; each step = one commit per repo, verified before the next)

### Step 0 — preconditions (core)
- Rust session must be idle before this session touches rust or a shared repo's consumer
  entry (last `turn/end` in its session log, tree clean). It promised not to edit core.
- Core: `tools/eda-resume.sh` (exit 3 = a run is live, stop).
- `git status --short`: 8 modified + untracked; owner confirms the WIP is complete
  (`builder/orfs.sh` + regenerated darwin baseline imply a re-run that must have been green).
- `tools/eda-retro.sh --write` → triage until `open = 0`; `tools/audit-offline.sh` green.
- Resolve R12: `count` vs `static` vs README/AGENTS; `tools/verify-gates.sh capture` if the
  registry is behind the WIP. Untracked rebuildables are deleted/ignored, never committed.

### Step 1 — push core (R10)
- Commit WIP + this plan file; `git push origin main`; verify no `ahead`.

### Step 2 — LICENSE + third-party notices (R1, all six)
- Core and rust: `LICENSE` = **Apache-2.0** for own code (`builder/`, `tools/`, `patches/`,
  `tests/`, `docs/`, `.agents/`); `vendor/src/*` keep upstream licenses.
- `vendor/LICENSES.tsv` (`<name>  <license>  <source>`), **hand-curated** (MANIFEST has no
  license column); audit rule: every MANIFEST row has a row (fail-closed + selftest).
- Externals: `LICENSE` restating upstream (pdk-*: Apache-2.0 © PDK authors; klayout:
  GPL-3.0-or-later; cvdp-heavy: per `SOURCE.md`).
- **Hand-off**: rust's `LICENSE` + `LICENSES.tsv` are written by the rust session (its tree);
  this session supplies the text. Shared repos: this session edits directly (rust session idle).

### Step 3+4 — pin bump + rename + relative URLs (R2, R3, R13) — **one commit**
- Target pin read at execution time: `gh api repos/ziyu4huang/eda-cad-builder-pdk-sky130/commits/main`
  (today `94018d0`); assert via GitHub compare that `tarballs/` is unchanged vs `0469eab4`.
- `.gitmodules`: three URLs → relative `../eda-cad-builder-<repo>` (family rule, rust §1b);
  `git submodule sync`; then `git -C vendor/external/<sky130> fetch && checkout <pin>`.
- Rename `sky130` → `pdk-sky130` in **all five places**:
  1. `.gitmodules` section name + `path` (`git mv vendor/external/sky130 vendor/external/pdk-sky130`);
  2. `vendor/EXTERNAL.txt` name column (so `audit-offline.sh` `d=vendor/external/$name` and
     `tools/fetch-external.sh pdk-sky130` keep working) + commit column;
  3. `builder/pdk-sky130.sh` (`EXT=`, die messages);
  4. usage comments in `tools/fetch-external.sh` / `tools/audit-offline.sh`;
  5. `docs/external-repos.md`, `AGENTS.md`, `.agents/skills/*`, `docs/handoff.md`.
  Gate: `grep -rn "external/sky130" builder tools docs patches .agents` → 0 hits.
- `docs/external-repos.md`: delete the duplicated table; replace "= main 最新" with the SHA;
  add a "Shared with eda-cad-builder-rust" section holding the six §1b rules **in core**
  (rust's §1b declares this file the normative contract, so it cannot be a pointer back),
  pointing at the pdk-sky130 README consumers table for the live pins (do not copy it).
  **Rule 3 written in its relaxed form (R14, owner decision 2026-12-27):**
  *"Both cores must pin commits whose **consumed data content** is identical (same sha256 of
  every consumed path). README-only drift between the two pins is allowed and is recorded in
  the consumers table; a data change still moves every consumer together."*
  Enforcement: a consumer's audit checks its own gitlink == checkout (already the case) and
  the content hashes of what it consumes (core: `MANIFEST.sha256`/`pdk.sha256`; rust: G6/G7).
  Cross-core pin equality is **not** audited — it is a documented consequence of equal content.
- Audit parity with rust A6: add to core `audit-offline.sh` — every `.gitmodules` entry has
  a relative URL and an `EXTERNAL.txt` row (negative control: absolute URL → FAIL).
- Verify: `tools/audit-offline.sh`; `ONLY=pdk-sky130 tools/build.sh`; `tools/baseline.sh local`
  (darwin); `tools/baseline.sh linux` in tmux via `tools/eda-run.sh` (volume mirror
  re-synced, `tools/tree-snapshot.sh verify-volume` green). Push.

### Step 5 — wire pdk-ihp into core (R4, owner decision: yes)
- **5a core**: `git submodule add ../eda-cad-builder-pdk-ihp vendor/external/pdk-ihp`
  (relative, like the others) at head `a85b00b`; `EXTERNAL.txt` row.
  **Audit fix first**: the external loop verifies `MANIFEST.sha256` for every external;
  pdk-ihp ships `pdk.sha256` → add a manifest-name column or fallback, else audit goes red
  for a non-reason.
  New gate: **integrity only** (11/11 `pdk.sha256` == `samples/first-chip/expected.json`),
  same claim as rust G6; comment states core has no IHP consumer yet.
  **Negative control (mandatory)**: temp copy, flip one hash → same check must fail.
  Task line B verbatim: explicit `/` run dirs, `verify-gates.sh capture`, `coverage-gen.sh`,
  README/AGENTS "N 項" = whatever `count` reports (never hardcode), full `verify.sh` both
  platforms. Push core.
- **5b pdk-ihp README** (shared repo, edit directly + push): "Consumers" → both cores
  (core: integrity gate `<name>`, rust: G6); pin table. New commit `X`.
- **5c re-pin** (R14 relaxed): core gitlink → `X` (one commit, audit green, push).
  Rust stays at `a85b00b` — `X` differs by README only, which the relaxed rule allows.
  Record both pins in the pdk-ihp README consumers table ("core `X`, rust `a85b00b`, data
  identical"). No rust re-pin, no hand-off for this step.
- **5d §1b amendment** (rust tree, `docs/offline.md` rule 3 + the pdk-ihp README update
  procedure step 2 "in every consumer"): replace "same commit" with the relaxed wording above.
  Owner of that tree is the rust session; if it is confirmed idle (last `turn/end`, clean
  tree), this session applies the two-paragraph edit and pushes, otherwise it is a hand-off
  note with the exact replacement text.

### Step 6 — slim rust's pdk-sky130, option 6a (R5) — **executed by the rust session**
Spec handed over; this session verifies read-only afterwards.
- `git -C vendor/external/pdk-sky130 sparse-checkout set --no-cone rusteda-e7a6777d/`.
  Expected: worktree 438 → ~50 MB; `.git/modules` stays 361 MB (objects are not removed —
  accepted, 6b partial clone rejected as offline-breaking, 6c split rejected by owner).
- Must survive re-init: rust's own test showed `git submodule deinit -f` drops
  `.git/modules` and re-clones → put the sparse command in rust's submodule-init path
  (docs §1b + a helper), assert in audit A5/A6 that the sparse set is the expected one
  (nothing silently skipped), and confirm `verify.sh`'s new guard and A6 still pass
  (both check gitlink/checkout, not tree size; G7 reads only the subdir).
- Verify: `tools/verify.sh` 16/16, `tools/audit-offline.sh` rc=0, `du -sh` numbers in commit.

### Step 7 — naming clarity (R7)
- "Sibling repos" sections in `eda-cad-builder-rust` (rust session) and `rust-cad-suite`
  (this session) READMEs. Optional rename → `eda-cad-builder-rusteda` (owner decision).

### Step 8 — CI (R9)
- `.github/workflows/offline-contract.yml`, ubuntu + macos, **no build**.
  Core: `git submodule update --init --depth 1` (all externals, else pins SKIP) →
  `tools/audit-offline.sh` → `tools/verify-gates.sh static` → `tools/skill-lint.sh`.
  Rust (rust session): `tools/audit-offline.sh` → `tools/verify-gates.sh count`.
  ~10 min budget; guards the contract between baselines, does not replace `baseline.sh`.

### Step 9 — GitHub org (owner decision, before more repos land)
- Planned `toolchain-riscv`, `pdk-nangate45`, `pdk-asap7` push the family past 9 repos.
- After Step 3+4 all `.gitmodules` are relative → move needs no URL rewrite; pins are SHAs.
  Do it once, after Steps 1–8.

### Step 10 — discoverability
- Topics on all six; core homepage = family table anchor.

## 7. Execution log (what actually happened; pins here supersede §1)

| Step | Repo | Commit | Evidence / notes |
|---|---|---|---|
| 0 | core | — | rust session idle (turn/end 12:19:11); `eda-resume.sh` idle; retro: nothing to intake; audit rc=0. **R12**: real count = 139 on both platforms (darwin `baseline-local-i2c2`, linux `linux-cold` verify 139/0 — its rc=1 was only the stale-registry assertion). Fixed by deriving the count in `tools/coverage-gen.sh` + AGENTS 130→139 |
| 1 | core | `a67cd1ffc` i2c Phase 9 WIP · `a0af159f9` benchmark-collect plan · `a66e41b1f` family plan + R12 | pushed, ahead 0 |
| 2 | core | `ca24e9122` | `LICENSE` Apache-2.0; `vendor/LICENSES.tsv` 104/104 (spdx + evidence file, from each tree's own text); `tools/license-lint.sh` L1–L4 with selftest 8/8 (1 positive + 7 negative); wired into audit |
| 2 | pdk-sky130 | `2d032c6` | LICENSE Apache-2.0 + ORFS platform BSD-3 note (README-only + LICENSE; `tarballs/` untouched) |
| 2 | pdk-ihp | `ee93cb1` | LICENSE Apache-2.0 + README license section |
| 2 | klayout | `8a26432` | LICENSE = the GPL-3.0 text bundled in the wheels (verbatim) |
| 2 | bench-cvdp-heavy | `655da94` | LICENSE = upstream notices (no license claimed by the repo); README row rehashed in `MANIFEST.sha256` |
| 3+4 | core | `bd58cb545` + `5cc9b1252` (darwin baseline doc) | relative URLs, rename, pins (pdk-sky130 `2d032c6`, klayout `8a26432`, cvdp-heavy `655da94`), `docs/external-repos.md` §0/§0b, `tools/submodule-lint.sh` (selftest 7/7, negative control on the real tree). darwin `baseline.sh local` GREEN: verify 139/0, regression 66/0/2 SKIP. Linux first run: verify 139/0 but EXIT=1 — **pre-existing registry bug** (no Linux variant row for the platform gate; L0098), fixed by container capture + `merge` + per-platform `count`; Linux re-run for the green evidence follows |
| 2 | rust | — | **hand-off**: `LICENSE` (same Apache-2.0 text) + `LICENSES.tsv` + lint gate are for the rust session (its tree) |

Consequences for the next steps: Step 3+4 pins pdk-sky130 at **`2d032c6`** (not `94018d0`) and
also bumps the gitlinks of klayout (`8a26432`) and cvdp-heavy (`655da94`), which until then
sit one README/LICENSE commit behind their repos; Step 5a pins pdk-ihp at **`ee93cb1`**.
Rust keeps `94018d0` / `a85b00b` — each differs from core's pin by LICENSE/README only
(relaxed rule 3).

## 4. Out of scope / debt

- R6 two sky130 builds; R8 `dsh-plugins/` split; core IHP *consumer* gate (after 5a).
- **Naming debt found in Step 3+4**: two externals predate the `<kind>-<name>` rule and are
  exempted inside `tools/submodule-lint.sh`: path `vendor/external/cvdp-heavy` vs repo
  `eda-cad-builder-bench-cvdp-heavy` (rename touches the transcriber, pins JSON and generated
  taskpacks → own step), and `klayout` has no kind prefix. New externals must comply.

## 5. Review log

| # | Problem | Found in | Fix |
|---|---|---|---|
| V1 | Sparse-checkout claimed to shrink the 360 MB fetch | rev 1 | 6a/6b/6c with honest numbers; owner chose 6a |
| V2 | Rename treated as path move only | rev 1 | five load-bearing places listed |
| V3 | Local `git diff` for the pin bump impossible (object absent) | rev 1 | GitHub compare API |
| V4 | Gate without negative control; "wired" overstated | rev 1 | tamper control; integrity-only stated |
| V5 | Audit expects `MANIFEST.sha256`, pdk-ihp has `pdk.sha256` | rev 1 | audit fix is a precondition of 5a |
| V6 | Hardcoded "130 → 131" | rev 1 | read `count` at execution (139 today) |
| V7 | THIRD_PARTY "generated from MANIFEST" | rev 1 | hand-curated `LICENSES.tsv` + audit |
| V8 | Missing `eda-retro.sh` / rebuildable check | rev 1 | added to Step 0 |
| V9 | Two baseline cycles for 3 and 4 | rev 1 | merged |
| V10 | Org move relied on redirects | rev 1 | superseded: relative URLs in Step 3+4 |
| V11 | Acceptance "verify 130" | rev 1 | count as reported |
| V12 | **Pin target stale** (`b554d5b`) after the rust session's README commit | rev 3 | read head at execution; today `94018d0` |
| V13 | **Two sessions queued the same core edits** (rename/pin/docs) | rev 3 | §0 one-session-per-tree; D handed here, Step 6 handed to rust |
| V14 | Step 5 conflicted with rust session's README wording (done as "not a consumer") | rev 3 | 5a wire → 5b re-edit README → 5c re-pin + hand-off |
| V15 | Step 6 would run in a tree another session owns | rev 3 | spec here, execution by rust session |
| V16 | Core absolute URLs contradict the family rule rust now enforces (A6) | rev 3 | relative URLs folded into Step 3+4 + core audit parity |
| V17 | "Same commit in both cores" rule causes re-pin churn on README edits | rev 3 | R14 decided: relaxed to data-content equality (Step 3+4 wording, 5c, 5d) |

## 6. Acceptance for this plan

- `git status` clean and pushed on core, rust, pdk-sky130, pdk-ihp.
- Core: `tools/baseline.sh local` green after Steps 3+4 and 5a; Linux docker full test green
  once after Step 3+4. `tools/verify-gates.sh count` == `static` == README/AGENTS/coverage.
  Core audit: relative-URL + `EXTERNAL.txt`↔gitlink check green, negative control fails.
- Rust (verified read-only by this session after the rust session finishes):
  `tools/verify.sh` 16/16, audit A1–A6 rc=0, gitlinks == shared repo heads, sparse set as specified.
- Each external repo: sha256 manifest green, has `LICENSE`; pdk-ihp README lists both consumers.
