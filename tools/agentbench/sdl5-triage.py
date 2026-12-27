#!/usr/bin/env python3
# tools/agentbench/sdl5-triage.py — SDL8 死亡自動分診:子 session 結局 → 分類 → 帳本列 → 收案 → 路由建議
# (docs/self-improve-plan-v3.md §3 SDL8;2026-12-27 以 2026-12-26 的真實死亡 log 校準)
#
# 為什麼:2026-12-26 兩件 a2 在飛嘗試閒置 21 小時才被發現已死(glm-5.4 配額 429);前一天 qwen4 一天 7 次
# max-tokens 死亡靠完成通知才發現、帳本列手寫(L0088)→ 死亡沒有閘、沒有分診。本工具把「死亡 → 帳本 → 收案 →
# 下一次路由」做成一條可機判的路;不改 runner、不改 BRIEF、不派工。
#
# 輸入 = DSH 子 session log(~/.dsh/sessions/<ws>/<id>/session.v4.jsonl.zstd;zstd 壓縮的 JSONL,只讀):
#   subagent/descriptor{label,provider} · model/selection{provider,model} · request/header{header.config{reasoningEffort,
#   maxTokens}}(取最後一筆)· user/message(第一則含工作目錄 _builds/sdl5/<task>/<attempt> — 唯一可信的對映;
#   label 是自由文字,「intc 0019」對應 interrupt_controller_0019,不可用)· assistant/message{step,message.content[],
#   usage{outputTokens,totalTokens}} · turn/end{reason{kind,error}};沒有 turn/end = 在飛 / 停滯。
# 分類(turn/end reason):
#   max-tokens → reasoning-spiral(最大塊 = reasoning)/ text-loop(最大塊 = text、≥ 4 KB、相異非空行 ≤ 25%)/
#                output-cap(吃滿上限但不重複 = 真的寫太長)/ context-overflow(沒吃滿輸出卻以 max-tokens 結束 =
#                要求撞到上下文上限;2026-12-26 gguf 實證 out=582 total=65536)
#   error      → 訊息含 429 → quota-429(帳本 ratelimit,註記 QUOTA);其他 → transport-fail
#   completed  → 正常結束,不動(負控);無 turn/end:最後紀錄 < 60 分 = 在飛(不動),否則 stall(註記列,仍算在飛)
# 帳本(_builds/sdl5/ledger.tsv,9 欄)規則:只對「該題該次最後一列 = redispatch / stall / 無」的在飛嘗試寫列
#   (已終端 = 已處理,不重複);一律走 tools/agentbench/sdl5-ledger-row.sh(欄位數由腳本保證);max-tokens 註記以
#   "max-tokens:<class>" 開頭 = 升級閘(sdl5-dispatch-log.sh)的依據。收案:--collect(預設)對有落盤檔的 max-tokens
#   死亡以 ALLOW_UNFIN=1 走 agent-collect.sh(D14:帳本 done=no);配額死亡不收案(重備重派,不是評分)。
# 分級(路由建議;D13 初版):同題 ≥ 2 次 max-tokens 死亡 → T2 升級(zai-coding-plan/glm-5.4,不得再同模型);
#   a2 以上 → T1(qwen4 off + maxTokens ≤ 24576 第一輪);其餘 → T0(qwen4 off 試驗)。
# 用法:
#   tools/agentbench/sdl5-triage.sh [--hours 30] [--limit 80] [--apply] [--no-collect] [--task <t>] [--report <json>]
#   tools/agentbench/sdl5-triage.sh --selftest     # 暫存 DSH_HOME + 暫存帳本:各種結局的正控 / 負控(無 zstd → SKIP)
# 預設唯讀(印計畫);--apply 才寫帳本 / 收案。rc:0 = 完成;1 = 唯讀模式發現待寫的死亡 / 停滯列(未 --apply),
#   或 --apply 時有腳本失敗;2 = 環境壞掉(缺 zstd / 缺帳本;不寫入)。環境變數:DSH_HOME、SDL5_DIR、LEDGER、TASKS。

