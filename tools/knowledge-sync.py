#!/usr/bin/env python3
# tools/knowledge-sync.py — docs/lessons.tsv → DSH 知識庫(dsh-plugins/knowledge)單向同步
#
# 為什麼:docs/self-improve-plan-v3.md §3 SDL7「下一步」— 每個教訓同時落兩處:repo 的閘(lessons.tsv)
# 與 DSH 的知識庫(系統提示摘要 / dsh_knowledge search / bash 偵測提醒)。只走 tsv → jsonl 一個方向,避免雙寫。
#
# 選取:status = landed 且 class ∈ H/K/P/T(D 紀律 / A agent 能力 / open / debt 不同步)。
# 紀錄衍生(確定性;帳本文字逐字保留,不翻譯):
#   title    = "L#### <root_cause>"(根因一句 = 坑的名字;L 號讓摘要 / 搜尋結果對得回帳本)
#   fix      = 依 landing:「已落成工具閘 / 修法 → <ref>」「已落成 skill 規則 → <ref>」「純文字修法 → <ref>」
#   scope    = 由 ref + root_cause + symptom 的關鍵字推斷(SCOPE_RULES,順序 = 優先序;預設 eda)
#   at       = 帳本 date(不是同步時刻)— 摘要只取每工作區最新 8 筆;用同步時刻會把精選 K 紀錄全擠出去
#   evidence = ["docs/lessons.tsv#L####", ref, <evidence 欄>]
#   tags     = lessons.tsv lesson class:<c> landing:<l> <l####> <ref>
#   detect   = T 類且在 DETECT 表者(bash 指令符合 pattern → 該次結果附加 advice;只提醒、不擋)
# 去重 / 更新:evidence 含 "docs/lessons.tsv#L####" 的紀錄 = 本同步的產物 → 內容指紋變了才原地更新
#   (id / at 不動);標題與既有紀錄相同(大小寫 / 空白不分)= 已存在,不再入庫(與外掛 add() 同規則);
#   CURATED 表 = 帳本列與某精選 K 紀錄是同一個坑 → 略過(僅在該 K 紀錄存在時)。
# 不動的東西:非本同步寫的行逐位元組保留(含壞行);寫入 = 同目錄 tmp + rename;前一份留在 <store>.prev。
# 用法:
#   tools/knowledge-sync.sh                 # 同步(寫入)
#   tools/knowledge-sync.sh --check         # 帳本有新 / 改的 landed 列而知識庫沒有 → rc 1(不寫)
#   tools/knowledge-sync.sh --dry-run       # 只印計畫
#   tools/knowledge-sync.sh --selftest      # 暫存知識庫 + 暫存帳本:正控 / 負控(node 在 PATH 時另以外掛 store.js 對拍)
# rc:0 = 同步完成 / 已同步;1 = --check 發現過期;2 = 帳本 / 偵測表壞掉(fail-closed,不寫)

import contextlib
import hashlib
import io
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
HEADER = "id\tdate\tsource\tsymptom\troot_cause\tclass\tlanding\tref\tstatus\tverified_on\tevidence"
CLASSES = ("H", "K", "P", "T")
POINTER = "docs/lessons.tsv#"
FIELDS = ("id", "at", "scope", "project", "title", "symptom", "rootCause", "fix", "evidence", "tags", "detect")
CONTENT = ("scope", "project", "title", "symptom", "rootCause", "fix", "evidence", "tags", "detect")

# 帳本列 → 已手工精選的 K 紀錄(同一個坑、DSH 面措辭);該 K 紀錄存在時才略過
CURATED = {"L0088": "K0011", "L0089": "K0010"}

