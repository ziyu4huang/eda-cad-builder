#!/usr/bin/env bash
# make_cvdp_taskpack.sh —(網路機)抓 CVDP dataset → 轉錄 committed taskpack。
# 鐵則 3 慣例(同 make_asap7_pnr_fixture.sh):來源快取
# vendor/src/cvdp-fixture/(audit 對 *-fixture 免 MANIFEST),離線端零觸網;
# 成品(轉錄 taskpack)commit 進 repo。
# 用法:tools/make_cvdp_taskpack.sh [PER_BUCKET]   # 每 (cid,difficulty) 桶取前 N
#       題;全量 = tools/make_cvdp_taskpack.sh 999(2026-12-13 AB2 = 999)
# 選題 = 決定性:桶內按 id 排序取前 N 個通過過濾的題 — 同 cache 重跑必產同 pack。
# 過濾(nonagentic no_commercial 面;cid007 synth/lint 另立 verifier 再收):
#   1. harness 有 cocotb TB(test_*.py);無 synth.py/lint.py/Dockerfile.synth
#   2. reference 必為空(官方抽掉;非空 = 汙染,拒收)
#   3. build parameters 可全萃為整數(test_runner 的 parameter/parameters = {…};
#      預設值來源 = 函式簽名 / os.getenv 預設 / parametrize 單值 / plain 常數
#      指派(int 與 bool)/ sweep 變數佔位;不可解 = 拒收不靜默丟參數)
#   4. 多檔案題:VERILOG_SOURCES − toplevel 檔(依賴)必須由 context 提供
#      (依賴轉錄為 public/src 固定檔,verifier 以 AB_SRCS 一併編譯;
#       缺依賴 = 官方 image 私料,無法忠實轉錄 → 濾掉)
#   5. TB 不得讀「runner 私傳 env」(不在 .env、也非 params/sweep 可匯出者;
#      例:TEST_SEQUENCE 逐向量資料 = 契約外 → 濾掉;WAVE 等 .env 樣板讀取無害)
# 評測契約(對齊官方 test_runner.py 形態;逐題寫進 task.yaml verifier 欄):
#   params       = 靜態 build parameters(單一組態)
#   param_sweep  = 多組態題;兩形:
#                  "K v1 v2 …"(parametrize 單參數多值 / for VAR in […])
#                  "K1=a,K2=b K1=c,K2=d"(parametrize 多參數 tuple 逐值)
#                  verifier 逐值 build+test 計總(= 官方逐 parametrize build)
#   plusargs     = TB 吃 cocotb.plusargs 時:官方 pytest parametrize ×10 隨機向量
#                  → verifier 以固定 seed RNG sweep ×10(決定性;官方無 seed =
#                  我們的已記差異)
# 授權:dataset 非代碼 CC BY 4.0、代碼(TB/harness)Apache-2.0 — 每題 NOTICE.md
# 帶歸因(LICENSE/NOTICE 快取在同目錄)。
set -e
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CACHE="$REPO_ROOT/vendor/src/cvdp-fixture"
PACK="$REPO_ROOT/tools/agentbench/taskpack/cvdp"
BASE="https://huggingface.co/datasets/nvidia/cvdp-benchmark-dataset/resolve/main"
VER="v1.1.0"
JSONL="cvdp_${VER}_nonagentic_code_generation_no_commercial.jsonl"
PER_BUCKET="${1:-2}"

mkdir -p "$CACHE" "$PACK"
for f in "$JSONL" README.md LICENSE NOTICE; do
    [ -s "$CACHE/$f" ] || curl -fsSL "$BASE/$f" -o "$CACHE/$f"
done

"$(command -v python3)" - "$CACHE/$JSONL" "$PACK" "$PER_BUCKET" <<'PYEOF'
import json
import os
import re
import sys

src, pack, per_bucket = sys.argv[1], sys.argv[2], int(sys.argv[3])
rows = [json.loads(l) for l in open(src) if l.strip()]