import argparse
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
import time
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
WORKDIR_RE = re.compile(r"_builds/sdl5/([A-Za-z0-9_]+)/(a[0-9]+)")
CAP_RATIO = 0.9       # outputTokens ≥ 0.9 × maxTokens = 單步吃滿輸出上限
LOOP_RATIO = 0.25     # text 塊相異非空行 ≤ 25% = 逐字迴圈
LOOP_MIN_CHARS = 4096
STALL_MIN = 60        # 無 turn/end 且最後紀錄 ≥ 60 分 = 停滯(註記,不終端)
ESCALATE_AFTER = 2    # 同題 ≥ 2 次 max-tokens 死亡 → T2
# 帳本死亡列的 max-tokens 訊號(歷史列是手寫自由文字:「turn ended max-tokens」「reasoning spiral at …」;
# 本工具寫的列以 max-tokens:<class> 開頭)— sdl5-dispatch-log.sh 的升級閘用同一組字樣
MT_NOTE_RE = re.compile(r"max[- ]tokens|out of room|reasoning[ -]spiral|text[- ]loop", re.I)
TIER_MODEL = {"T0": "lmstudio/qwen/qwen4-35b-a3b off(maxTokens ≤ 24576)",
              "T1": "lmstudio/qwen/qwen4-35b-a3b off(maxTokens ≤ 24576)第一輪;死亡即升級",
              "T2": "zai-coding-plan/glm-5.4(不得再同模型)"}


def dsh_home():
    return Path(os.environ.get("DSH_HOME") or Path.home() / ".dsh")


def read_session(file, zstd="zstd"):
    """→ dict;壞檔回 {"error": …}(呼叫端只報不寫);缺 zstd 丟 FileNotFoundError(整支 fail-closed)。"""
    try:
        proc = subprocess.run([zstd, "-dc", str(file)], capture_output=True, timeout=120)
    except FileNotFoundError:
        raise
    s = {"file": str(file), "label": None, "model": None, "effort": None, "max_tokens": None, "steps": 0,
         "end": None, "ended_at": None, "last": None, "last_time": 0.0, "task": None, "attempt": None}
    if proc.returncode != 0:
        return dict(s, error=f"zstd rc={proc.returncode}")
    for raw in proc.stdout.decode("utf-8", "replace").split("\n"):
        if not raw:
            continue
        try:
            rec = json.loads(raw)
        except ValueError:
            continue
        kind, data = rec.get("type"), rec.get("data") or {}
        if kind == "subagent/descriptor":
            s["label"] = data.get("label")
        elif kind == "model/selection":
            s["model"] = f"{data.get('provider')}/{data.get('model')}"
        elif kind == "request/header":
            cfg = (data.get("header") or {}).get("config") or {}
            s["effort"], s["max_tokens"] = cfg.get("reasoningEffort"), cfg.get("maxTokens")
        elif kind == "user/message" and not s["task"]:
            m = WORKDIR_RE.search(raw)
            if m:
                s["task"], s["attempt"] = m.group(1), m.group(2)
        elif kind == "assistant/message":
            s["steps"] += 1
            s["last"] = data
        elif kind == "turn/end":
            s["end"], s["ended_at"] = data, rec.get("time")
        if isinstance(rec.get("time"), (int, float)):
            s["last_time"] = max(s["last_time"], rec["time"])
    if s["ended_at"]:
        s["ended_at"] = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(s["ended_at"] / 1000))
    return s


def scan(root, hours, limit, zstd="zstd"):
    """近期(檔案 mtime ≥ now − hours)的子 session(有 descriptor 才算),新的在前;傳回 (sessions, errors)。"""
    cutoff = time.time() - hours * 3600
    files = []
    for ws in sorted(os.listdir(root)) if root.is_dir() else []:
        wdir = root / ws
        if not wdir.is_dir():
            continue
        for sid in os.listdir(wdir):
            f = wdir / sid / "session.v4.jsonl.zstd"
            try:
                if f.stat().st_mtime >= cutoff:
                    files.append(f)
            except OSError:
                continue
    files.sort(key=lambda f: f.stat().st_mtime, reverse=True)
    out, errors = [], []
    for f in files[:limit]:
        try:
            s = read_session(f, zstd)
        except FileNotFoundError:
            raise
        if s.get("error"):
            errors.append({"file": str(f), "error": s["error"]})
            continue
        if s["label"] is None:          # 非 subagent session(主 session 也住在同一棵樹)
            continue
        out.append(s)
    return out, errors


