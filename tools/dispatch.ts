#!/usr/bin/env bun
// tools/dispatch.ts — 子代理派工的佇列帳本 + 隔離工作樹管理(並發由呼叫端控制;
// 子代理只能由主 session 派出,本工具不派工)。
//
// 模型:每個工作項在自己的 git worktree(_builds/wt/<id>,gitignored)裡動工,
// output/ _libs/ _toolchain/ 以 symlink 共用主樹的暖建置產物;子代理不 add /
// commit / push。收案時本工具檢查變更是否越界(allow 前綴表),再把檔案複製回主樹,
// 由主 session 做 commit 與全量驗證。
//
// 用法:
//   bun tools/dispatch.ts init                     建立佇列(既有狀態保留)
//   bun tools/dispatch.ts status                   佇列總覽
//   bun tools/dispatch.ts start <id>               開工作樹(必為 pending / retry)
//   bun tools/dispatch.ts finish <id> [--fail]     收案:越界檢查 + 列變更
//   bun tools/dispatch.ts integrate <id>           複製回主樹(需已 finish 且無越界)
//   bun tools/dispatch.ts drop <id>                移除工作樹
//   bun tools/dispatch.ts watch                    執行中項目:耗時 / tmux / 報告尾
//   bun tools/dispatch.ts brief <id>               印工作樹路徑與 allow 前綴(給任務書)
//   bun tools/dispatch.ts selftest                 整合前閘的對照測試(壞題必擋、好題必放行)
import { existsSync, mkdirSync, readFileSync, writeFileSync, symlinkSync, statSync } from "node:fs";
import { spawnSync, type SpawnSyncReturns } from "node:child_process";
import { dirname, join, relative } from "node:path";

const ROOT = dirname(dirname(import.meta.path));
const STATE_DIR = join(ROOT, "_builds", "dispatch");
const STATE = join(STATE_DIR, "state.json");
const WT_ROOT = join(ROOT, "_builds", "wt");
const SHARED_LINKS = ["output", "_libs", "_toolchain"];

type Item = { id: string; title: string; allow: string[] };
type Rec = Item & { status: string; startedAt?: number; endedAt?: string; note?: string };
type State = { items: Record<string, Rec>; order: string[] };

const FIX = (n: string) => [`vendor/src/${n}-fixture/`, "tools/make_" + n + "_taskpack.sh", "tools/agentbench/taskpack/" + n + "/", "tools/agentbench/" + n + "_"];
const ITEMS: Item[] = [
    { id: "rtllm-recover", title: "RTLLM 拒收 10 題回收評估", allow: ["tools/make_rtllm_taskpack.sh", "tools/agentbench/taskpack/rtllm/", "tools/agentbench/rtllm_"] },
    { id: "verilogeval", title: "VerilogEval 收錄", allow: FIX("verilogeval") },
    { id: "correctbench", title: "CorrectBench 收錄", allow: FIX("correctbench") },
    { id: "fveval", title: "FVEval 收錄", allow: FIX("fveval") },
    { id: "rtl-repo", title: "RTL-Repo 收錄", allow: FIX("rtl-repo") },
    { id: "hls-eval", title: "HLS-Eval 收錄", allow: FIX("hls-eval") },
    { id: "floorset", title: "FloorSet 收錄", allow: FIX("floorset") },
    { id: "openrtlset", title: "OpenRTLSet 收錄", allow: FIX("openrtlset") },
    { id: "razavi-bench", title: "razavi-bench 收錄(先細讀授權)", allow: FIX("razavi-bench") },
    { id: "netlistbench", title: "NetlistBench 收錄", allow: FIX("netlistbench") },
    { id: "cvdp-agentic", title: "CVDP 分集擴收(agentic + heavy,no_commercial)",
      allow: ["vendor/src/cvdp-fixture/", "tools/make_cvdp_agentic_taskpack.sh", "tools/agentbench/taskpack/cvdp_agentic/",
               "tools/agentbench/cvdp_agentic_", "tools/agentbench/verifiers/cvdp-agentic"] },
    ...["yosys", "z3", "boost", "magic", "pypkgs"].map((c) => ({
        id: `patch-${c}`, title: `patch 第二階段:${c} inline 修改物化`,
        allow: [`builder/${c}.sh`, `patches/${c}/`],
    })),
];

