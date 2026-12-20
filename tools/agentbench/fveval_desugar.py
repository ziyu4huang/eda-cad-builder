#!/usr/bin/env python3
# fveval_desugar.py — FVEval PEC 的共用斷言解析/降級層(轉錄器與 verifier 共用)。
#
# 上游 FVEval(NVlabs,Apache-2.0)的評分 = Jasper Property Equivalence Check
# (tool_scripts/pec/pec.tcle,加密 app)。本 repo 的替代機判 = 在同一 testbench 上
# 檢查「agent 斷言 A ⇔ 參考斷言 R」(兩方向蘊含),編碼成 yosys/sby 可證的
# immediate assertion。可表達的文法(支援片段,超出一律 fail-closed):
#
#   assert [label:] property (@(posedge clk) [disable iff (D)] BODY);
#
# BODY 降級為「單時鐘週期布林述詞」:
#   - 純布林運算式(現值)                    -> 原樣
#   - X |-> Y(同週期蘊含)                   -> !(X) || (Y)
#   - X |=> Y(次週期蘊含)                   -> !($past(X)) || (Y)
#   - $rose/$fell/$stable(x)                 -> 以 $past(x) 改寫
# 含 ## / until / [*] / throughout / 殘留時序蘊含 / 巢狀 $past 者 = 不支援,
# 回 Unsupported(轉錄端 -> 拒收留痕;verifier 端 -> 判 FAIL,與官方「不等價」同向)。
#
# disable iff:agent 與 ref 的 disable 條件須逐字相同(不同 = 不同性質 -> FAIL);
# 相同條件 D 時,「disable iff D 下的等價」= 在非 D 週期上 P_A ⇔ P_R(精確)。
# 時間性述詞($past)的等價檢查以 mode prove(BMC+歸納)做無界證明;$past 的
# 歷史暫存器在 t=0 無值,SVA 語義下首週期嘗試不存在 -> 以 !$initstate 跳過首拍
# (探針 _builds/dispatch/fveval-probe 驗證正控/負控鑑別力)。

import re


class Unsupported(Exception):
    """斷言超出支援片段(reason 附在例外)。"""


def strip_whitespace(s):
    return ' '.join(s.split())


def _depth0_find(s, op):
    """回第一個 depth-0 的 op 位置;找不到回 None。"""
    depth = 0
    i = 0
    n = len(s)
    while i < n:
        c = s[i]
        if c == '(':
            depth += 1
        elif c == ')':
            depth -= 1
            if depth < 0:
                raise Unsupported('括號不平衡')
        elif depth == 0 and s.startswith(op, i):
            return i
        i += 1
    return None


def _strip_outer_parens(b):
    """全文被單層括號包住時剝掉(反覆);否則原樣。"""
    while True:
        b = b.strip()
        if not (b.startswith('(') and b.endswith(')')):
            return b
        depth = 0
        wrapped = True
        for i, c in enumerate(b):
            if c == '(':
                depth += 1
            elif c == ')':
                depth -= 1
                if depth == 0 and i != len(b) - 1:
                    wrapped = False
                    break
        if depth != 0:
            raise Unsupported('括號不平衡')
        if not wrapped:
            return b
        b = b[1:-1]


# 殘留(不得出現在降級後述詞)的時序構造
_RESIDUE = [
    (r'##', '序列延遲 ##'),
    (r'\b(s_)?until(_with)?\b', 'until 類時序算子'),
    (r'\[\*|\[\+|\[-', '序列重複 [*]/[+]'),
    (r'\bthroughout\b|\bwithin\b|\bintersect\b|\bfirst_match\b|\bmatched\b', '序列組合算子'),
    (r'\b(s_)?(always|eventually|nexttime)\b', 'LTL always/eventually/nexttime'),
    (r'\|->', '殘留同週期蘊含(巢狀時序)'),
    (r'\|=>', '殘留次週期蘊含(巢狀時序)'),
    (r'\$(rose|fell|stable)\s*\(', '巢狀 edge 系統函式'),
    (r'\bnow\b|\bended\b|\bstarted\b', '序列方法呼叫'),
]


