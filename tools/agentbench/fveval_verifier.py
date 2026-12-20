#!/usr/bin/env python3
# fveval_verifier.py — FVEval taskpack 的機判 verifier(PEC on yosys/sby)。
#
# 用法:fveval_verifier.py <taskpack_dir> <solution_file> [--work DIR] [--timeout SEC]
#
# 評分 = Property Equivalence Check:agent 斷言 A 與 private/ref.json 的參考述詞 R
# 在同一 testbench(組合環境、輸入自由)上,A ⊢ R 且 R ⊢ A 是否都成立。
# 編碼:TB 模組內 always @(posedge clk):
#   [disable 條件 d 跳過 | $past 需歷史 → !$initstate 跳過首拍]
#   pec_a_r: assert (d || !(P_A) || P_R)
#   pec_r_a: assert (d || !(P_R) || P_A)
# sby mode prove(BMC + 歸納)= 無界證明;兩方向都 proven = PASS。
#
# 與上游 Jasper PEC(加密 app pec.tcle)的語義對應:
#   - 支援片段(單週期述詞 / |-> / |=> / $past / $rose/$fell/$stable、共同 disable iff)
#     內 = 精確等價;超片斷 = 判 FAIL(與官方「不等價」同向;見 taskpack NOTICE)。
#
# 退出碼:0 = PASS;1 = FAIL(機判成立:不等價/不合契約);2 = harness-error。
# 輸出行契約:PASS/FAIL:/HARNESS 前綴(ab.py 分類依賴;AB_METRIC 有設時寫 JSON)。

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fveval_desugar import parse_assertion, Unsupported  # noqa: E402


def emit(verdict, msg, metric_path):
    tag = {'PASS': 'PASS', 'FAIL': 'FAIL:', 'HARNESS': 'HARNESS'}[verdict]
    line = '%s fveval-pec %s' % (tag, msg)
    print(line)
    if metric_path:
        try:
            with open(metric_path + '.tmp', 'w') as f:
                json.dump({'name': 'fveval-pec', 'verdict': verdict, 'detail': msg}, f)
            os.replace(metric_path + '.tmp', metric_path)
        except OSError as e:
            print('HARNESS fveval-pec metric write failed: %s' % e)
    return 0 if verdict == 'PASS' else (1 if verdict == 'FAIL' else 2)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('taskpack')
    ap.add_argument('solution')
    ap.add_argument('--work', default=None)
    ap.add_argument('--timeout', type=int, default=300)
    ap.add_argument('--keep', action='store_true')
    args = ap.parse_args()

    metric_path = os.environ.get('AB_METRIC') or None
    ref_path = os.path.join(args.taskpack, 'private', 'ref.json')
    tb_path = os.path.join(args.taskpack, 'private', 'task.sv')
    for p in (ref_path, tb_path, args.solution):
        if not os.path.isfile(p):
            return emit('HARNESS', 'missing file %s' % p, metric_path)
    try:
        with open(ref_path) as f:
            ref = json.load(f)
        with open(tb_path) as f:
            tb = f.read()
        with open(args.solution) as f:
            sol_text = f.read()
    except OSError as e:
        return emit('HARNESS', 'read failed: %s' % e, metric_path)

    # 解析 agent 斷言:僅接受單一語句;超片斷/契約不符 = FAIL(與官方不等價同向)
    try:
        sol = parse_assertion(sol_text, expect_disable=ref.get('disable'))
    except Unsupported as e:
        return emit('FAIL', 'solution not equivalent/unsupported: %s' % e, metric_path)
    if (sol.get('disable') or None) != (ref.get('disable') or None):
        return emit('FAIL', 'disable iff condition mismatch', metric_path)

    if sol['predicate'] == ref['predicate']:
        # 文字層相同 = 平凡等價;仍跑形式證明保持管線一致(也驗 TB 可解析)
        pass

    work = args.work or tempfile.mkdtemp(prefix='fveval-pec.')
    os.makedirs(work, exist_ok=True)
    try:
        sv = build_sv(tb, ref, sol)
        sv_path = os.path.join(work, 'pec.sv')
        with open(sv_path, 'w') as f:
            f.write(sv)
        with open(os.path.join(work, 'pec.sby'), 'w') as f:
            f.write(
                '[options]\nmode prove\ndepth 16\n\n'
                '[engines]\nsmtbmc z3\n\n'
                '[script]\nread_verilog -nolatches -formal -sv pec.sv\n'
                'prep -top %s\n\n[files]\npec.sv\n' % ref['top'])
        log_path = os.path.join(work, 'sby.log')
        env = dict(os.environ)
        try:
            with open(log_path, 'w') as logf:
                proc = subprocess.run(['sby', '-f', 'pec.sby'], cwd=work,
                                      stdout=logf, stderr=subprocess.STDOUT,
                                      timeout=args.timeout, env=env)
            rc = proc.returncode
        except subprocess.TimeoutExpired:
            return emit('FAIL', 'timeout: PEC proof exceeded %ds' % args.timeout, metric_path)
        except OSError as e:
            return emit('HARNESS', 'cannot run sby: %s' % e, metric_path)
        with open(log_path, errors='replace') as f:
            log = f.read()
        if 'Traceback' in log:
            return emit('HARNESS', 'sby traceback (see verifier run dir)', metric_path)
        if re.search(r'DONE \(ERROR', log) or rc == 16:
            return emit('HARNESS', 'sby infrastructure error rc=%d' % rc, metric_path)
        if rc == 0 and re.search(r'DONE \(PASS', log):
            return emit('PASS', 'full equivalence proven (both directions)', metric_path)
        if rc == 2 and re.search(r'DONE \(FAIL', log):
            failed = re.findall(r'failed assertion (\S+)', log)
            side = 'A->R' if 'pec_a_r' in ' '.join(failed) else 'R->A'
            return emit('FAIL', 'not equivalent (cex on %s)' % side, metric_path)
        return emit('HARNESS', 'unexpected sby rc=%d (see log)' % rc, metric_path)
    finally:
        if not args.keep and not args.work:
            shutil.rmtree(work, ignore_errors=True)


def build_sv(tb, ref, sol):
    """TB 模組內插入 PEC 述詞對。述詞含 $past(或 disable 有 tb_reset 條件)時,
    用 !$initstate 跳過首拍($past 首拍無歷史;SVA 首拍嘗試不存在)。"""
    m = re.search(r'\nendmodule', tb)
    if not m:
        raise RuntimeError('task.sv 無 endmodule')
    past_used = ('$past(' in ref['predicate']) or ('$past(' in sol['predicate'])
    guard = '  if (!$initstate) begin\n' if past_used else ''
    endg = '  end\n' if past_used else ''
    d = ref.get('disable')

    def _imp(x, y):
        t = '!(%s) || (%s)' % (x, y)
        return '(%s) || (%s)' % (d, t) if d else t

    body = (
        '\n// fveval PEC: A->R / R->A(inserted by fveval_verifier)\n'
        'always @(posedge clk) begin\n'
        + guard
        + '  pec_a_r: assert (%s);\n' % _imp(ref['predicate'], sol['predicate'])
        + '  pec_r_a: assert (%s);\n' % _imp(sol['predicate'], ref['predicate'])
        + endg
        + 'end\n')
    return tb[:m.start()] + body + tb[m.start():]


if __name__ == '__main__':
    raise SystemExit(main())