def env_vars(files):
    env = {}
    txt = files.get('src/.env', '')
    for line in txt.splitlines():
        if '=' in line:
            k, v = line.split('=', 1)
            env[k.strip()] = v.strip()
    return env


def _lits(txt):
    return [v.strip() for v in txt.split(',') if v.strip()]


def _resolve_list(tr_code, name):
    """NAME = [整數…] 指派的解析;含 random = 官方自身不可重現 → 'NONDET'。"""
    m = re.search(r'^\s*%s\s*=\s*\[([^\]]*)\]' % re.escape(name), tr_code, re.M)
    if not m:
        return None
    body = m.group(1).strip()
    if not body:
        return None
    if 'random' in body:
        return 'NONDET'
    lits = _lits(body)
    if lits and all(re.fullmatch(r'-?\d+', v) for v in lits):
        return [int(v) for v in lits]
    return None


def parametrize(tr_code):
    """官方 parametrize / for 迴圈 → (預設值 map, sweep 規格)。

    sweep = None | 'AMBIG'(契約外/不可重現)| ('sets', ["K=V,K=V" …])。
    支援:parametrize 單參數/多參數 tuple(list literal 或 identifier 清單)、
    for VAR in […]/NAME、for A, B in zip(L1, L2)。值一律來自 committed 決定性
    清單;random 設定(官方逐 run 變)= NONDET 拒收。
    """
    defaults, sweep = {}, None
    m = re.search(r'@pytest\.mark\.parametrize\(\s*["\']([^"\']+)["\']\s*,'
                  r'\s*(\[[^\]]*\]|\w+)\s*\)', tr_code)
    if not m:
        m = re.search(r'for\s+(\w+)\s+in\s+(\[([^\]]*)\]|\w+)\s*:', tr_code)
        if m:
            var, src, lit = m.group(1), m.group(2), m.group(3)
            if lit is not None:
                vals = _lits(lit)
                if vals and all(re.fullmatch(r'-?\d+', v) for v in vals) \
                        and len(vals) > 1:
                    sweep = ('sets', ['%s=%s' % (var, v) for v in vals])
            else:
                vals = _resolve_list(tr_code, src)
                if vals == 'NONDET':
                    sweep = 'AMBIG'
                elif vals and len(vals) > 1:
                    sweep = ('sets', ['%s=%s' % (var, v) for v in vals])
        mz = re.search(r'for\s+(\w+(?:\s*,\s*\w+)+)\s+in\s+zip\(([^)]*)\)\s*:',
                       tr_code)
        if mz and not sweep:
            vars_ = [v.strip() for v in mz.group(1).split(',')]
            lists = [l.strip() for l in mz.group(2).split(',')]
            if len(vars_) == len(lists):
                cols, ok = [], True
                for ln in lists:
                    vals = _resolve_list(tr_code, ln)
                    if vals in (None, 'NONDET'):
                        ok = False
                        break
                    cols.append(vals)
                if ok and len({len(c) for c in cols}) == 1 and len(cols[0]) > 1:
                    sweep = ('sets', [','.join('%s=%s' % (v, c[i]) for v, c in
                                               zip(vars_, cols))
                                      for i in range(len(cols[0]))])
        return defaults, sweep
    args = [a.strip() for a in m.group(1).split(',')]
    inner = m.group(2).strip()
    if not inner:
        return defaults, sweep
    if not inner.startswith('['):   # identifier 清單
        vals = _resolve_list(tr_code, inner)
        if vals == 'NONDET':
            sweep = 'AMBIG'
        elif vals and len(args) == 1:
            if len(vals) == 1:
                defaults[args[0]] = vals[0]
            else:
                sweep = ('sets', ['%s=%s' % (args[0], v) for v in vals])
        elif vals and len(vals) > 1:
            sweep = 'AMBIG'   # 多參數 identifier 清單 = 契約外
        return defaults, sweep
    if '(' in inner:   # tuple 值:(8, 32) — 逐 arg 對位
        tuples = [_lits(t) for t in re.findall(r'\(([^)]*)\)', inner)]
        tuples = [t for t in tuples if t]
        if len(tuples) == 1 and len(tuples[0]) == len(args):
            for a, v in zip(args, tuples[0]):
                if re.fullmatch(r'-?\d+', v):
                    defaults[a] = int(v)
        elif len(tuples) > 1 and all(len(t) == len(args) for t in tuples) \
                and all(re.fullmatch(r'-?\d+', x) for t in tuples for x in t):
            sweep = ('sets', [','.join('%s=%s' % (a, t[i])
                                       for i, a in enumerate(args))
                              for t in tuples])
        else:
            sweep = 'AMBIG'   # 多參數多值混合面 = 契約外
    else:
        lits = _lits(inner)
        if len(args) == 1 and lits and all(re.fullmatch(r'-?\d+', v) for v in lits):
            if len(lits) == 1:
                defaults[args[0]] = int(lits[0])
            else:
                sweep = ('sets', ['%s=%s' % (args[0], v) for v in lits])
    return defaults, sweep