def classify(s, stall_min=STALL_MIN):
    """→ (kind, detail)。kind ∈ completed / in-flight / stalled / quota-429 / transport-fail / max-tokens:<class> / other。"""
    end = s.get("end") or {}
    reason = end.get("reason") or {}
    kind = reason.get("kind")
    if kind is None:
        age = (time.time() - s["last_time"] / 1000) / 60 if s["last_time"] else None
        if age is None or age < stall_min:
            return "in-flight", f"no turn/end; last record {age:.0f} min ago" if age is not None else "no records"
        return "stalled", f"no turn/end; last record {age:.0f} min ago (≥ {stall_min})"
    if kind == "completed":
        return "completed", ""
    if kind == "error":
        err = reason.get("error") or ""
        msg = str(err.get("message", "")) if isinstance(err, dict) else json.dumps(err, ensure_ascii=False)
        return ("quota-429", msg[:160]) if "429" in msg else ("transport-fail", msg[:160])
    if kind != "max-tokens":
        return "other", str(kind)
    last = s.get("last") or {}
    usage, blocks = last.get("usage") or {}, (last.get("message") or {}).get("content") or []
    out, cap = usage.get("outputTokens") or 0, s.get("max_tokens") or 0
    body_of = lambda b: b.get("text") or b.get("thinking") or ""  # noqa: E731
    big = max(blocks, key=lambda b: len(body_of(b))) if blocks else {}
    body = body_of(big)
    detail = f"out={out}/{cap} total={usage.get('totalTokens')} block={big.get('type')}:{len(body)}"
    if not cap or out < CAP_RATIO * cap:
        return "max-tokens:context-overflow", detail
    if big.get("type") == "reasoning":
        return "max-tokens:reasoning-spiral", detail
    lines = [ln.strip() for ln in body.split("\n") if ln.strip()]
    ratio = len(set(lines)) / len(lines) if lines else 1.0
    return ("max-tokens:text-loop" if len(body) >= LOOP_MIN_CHARS and ratio <= LOOP_RATIO else "max-tokens:output-cap"), detail


# ---- ledger / workdir ----------------------------------------------------------------

def read_ledger(path):
    rows = []
    if Path(path).is_file():
        rows = [line.split("\t") for line in Path(path).read_text(encoding="utf-8", errors="surrogateescape").split("\n") if line.strip()]
    return rows


def last_row(rows, task, attempt):
    for row in reversed(rows):
        if len(row) >= 9 and row[0] == task and row[1] == attempt:
            return row
    return None


def mt_deaths(rows, task, attempt=None):
    """該題(可限某次嘗試)已入帳、看起來是 max-tokens 的死亡列(transport-fail + 註記含 max-tokens 字樣)。"""
    return [r for r in rows if len(r) >= 9 and r[0] == task and (attempt is None or r[1] == attempt)
            and r[2] == "transport-fail" and MT_NOTE_RE.search(r[8])]


def pack_dir(task):
    """tools/agentbench/taskpack/*/<task> — 只比對目錄名,不讀內容(私有測題在裡面)。"""
    for pack in sorted((REPO / "tools" / "agentbench" / "taskpack").glob("*/")):
        if (pack / task).is_dir():
            return pack / task
    return None


def solution_files(wd):
    sol = Path(wd) / "solution"
    return [p for p in sol.rglob("*") if p.is_file()] if sol.is_dir() else []


def tier_of(attempt, deaths):
    if deaths >= ESCALATE_AFTER:
        return "T2", deaths
    return ("T1" if attempt and attempt != "a1" else "T0"), deaths


def mt_death_count(rows, task, seen):
    """Σ_嘗試 max(帳本 max-tokens 列, 時窗內該次嘗試的 max-tokens session)。
    帳本列 = 全歷史但手寫字樣可能漏;session = 可信但只涵蓋時窗。逐次嘗試取大者,不相加(同一死會同時出現在兩邊)。"""
    attempts = {r[1] for r in mt_deaths(rows, task)} | {a for t, a in seen if t == task}
    return sum(max(len(mt_deaths(rows, task, a)), seen.get((task, a), 0)) for a in attempts)