# T 類偵測樣式(大小寫不分的 JS regex,套在 bash 指令文字上)+ 提醒 + 自檢例(必中 / 必不中)
DETECT = {
    "L0030": (r"\bbash\s+-c\b.*\bbash\s+-c\b",
              "nested bash -c quoting breaks the tool call (syntax error / zero-effect command); put multi-line or nested shell in a script file (tools/eda-run.sh takes a .cmd file).",
              "bash -c 'source x && bash -c \"echo hi\"'", "bash -c 'source builder/common.sh; ls'"),
    "L0043": (r"\bbash\s+-c\b.*\bbash\s+-c\b",
              "nested bash -c quoting breaks the tool call (syntax error / zero-effect command); put multi-line or nested shell in a script file (tools/eda-run.sh takes a .cmd file).",
              "bash -c 'tmux new -d \"bash -c ls\"'", "bash -c 'tools/verify.sh > out.txt 2>&1'"),
    "L0044": (r"\bawk\b[^'\n]*'[^'\n]*/[^/\n]*#[^/\n]*/",
              "BSD awk treats # inside a /regex/ literal as a comment start (nonterminated character class); write awk regexes as strings: ~ \"...\".",
              "awk '/foo#bar/ {print}'", "awk -F'\\t' '{print $1}' file"),
    "L0045": (r"\$[A-Za-z_][A-Za-z0-9_]*[^\x00-\x7F]",
              "bash 3.2 eats a multibyte character that directly follows a variable name (unbound-variable garbage); write ${var} before CJK text.",
              "die \"…應含「$pat」\"", "echo \"$pat\" && echo $pat"),
    "L0046": (r"\$[A-Za-z_][A-Za-z0-9_]*[^\x00-\x7F]",
              "bash 3.2 eats a multibyte character that directly follows a variable name (unbound-variable garbage); write ${var} before CJK text.",
              "echo \"「$desc」首跑即炸\"", "echo \"${desc} ok\" && echo $desc"),
    "L0050": (r"\blocal\s+([A-Za-z_][A-Za-z0-9_]*)\s*=[^;\n]*?[ \t][A-Za-z_][A-Za-z0-9_]*\s*=\s*[\"']?\$\1\b",
              "bash 3.2: on one `local a=... b=$a` line the right-hand side cannot read the left (unbound variable); declare on separate lines.",
              "local note=\"n\" sol=\"$note\"", "local rd=\"$1\"; local log=\"$rd/x\""),
    "L0095": (r"source builder/common\.sh(?![^\n]*set \+e)(?=[^\n]*--(?:selftest|check)\b)",
              "builder/common.sh enables set -e: a --check/--selftest that (expectedly) returns non-zero kills the shell before you read rc or the log; put `set +e` right after sourcing.",
              "bash -c 'source builder/common.sh; export PATH=\"$STAGE_ROOT/bin:$PATH\"; tools/knowledge-sync.sh --selftest > f.txt 2>&1; echo rc=$?'",
              "bash -c 'source builder/common.sh; set +e; export PATH=\"$STAGE_ROOT/bin:$PATH\"; tools/knowledge-sync.sh --selftest > f.txt 2>&1; echo rc=$?'"),
}

# scope 推斷:順序 = 優先序;套在 ref + root_cause + symptom(不含 evidence,evidence 常順帶提到 git)
SCOPE_RULES = (
    ("dsh-plugin", r"dsh-plugins/|llm-doctor|dsh-knowledge|llm_doctor|dsh_knowledge"),
    ("dsh", r"\bdsh\b|cordis|subagent|sdl_dispatch|sdl-worker|reasoning_effort|max-tokens|session log|brief\.md"),
    ("lmstudio", r"lm studio|lmstudio|\blms\b"),
    ("model", r"qwen|glm-5|\bllm\b"),
    ("shell", r"bash 3\.2|bsd (awk|sed|grep|macos)|sigpipe|pipefail|\bawk\b|\bsed\b|\bzsh\b|引號|heredoc|printf|多行 shell"),
    ("git", r"\bgit\b|gitlink|\bhunk"),
)
FIX_PREFIX = {"tool": "已落成工具閘 / 修法 → ", "skill": "已落成 skill 規則 → ", "pitfall": "純文字修法 → "}


def infer_scope(text):
    for scope, pattern in SCOPE_RULES:
        if re.search(pattern, text, re.I):
            return scope
    return "eda"