def runner_params(tr, extra_defaults, sweep):
    """test_runner 的 parameter/parameters = {…} → 靜態 int 參數面。

    預設值來源:函式簽名(K: int = v)、os.getenv 預設、parametrize 單值、
    plain 常數指派(int/bool)。任何值不可解為整數 → (None, 理由)(整題拒收;
    靜默丟參數 = TB 與 DUT 參數面錯位)。kv 值 = sweep 變數名 → 該鍵改由
    sweep 逐值注入(var→key 轉位,回寫 sweep sets)。多 dict 本體逐候選解析,
    取鍵數最多者;空 dict 本體(`parameter={}`)= 官方無參數 build。
    回 (params | None, 理由, sweep sets | None)。
    """
    tr_code = re.sub(r'(?m)^\s*#.*$', '', tr)   # 整行註解不出現在萃取面
    defaults = dict(re.findall(r'(\w+)\s*:\s*\w+\s*=\s*([\w.]+)', tr_code))
    defaults.update(re.findall(
        r'(\w+)\s*=\s*os\.getenv\(\s*["\']\w+["\']\s*,\s*["\']?([\w.]+)["\']?',
        tr_code))
    for k, v in re.findall(r'^\s*(\w+)\s*=\s*(-?\d+)\s*(?:#.*)?$', tr_code, re.M):
        defaults[k] = v
    for k, v in re.findall(r'^\s*(\w+)\s*=\s*(True|False)\s*(?:#.*)?$', tr_code, re.M):
        defaults[k] = '1' if v == 'True' else '0'
    defaults.update({k: str(v) for k, v in extra_defaults.items()})
    sweep_sets = list(sweep[1]) if sweep else []
    sweep_vars = {kv.split('=')[0] for s in sweep_sets
                  for kv in s.split(',')} if sweep_sets else set()
    bodies = [b for b in re.findall(r'parameters?\s*=\s*\{([^}]*)\}', tr_code, re.S)
              if b.strip()]
    parsed, reasons = None, []
    bindings = {}
    if not bodies:
        return {}, [], sweep_sets   # 無 dict 本體 = 官方也無參數 build
    for body in bodies:
        params, bad, saw_kv = {}, False, False
        for kv in body.split(','):
            kv = kv.strip()
            if kv.startswith('#'):
                continue   # 註解掉的 kv 行
            if ':' not in kv:
                continue
            saw_kv = True
            k, v = kv.split(':', 1)
            k = k.strip().strip('"\'')
            v = v.split('#', 1)[0].strip().strip('"\'')
            if v in sweep_vars:
                if v in bindings and bindings[v] != k:
                    bad = True
                    reasons = [(k, 'sweep var %s 多鍵綁定' % v)]
                    break
                bindings[v] = k   # sweep 逐值注入此鍵,靜態面不需它
                continue
            if re.fullmatch(r'[\w.]+', v) and v in defaults:
                v = str(defaults[v])
            if re.fullmatch(r'-?\d+', v):
                params[k] = int(v)
            else:
                bad = True
                reasons = [(k, v[:60])]
                break
        if not bad and saw_kv and (parsed is None or len(params) > len(parsed)):
            parsed = params
    if parsed is None:
        return None, reasons, None
    out_sets = []
    for s in sweep_sets:
        kvs = []
        for kvstr in s.split(','):
            var, val = kvstr.split('=', 1)
            kvs.append('%s=%s' % (bindings.get(var, var), val))
        out_sets.append(','.join(kvs))
    return parsed, [], out_sets