function sh(cmd: string[], cwd = ROOT, ok = true): SpawnSyncReturns<string> {
    const r = spawnSync(cmd[0], cmd.slice(1), { cwd, encoding: "utf8", maxBuffer: 1 << 28 });
    if (ok && r.status !== 0) throw new Error(`${cmd.join(" ")} → rc ${r.status}\n${r.stderr}`);
    return r;
}
function load(): State {
    if (!existsSync(STATE)) throw new Error("無佇列,先跑 init");
    return JSON.parse(readFileSync(STATE, "utf8"));
}
function save(s: State) { writeFileSync(STATE, JSON.stringify(s, null, 2) + "\n"); }
function get(s: State, id: string): Rec {
    const r = s.items[id];
    if (!r) throw new Error(`未知工作項 ${id}`);
    return r;
}
const wt = (id: string) => join(WT_ROOT, id);
const hours = (t: number) => ((Date.now() - t) / 3.6e6).toFixed(1) + "h";

// 工作樹內的變更檔(尊重 gitignore;三類:已追蹤的修改/刪除、未追蹤新檔)
function changed(id: string): { list: string[]; del: string[] } {
    const w = wt(id);
    const lines = (s: string) => s.split("\n").filter(Boolean);
    const mod = lines(sh(["git", "diff", "--name-only", "--diff-filter=d"], w).stdout);
    const del = lines(sh(["git", "diff", "--name-only", "--diff-filter=D"], w).stdout);
    const untracked = lines(sh(["git", "ls-files", "--others", "--exclude-standard"], w).stdout)
        .filter((p) => !SHARED_LINKS.includes(p)); // 共用 symlink 是檔案,gitignore 的 /x/ 樣式比對不到
    return { list: [...mod, ...untracked], del };
}
// 整合前機器閘:子代理的回報不是結論。實證過的缺口 — task.yaml 缺 top 欄、純數字題名、
// patch 標頭含絕對路徑 — 都是「看一眼就能判定」的契約問題,所以先於複製擋下來。
// 輸出寫檔再讀、以回傳碼判定(spawnSync 直接給 rc;不用管線 — 管線會蓋掉非零 rc)。
function gate(id: string, name: string, script: string, args: string[], cwd: string, env: Record<string, string>): void {
    const log = join(STATE_DIR, `${id}-${name}.log`);
    mkdirSync(STATE_DIR, { recursive: true });
    const r = spawnSync("bash", [script, ...args], { cwd, env: { ...process.env, ...env }, encoding: "utf8", maxBuffer: 1 << 26 });
    writeFileSync(log, (r.stdout || "") + (r.stderr || ""));
    const lines = ((r.stdout || "") + (r.stderr || "")).trim().split("\n");
    for (const l of lines.slice(0, 12)) console.log("  " + l);
    if (lines.length > 12) console.log(`  …(全文見 ${log})`);
    if (r.status !== 0) throw new Error(`整合前閘「${name}」不過(rc=${r.status})— 退回工作樹修正後重跑 finish / integrate`);
}
// 工作樹可能早於閘腳本進 repo(舊 worktree 沒有這支檔)→ 退回主樹的同一支腳本
function gateScript(w: string, rel: string): string {
    return existsSync(join(w, rel)) ? join(w, rel) : join(ROOT, rel);
}

function preIntegrateGates(id: string, list: string[], w: string): void {
    // 整合前閘(任一不過 = 不複製任何檔):taskpack 契約 lint(整合前模式)+ patch 系列重放
    const benches = [...new Set(list.filter((p) => p.startsWith("tools/agentbench/taskpack/")).map((p) => p.split("/")[3]))];
    const series = [...new Set(list.filter((p) => p.startsWith("patches/")).map((p) => p.split("/")[1]))];
    if (benches.length)
        gate(id, "taskpack-lint", gateScript(w, "tools/taskpack-lint.sh"),
            benches.map((b) => `tools/agentbench/taskpack/${b}`), w, { TP_ROOT: w, TP_LINT_PREINTEGRATE: "1" });
    if (series.length)
        gate(id, "patch-replay", gateScript(w, "tools/patch-replay.sh"), series, w, {});
}

function outOfScope(id: string, list: string[]): string[] {
    const { allow } = get(load(), id);
    return list.filter((p) => !allow.some((a) => p.startsWith(a)));
}