def lesson_time(date, num):
    """帳本日期 + L 號當秒數:同日多列仍唯一、遞增(到 L3599),且早於當天任何真實時刻。"""
    return f"{date}T00:{num // 60:02d}:{num % 60:02d}.000Z"


def default_store():
    home = os.environ.get("DSH_HOME") or os.path.join(os.path.expanduser("~"), ".dsh")
    return Path(home) / "knowledge" / "pitfalls.jsonl"


def read_ledger(path):
    """→ (rows, errors, total);rows = {lineno, id, date, num, symptom, root, cls, landing, ref, evidence};
    total = 11 欄的非註解列數;errors 非空 = fail-closed。"""
    rows, errors, total = [], [], 0
    try:
        lines = Path(path).read_text(encoding="utf-8").split("\n")
    except OSError as exc:
        return [], [f"無法讀帳本 {path}: {exc}"], 0
    if not lines or lines[0] != HEADER:
        return [], [f"{path}: 表頭不符 lesson-lint E1"], 0
    for n, line in enumerate(lines[1:], 2):
        if not line.strip() or line.startswith("#"):
            continue
        f = line.split("\t")
        if len(f) != 11:
            errors.append(f"{path}: line {n}: 欄數 {len(f)} ≠ 11(lesson-lint E2)")
            continue
        total += 1
        lid, date, _src, symptom, root, cls, landing, ref, status, _vo, evidence = f
        if status != "landed" or cls not in CLASSES:
            continue
        if not re.fullmatch(r"L\d{4}", lid) or not re.fullmatch(r"\d{4}-\d{2}-\d{2}", date):
            errors.append(f"{path}: line {n}: id / 日期格式壞掉:{lid!r} {date!r}(lesson-lint E3/E4)")
            continue
        if landing not in FIX_PREFIX:
            errors.append(f"{path}: line {n}: landing {landing!r} 不在 tool/skill/pitfall(lesson-lint E6)")
            continue
        if any(not f[i].strip() for i in (3, 4, 7, 10)):
            errors.append(f"{path}: line {n}: symptom / root_cause / ref / evidence 不可為空(外掛 normalizeRecord 必拒)")
            continue
        rows.append({"lineno": n, "id": lid, "date": date, "num": int(lid[1:]), "symptom": symptom,
                    "root": root, "cls": cls, "landing": landing, "ref": ref, "evidence": evidence})
    return rows, errors, total


def build_record(row, project):
    """帳本列 → 外掛紀錄(不含 id / at;由 plan 指派)。欄序 = store.js normalizeRecord 的欄序。"""
    lid, ref = row["id"], row["ref"]
    rec = {
        "scope": infer_scope(f"{ref} {row['root']} {row['symptom']}"),
        "project": project,
        "title": f"{lid} {row['root']}",
        "symptom": row["symptom"],
        "rootCause": row["root"],
        "fix": FIX_PREFIX[row["landing"]] + ref,
        "evidence": list(dict.fromkeys([POINTER + lid, ref, row["evidence"]])),
        # 外掛 normalizeRecord 會把 tag 轉小寫再存 — 這裡先轉,免得每次對拍都「內容變了」
        "tags": [t.lower() for t in ("lessons.tsv", "lesson", f"class:{row['cls']}", f"landing:{row['landing']}", lid, ref)],
    }
    if row["id"] in DETECT:
        pattern, advice = DETECT[row["id"]][:2]
        rec["detect"] = {"tool": "bash", "pattern": pattern, "advice": advice}
    return rec


def check_detect_table():
    """每個樣式必須:可編譯、必中自檢例、必不中良性例 → 否則 fail-closed(樣式表是我們的程式,壞了就是 bug)。"""
    bad = []
    for lid, (pattern, advice, hit, miss) in DETECT.items():
        try:
            rx = re.compile(pattern, re.I)
        except re.error as exc:
            bad.append(f"{lid}: pattern 不可編譯:{exc}")
            continue
        if not rx.search(hit):
            bad.append(f"{lid}: pattern 必中例沒中:{hit!r}")
        if rx.search(miss):
            bad.append(f"{lid}: pattern 良性例誤中:{miss!r}")
        if not advice.strip():
            bad.append(f"{lid}: advice 為空")
    return bad