def tb_env_reads(files):
    """TB(除 test_runner.py 本體)讀的 env 名,分兩類:

    - 無預設值(os.getenv("X") / os.environ["X"] / os.environ.get("X")):
      官方靠 runner 私傳才有值 → 我們不設 = 炸 → 真缺口
    - 帶預設值(os.getenv("X", d)):官方 runner 若沒設,官方 TB 也是用 d
      → 我們不設 = 同官方行為,安全(有設的名字會出現在 exportable)
    """
    no_def, with_def = set(), set()
    for n, c in files.items():
        if not (n.startswith('src/test_') and n.endswith('.py')) \
                or n == 'src/test_runner.py':
            continue
        for m in re.finditer(r'os\.getenv\(\s*["\'](\w+)["\']\s*(,)?|'
                             r'os\.environ\.get\(\s*["\'](\w+)["\']\s*(,)?|'
                             r'os\.environ\[\s*["\'](\w+)["\']\s*\]', c):
            name = m.group(1) or m.group(3) or m.group(5)
            if m.group(2) or m.group(4):
                with_def.add(name)
            else:
                no_def.add(name)
    return no_def, with_def


def top_file_of(top, files, ctx_base):
    """VERILOG_SOURCES 中 agent 要交付的 toplevel 檔(其餘 = 固定依賴)。"""
    vs = [os.path.basename(p)
          for p in env_vars(files).get('VERILOG_SOURCES', '').split()]
    stems = {p.rsplit('.', 1)[0]: p for p in vs}
    if top in stems:
        return stems[top]
    rest = [p for p in vs if p not in ctx_base]
    if len(rest) == 1:
        return rest[0]
    if len(vs) == 1 and vs[0] in ctx_base:
        return vs[0]   # 唯一源檔由 context 提供 = agent 全檔重寫
    return None


stats = {'total': len(rows), 'no_tb': 0, 'cid007_synthlint': 0, 'ref_leak': 0,
         'bad_params': 0, 'top_ambig': 0, 'multi_src_gap': 0, 'tb_env_gap': 0,
         'ambig_sweep': 0, 'taken': 0, 'buckets': {}, 'with_deps': 0,
         'param_sweep': 0, 'plusargs': 0, 'env_gap_names': {}}