def desugar_predicate(body):
    """把 property body 降級為單週期布林述詞(SystemVerilog 運算式字串)。"""
    b = _strip_outer_parens(strip_whitespace(body))
    pos = _depth0_find(b, '|=>')
    shift = pos is not None
    if pos is None:
        pos = _depth0_find(b, '|->')
    if pos is None:
        pred = b
    else:
        ant = strip_whitespace(_strip_outer_parens(b[:pos]))
        cons = strip_whitespace(b[pos + 3:])
        if not ant or not cons:
            raise Unsupported('蘊含算子缺運算元')
        if shift:
            pred = '(!($past(%s))) || (%s)' % (ant, cons)
        else:
            pred = '(!(%s)) || (%s)' % (ant, cons)
    pred = _desugar_edges(pred)
    for pat, why in _RESIDUE:
        if re.search(pat, pred):
            raise Unsupported(why)
    for m in re.finditer(r'\$[A-Za-z_]\w*\s*\(', pred):
        if not m.group(0).startswith('$past'):
            raise Unsupported('未支援的系統函式 %s' % m.group(0))
    for _, _, arg in _balanced_calls(pred, '$past'):
        args = []
        depth = 0
        cur = ''
        for c in arg:
            if c == ',' and depth == 0:
                args.append(cur)
                cur = ''
            else:
                if c == '(':
                    depth += 1
                elif c == ')':
                    depth -= 1
                cur += c
        args.append(cur)
        if len(args) > 2:
            raise Unsupported('$past 參數過多')
        if len(args) == 2 and args[1].strip() != '1':
            raise Unsupported('$past 期數僅接受 1')
        if '$past' in arg:
            raise Unsupported('巢狀 $past')
    # 終檢:述詞括號必須平衡(上游資料缺陷 / 剝括號殘留 -> fail-closed)
    depth = 0
    for c in pred:
        if c == '(':
            depth += 1
        elif c == ')':
            depth -= 1
            if depth < 0:
                raise Unsupported('括號不平衡(多餘閉括號)')
    if depth != 0:
        raise Unsupported('括號不平衡(缺 %d 個閉括號)' % depth)
    return pred


def _balanced_calls(s, name):
    """找出所有 name( ... ) 呼叫(括號平衡萃取);回 [(start, end, arg)]。
    end = 閉括號後一格;arg = 引數原文(多層巢狀原樣)。"""
    out = []
    for m in re.finditer(re.escape(name) + r'\s*\(', s):
        i = m.end()
        depth = 1
        while i < len(s) and depth > 0:
            if s[i] == '(':
                depth += 1
            elif s[i] == ')':
                depth -= 1
            i += 1
        if depth != 0:
            raise Unsupported('括號不平衡(%s)' % name)
        out.append((m.start(), i, s[m.end():i - 1]))
    return out


def _sub_calls(s, name, fn):
    """把 s 內所有 name(x) 呼叫以 fn(x) 的回傳字串取代(由後至前套用)。"""
    calls = _balanced_calls(s, name)
    for start, end, arg in reversed(calls):
        s = s[:start] + fn(arg) + s[end:]
    return s


def _desugar_edges(pred):
    """$rose(x) -> ((x) && !($past(x)));$fell(x) -> (!(x) && ($past(x)));
    $stable(x) -> ((x) == ($past(x)))。巢狀逐步降級;50 輪不收斂 = 放棄。"""
    for _ in range(50):
        before = pred
        pred = _sub_calls(pred, '$rose',
                          lambda x: '((%s) && !($past(%s)))' % (x, x))
        pred = _sub_calls(pred, '$fell',
                          lambda x: '(!( %s ) && ($past(%s)))' % (x, x))
        pred = _sub_calls(pred, '$stable',
                          lambda x: '((%s) == ($past(%s)))' % (x, x))
        pred = _sub_calls(pred, '$changed',
                          lambda x: '((%s) != ($past(%s)))' % (x, x))
        if pred == before:
            return pred
    raise Unsupported('$rose/$fell/$stable 降級不收斂')


def parse_assertion(text, expect_disable=None):
    """解析 assert property;回 dict(clk, disable, predicate)。
    expect_disable 非 None 時:agent 缺 disable 或條件不一致 = UNSUPPORTED
    (不同 disable 條件 = 不同性質,官方 PEC 亦不會判等價)。"""
    s = strip_whitespace(text)
    m = re.match(
        r'^(?:[A-Za-z_]\w*\s*:\s*)?assert\s+property\s*\(\s*@\s*\(\s*posedge\s+clk\s*\)\s*(.*)\)\s*;\s*$',
        s)
    if not m:
        raise Unsupported('斷言形態不合:須為單一 assert property (@(posedge clk) BODY); 語句')
    rest = m.group(1).strip()
    disable = None
    md = re.match(r'^disable\s+iff\s*\(\s*(.*?)\s*\)\s*(.*)$', rest)
    if md:
        disable = strip_whitespace(md.group(1))
        rest = md.group(2).strip()
    if expect_disable is not None:
        if disable is None:
            raise Unsupported('缺 disable iff(參考有,agent 沒有 = 不同性質)')
        if disable != strip_whitespace(expect_disable):
            raise Unsupported('disable iff 條件與參考不一致(%r vs %r)' % (disable, expect_disable))
    pred = desugar_predicate(rest)
    return {'clk': 'posedge clk', 'disable': disable, 'predicate': pred}