# ---- store ----------------------------------------------------------------------------

USAGE = """usage: tools/knowledge-sync.sh [--file <tsv>] [--store <jsonl>] [--project <name>]
                                 [--check | --dry-run] [--no-backup] | --selftest
  (no mode flag)  sync docs/lessons.tsv → the DSH knowledge store (default $DSH_HOME/knowledge/pitfalls.jsonl)
  --check         rc 1 when landed H/K/P/T rows are missing or changed in the store; writes nothing
  --dry-run       print the plan; writes nothing
  --selftest      temp store + temp ledger: positive and negative controls (never touches the real store)"""


def parse_line(line):
    try:
        rec = json.loads(line)
    except ValueError:
        return None
    return rec if isinstance(rec, dict) else None


def dump(rec):
    """與 store.js 的 JSON.stringify 同形(無空白、非 ASCII 原樣);欄序 = normalizeRecord 的欄序,未知欄保留在後。"""
    out = {k: rec[k] for k in FIELDS if k in rec}
    out.update({k: v for k, v in rec.items() if k not in out})
    return json.dumps(out, ensure_ascii=False, separators=(",", ":"))


def pointer_of(rec):
    ev = rec.get("evidence")
    if not isinstance(ev, list):
        return None
    for e in ev:
        m = re.fullmatch(re.escape(POINTER) + r"(L\d{4})", str(e))
        if m:
            return m.group(1)
    return None


def norm_title(title):
    return re.sub(r"\s+", " ", str(title)).strip().lower()


def content_key(rec):
    return json.dumps({k: rec.get(k) for k in CONTENT}, sort_keys=True, ensure_ascii=False)


def build_plan(rows, lines, project):
    """每個選取列 → add / update / keep / curated / duptitle。id = 現有最大 K 號 + 1(與外掛 add() 同規則)。"""
    parsed = [parse_line(line) for line in lines]
    by_pointer, by_title, ids, next_id = {}, {}, set(), 1
    for i, rec in enumerate(parsed):
        if rec is None:
            continue
        rid = str(rec.get("id", ""))
        if re.fullmatch(r"K\d{4}", rid):
            ids.add(rid)
            next_id = max(next_id, int(rid[1:]) + 1)
        lid = pointer_of(rec)
        if lid and lid not in by_pointer:
            by_pointer[lid] = i
        if rec.get("title"):
            by_title.setdefault(norm_title(rec["title"]), i)
    plan = []
    for row in rows:
        lid, rec = row["id"], build_record(row, project)
        if lid in by_pointer:
            i = by_pointer[lid]
            old = parsed[i]
            new = dict(old)
            new.update(rec)
            kind = "keep" if content_key(old) == content_key(new) else "update"
            plan.append({"kind": kind, "lid": lid, "idx": i, "kid": str(old.get("id")), "rec": new if kind == "update" else None})
            continue
        curated = CURATED.get(lid)
        if curated and curated in ids:
            plan.append({"kind": "curated", "lid": lid, "kid": curated})
            continue
        dup = by_title.get(norm_title(rec["title"]))
        if dup is not None:
            plan.append({"kind": "duptitle", "lid": lid, "kid": str(parsed[dup].get("id"))})
            continue
        new = {"id": f"K{next_id:04d}", "at": lesson_time(row["date"], row["num"]), **rec}
        next_id += 1
        plan.append({"kind": "add", "lid": lid, "kid": new["id"], "rec": new})
    return plan


def apply_plan(lines, plan, store, backup):
    out = list(lines)
    for item in plan:
        if item["kind"] == "update":
            out[item["idx"]] = dump(item["rec"])
    for item in plan:
        if item["kind"] == "add":
            out.append(dump(item["rec"]))
    store = Path(store)
    store.parent.mkdir(parents=True, exist_ok=True)
    if backup and store.exists():
        shutil.copyfile(store, store.with_name(store.name + ".prev"))
    tmp = store.with_name(store.name + ".sync-tmp")  # 外掛用 <store>.tmp;名字分開,互不踩
    tmp.write_text("\n".join(out) + "\n", encoding="utf-8", errors="surrogateescape")
    os.replace(tmp, store)