picks = {}
for r in rows:
    files = r['harness']['files']
    tb = [n for n in files if n.startswith('src/test_') and n.endswith('.py')
          and n != 'src/test_runner.py']
    if not tb:
        stats['no_tb'] += 1
        continue
    if any(n.endswith(('synth.py', 'lint.py', 'Dockerfile.synth')) for n in files):
        stats['cid007_synthlint'] += 1   # 綜合/lint 題型:另立 verifier 再收
        continue
    out = r.get('output') or {}
    if (out.get('response') or '').strip() or any(
            (v or '').strip() for v in (out.get('context') or {}).values()):
        stats['ref_leak'] += 1   # reference 非空 = 官方形態變了,拒收(汙染防線)
        continue
    tr = files.get('src/test_runner.py', '')
    tr_code = re.sub(r'(?m)^\s*#.*$', '', tr)   # 註解行不構成 parametrize/參數面
    pdef, sweep = parametrize(tr_code)
    if sweep == 'AMBIG':
        stats['ambig_sweep'] += 1   # 不可重現(random)或契約外的多組態面
        continue
    params, _reasons, sweep_sets = runner_params(tr, pdef, sweep)
    if params is None:
        stats['bad_params'] += 1
        continue
    if sweep_sets:
        sweep = ('sets', sweep_sets)   # 含 var→key 轉位後的逐值注入面
    env = env_vars(files)
    top = env.get('TOPLEVEL')
    if not top:
        stats['top_ambig'] += 1
        continue
    ctx = r['input'].get('context')
    ctx = json.loads(ctx) if isinstance(ctx, str) else (ctx or {})
    ctx_base = {os.path.basename(k) for k in ctx}
    tf = top_file_of(top, files, ctx_base)
    if tf is None:
        stats['top_ambig'] += 1
        continue
    deps = [os.path.basename(p) for p in env.get('VERILOG_SOURCES', '').split()]
    deps = [p for p in deps if p != tf]
    missing = [p for p in deps if p not in ctx_base]
    if missing:
        stats['multi_src_gap'] += 1   # 依賴檔是官方 image 私料 → 無法忠實轉錄
        continue
    # TB 的 env 缺口 = 「無預設值讀取」且不在 .env 樣板/cocotb 契約/
    # params/sweep 匯出面/runner os.environ 指派內(帶預設值讀取 = 同官方 fallback,安全)
    exportable = set(params) | {'PARAM_' + k for k in params}
    if sweep:
        for s in sweep[1]:
            exportable |= {kv.split('=')[0] for kv in s.split(',')}
    exportable |= set(re.findall(r'os\.environ\[\s*["\'](\w+)["\']\s*\]\s*=',
                                 tr_code))
    no_def, _with_def = tb_env_reads(files)
    gap = sorted(n for n in no_def
                 if n not in env and not n.startswith('COCOTB_')
                 and n not in exportable)
    if gap:
        stats['tb_env_gap'] += 1
        for n in gap:
            stats['env_gap_names'][n] = stats['env_gap_names'].get(n, 0) + 1
        continue
    cid, diff = r['categories'][0], r['categories'][1]
    picks.setdefault((cid, diff), []).append(
        (r, params, sweep, deps, ctx, top))