# ---------------------------------------------------------------- S0 單元自檢

def _selftest():
    cases = [
        # (輸入 body, 期望述詞;None = 應拒收)
        ('sig_A && sig_B', 'sig_A && sig_B'),
        ('(sig_A || sig_B) && !sig_C', '(sig_A || sig_B) && !sig_C'),
        ('a |-> b', '(!(a)) || (b)'),
        ('a |=> b', '(!($past(a))) || (b)'),
        ('(((sig_F && sig_H) || &sig_I) || sig_B)', '((sig_F && sig_H) || &sig_I) || sig_B'),
        ('cond |-> (x == y)', '(!(cond)) || ((x == y))'),
        ('$rose(req) |-> gnt', '(!(((req) && !($past(req))))) || (gnt)'),
        ('$stable(x) |-> y', '(!(((x) == ($past(x))))) || (y)'),
        ('$fell(vld)', '(!( vld ) && ($past(vld)))'),
        ('en |=> (count == $past(count) + 1)', '(!($past(en))) || ((count == $past(count) + 1))'),
        ('(a && b) |=> (c)', '(!($past(a && b))) || ((c))'),
        ('a ##1 b |-> c', None),
        ('a |=> b |-> c', None),
        ('x until y', None),
        ('a[*3] |-> b', None),
        ('$past(a, 2)', None),
        ('always (x) |-> y', None),
        ('s_eventually x', None),
        ('$onehot(a) |-> b', None),
        ('$changed(x) |-> y', '(!(((x) != ($past(x))))) || (y)'),
        ('$past(a[1])', '$past(a[1])'),  # 位元選擇在 $past 內 = 合法 SV,放行(yosys 為最終仲裁)
        ('a |-> (b |-> c)', None),
        ('(a |=> b))', None),  # 上游括號不平衡資料缺陷形態
    ]
    errs = []
    for body, want in cases:
        try:
            got = desugar_predicate(body)
        except Unsupported:
            if want is None:
                continue
            errs.append('body %r 應支援卻拒收' % body)
            continue
        if want is None:
            errs.append('body %r 應拒收卻得到 %r' % (body, got))
        elif got != want:
            errs.append('body %r:述詞 %r != 期望 %r' % (body, got, want))
    a = parse_assertion('assert property(@(posedge clk)\n\t(sig_A && sig_B)\n);')
    assert a == {'clk': 'posedge clk', 'disable': None, 'predicate': 'sig_A && sig_B'}, a
    a = parse_assertion(
        'asrt: assert property (@(posedge clk) disable iff (tb_reset)\n    (x !== 1\'b1)\n);',
        expect_disable='tb_reset')
    assert a['disable'] == 'tb_reset' and a['predicate'] == "x !== 1'b1", a
    for bad, why in [
        ('assert property (@(posedge clk) disable iff (foo) x);', 'disable 不一致'),
        ('assert property (@(posedge clk) x);', '缺 disable'),
        ('always @(posedge clk) x;', '形態不合'),
        ('assert property (@(posedge clk) a); assert property (@(posedge clk) b);', '多語句'),
    ]:
        try:
            parse_assertion(bad, expect_disable='tb_reset')
            errs.append('%s(%s)應拒收' % (bad, why))
        except Unsupported:
            pass
    a = parse_assertion(
        'assert property(@(posedge clk)\n\t(((sig_F && sig_H) || &sig_I) || sig_B)\n);')
    assert a['predicate'] == '((sig_F && sig_H) || &sig_I) || sig_B', a
    a = parse_assertion(
        "asrt: assert property (@(posedge clk) disable iff (tb_reset)\n"
        "    ((count_d1 === max) && !jump_vld_d1 && ((count <= min) || (count > max)) "
        "&& !tb_reset_1_cycle_pulse_shadow) !== 1'b1\n);",
        expect_disable='tb_reset')
    assert a['predicate'] == (
        "((count_d1 === max) && !jump_vld_d1 && ((count <= min) || (count > max)) "
        "&& !tb_reset_1_cycle_pulse_shadow) !== 1'b1"), a
    if errs:
        for e in errs:
            print('S0 FAIL:', e)
        raise SystemExit(1)
    print('S0 selftest: %d cases OK' % len(cases))


if __name__ == '__main__':
    _selftest()