def describe(item):
    kind, lid, kid = item["kind"], item["lid"], item["kid"]
    if kind == "add":
        rec = item["rec"]
        return f"+ {kid} {lid} [{rec['scope']}] {rec['title']}"
    if kind == "update":
        return f"~ {kid} {lid} 帳本內容變了 → 原地更新:{item['rec']['title']}"
    if kind == "curated":
        return f"s {lid} → 已精選為 {kid}(不重複入庫)"
    if kind == "duptitle":
        return f"d {lid} → 標題同 {kid}(不重複入庫)"
    return f"= {kid} {lid}"


def fail(msg):
    print(f"knowledge-sync: {msg}", file=sys.stderr)
    return 2


def run(argv):
    args, opts = list(argv), {}
    flags = {"--check": "check", "--dry-run": "dry_run", "--no-backup": "no_backup", "--selftest": "selftest",
             "-h": "help", "--help": "help"}
    valued = {"--file": "file", "--store": "store", "--project": "project"}
    while args:
        a = args.pop(0)
        if a in flags:
            opts[flags[a]] = True
        elif a in valued and args:
            opts[valued[a]] = args.pop(0)
        else:
            return fail(f"未知參數 {a!r}\n{USAGE}")
    if opts.get("help"):
        print(USAGE)
        return 0
    if opts.get("selftest"):
        return selftest()
    bad = check_detect_table()
    if bad:
        return fail("偵測表壞掉(不寫入):\n  " + "\n  ".join(bad))
    tsv = opts.get("file") or str(REPO / "docs" / "lessons.tsv")
    rows, errors, total = read_ledger(tsv)
    if errors:
        return fail("帳本壞掉(fail-closed,不寫入):\n  " + "\n  ".join(errors))
    store = Path(opts.get("store") or default_store())
    lines = []
    if store.exists():
        lines = [line for line in store.read_text(encoding="utf-8", errors="surrogateescape").split("\n") if line.strip()]
    before = sum(parse_line(line) is not None for line in lines)
    plan = build_plan(rows, lines, opts.get("project") or REPO.name)
    count = {kind: sum(item["kind"] == kind for item in plan) for kind in ("add", "update", "keep", "curated", "duptitle")}
    summary = (f"knowledge-sync: 帳本 {tsv}:選取 {len(rows)} / 全部 {total} 列 | 新增 {count['add']} | 更新 {count['update']} | "
               f"不變 {count['keep']} | 精選略過 {count['curated']} | 重複標題略過 {count['duptitle']} | "
               f"存檔 {store}:{before} → {before + count['add']} 筆")
    for item in plan:
        if item["kind"] != "keep":
            print(describe(item))
    print(summary)
    if opts.get("check"):
        return 1 if count["add"] or count["update"] else 0
    if opts.get("dry_run"):
        return 0
    if count["add"] or count["update"]:
        apply_plan(lines, plan, store, not opts.get("no_backup"))
    return 0


# ---- selftest -------------------------------------------------------------------------

def R(lid, date, symptom, root, cls, landing, ref, status, evidence):
    """帳本列(11 欄;landed 的 verified_on 填 darwin)。"""
    return "\t".join([lid, date, "selftest", symptom, root, cls, landing, ref, status,
                      "darwin" if status == "landed" else "-", evidence])


