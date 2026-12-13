#!/usr/bin/env bash
# make_cvdp_taskpack.sh —(網路機)抓 CVDP dataset → 分層樣本 → 轉錄 committed
# taskpack。鐵則 3 慣例(同 make_asap7_pnr_fixture.sh):來源快取
# vendor/src/cvdp-fixture/(audit 對 *-fixture 免 MANIFEST),離線端零觸網;
# 成品(轉錄 taskpack)commit 進 repo。
# 用法:tools/make_cvdp_taskpack.sh [PER_BUCKET]   # 預設每 (cid,difficulty) 桶 2 題
# 選題 = 決定性:桶內按 id 排序取前 N 個通過過濾的題 — 同 cache 重跑必產同 pack。
# 過濾(v1 樣本面):nonagentic no_commercial、harness 有 cocotb TB(test_*.py)、
# 純 cocotb 評分(無 synth.py/lint.py/Dockerfile.synth = 不收綜合/lint 題型,
# 另立 verifier 再收)、reference 必為空(官方抽掉;非空 = 汙染,拒收)。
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

def env_vars(harness):
    env = {}
    txt = harness.get('src/.env', '')
    for line in txt.splitlines():
        if '=' in line:
            k, v = line.split('=', 1)
            env[k.strip()] = v.strip()
    return env

def runner_params(harness):
    """test_runner.py 的 parameter={...};bare 名回頭查 runner(<name>: int = <d>)預設。"""
    tr = harness.get('src/test_runner.py', '')
    m = re.search(r'parameter\s*=\s*\{([^}]*)\}', tr, re.S)
    if not m:
        return {}
    defaults = dict(re.findall(r'(\w+)\s*:\s*\w+\s*=\s*([\w.]+)', tr))
    params = {}
    for kv in m.group(1).split(','):
        if ':' not in kv:
            continue
        k, v = kv.split(':', 1)
        k, v = k.strip().strip('"\''), v.strip()
        if re.fullmatch(r'[\w.]+', v) and v in defaults:
            v = defaults[v]
        if re.fullmatch(r'-?\d+', v):
            params[k] = int(v)
        else:
            return {}   # 非整數參數面 = v1 樣本不收
    return params

stats = {'total': len(rows), 'no_tb': 0, 'extra_harness': 0, 'ref_leak': 0,
         'bad_params': 0, 'taken': 0, 'buckets': {}}
picks = {}
for r in rows:
    files = r['harness']['files']
    tb = [n for n in files if n.startswith('src/test_') and n.endswith('.py')]
    if not tb:
        stats['no_tb'] += 1
        continue
    if any(n.endswith(('synth.py', 'lint.py', 'Dockerfile.synth')) for n in files):
        stats['extra_harness'] += 1
        continue
    out = r.get('output') or {}
    if (out.get('response') or '').strip() or any(
            (v or '').strip() for v in (out.get('context') or {}).values()):
        stats['ref_leak'] += 1   # reference 非空 = 官方形態變了,拒收(汙染防線)
        continue
    if runner_params(files) is None or any(
            not isinstance(v, int) for v in runner_params(files).values()):
        stats['bad_params'] += 1
        continue
    cid, diff = r['categories'][0], r['categories'][1]
    picks.setdefault((cid, diff), []).append(r)

for bucket in sorted(picks):
    chosen = sorted(picks[bucket], key=lambda r: r['id'])[:per_bucket]
    stats['buckets']['%s/%s' % bucket] = len(chosen)
    for r in chosen:
        files = r['harness']['files']
        env = env_vars(files)
        top = env.get('TOPLEVEL')
        if not top:
            stats['bad_params'] += 1
            continue
        params = runner_params(files)
        tid = r['id']
        d = os.path.join(pack, tid)
        os.makedirs(os.path.join(d, 'public', 'src'), exist_ok=True)
        os.makedirs(os.path.join(d, 'private', 'tb'), exist_ok=True)
        # public:spec.md(題目聲明)+ context 檔(agent 的起點/參考檔)
        spec = ['%s' % r['input']['prompt'].strip(), '']
        ctx = r['input']['context']
        ctx = json.loads(ctx) if isinstance(ctx, str) else (ctx or {})
        if ctx:
            spec.append('## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)')
            for k in sorted(ctx):
                with open(os.path.join(d, 'public', 'src', os.path.basename(k)), 'w') as f:
                    f.write(ctx[k])
                spec.append('- `src/%s`' % os.path.basename(k))
            spec.append('')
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
                           if n.startswith('src/test_') and n.endswith('.py'))
        pa = re.search(r'cocotb\.plusargs\[\s*[\'"](\w+)[\'"]\s*\]', tb_all)
        vr = re.search(r'randint\(\s*(\d+)\s*,\s*(\d+)\s*\)',
                       files.get('src/test_runner.py', ''))
        extra_lines = ''
        if params_kv:
            extra_lines += '\n    params: %s' % params_kv
        if pa:
            extra_lines += '\n    plusargs: "%s %s %s"' % (
                pa.group(1), vr.group(1) if vr else '0',
                vr.group(2) if vr else '4294967295')
            stats['plusargs'] = stats.get('plusargs', 0) + 1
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
ls "$PACK"