def build_plan(sessions, rows, sdl5_dir, collect, stall_min=STALL_MIN):
    """每個子 session → 一個計畫項:write(寫死亡列)/ note(stall 註記)/ already-terminal / already-noted / unmapped / none。"""
    plan, seen = [], {}
    for s in sessions:
        kind, detail = classify(s, stall_min)
        if kind.startswith("max-tokens") and s["task"] and s["attempt"]:
            seen[(s["task"], s["attempt"])] = seen.get((s["task"], s["attempt"]), 0) + 1   # 時窗內看得到的 max-tokens 死亡(含本次要寫的)
        item = {"label": s["label"], "model": s["model"], "effort": s["effort"], "steps": s["steps"], "kind": kind,
                "detail": detail, "task": s["task"], "attempt": s["attempt"], "ended_at": s["ended_at"],
                "session": os.path.relpath(s["file"], str(dsh_home())), "action": "none", "ledger": None, "note": None, "collect": False}
        if kind in ("completed", "in-flight", "other"):
            plan.append(item)
            continue
        if not s["task"] or not s["attempt"]:
            item["action"] = "unmapped"
            plan.append(item)
            continue
        last = last_row(rows, s["task"], s["attempt"])
        if last and last[2] not in ("redispatch", "stall"):
            item["action"] = "already-terminal"
            plan.append(item)
            continue
        who = f"{s['model']}@{s['effort']} steps={s['steps']}"
        if kind == "stalled":
            if last and last[2] == "stall":
                item["action"] = "already-noted"
            else:
                item.update(action="note", ledger="stall", note=f"stalled: {detail}; {who} — triage")
            plan.append(item)
            continue
        item["action"] = "write"
        if kind == "quota-429":
            item.update(ledger="ratelimit", note=f"QUOTA agent killed HTTP 429 ({detail[:60]}); {who} ({s['ended_at']}) — triage")
        elif kind.startswith("max-tokens"):
            item.update(ledger="transport-fail", note=f"{kind} {who} {detail} ({s['ended_at']}) — triage")
            wd = Path(sdl5_dir) / s["task"] / s["attempt"]
            if collect and solution_files(wd):
                item.update(collect=True, workdir=str(wd))
        else:
            item.update(ledger="transport-fail", note=f"agent died (TRANSPORT) {detail}; {who} ({s['ended_at']}) — triage")
        plan.append(item)
    tiers = {}
    for item in plan:
        if item["task"] and item["action"] in ("write", "note", "already-terminal", "already-noted"):
            tier, n = tier_of(item["attempt"], mt_death_count(rows, item["task"], seen))
            tiers[item["task"]] = {"tier": tier, "mt_deaths": n, "route": TIER_MODEL[tier], "escalate": n >= ESCALATE_AFTER}
    return plan, tiers


def run_script(args, env_extra=None):
    proc = subprocess.run(args, cwd=str(REPO), env=dict(os.environ, **(env_extra or {})), capture_output=True, text=True, timeout=900)
    out = (proc.stdout + proc.stderr).strip()
    return proc.returncode, (out.split("\n")[-1] if out else "")


def apply_plan(plan, ledger, collect):
    """寫列一律走 sdl5-ledger-row.sh;收案 = ALLOW_UNFIN=1 agent-collect.sh(死亡列先寫,收案失敗不影響帳本已記)。"""
    failed = 0
    for item in plan:
        if item["action"] in ("write", "note"):
            rc, msg = run_script(["bash", "tools/agentbench/sdl5-ledger-row.sh", item["task"], item["attempt"], item["ledger"], item["note"]])
            item["apply_rc"], item["apply_msg"] = rc, msg
            failed += rc != 0
        if item["action"] == "write" and item["collect"] and collect:
            pack = pack_dir(item["task"])
            if pack is None:
                item["collect_rc"], item["collect_msg"] = 1, "no taskpack dir"
                failed += 1
                continue
            rc, msg = run_script(["bash", "tools/agentbench/agent-collect.sh", str(pack), item["workdir"], "sdl5", str(ledger), item["attempt"]], {"ALLOW_UNFIN": "1"})
            item["collect_rc"], item["collect_msg"] = rc, msg
    return failed


# ---- report ---------------------------------------------------------------------------

SYMBOL = {"write": "+", "note": "~", "already-terminal": "=", "already-noted": "=", "unmapped": "?", "none": "-"}