for bucket in sorted(picks):
    chosen = sorted(picks[bucket], key=lambda t: t[0]['id'])[:per_bucket]
    stats['buckets']['%s/%s' % bucket] = len(chosen)
    for r, params, sweep, deps, ctx, top in chosen:
        files = r['harness']['files']
        tid = r['id']
        d = os.path.join(pack, tid)
        os.makedirs(os.path.join(d, 'public', 'src'), exist_ok=True)
        os.makedirs(os.path.join(d, 'private', 'tb'), exist_ok=True)
        # public:spec.md(題目聲明)+ context 檔(agent 的起點/參考/固定依賴)
        spec = ['%s' % r['input']['prompt'].strip(), '']
        if ctx:
            dep_set = set(deps)
            fixed, start = [], []
            for k in sorted(ctx):
                base = os.path.basename(k)
                with open(os.path.join(d, 'public', 'src', base), 'w') as f:
                    f.write(ctx[k])
                (fixed if base in dep_set else start).append('- `src/%s`' % base)
            if start:
                spec.append('## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)')
                spec += start + ['']
            if fixed:
                spec.append('## 固定依賴檔(`src/`;不需修改 — verifier 自動一併編譯)')
                spec += fixed + ['']
        spec.append('## 交付')
        spec.append('- RTL 檔放 `solution/*.sv`(module 名 `%s`)— 檔名不拘,toplevel 以參數為準。' % top)
        with open(os.path.join(d, 'public', 'spec.md'), 'w') as f:
            f.write('\n'.join(spec))
        # private:tb(cocotb test modules + helper py;test_runner.py/docker-compose
        # 是 CVDP infra 的 pytest 包裝 — 本 harness 以 cocotb2 verifier 的 driver 取代)
        hidden = []
        for name, content in sorted(files.items()):
            if name.startswith('src/') and name.endswith('.py') \
                    and not name.endswith('test_runner.py'):
                base = os.path.basename(name)
                with open(os.path.join(d, 'private', 'tb', base), 'w') as f:
                    f.write(content)
                hidden.append('private/tb/%s' % base)
        params_kv = ' '.join('%s=%s' % kv for kv in sorted(params.items()))
        # TB 吃 plusargs 時,verifier 以官方同款方式 sweep 向量(名 = TB 的
        # cocotb.plusargs["…"];範圍 = test_runner 的 randint(LO,HI),缺省全寬)
        tb_all = '\n'.join(c for n, c in files.items()
                           if n.startswith('src/test_') and n.endswith('.py')
                           and n != 'src/test_runner.py')
        pa = re.search(r'cocotb\.plusargs\[\s*[\'"](\w+)[\'"]\s*\]', tb_all)
        vr = re.search(r'randint\(\s*(\d+)\s*,\s*(\d+)\s*\)',
                       files.get('src/test_runner.py', ''))
        extra_lines = ''
        if params_kv:
            extra_lines += '\n    params: %s' % params_kv
        if sweep:
            extra_lines += '\n    param_sweep: "%s"' % ' '.join(sweep[1])
            stats['param_sweep'] += 1
        if deps:
            extra_lines += '\n    srcs: %s' % ' '.join(
                sorted('public/src/%s' % p for p in deps))
            stats['with_deps'] += 1
        if pa:
            extra_lines += '\n    plusargs: "%s %s %s"' % (
                pa.group(1), vr.group(1) if vr else '0',
                vr.group(2) if vr else '4294967295')
            stats['plusargs'] += 1
        task_yaml = f"""# CVDP 轉錄題(鐵則 3;tools/make_cvdp_taskpack.sh 產生)— 來源 {tid}
# 授權:dataset 非代碼 CC BY 4.0 / TB 代碼 Apache-2.0(見 NOTICE.md);
# reference 官方抽空,評分 = cocotb TB pass/fail(results.xml 機判,seed 固定)。
task: {tid}
bench: cvdp
profile: core
budget:
  seconds: 300
verifiers:
  - name: cocotb2
    tb: private/tb
    top: {top}
    dut: solution/*.sv
    expect: "^PASS tests="{extra_lines}
validity:
  - glob: solution/*.sv
hidden:
"""
        task_yaml += ''.join('  - %s\n' % h for h in hidden)
        with open(os.path.join(d, 'task.yaml'), 'w') as f:
            f.write(task_yaml)
        notice = f"""# NOTICE(attribution)

- 來源:NVIDIA CVDP benchmark dataset(v1.1.0),問題 `{tid}`
  (categories: {','.join(r['categories'])})
- dataset: https://huggingface.co/datasets/nvidia/cvdp-benchmark-dataset
- 授權:題目文字 = CC BY 4.0;testbench/harness 代碼 = Apache-2.0
  (vendor/src/cvdp-fixture/LICENSE、NOTICE 為上游全文快取)
- 轉錄:tools/make_cvdp_taskpack.sh(鐵則 3 決定性轉錄;reference 不入 repo)
"""
        with open(os.path.join(d, 'NOTICE.md'), 'w') as f:
            f.write(notice)
        stats['taken'] += 1

print('CVDP 轉錄統計:', json.dumps(stats, ensure_ascii=False))
PYEOF

echo "taskpacks:"
ls "$PACK" | wc -l
