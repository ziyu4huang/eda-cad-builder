#!/usr/bin/env python3
"""orfs-tune verifier — 自造的 ORFS flow 調優題(sky130hd;依據 ORFS-Agent 的任務形態:
LLM 調 ORFS flow 參數以最佳化時序 / 面積)。

agent 契約:solution/config.mk 只准 `export KEY = VALUE` 行,KEY ∈ private/tune.json 的
knobs 白名單且 VALUE 在範圍內(逐行驗;白名單外 = FAIL invalid-config — SDC 不在交付面,
防「鬆綁時脈自肥」)。verifier = 上游設計 config + 题目 SDC(spec["sdc"],相對 taskpack)+
agent 覆寫(末行勝)→ WORK_HOME 隔離跑 `make finish` → 讀 6_report.json 的指標:

  ws     finish__timing__setup__ws        設置時序最差餘裕(ns;同一時脈週期下愈大愈好)
  tns    finish__timing__setup__tns
  area   Σ finish__design__instance__area__class:*(不含 fill_cell / cover;= 流程尾端
         `report_design_area` 的 Design area um^2;**不是** stdcell 總計 − fill 類 —
         fill 類別值不是分割的一部分,相減會得到假的 -15%)
  wl     detailedroute__route__wirelength(5_2_route.json)
  viol   所有 *__violations 的總和(繞線 DRC)

可行性閘:flow 完成 + viol == 0;目標(objective):
  slack  PASS ⇔ ws ≥ min_slack(絕對規格,不依賴「相對基線」→ 換機器不需重標)
  area   PASS ⇔ ws ≥ min_slack 且 area ≤ max_area(先滿足時序,再比面積)

成功行:PASS orfs-tune objective=<o> ws=<v> tns=<v> area=<v> wl=<v>(AB_METRIC 另寫 JSON)。
退出碼:0 = PASS、1 = FAIL、2 = HARNESS(工具鏈 / ORFS 佈局缺失、指標檔缺)。

呼叫:verifiers/orfs-tune.sh(參數由 ab.py 以 env 傳入;cwd = rundir)
  argv: <taskpack 目錄> <solution/config.mk>    env:AB_TOP / AB_LOG / AB_METRIC
  (task.yaml 以 tb 欄指 private/tune.json → AB_TB;殼由其目錄反推 taskpack)
"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

LINE = re.compile(r'^[ \t]*export[ \t]+([A-Za-z_][A-Za-z0-9_]*)[ \t]*=[ \t]*([-+0-9.eE]+)[ \t]*$')
ENV_KEYS = ('YOSYS_EXE', 'OPENROAD_EXE', 'OPENSTA_EXE', 'KLAYOUT_CMD', 'KLAYOUT_EXE', 'PDK_ROOT')


def say(tag, msg):
    print('%s orfs-tune %s' % (tag, msg))


def metric_out(path, obj):
    if not path:
        return
    try:
        with open(path, 'w', encoding='utf-8') as f:
            json.dump(obj, f, indent=1, sort_keys=True)
    except OSError as e:
        say('HARNESS', 'metric write failed: %s' % e)


def check_config(agent_cfg, knobs):
    """回傳 (overrides dict, 錯誤清單)。"""
    over, errs = {}, []
    with open(agent_cfg, encoding='utf-8') as f:
        for n, raw in enumerate(f, 1):
            line = raw.rstrip('\n')
            if not line.strip() or line.lstrip().startswith('#'):
                continue
            m = LINE.match(line)
            if not m:
                errs.append('line %d:只准 `export KEY = VALUE`:%s' % (n, line[:60]))
                continue
            k, v = m.group(1), float(m.group(2))
            if k not in knobs:
                errs.append('line %d:%s 不在白名單(可用:%s)' % (n, k, ', '.join(sorted(knobs))))
                continue
            lo, hi = knobs[k]
            if not (lo - 1e-9 <= v <= hi + 1e-9):
                errs.append('line %d:%s = %s 超出範圍 [%s, %s]' % (n, k, v, lo, hi))
                continue
            over[k] = m.group(2)
    return over, errs


def read_metrics(logdir):
    """指標:6_report.json(時序 / 面積)+ 5_2_route.json(繞線長 / 繞線違規)。"""
    with open(os.path.join(logdir, '6_report.json'), encoding='utf-8') as f:
        m = json.load(f)
    g = lambda k: float(m[k])
    route = {}
    rp = os.path.join(logdir, '5_2_route.json')
    if os.path.isfile(rp):
        with open(rp, encoding='utf-8') as f:
            route = json.load(f)
    viol = sum(v for d in (m, route) for k, v in d.items()
               if '__violations' in k and isinstance(v, (int, float)))
    wl = route.get('detailedroute__route__wirelength', m.get('finish__design__wirelength'))
    if wl is None:
        raise KeyError('繞線長指標缺(detailedroute__route__wirelength)')
    # 面積 = 非填充單元的各類面積和(stdcell 總計在某些配置下小於 fill_cell 類別值,不能相減)
    FILL = ('class:fill_cell', 'class:cover')
    area = sum(v for k, v in m.items()
               if k.startswith('finish__design__instance__area__class:') and not k.endswith(FILL))
    return {
        'ws': g('finish__timing__setup__ws'),
        'tns': g('finish__timing__setup__tns'),
        'area': area,
        'wl': float(wl),
        'viol': viol,
    }


def main():
    if len(sys.argv) != 3:
        say('HARNESS', 'usage: orfs_tune_verifier.py <taskpack> <solution/config.mk>')
        return 2
    tp, sol = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2])
    log = os.environ.get('AB_LOG') or ''
    top = os.environ.get('AB_TOP') or ''
    repo = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
    stage = os.path.join(repo, 'output', 'stage')
    flow = os.path.join(stage, 'share', 'orfs', 'flow')
    metric_path = os.environ.get('AB_METRIC') or None

    def out(tag, msg, metric=None, rc=None):
        say(tag, msg)
        if metric is not None:
            metric_out(metric_path, metric)
        if log:
            try:
                with open(log, 'a', encoding='utf-8') as f:
                    f.write('%s orfs-tune %s\n' % (tag, msg))
            except OSError:
                pass
        return rc

    try:
        with open(os.path.join(tp, 'private', 'tune.json'), encoding='utf-8') as f:
            spec = json.load(f)
    except (OSError, ValueError) as e:
        return out('HARNESS', 'private/tune.json 無法讀取:%s' % e, rc=2)
    if not os.path.isdir(flow):
        return out('HARNESS', 'ORFS flow 未佈入(share/orfs)— 跑 builder/orfs.sh', rc=2)
    design, platform = spec['design'], spec['platform']
    design_dir = os.path.join(flow, 'designs', platform, design)
    if not os.path.isfile(os.path.join(design_dir, 'config.mk')):
        return out('HARNESS', '缺設計 config:%s' % design_dir, rc=2)
    if not os.path.isfile(sol):
        return out('FAIL', 'solution/config.mk 不存在', rc=1)

    over, errs = check_config(sol, spec['knobs'])
    if errs:
        return out('FAIL', 'invalid-config(白名單外或格式不符):\n  ' + '\n  '.join(errs), rc=1)

    work = tempfile.mkdtemp(prefix='orfs-tune-')
    try:
        os.makedirs(os.path.join(work, 'design'))
        env = dict(os.environ)
        env['PATH'] = os.path.join(stage, 'bin') + os.pathsep + env.get('PATH', '')
        for k, rel in (('YOSYS_EXE', 'bin/yosys'), ('OPENROAD_EXE', 'bin/openroad'),
                       ('OPENSTA_EXE', 'bin/sta'), ('KLAYOUT_CMD', 'bin/klayout'),
                       ('KLAYOUT_EXE', 'bin/klayout'), ('PDK_ROOT', 'share/pdk')):
            env[k] = os.path.join(stage, rel)
        cfg = os.path.join(work, 'design', 'config.mk')
        sdc = os.path.join(tp, spec['sdc'])
        if not os.path.isfile(sdc):
            return out('HARNESS', '題目 SDC 缺:%s' % sdc, rc=2)
        with open(cfg, 'w', encoding='utf-8') as w, \
                open(os.path.join(design_dir, 'config.mk'), encoding='utf-8') as r:
            w.write('# assembled by orfs_tune_verifier.py:上游設計 config + 題目 SDC + agent 覆寫(末行勝)\n')
            w.write(r.read())
            w.write('\n# --- 題目時序約束(agent 不可改)---\n')
            w.write('export SDC_FILE = %s\n' % sdc)
            w.write('\n# --- agent overrides ---\n')
            for k in sorted(over):
                w.write('export %s = %s\n' % (k, over[k]))
        flow_log = os.path.join(work, 'flow.log')
        with open(flow_log, 'wb') as lf:
            rc = subprocess.call(['make', 'DESIGN_CONFIG=' + cfg, 'finish'], cwd=flow,
                                 env=dict(env, WORK_HOME=os.path.join(work, 'work')),
                                 stdout=lf, stderr=subprocess.STDOUT)
        logdir = os.path.join(work, 'work', 'logs', platform, design, 'base')
        rep = os.path.join(logdir, '6_report.json')
        if not os.path.isfile(rep):
            tail = ''
            try:
                with open(flow_log, 'rb') as lf:
                    tail = lf.read()[-1500:].decode('utf-8', 'replace')
            except OSError:
                pass
            if log:
                try:
                    with open(log, 'a', encoding='utf-8') as f:
                        f.write('\n--- flow.log 末段 ---\n' + tail + '\n')
                except OSError:
                    pass
            # make 成功卻沒有指標檔 = harness 問題;make 失敗 = agent 的配置讓 flow 跑不完
            tag = 'HARNESS' if rc == 0 else 'FAIL'
            return out(tag, 'flow-incomplete(make rc=%d;指標檔 %s)' % (rc, '缺' if rc == 0 else '未產生'),
                       {'objective': spec['objective'], 'flow_rc': rc}, 2 if rc == 0 else 1)
        try:
            m = read_metrics(logdir)
        except (KeyError, ValueError) as e:
            return out('HARNESS', '指標檔欄位缺:%s' % e, rc=2)
    finally:
        shutil.rmtree(work, ignore_errors=True)

    obj, lim = spec['objective'], spec['limits']
    base = 'objective=%s ws=%.3f tns=%.2f area=%.1f wl=%.0f viol=%d' % (
        obj, m['ws'], m['tns'], m['area'], m['wl'], m['viol'])
    metric = dict(m, objective=obj)
    if m['viol'] != 0:
        return out('FAIL', base + ' (繞線違規必須為 0)', metric, 1)
    if m['ws'] < lim['min_slack'] - 1e-9:
        return out('FAIL', base + ' (需 ws >= %s)' % lim['min_slack'], metric, 1)
    if obj == 'area' and m['area'] > lim['max_area'] + 1e-9:
        return out('FAIL', base + ' (需 area <= %s)' % lim['max_area'], metric, 1)
    return out('PASS', base, metric, 0)


if __name__ == '__main__':
    sys.exit(main())