def report_and_print(plan, tiers, errors, applied, report_path):
    for item in plan:
        if item["action"] == "none" and item["kind"] in ("completed", "in-flight"):
            continue  # 正常結束 / 在飛:摘要計數即可,不逐行印
        line = f"{SYMBOL[item['action']]} [{item['kind']}] {item['label'] or '?'} | {item['model']}@{item['effort']} steps={item['steps']}"
        if item["task"]:
            line += f" → {item['task']}/{item['attempt']}"
        if item["action"] in ("write", "note"):
            line += f" | {item['ledger']}: {item['note']}"
        if item.get("collect"):
            line += " | collect(ALLOW_UNFIN=1)"
        if item["action"] == "unmapped":
            line += " | 無工作目錄對映(不以 label 猜題)"
        if item["detail"] and item["kind"] not in ("quota-429", "stalled"):
            line += f" | {item['detail']}"
        if applied and item["action"] in ("write", "note"):
            line += f" | rc={item.get('apply_rc')}"
        if applied and item.get("collect"):
            line += f" | collect rc={item.get('collect_rc')}"
        print(line)
    for err in errors:
        print(f"! 讀不到 {err['file']}: {err['error']}(該檔不寫入)")
    for task, t in sorted(tiers.items()):
        print(f"  tier {t['tier']} {task}: max-tokens deaths={t['mt_deaths']} → {t['route']}" + ("  [ESCALATE:不得再同模型]" if t["escalate"] else ""))
    counts = {k: sum(i["action"] == k for i in plan) for k in ("write", "note", "already-terminal", "already-noted", "unmapped")}
    alive = sum(i["action"] == "none" for i in plan)
    print(f"triage: sessions {len(plan)} | 寫列 {counts['write']} | 註記 {counts['note']} | 已終端 {counts['already-terminal']} | "
          f"已註記 {counts['already-noted']} | 未對映 {counts['unmapped']} | 正常 / 在飛 {alive} | 讀不到 {len(errors)}"
          + (" | APPLIED" if applied else " | 唯讀"))
    if report_path:
        Path(report_path).parent.mkdir(parents=True, exist_ok=True)
        Path(report_path).write_text(json.dumps({"at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()), "applied": applied,
                                                 "plan": plan, "tiers": tiers, "errors": errors}, ensure_ascii=False, indent=1), encoding="utf-8")
        print(f"report: {report_path}")
    return counts


def run(argv):
    ap = argparse.ArgumentParser(prog="sdl5-triage")
    ap.add_argument("--hours", type=float, default=30.0, help="只看檔案 mtime 在此時窗內的 session(預設 30)")
    ap.add_argument("--limit", type=int, default=80, help="最新的 N 個 session 檔(預設 80)")
    ap.add_argument("--apply", action="store_true", help="寫帳本列 / 收案(預設唯讀)")
    ap.add_argument("--no-collect", action="store_true", help="不對 max-tokens 死亡收案")
    ap.add_argument("--task", help="只處理這一題")
    ap.add_argument("--report", help="JSON 報告路徑(預設 --apply 時寫 <SDL5_DIR>/triage/<ts>.json)")
    ap.add_argument("--zstd", default="zstd")
    ap.add_argument("--stall-min", type=float, default=STALL_MIN, help="無 turn/end 且最後紀錄早於 N 分 = 停滯註記(預設 60)")
    ap.add_argument("--selftest", action="store_true")
    a = ap.parse_args(argv)
    if a.selftest:
        return selftest(a.zstd)
    sdl5 = Path(os.environ.get("SDL5_DIR") or REPO / "_builds" / "sdl5")
    ledger = Path(os.environ.get("LEDGER") or sdl5 / "ledger.tsv")
    if not shutil.which(a.zstd):
        print(f"triage: 缺 {a.zstd}(不寫入)", file=sys.stderr)
        return 2
    if not ledger.is_file():
        print(f"triage: 缺帳本 {ledger}(不寫入)", file=sys.stderr)
        return 2
    sessions, errors = scan(dsh_home() / "sessions", a.hours, a.limit, a.zstd)
    if a.task:
        sessions = [s for s in sessions if s["task"] == a.task]
    rows = read_ledger(ledger)
    plan, tiers = build_plan(sessions, rows, sdl5, not a.no_collect, a.stall_min)
    failed = apply_plan(plan, ledger, not a.no_collect) if a.apply else 0
    report = a.report or (str(sdl5 / "triage" / f"{time.strftime('%Y%m%d-%H%M%S')}.json") if a.apply else None)
    counts = report_and_print(plan, tiers, errors, a.apply, report)
    pending = counts["write"] + counts["note"]
    return 1 if failed or (pending and not a.apply) else 0