ROWS = [
    R("L0001", "2026-12-20", "symptom A", "root A", "H", "tool", "tools/a.sh", "landed", "ev A"),
    R("L0002", "2026-12-21", "symptom B", "root B", "D", "tool", "tools/b.sh", "landed", "ev B"),
    R("L0003", "2026-12-21", "symptom C", "root C", "H", "tool", "tools/c.sh", "open", "ev C"),
    R("L0045", "2026-12-22", 'die "…應含「$pat」" 為 unbound variable', "bash 3.2 把緊接變數名的多位元組字元吃進變數名",
      "T", "pitfall", "docs/pitfalls.md", "landed", "pitfalls #291"),
    R("L0044", "2026-12-22", "lesson-lint.awk 首跑炸 nonterminated character class", "BSD awk 把 regex literal 裡的 # 當註解起點",
      "T", "tool", "tools/lesson-lint.sh", "landed", "selftest 正控首跑即抓"),
    R("L0006", "2026-12-23", "symptom F", "root F", "H", "tool", "tools/f.sh", "landed", "ev F"),
    R("L0089", "2026-12-26", "sed -i '' -e '$d' -e '$d' 預期刪兩行只刪一行", "BSD sed 對同一最後一行把兩個 -e 各評估一次",
      "T", "pitfall", "docs/pitfalls.md", "landed", "ledger"),
    R("L0090", "2026-12-26", "派工沒帶 reasoning_effort", "派工預設 high 且 maxTokens 無上限",
      "H", "tool", "dsh-plugins/llm-doctor/lib/gates.js", "landed", "doctor"),
]


def node_crosscheck(store, want_synced):
    """用外掛本尊的 store.js 對拍:load() 一筆不掉(normalizeRecord 全收)、detect 必中 / 必不中、摘要最新仍是精選 K0010。"""
    js = REPO / "dsh-plugins" / "knowledge" / "lib" / "store.js"
    if not js.exists():
        return True, "SKIP: dsh-plugins/knowledge/lib/store.js not present"
    script = f"""
import {{ createStore }} from {json.dumps(js.as_uri())};
const store = createStore({json.dumps(str(store))});
const problems = [];
const mine = store.load().filter(r => Array.isArray(r.evidence) && r.evidence.some(e => String(e).startsWith('docs/lessons.tsv#')));
if (mine.length !== {want_synced}) problems.push(`records surviving normalizeRecord = ${{mine.length}} (want {want_synced})`);
const hit = store.detect('bash', {json.dumps(DETECT["L0045"][2])}).map(h => h.record.id);
if (!hit.includes('K0012')) problems.push(`detect misses the L0045 example (got ${{hit}})`);
if (store.detect('bash', {json.dumps(DETECT["L0045"][3])}).length) problems.push('detect false positive on the benign example');
const top = store.forProject('eda-cad-builder', 8);
if (top[0]?.id !== 'K0010') problems.push(`digest top = ${{top[0]?.id}}; curated K0010 must stay newest`);
if (!top.some(r => r.id === 'K0012')) problems.push('synced K0012 missing from forProject(eda-cad-builder)');
console.log(problems.length ? 'FAIL ' + problems.join('; ') : 'OK');
"""
    script_path = Path(store).with_name("crosscheck.mjs")
    script_path.write_text(script, encoding="utf-8")
    try:
        proc = subprocess.run(["node", str(script_path)], capture_output=True, text=True, cwd=str(REPO), timeout=60)
    finally:
        script_path.unlink(missing_ok=True)
    out = (proc.stdout + proc.stderr).strip()
    if proc.returncode == 0 and out.endswith("OK"):
        return True, ("plugin store.js: every synced record survives normalizeRecord; detect hits its example and misses "
                      "the benign one; curated K0010 stays newest in the digest")
    return False, f"node cross-check failed: {out[-400:]}"