const [cmd, id, ...rest] = process.argv.slice(2);
switch (cmd) {
    case "init": {
        mkdirSync(STATE_DIR, { recursive: true });
        let prev: State | null = null;
        if (existsSync(STATE)) prev = JSON.parse(readFileSync(STATE, "utf8"));
        const s: State = { items: {}, order: ITEMS.map((i) => i.id) };
        for (const i of ITEMS) {
            const old = prev?.items[i.id];
            s.items[i.id] = old ? { ...i, status: old.status, startedAt: old.startedAt, endedAt: old.endedAt, note: old.note } : { ...i, status: "pending" };
        }
        save(s);
        console.log(`佇列 ${ITEMS.length} 項已建立(${ITEMS.filter((i) => prev?.items[i.id]).length} 項保留原狀態)`);
        break;
    }
    case "status": {
        const s = load();
        for (const k of s.order) {
            const r = s.items[k];
            console.log(`${r.status.padEnd(10)} ${k.padEnd(16)} ${r.title}${r.status === "running" && r.startedAt ? `  (${hours(r.startedAt)})` : ""}${r.note ? `  — ${r.note}` : ""}`);
        }
        break;
    }
    case "start": {
        const s = load(); const r = get(s, id);
        if (!["pending", "retry"].includes(r.status)) throw new Error(`${id} 狀態 ${r.status},不可 start`);
        const w = wt(id);
        if (existsSync(w)) sh(["git", "worktree", "remove", "--force", w]);
        mkdirSync(WT_ROOT, { recursive: true });
        sh(["git", "worktree", "add", "--detach", w, "HEAD"]);
        for (const l of SHARED_LINKS) {
            const t = join(w, l);
            if (!existsSync(t)) symlinkSync(join(ROOT, l), t);
        }
        r.status = "running"; r.startedAt = Date.now(); r.note = undefined; delete r.endedAt; save(s);
        console.log(`已開工作樹 ${w}`);
        break;
    }
    case "reopen": { // 只改狀態,不動工作樹(收案誤判後重跑 finish 用)
        const s = load(); const r = get(s, id);
        if (!["failed", "done"].includes(r.status) || !existsSync(wt(id))) throw new Error(`${id} 狀態 ${r.status} 或工作樹已不存在`);
        r.status = "running"; delete r.endedAt; r.note = undefined; save(s);
        console.log(`${id} → running(工作樹保留)`);
        break;
    }
    case "finish": {
        const s = load(); const r = get(s, id);
        if (r.status !== "running") throw new Error(`${id} 狀態 ${r.status},不可 finish`);
        const { list, del } = changed(id);
        const bad = outOfScope(id, list);
        const fail = rest.includes("--fail") || bad.length > 0;
        r.status = fail ? "failed" : "done";
        r.endedAt = new Date().toISOString();
        r.note = `${list.length} 個變更檔${del.length ? `、刪除 ${del.length}` : ""}${bad.length ? `;越界 ${bad.length}` : ""}${rest.includes("--fail") ? ";子代理回報失敗" : ""}`;
        save(s);
        console.log(`${id} → ${r.status}(${r.note})`);
        if (bad.length) { console.log("越界檔案(不在 allow 前綴內):"); for (const p of bad) console.log("  " + p); }
        else for (const p of list.slice(0, 40)) console.log("  " + p);
        if (list.length > 40) console.log(`  …其餘 ${list.length - 40} 檔`);
        process.exitCode = fail ? 1 : 0;
        break;
    }
    case "integrate": {
        const s = load(); const r = get(s, id);
        if (r.status !== "done") throw new Error(`${id} 狀態 ${r.status},需先 finish 為 done`);
        const w = wt(id);
        const { list, del } = changed(id);
        if (outOfScope(id, list).length) throw new Error("收案後又出現越界變更,先重跑 finish");
        preIntegrateGates(id, list, w);
        sh(["git", "checkout", "HEAD", "--", ...del]);
        let n = 0;
        for (const p of list) {
            const src = join(w, p);
            if (!existsSync(src) || !statSync(src).isFile()) continue; // 已刪除或目錄
            mkdirSync(dirname(join(ROOT, p)), { recursive: true });
            sh(["cp", "-p", src, join(ROOT, p)]); n++;
        }
        r.status = "integrated"; save(s);
        console.log(`已複製 ${n} 檔進主樹、還原刪除 ${del.length} 檔;主 session 接手:註冊 unit、verify gate、audit、commit`);
        break;
    }
    case "drop": {
        const s = load(); const r = get(s, id);
        if (r.status === "running") throw new Error(`${id} 執行中,不可 drop`);
        const w = wt(id);
        for (const l of SHARED_LINKS) { const t = join(w, l); if (existsSync(t)) sh(["rm", t]); } // 只拆 symlink
        if (existsSync(w)) sh(["git", "worktree", "remove", "--force", w]);
        console.log(`已移除工作樹 ${w}`);
        break;
    }
    case "watch": {
        const s = load(); let any = false;
        for (const k of s.order) {
            const r = s.items[k];
            if (r.status !== "running" || !r.startedAt) continue;
            any = true;
            console.log(`== ${k}(${hours(r.startedAt)})==  ${wt(k)}`);
            const tm = spawnSync("tmux", ["ls"], { encoding: "utf8" }).stdout.trim();
            const mine = tm.split("\n").filter((l) => l.includes(k));
            console.log("  tmux: " + (mine.length ? mine.join(" | ") : "(無)"));
            for (const rep of ["_builds/dispatch/report.md"]) {
                const f = join(wt(k), rep);
                if (existsSync(f)) console.log("  報告:\n" + readFileSync(f, "utf8").trim().split("\n").slice(-15).map((l) => "    " + l).join("\n"));
                else console.log(`  報告: (尚無 ${rep})`);
            }
            console.log(`  變更檔數: ${changed(k).list.length}`);
        }
        if (!any) console.log("無執行中的工作項");
        break;
    }
    case "selftest": {
        // 閘自己的對照測試(沒被實際觸發過的檢查不可信):拋棄式工作樹裡放壞題 → 整合閘必擋;
        // 換成好題 → 必放行。patch 標頭同理。結束時移除工作樹,主樹不留任何檔。
        const sid = "selftest-gate";
        const w = wt(sid);
        if (existsSync(w)) { for (const l of SHARED_LINKS) { const t = join(w, l); if (existsSync(t)) sh(["rm", t]); } sh(["git", "worktree", "remove", "--force", w]); }
        mkdirSync(WT_ROOT, { recursive: true });
        sh(["git", "worktree", "add", "--detach", w, "HEAD"]);
        for (const l of SHARED_LINKS) if (!existsSync(join(w, l))) symlinkSync(join(ROOT, l), join(w, l));
        const pk = join(w, "tools/agentbench/taskpack/_gatest/t1");
        mkdirSync(join(pk, "private"), { recursive: true });
        writeFileSync(join(pk, "private/tb.v"), "module t; endmodule\n");
        const good = ['task: "t1"', "bench: _gatest", "budget:", "  seconds: 60", "verifiers:", "  - name: sim-iverilog", "    tb: private/tb.v", "    top: t", "    dut: solution/*.v", "validity:", "  - glob: solution/*.v", ""].join("\n");
        const badInt = good.replace('task: "t1"', "task: 7420");
        const badTop = good.replace("    top: t\n", "");
        let fails = 0;
        const expect = (name: string, text: string, wantBlock: boolean) => {
            writeFileSync(join(pk, "task.yaml"), text);
            let blocked = false, why = "";
            try { preIntegrateGates(sid, ["tools/agentbench/taskpack/_gatest/t1/task.yaml"], w); }
            catch (e) { blocked = true; why = String(e); }
            const ok = blocked === wantBlock && (!wantBlock || /taskpack-lint/.test(why));
            if (!ok) fails++;
            console.log(`${ok ? "ok  " : "FAIL"} ${name}: ${blocked ? "已擋" : "放行"}${why ? " — " + why.split("\n")[0].slice(0, 70) : ""}`);
        };
        expect("純數字題名(未加引號)", badInt, true);
        expect("verifier 缺 top 欄", badTop, true);
        expect("合格題(整合前模式:無殼只列 TODO)", good, false);
        // patch 標頭:絕對路徑必擋、a/ b/ 相對形式放行(對 vendor/src/lemon 乾跑)
        mkdirSync(join(w, "patches/lemon"), { recursive: true });
        writeFileSync(join(w, "patches/lemon/0001-selftest-main.patch"), readFileSync(join(ROOT, "patches/lemon/0001-main.patch")));
        const badHdr = join(w, "patches/lemon/0001-selftest-main.patch");
        const orig = readFileSync(badHdr).toString();
        const m = orig.toString().match(/^--- (a\/[^\t\n]+)/m);
        if (!m) throw new Error("lemon 0001 標頭形態與預期不符");
        writeFileSync(badHdr, orig.replace(m[0], `--- ${join(w, m[1])}`));
        let blocked = false, why = "";
        try { preIntegrateGates(sid, ["patches/lemon/0001-selftest-main.patch"], w); } catch (e) { blocked = true; why = String(e); }
        const okP = blocked && /patch-replay/.test(why);
        if (!okP) fails++;
        console.log(`${okP ? "ok  " : "FAIL"} patch 標頭含絕對路徑: ${blocked ? "已擋" : "放行"}${why ? " — " + why.split("\n")[0].slice(0, 60) : ""}`);
        for (const l of SHARED_LINKS) { const t = join(w, l); if (existsSync(t)) sh(["rm", t]); }
        sh(["git", "worktree", "remove", "--force", w]);
        console.log(fails ? `SELFTEST: ${fails} 項失敗` : "SELFTEST: ALL GREEN");
        process.exitCode = fails ? 1 : 0;
        break;
    }
    case "brief": {
        const s = load(); const r = get(s, id);
        console.log(JSON.stringify({ id, title: r.title, worktree: existsSync(wt(id)) ? relative(ROOT, wt(id)) : "(未 start)", allow: r.allow }, null, 2));
        break;
    }
    default:
        console.log("用法見檔頭註解:init / status / start / finish [--fail] / integrate / drop / watch / brief");
        process.exitCode = 2;
}