# ---- selftest -------------------------------------------------------------------------

def _session_jsonl(label, workdir, end, blocks=None, out=0, total=0, cap=24576, effort="off", last_age_min=1.0):
    now = time.time() * 1000
    recs = [
        {"type": "session", "time": now - 7_200_000, "data": {"cwd": "/x", "id": "s"}},
        {"type": "subagent/descriptor", "data": {"label": label, "provider": "lmstudio"}},
        {"type": "model/selection", "data": {"provider": "lmstudio", "model": "qwen4-35b-a3b"}},
        {"type": "request/header", "data": {"header": {"config": {"reasoningEffort": effort, "maxTokens": cap}}}},
    ]
    if workdir:
        recs.append({"type": "user/message", "time": now - 7_100_000,
                     "data": {"message": {"content": [{"type": "text", "text": f"Work directory: {workdir}. BRIEF.md is the contract."}]}}})
    for i, b in enumerate(blocks or []):
        recs.append({"type": "assistant/message", "time": now - last_age_min * 60_000 - 5_000 + i,
                     "data": {"turn": 1, "step": i + 1, "message": {"content": [b]}, "usage": {"outputTokens": out, "totalTokens": total}}})
    if end is not None:
        recs.append({"type": "turn/end", "time": now - last_age_min * 60_000, "data": {"turn": 1, "reason": end}})
    return "".join(json.dumps(r) + "\n" for r in recs)