def selftest():
    tmp = Path(tempfile.mkdtemp(prefix="knowledge-sync-"))
    tally = [0, 0]

    def expect(cond, label):
        tally[0 if cond else 1] += 1
        print(f"  {'PASS' if cond else 'FAIL'} {label}")

    def call(*args):
        buf = io.StringIO()
        with contextlib.redirect_stdout(buf), contextlib.redirect_stderr(buf):
            rc = run(list(args))
        return rc, buf.getvalue()

    def sha(path):
        return hashlib.sha256(Path(path).read_bytes()).hexdigest()

    def rec(path, kid):
        for line in Path(path).read_text(encoding="utf-8").split("\n"):
            if line:
                got = parse_line(line)
                if got and got.get("id") == kid:
                    return got
        return None

    def titles_starting(path, prefix):
        return [line for line in Path(path).read_text(encoding="utf-8").split("\n")
                if line and (parse_line(line) or {}).get("title", "").startswith(prefix)]

    store, tsv = tmp / "knowledge" / "pitfalls.jsonl", tmp / "lessons.tsv"

    def write_tsv():
        tsv.write_text("\n".join([HEADER, "# 註解列"] + ROWS) + "\n", encoding="utf-8")

    def add_row(row):
        tsv.write_text(tsv.read_text(encoding="utf-8").rstrip("\n") + "\n" + row + "\n", encoding="utf-8")

    cur = dump({"id": "K0001", "at": "2026-12-26T01:07:29.849Z", "scope": "dsh", "project": "*", "title": "curated one",
                "symptom": "s", "rootCause": "r", "fix": "f", "evidence": [], "tags": []})
    dup = dump({"id": "K0002", "at": "2026-12-26T01:07:29.850Z", "scope": "eda", "project": "eda-cad-builder", "title": "L0006 root F",
                "symptom": "s", "rootCause": "r", "fix": "f", "evidence": [], "tags": []})
    sed = dump({"id": "K0010", "at": "2026-12-26T02:00:00.000Z", "scope": "shell", "project": "*", "title": "BSD sed two -e $d",
                "symptom": "s", "rootCause": "r", "fix": "f", "evidence": [], "tags": [],
                "detect": {"tool": "bash", "pattern": "-e '\\$d'\\s+-e '\\$d'", "advice": "twice"}})
    store.parent.mkdir(parents=True)
    store.write_text("\n".join([cur, "{not json", dup, sed]) + "\n", encoding="utf-8")
    write_tsv()
    # --project 明給:容器裡樹在 /work,預設 project(= 樹目錄名)會變;自檢不得依賴 checkout 位置
    common = ("--file", str(tsv), "--store", str(store), "--project", "eda-cad-builder")

    print("sync (positive control)")
    expect(check_detect_table() == [], "detect table: every pattern compiles, hits its own example, misses the benign one")
    rc, out = call(*common, "--no-backup")
    expect(rc == 0, "rc 0 on a good ledger")
    r = rec(store, "K0011")
    expect(bool(r) and r["title"] == "L0001 root A", "landed H/tool row synced under the next free K id")
    expect(bool(r) and r["project"] == "eda-cad-builder" and r["scope"] == "eda" and r["fix"] == "已落成工具閘 / 修法 → tools/a.sh"
           and r["evidence"][0] == "docs/lessons.tsv#L0001" and "class:h" in r["tags"] and "tools/a.sh" in r["tags"],
           "derived fields: project / scope / fix / evidence pointer / tags")
    expect(bool(r) and r["at"] == "2026-12-20T00:00:01.000Z", "at = ledger date + L number (not the sync time)")
    expect([k for k in ("K0011", "K0012", "K0013", "K0014") if rec(store, k)] == ["K0011", "K0012", "K0013", "K0014"]
           and (rec(store, "K0012") or {}).get("title", "").startswith("L0045") and (rec(store, "K0013") or {}).get("title", "").startswith("L0044")
           and (rec(store, "K0014") or {}).get("title", "").startswith("L0090"),
           "adds follow ledger order; class D and status open rows excluded")
    expect((rec(store, "K0012") or {}).get("detect", {}).get("pattern") == DETECT["L0045"][0]
           and (rec(store, "K0012") or {}).get("scope") == "shell",
           "T-class row carries its detect pattern; scope = shell")
    expect((rec(store, "K0014") or {}).get("scope") == "dsh-plugin", "scope inferred from ref (dsh-plugins/)")
    expect(rec(store, "K0015") is None and "s L0089" in out, "curated alias: L0089 skipped while K0010 exists")
    expect(titles_starting(store, "L0006") == [dup], "duplicate title (L0006 ≡ K0002) not re-added (the fixture line itself is the only one)")
    expect(store.read_text(encoding="utf-8").split("\n")[:4] == [cur, "{not json", dup, sed],
           "foreign lines (incl. the malformed one) preserved byte-for-byte, in order")
    expect("選取 6 / 全部 8 列 | 新增 4 | 更新 0 | 不變 0 | 精選略過 1 | 重複標題略過 1" in out,
           "summary: selected 6 / 8 rows, added 4, curated 1, dup-title 1")

    print("idempotent (re-run)")
    h1 = sha(store)
    rc, out = call(*common, "--no-backup")
    expect(rc == 0 and sha(store) == h1 and "新增 0 | 更新 0 | 不變 4" in out, "second run: 0 added / 0 updated, store byte-identical")
    rc, out = call(*common, "--check")
    expect(rc == 0, "--check rc 0 when the store is in sync")

    print("update in place")
    tsv.write_text(tsv.read_text(encoding="utf-8").replace("symptom A", "symptom A2"), encoding="utf-8")
    rc, out = call(*common, "--no-backup")
    r2 = rec(store, "K0011")
    expect(rc == 0 and (r2 or {}).get("symptom") == "symptom A2" and (r2 or {}).get("at") == (r or {}).get("at") and "更新 1" in out,
           "changed ledger row → updated in place: same K id, at unchanged")
    expect(len([line for line in store.read_text(encoding="utf-8").split("\n") if line]) == 8, "update adds no line (7 records + malformed)")

    print("check / dry-run")
    add_row(R("L0007", "2026-12-24", "symptom G", "root G", "K", "skill", ".agents/skills/x/SKILL.md", "landed", "ev G"))
    h2 = sha(store)
    rc, out = call(*common, "--check")
    expect(rc == 1 and sha(store) == h2, "--check rc 1 when a landed row is missing from the store; writes nothing")
    rc, out = call(*common, "--dry-run")
    expect(rc == 0 and sha(store) == h2 and "+ K0015 L0007 [eda] L0007 root G" in out, "--dry-run prints the plan and writes nothing")
    rc, out = call(*common)
    expect(rc == 0 and (rec(store, "K0015") or {}).get("fix") == "已落成 skill 規則 → .agents/skills/x/SKILL.md"
           and store.with_name("pitfalls.jsonl.prev").exists(), "sync adds K0015 and leaves <store>.prev")

    print("fail-closed")
    add_row("L0008\t2026-12-25\tx\tshort row")
    h3 = sha(store)
    rc, out = call(*common, "--no-backup")
    expect(rc == 2 and sha(store) == h3, "malformed ledger row → rc 2, store untouched")
    rc, out = call(*common, "--check")
    expect(rc == 2, "--check also fails closed (rc 2) on a malformed ledger")
    print("curated alias is store-aware / project override")
    store2 = tmp / "knowledge2" / "pitfalls.jsonl"
    store2.parent.mkdir(parents=True)
    store2.write_text("\n".join([cur, dup]) + "\n", encoding="utf-8")
    write_tsv()
    rc, out = call("--file", tsv, "--store", str(store2), "--no-backup")
    expect(rc == 0 and titles_starting(store2, "L0089"), "without K0010 in the store, L0089 is synced (alias skips only when the K record exists)")
    store3 = tmp / "knowledge3" / "pitfalls.jsonl"
    rc, out = call("--file", tsv, "--store", str(store3), "--project", "other-ws", "--no-backup")
    expect(rc == 0 and (rec(store3, "K0001") or {}).get("project") == "other-ws", "--project override; a missing store is created")

    print("cross-check through the plugin's own store.js")
    if not shutil.which("node"):
        print("  SKIP node is not on PATH — normalizeRecord round-trip / detect / digest not exercised here")
    else:
        ok, label = node_crosscheck(store, 5)
        expect(ok, label)
    print(f"knowledge-sync selftest: {tally[0]} PASS / {tally[1]} FAIL")
    shutil.rmtree(tmp, ignore_errors=True)
    return 0 if tally[1] == 0 else 1


if __name__ == "__main__":
    sys.exit(run(sys.argv[1:]))