def selftest(zstd="zstd"):
    """暫存 DSH_HOME + 暫存 SDL5 帳本:每種結局的正控 / 負控;寫列走真腳本(sdl5-ledger-row.sh,LEDGER / TASKS 指向暫存)。"""
    if not shutil.which(zstd):
        print("sdl5-triage selftest: SKIP — 無 zstd,無法讀 / 造 session log")
        return 0
    tmp = Path(tempfile.mkdtemp(prefix="sdl5-triage-"))
    home, sdl5 = tmp / "dsh", tmp / "sdl5"
    sess = home / "sessions" / "ws"
    tally = [0, 0]
    saved = {k: os.environ.get(k) for k in ("DSH_HOME", "SDL5_DIR", "LEDGER", "TASKS")}
    os.environ.update(DSH_HOME=str(home), SDL5_DIR=str(sdl5), LEDGER=str(sdl5 / "ledger.tsv"), TASKS=str(sdl5 / "tasks.txt"))
    mt = "transport-fail"

    def expect(cond, label):
        tally[0 if cond else 1] += 1
        print(f"  {'PASS' if cond else 'FAIL'} {label}")

    def call(*args):
        buf = io.StringIO()
        with contextlib.redirect_stdout(buf), contextlib.redirect_stderr(buf):
            rc = run(list(args))
        out = buf.getvalue()
        if os.environ.get("TRIAGE_SELFTEST_DEBUG"):
            print(out)
        return rc, out

    def put(name, **kw):
        d = sess / name
        d.mkdir(parents=True)
        plain = d / "s.jsonl"
        plain.write_text(_session_jsonl(name, **kw), encoding="utf-8")
        subprocess.run([zstd, "-q", "-f", str(plain), "-o", str(d / "session.v4.jsonl.zstd")], check=True)
        plain.unlink()

    def rows_of(task):
        return [r for r in read_ledger(sdl5 / "ledger.tsv") if r[0] == task]

    try:
        W = "_builds/sdl5"
        put("spiral", workdir=f"{W}/zz_tri_spiral/a2", end={"kind": "max-tokens"}, out=24576, effort="low",
            blocks=[{"type": "reasoning", "thinking": "let me think\n" * 3000}])
        put("loop", workdir=f"{W}/zz_tri_loop/a2", end={"kind": "max-tokens"}, out=24576, blocks=[{"type": "text", "text": "Now I understand.\n" * 4000}])
        put("cap", workdir=f"{W}/zz_tri_cap/a1", end={"kind": "max-tokens"}, out=24576,
            blocks=[{"type": "text", "text": "\n".join(f"line {i} is unique" for i in range(600))}])
        put("ctx", workdir=f"{W}/zz_tri_ctx/a1", end={"kind": "max-tokens"}, out=582, total=65536, cap=16384, blocks=[{"type": "text", "text": "I've been theorizing too long."}])
        put("quota", workdir=f"{W}/zz_tri_quota/a2", end={"kind": "error", "error": {"message": "智谱 Coding Plan 返回 HTTP 429:Usage limit reached for 5 hour"}})
        put("transport", workdir=f"{W}/zz_tri_transport/a1", end={"kind": "error", "error": {"message": "socket hang up"}})
        put("done", workdir=f"{W}/zz_tri_done/a2", end={"kind": "completed"})
        put("alive", workdir=f"{W}/zz_tri_alive/a2", end=None, last_age_min=5, blocks=[{"type": "text", "text": "working on it"}])
        put("stall", workdir=f"{W}/zz_tri_stall/a2", end=None, last_age_min=120)
        put("unmapped", workdir=None, end={"kind": "max-tokens"}, out=24576, blocks=[{"type": "reasoning", "thinking": "x" * 5000}])
        put("term", workdir=f"{W}/zz_tri_term/a2", end={"kind": "max-tokens"}, out=24576, blocks=[{"type": "reasoning", "thinking": "y" * 5000}])
        put("escal", workdir=f"{W}/zz_tri_escal/a3", end={"kind": "max-tokens"}, out=24576, blocks=[{"type": "reasoning", "thinking": "z" * 5000}])
        put("hist1", workdir=f"{W}/zz_tri_hist/a2", end={"kind": "max-tokens"}, out=24576, blocks=[{"type": "reasoning", "thinking": "h" * 5000}])
        put("hist2", workdir=f"{W}/zz_tri_hist/a2", end={"kind": "max-tokens"}, out=24576, blocks=[{"type": "text", "text": "loop\n" * 5000}])
        (sess / "corrupt").mkdir()
        (sess / "corrupt" / "session.v4.jsonl.zstd").write_bytes(b"not zstd at all")
        (sess / "main-session").mkdir()
        (sess / "main-session" / "session.v4.jsonl.zstd").write_bytes(
            subprocess.run([zstd, "-q", "-c"], input=json.dumps({"type": "session", "data": {}}).encode(), capture_output=True, check=True).stdout)
        (sdl5 / "zz_tri_spiral" / "a2" / "solution").mkdir(parents=True)
        (sdl5 / "zz_tri_spiral" / "a2" / "solution" / "x.v").write_text("module x; endmodule\n")
        tasks = [p.name for p in sdl5.iterdir() if p.is_dir()] + ["zz_tri_loop", "zz_tri_cap", "zz_tri_ctx", "zz_tri_quota", "zz_tri_transport",
                                                               "zz_tri_done", "zz_tri_alive", "zz_tri_stall", "zz_tri_term", "zz_tri_escal", "zz_tri_hist"]
        (sdl5 / "tasks.txt").write_text("\n".join(sorted(set(tasks))) + "\n")
        row = lambda t, a, k, n: f"{t}\t{a}\t{k}\t-\t-\t-\t-\t-\t{n}"  # noqa: E731 — 9 欄,與 sdl5-ledger-row.sh 同形
        ledger = [row("zz_tri_term", "a2", mt, "old death"), row("zz_tri_escal", "a1", mt, "max-tokens:reasoning-spiral old"),
                  row("zz_tri_escal", "a2", mt, "agent died ~08:22 (reasoningEffort=low): turn ended max-tokens again — step 5 reasoning spiral"),
                  row("zz_tri_escal", "a3", "redispatch", "dispatched"),
                  row("zz_tri_hist", "a2", mt, "agent died (TRANSPORT) ~35 min, zero files; redispatch")]
        (sdl5 / "ledger.tsv").write_text("\n".join(ledger) + "\n")
        print("classify + plan (read-only)")
        h0 = hashlib.sha256((sdl5 / "ledger.tsv").read_bytes()).hexdigest()
        rc, out = call("--hours", "48", "--no-collect")
        expect(rc == 1 and hashlib.sha256((sdl5 / "ledger.tsv").read_bytes()).hexdigest() == h0, "read-only: rc 1 with pending rows, ledger untouched")
        want = {"spiral": "max-tokens:reasoning-spiral", "loop": "max-tokens:text-loop", "cap": "max-tokens:output-cap",
                "ctx": "max-tokens:context-overflow", "quota": "quota-429", "transport": "transport-fail", "stall": "stalled"}
        expect(all(f"[{k}] {n} |" in out for n, k in want.items()),
               "classes: spiral / text-loop / output-cap / context-overflow / quota-429 / transport-fail / stalled")
        written = [line for line in out.split("\n") if line.startswith("+ ") or line.startswith("~ ")]
        expect("= [max-tokens:reasoning-spiral] term |" in out and not any("zz_tri_term" in line for line in written),
               "already-terminal attempt (old death row) is not written again")
        expect("? [max-tokens:reasoning-spiral] unmapped" in out and "不以 label 猜題" in out, "unmapped session (no workdir) never writes a row")
        expect("zz_tri_done" not in out and "zz_tri_alive" not in out and "] done |" not in out and "] alive |" not in out and "main-session" not in out,
               "negative controls: completed / alive sessions and non-subagent sessions produce nothing")
        expect("! 讀不到" in out and "corrupt" in out, "corrupt log is reported and skipped")
        expect("tier T2 zz_tri_escal: max-tokens deaths=3" in out and "[ESCALATE" in out and "tier T1 zz_tri_spiral" in out
               and "tier T0 zz_tri_cap" in out,
               "tiers: prior deaths (free-text rows) → T2 escalate; a2 → T1; a1 → T0")
        expect("tier T2 zz_tri_hist: max-tokens deaths=2" in out and "zz_tri_hist" not in "".join(
            line for line in out.split("\n") if line.startswith("+ ")),
               "sessions beat the ledger: 2 max-tokens sessions whose hand-written row never says so → T2, no new rows")
        rc, out2 = call("--hours", "48")
        expect("zz_tri_spiral/a2 | transport-fail" in out2 and "collect(ALLOW_UNFIN=1)" in out2.split("zz_tri_spiral/a2")[1].split("\n")[0]
               and "collect(ALLOW_UNFIN=1)" not in out2.split("zz_tri_loop/a2")[1].split("\n")[0],
               "collect flag: max-tokens death with landed files → collect; without files → no")
        print("apply (real sdl5-ledger-row.sh on a temp ledger)")
        rc, out = call("--hours", "48", "--apply", "--no-collect", "--report", str(tmp / "r.json"))
        expect(rc == 0 and "| APPLIED" in out and (tmp / "r.json").exists(), "apply rc 0 and JSON report written")
        new = read_ledger(sdl5 / "ledger.tsv")
        expect(len(new) == 5 + 8 and all(len(r) == 9 for r in new), "8 rows appended (7 deaths + 1 stall note), every row 9 fields")
        expect([r for r in new if r[0] == "zz_tri_quota"][0][2] == "ratelimit" and "QUOTA" in [r for r in new if r[0] == "zz_tri_quota"][0][8],
               "quota death → ratelimit row with QUOTA in the note (status counts it as quota)")
        expect([r for r in new if r[0] == "zz_tri_spiral"][-1][8].startswith("max-tokens:reasoning-spiral lmstudio/qwen4-35b-a3b@low steps=1"),
               "max-tokens row note = class + model@effort + steps (the escalation gate's key)")
        expect([r for r in new if r[0] == "zz_tri_stall"][-1][2] == "stall", "stalled attempt → stall note (non-terminal)")
        h1 = hashlib.sha256((sdl5 / "ledger.tsv").read_bytes()).hexdigest()
        rc, out = call("--hours", "48", "--apply", "--no-collect")
        expect(rc == 0 and hashlib.sha256((sdl5 / "ledger.tsv").read_bytes()).hexdigest() == h1 and "寫列 0 | 註記 0" in out,
               "second apply: nothing new (already-terminal / already-noted), ledger byte-identical")
        rc, out = call("--hours", "48")
        expect(rc == 0, "read-only rc 0 once everything is recorded")
        rc, out = call("--hours", "48", "--task", "zz_tri_loop")
        expect(rc == 0 and "zz_tri_spiral" not in out, "--task filter")
    finally:
        for k, v in saved.items():
            if v is None:
                os.environ.pop(k, None)
            else:
                os.environ[k] = v
        shutil.rmtree(tmp, ignore_errors=True)
    print(f"sdl5-triage selftest: {tally[0]} PASS / {tally[1]} FAIL")
    return 0 if tally[1] == 0 else 1


if __name__ == "__main__":
    sys.exit(run(sys.argv[1:]))
if __name__ == "__main__":
    sys.exit(run(sys.argv[1:]))
