#!/usr/bin/env python3
# rvasm — R0 RV32I/RV32E 組譯器(D1;純 stdlib,離線)。
# 定位:GCC cross(D3)前的最小組譯路徑 — 讓 SERV(RV32E)/ Ibex(RV32IMC,
# 跑 RV32I 程式)能執行組合語言程式,不需 binutils/GCC。
#
# 支援:
#   - RV32I 全指令(+Zicsr、fence/fence.i/ecall/ebreak);--rv32e 收緊暫存器 x0-x15
#   - 偽指令:nop/li/la/mv/not/neg/seqz/snez/sltz/j/jal/jr/jalr/ret/call/tail/
#     beqz/bnez/blez/bgez/bltz/bgtz/bgt/ble/bgtu/bleu/csrr/csrw/csrs/csrc
#   - 指示詞:.org/.word/.half/.byte/.space/.zero(可帶 fill)/.ascii/.asciz/
#     .align(2^n)/.equ/.set/.globl(忽略)/.text/.data(平坦單一空間,標記性接受)
#   - 運算式:數字(0x/0b/dec)、符號(標籤/.equ 常數)、sym±n、%hi()/lo()
#     branch/jal 的數字運算元 = 相對偏移、符號 = 絕對位址(GAS 慣例)
# 輸出:
#   - hex(預設):Verilog $readmemh 相容 — 每行一個 8 位 hex word;
#     位址斷點(.org 跳躍)插 @hh 行(單位 = word index);起址 ≠ 0 時首行補 @。
#     子字資料(.byte/.half/.ascii)攤進所屬 word,缺 byte 補 0。
#   - bin:原始位元組(little-endian;洞補 0;一律從 0 舖到 max_end)
# 兩趟:pass1 定址(指令 4B、.word 4B、.half 2B、.byte 1B、.ascii=len、
# .align/.org/.space 計 padding)並綁標籤;pass2 解符號後編碼。
# 錯誤:file:line 訊息、stderr、任何錯誤 = exit 1、不產出檔案。
# 限制(R0):字串內不可含 '#'(一律視為註解頭);無 numeric local labels(1f/1b)、
# 無 ELF、無 section/linker 語意(單一平坦位址空間)。
# 金值驗證:tests/rvasm/(enc-base = 逐格式手推 spec 值;serv_run = 真跑 SERV RTL)。
import argparse
import re
import sys

# --- 暫存器(ABI + 數字;rv32e 模式擋 x16+)-----------------------------------
_ABI = {}
for _i in range(32):
    _ABI['x%d' % _i] = _i
for _n, _r in enumerate(
        'zero ra sp gp tp t0 t1 t2 s0 s1 a0 a1 a2 a3 a4 a5 a6 a7 '
        's2 s3 s4 s5 s6 s7 s8 s9 s10 s11 t3 t4 t5 t6'.split()):
    _ABI[_r] = _n
_ABI['fp'] = 8  # s0 別名

# --- 指令表 ------------------------------------------------------------------
R_TYPE = {'add': (0, 0x00), 'sub': (0, 0x20), 'sll': (1, 0x00), 'slt': (2, 0x00),
          'sltu': (3, 0x00), 'xor': (4, 0x00), 'srl': (5, 0x00), 'sra': (5, 0x20),
          'or': (6, 0x00), 'and': (7, 0x00)}                     # op=0x33 <f3,funct7>
I_TYPE = {'addi': 0, 'slti': 2, 'sltiu': 3, 'xori': 4, 'ori': 6, 'andi': 7}  # op=0x13
SHIFT_I = {'slli': (1, 0x00), 'srli': (5, 0x00), 'srai': (5, 0x20)}          # op=0x13
LOADS = {'lb': 0, 'lh': 1, 'lw': 2, 'lbu': 4, 'lhu': 5}          # op=0x03
STORES = {'sb': 0, 'sh': 1, 'sw': 2}                              # op=0x23
BRANCH = {'beq': 0, 'bne': 1, 'blt': 4, 'bge': 5, 'bltu': 6, 'bgeu': 7}  # op=0x63
CSR = {'csrrw': 1, 'csrrs': 2, 'csrrc': 3,
       'csrrwi': 5, 'csrrsi': 6, 'csrrci': 7}                    # op=0x73
# z-偽指令:<真指令, rs1 是否 = 輸入暫存器, rs2 是否 = 輸入暫存器>
Z_FORM = {'beqz': ('beq', 1, 0), 'bnez': ('bne', 1, 0),
          'blez': ('bge', 0, 1), 'bgez': ('bge', 1, 0),
          'bltz': ('blt', 1, 0), 'bgtz': ('blt', 0, 1)}
REV_FORM = {'bgt': 'blt', 'ble': 'bge', 'bgtu': 'bltu', 'bleu': 'bgeu'}
FENCE, FENCE_I = 0x0FF0000F, 0x0001000F
ECALL, EBREAK, RET = 0x00000073, 0x00100073, 0x00008067  # ret = jalr x0,x1,0

NUM_RE = r'[+-]?(?:0[xX][0-9a-fA-F]+|0[bB][01]+|\d+)'
LABEL_RE = re.compile(r'^([A-Za-z_.$][A-Za-z0-9_.$]*)\s*:')
DIRECTIVE_RE = re.compile(r'\.([A-Za-z_.][A-Za-z0-9_.]*)\s*(.*)$', re.S)


class AsmError(Exception):
    """單點組譯錯誤(訊息含 line N;main 加檔名)。"""


def parse_reg(tok, ln, rv32e):
    r = _ABI.get(tok.strip().lower())
    if r is None:
        raise AsmError('line %d: 非法暫存器「%s」' % (ln, tok))
    if rv32e and r > 15:
        raise AsmError('line %d: rv32e 只有 x0-x15,收到「%s」(x%d)' % (ln, tok, r))
    return r


def parse_int(tok, ln):
    tok = tok.strip()
    if not re.fullmatch(NUM_RE, tok):
        raise AsmError('line %d: 非法數字「%s」' % (ln, tok))
    return int(tok, 0)


def sign_ext(v, bits):
    return v - (1 << bits) if v & (1 << (bits - 1)) else v


class Expr:
    """pass2 求值:kind = num(純數字)/ sym / hi / lo。"""

    def __init__(self, kind, sym=None, off=0):
        self.kind, self.sym, self.off = kind, sym, off

    def eval(self, symbols, pc, ln):
        base = 0
        if self.sym is not None:
            base = symbols.get(self.sym)
            if base is None:
                raise AsmError('line %d: 未定義符號「%s」' % (ln, self.sym))
        v = base + self.off
        if self.kind == 'hi':
            return (((v - sign_ext(v & 0xFFF, 12)) >> 12) & 0xFFFFF)
        if self.kind == 'lo':
            return sign_ext(v & 0xFFF, 12)
        return v


def parse_expr(tok, ln):
    """數字 | 符號 | 符號±數字 | %hi(expr) / %lo(expr) → Expr。"""
    tok = tok.strip()
    m = re.fullmatch(r'%(hi|lo)\s*\(\s*(.+?)\s*\)', tok)
    if m:
        sym, off = _sym_off(m.group(2), ln)
        return Expr(m.group(1), sym, off)
    if re.fullmatch(NUM_RE, tok):
        return Expr('num', None, parse_int(tok, ln))
    sym, off = _sym_off(tok, ln)
    return Expr('sym', sym, off)


def _sym_off(tok, ln):
    m = re.fullmatch(r'([A-Za-z_.$][A-Za-z0-9_.$]*)\s*(?:([+-])\s*(?:'
                     r'0[xX][0-9a-fA-F]+|0[bB][01]+|\d+))?', tok)
    if not m:
        raise AsmError('line %d: 非法符號運算式「%s」' % (ln, tok))
    off = 0
    if m.group(2):
        mm = re.search(r'([+-]?)\s*((?:0[xX][0-9a-fA-F]+|0[bB][01]+|\d+))\s*$', tok)
        off = int(mm.group(2), 0)
        if mm.group(1) == '-':
            off = -off
    return m.group(1), off


def split_ops(text, ln):
    """以逗號切運算元;括號內與引號內不切。空字串 → []。"""
    if not text.strip():
        return []
    if '"' in text:
        parts, cur, inq, esc = [], [], False, False
        for ch in text:
            if esc:
                cur.append(ch); esc = False
            elif ch == '\\' and inq:
                cur.append(ch); esc = True
            elif ch == '"':
                inq = not inq; cur.append(ch)
            elif ch == ',' and not inq:
                parts.append(''.join(cur)); cur = []
            else:
                cur.append(ch)
        parts.append(''.join(cur))
    else:
        parts, cur, depth = [], [], 0
        for ch in text:
            if ch == '(':
                depth += 1
            elif ch == ')':
                depth -= 1
                if depth < 0:
                    raise AsmError('line %d: 不成對的「)」' % ln)
            if ch == ',' and depth == 0:
                parts.append(''.join(cur)); cur = []
            else:
                cur.append(ch)
        parts.append(''.join(cur))
    return [p.strip() for p in parts]


def split_mem(tok, ln):
    """imm(reg) → (imm 字串, reg 字串)。"""
    m = re.fullmatch(r'(.+?)\s*\(\s*([A-Za-z0-9]+)\s*\)', tok.strip())
    if not m:
        raise AsmError('line %d: 需要 imm(reg) 形式,收到「%s」' % (ln, tok))
    return m.group(1), m.group(2)


def _is_pure_num(tok):
    return bool(re.fullmatch(NUM_RE, tok.strip()))


def _unquote(tok, ln):
    m = re.match(r'\s*"(.*)"\s*$', tok, re.S)
    if not m:
        raise AsmError('line %d: 引號字串格式錯誤' % ln)
    table = {'n': '\n', 't': '\t', 'r': '\r', '0': '\0', '"': '"', '\\': '\\'}
    out, esc = [], False
    for ch in m.group(1):
        if esc:
            if ch not in table:
                raise AsmError('line %d: 不支援的跳脫「\\%s」' % (ln, ch))
            out.append(table[ch]); esc = False
        elif ch == '\\':
            esc = True
        else:
            out.append(ch)
    if esc:
        raise AsmError('line %d: 字串以 \\ 結尾' % ln)
    return ''.join(out)


# --- 組譯器 ------------------------------------------------------------------
class Assembler:
    def __init__(self, rv32e=False):
        self.rv32e = rv32e
        self.symbols = {}   # pass1:標籤/.equ → 位址/值
        self.items = []     # (kind, addr, payload, lineno)
        self.addr = 0

    # ---- pass1:定址與標籤 ----
    def pass1(self, text):
        for ln, raw in enumerate(text.splitlines(), 1):
            line = raw.split('#', 1)[0].strip()   # 註解:字串內 # 不支援(R0)
            if not line:
                continue
            while True:
                m = LABEL_RE.match(line)
                if not m:
                    break
                self._define(m.group(1), self.addr, ln)
                line = line[m.end():].strip()
            if not line:
                continue
            if line.startswith('.'):
                self._directive(line, ln)
            else:
                parts = line.split(None, 1)
                ops = [parts[0]] + split_ops(parts[1] if len(parts) > 1 else '', ln)
                self.items.append(('insn', self.addr, ops, ln))
                self.addr += self._insn_size(ops, ln)
        return self.items

    def _insn_size(self, ops, ln):
        """pass1 位址預算:多 word 展開(li 大常數/符號、call/tail = 8B),
        其餘 4B。li/la 對「符號或數字運算式」恆視為 2 條(lui+addi,lo=0 也照加)
        — 大小必須在 pass1 可判定(符號值此時未知),encode 端與此一致。"""
        mn = ops[0].lower()
        if mn in ('call', 'tail'):
            return 8
        if mn in ('li', 'la'):
            if len(ops) != 3:
                raise AsmError('line %d: %s 需要 2 個運算元' % (ln, mn))
            if not _is_pure_num(ops[2]):
                return 8
            v = parse_int(ops[2], ln)
            return 4 if -2048 <= v <= 2047 else 8
        return 4

    def _define(self, name, value, ln):
        if name in self.symbols:
            raise AsmError('line %d: 重複定義符號「%s」' % (ln, name))
        self.symbols[name] = value

    def _directive(self, line, ln):
        m = DIRECTIVE_RE.match(line)
        if not m:
            raise AsmError('line %d: 指示詞格式錯誤「%s」' % (ln, line))
        name, rest = m.group(1), m.group(2).strip()
        ev = lambda t: parse_expr(t, ln).eval(self.symbols, self.addr, ln)
        if name in ('text', 'data', 'globl', 'global'):
            return  # 平坦單一空間;globl 僅標記性接受(R0 無 linker)
        if name == 'org':
            self.addr = ev(rest)
            if self.addr % 4:
                raise AsmError('line %d: .org 位址未 4 對齊:0x%x' % (ln, self.addr))
        elif name in ('equ', 'set'):
            kv = rest.split(',', 1)
            if len(kv) != 2:
                raise AsmError('line %d: .%s 需要「name, expr」' % (ln, name))
            self._define(kv[0].strip(), ev(kv[1]), ln)
        elif name == 'align':
            n = parse_int(rest, ln)
            if not 0 <= n <= 12:
                raise AsmError('line %d: .align 次方不合理:%s' % (ln, rest))
            step = 1 << n
            self.addr = (self.addr + step - 1) // step * step
        elif name in ('word', 'half', 'byte'):
            size = {'word': 4, 'half': 2, 'byte': 1}[name]
            for t in split_ops(rest, ln):
                self.items.append(('data', self.addr, (size, t, ln), ln))
                self.addr += size
        elif name in ('space', 'zero'):
            vals = rest.split(',')
            n = parse_int(vals[0], ln)
            fill = parse_int(vals[1], ln) & 0xFF if len(vals) > 1 and vals[1].strip() else 0
            self.items.append(('space', self.addr, (n, fill), ln))
            self.addr += n
        elif name in ('ascii', 'asciz'):
            if '"' not in rest:
                raise AsmError('line %d: .%s 需要帶引號字串' % (ln, name))
            s = _unquote(rest, ln)
            if name == 'asciz':
                s += '\0'
            self.items.append(('bytes', self.addr, s, ln))
            self.addr += len(s)
        else:
            raise AsmError('line %d: 不支援的指示詞「.%s」' % (ln, name))

    # ---- pass2:解符號、編碼 ----
    def pass2(self):
        out = []  # (addr, bytes)
        for kind, addr, payload, ln in self.items:
            if kind == 'space':
                n, fill = payload
                out.append((addr, bytes([fill]) * n))
            elif kind == 'bytes':
                out.append((addr, payload.encode('latin-1')))
            elif kind == 'data':
                size, expr, dln = payload
                v = parse_expr(expr, dln).eval(self.symbols, addr, dln)
                out.append((addr, (v & ((1 << (size * 8)) - 1)).to_bytes(size, 'little')))
            else:
                for w in self.encode(addr, payload, ln):
                    out.append((addr, w.to_bytes(4, 'little')))
                    addr += 4
        return out

    # ---- 指令編碼(含偽指令展開)----
    def encode(self, pc, ops, ln):
        mn = ops[0].lower()
        a = ops[1:]
        n = len(a)
        E = lambda t: parse_expr(t, ln).eval(self.symbols, pc, ln)
        R = lambda t: parse_reg(t, ln, self.rv32e)

        def imm12(v, what):
            if not -2048 <= v <= 2047:
                raise AsmError('line %d: %s 立即值超出 12-bit 有號範圍:%d' % (ln, what, v))
            return v & 0xFFF

        # --- 偽指令(單一/固定展開)---
        if mn == 'nop':
            return [0x00000013]
        if mn == 'ret':
            return [RET]
        if mn in ('ecall', 'ebreak', 'fence', 'fence.i'):
            return [{'ecall': ECALL, 'ebreak': EBREAK,
                     'fence': FENCE, 'fence.i': FENCE_I}[mn]]
        if mn == 'li' or mn == 'la':   # 平坦模型:la = li(sym 位址)
            if n != 2:
                raise AsmError('line %d: %s 需要 2 個運算元' % (ln, mn))
            rd = R(a[0])
            if _is_pure_num(a[1]):
                v = parse_int(a[1], ln)
                if -2048 <= v <= 2047:
                    return [(imm12(v, mn) << 20) | (rd << 7) | 0x13]
            v = E(a[1])
            lo = sign_ext(v & 0xFFF, 12)
            hi = (v - lo) >> 12
            # 恆 2 條(與 pass1 _insn_size 一致);lo=0 照加 = addi rd,rd,0
            return [((hi & 0xFFFFF) << 12) | (rd << 7) | 0x37,
                    (imm12(lo, mn) << 20) | (rd << 15) | (rd << 7) | 0x13]
        if mn == 'mv':
            return [(R(a[1]) << 15) | (R(a[0]) << 7) | 0x13]
        if mn == 'not':
            return [(0xFFF << 20) | (R(a[1]) << 15) | (4 << 12) | (R(a[0]) << 7) | 0x13]
        if mn == 'neg':   # sub rd, x0, rs
            return [(0x20 << 25) | (R(a[1]) << 20) | (R(a[0]) << 7) | 0x33]
        if mn == 'seqz':  # sltiu rd, rs, 1
            return [(1 << 20) | (R(a[1]) << 15) | (3 << 12) | (R(a[0]) << 7) | 0x13]
        if mn == 'snez':  # sltu rd, x0, rs
            return [(R(a[1]) << 20) | (3 << 12) | (R(a[0]) << 7) | 0x33]
        if mn == 'sltz':  # slt rd, rs, x0
            return [(R(a[1]) << 15) | (2 << 12) | (R(a[0]) << 7) | 0x33]
        if mn == 'j':
            return self._jal(pc, 0, a[0], ln)
        if mn == 'tail':  # jal x6, label
            return self._jal(pc, 6, a[0], ln)
        if mn == 'jal' and n == 1:    # jal label(rd = ra)
            return self._jal(pc, 1, a[0], ln)
        if mn == 'call':
            return self._call_tail(pc, 1, a[0], ln)
        if mn in Z_FORM:
            zmn, u1, u2 = Z_FORM[mn]
            rs1 = R(a[0]) if u1 else 0
            rs2 = R(a[0]) if u2 else 0
            return self._branch(pc, zmn, rs1, rs2, a[1], ln)
        if mn in REV_FORM:   # bgt rs,rt,l → blt rt,rs
            return self._branch(pc, REV_FORM[mn], R(a[1]), R(a[0]), a[2], ln)
        if mn == 'csrr':  # csrrs rd, csr, x0
            return [(E(a[1]) << 20) | (2 << 12) | (R(a[0]) << 7) | 0x73]
        if mn in ('csrw', 'csrs', 'csrc'):   # csrr<x> x0, csr, rs(運算元:csr, rs)
            f3 = {'csrw': 1, 'csrs': 2, 'csrc': 3}[mn]
            return [(E(a[0]) << 20) | (R(a[1]) << 15) | (f3 << 12) | 0x73]

        # --- 真指令 ---
        if mn in R_TYPE:
            if n != 3:
                raise AsmError('line %d: %s 需要 rd, rs1, rs2' % (ln, mn))
            f3, f7 = R_TYPE[mn]
            return [(f7 << 25) | (R(a[2]) << 20) | (R(a[1]) << 15) | (f3 << 12)
                    | (R(a[0]) << 7) | 0x33]
        if mn in I_TYPE:
            if n != 3 or '(' in a[1]:
                raise AsmError('line %d: %s 需要 rd, rs1, imm' % (ln, mn))
            return [(imm12(E(a[2]), mn) << 20) | (R(a[1]) << 15)
                    | (I_TYPE[mn] << 12) | (R(a[0]) << 7) | 0x13]
        if mn in SHIFT_I:
            if n != 3:
                raise AsmError('line %d: %s 需要 rd, rs1, shamt' % (ln, mn))
            f3, f7 = SHIFT_I[mn]
            v = E(a[2])
            if not 0 <= v <= 31:
                raise AsmError('line %d: %s shamt 超出 0-31:%d' % (ln, mn, v))
            return [(f7 << 25) | (v << 20) | (R(a[1]) << 15) | (f3 << 12)
                    | (R(a[0]) << 7) | 0x13]
        if mn in LOADS:
            if n != 2:
                raise AsmError('line %d: %s 需要 rd, imm(rs1)' % (ln, mn))
            off, reg = split_mem(a[1], ln)
            return [(imm12(E(off), mn) << 20) | (R(reg) << 15)
                    | (LOADS[mn] << 12) | (R(a[0]) << 7) | 0x03]
        if mn in STORES:
            if n != 2:
                raise AsmError('line %d: %s 需要 rs2, imm(rs1)' % (ln, mn))
            off, reg = split_mem(a[1], ln)
            v = imm12(E(off), mn)
            return [((v >> 5) << 25) | (R(a[0]) << 20) | (R(reg) << 15)
                    | (STORES[mn] << 12) | ((v & 0x1F) << 7) | 0x23]
        if mn in BRANCH:
            if n != 3:
                raise AsmError('line %d: %s 需要 rs1, rs2, target' % (ln, mn))
            return self._branch(pc, mn, R(a[0]), R(a[1]), a[2], ln)
        if mn in ('lui', 'auipc'):
            op = 0x37 if mn == 'lui' else 0x17
            v = E(a[1])
            if not 0 <= v <= 0xFFFFF:
                raise AsmError('line %d: %s 需要 20-bit 值(0-0xFFFFF):%d' % (ln, mn, v))
            return [(v << 12) | (R(a[0]) << 7) | op]
        if mn == 'jal':
            if n != 2:
                raise AsmError('line %d: jal 需要 rd, target' % ln)
            return self._jal(pc, R(a[0]), a[1], ln)
        if mn == 'jalr':
            if n == 1:   # jalr rs / jalr imm(rs)
                if '(' in a[0]:
                    off, reg = split_mem(a[0], ln)
                    rs1, v = R(reg), E(off)
                else:
                    rs1, v = R(a[0]), 0
                return [(imm12(v, 'jalr') << 20) | (rs1 << 15) | (1 << 7) | 0x67]
            if n == 2:   # jalr rd, imm(rs1)
                off, reg = split_mem(a[1], ln)
                return [(imm12(E(off), 'jalr') << 20) | (R(reg) << 15)
                        | (R(a[0]) << 7) | 0x67]
            return [(imm12(E(a[2]), 'jalr') << 20) | (R(a[1]) << 15)
                    | (R(a[0]) << 7) | 0x67]
        if mn == 'jr':
            if '(' in a[0]:
                off, reg = split_mem(a[0], ln)
                rs1, v = R(reg), E(off)
            else:
                rs1, v = R(a[0]), 0
            return [(imm12(v, 'jr') << 20) | (rs1 << 15) | 0x67]
        if mn in CSR:
            f3 = CSR[mn]
            if f3 < 4:   # csrrw/csrrs/csrrc rd, csr, rs
                return [(E(a[1]) << 20) | (R(a[2]) << 15) | (f3 << 12)
                        | (R(a[0]) << 7) | 0x73]
            # csrrwi/csrrsi/csrrci rd, csr, zimm
            return [(E(a[1]) << 20) | ((parse_int(a[2], ln) & 0x1F) << 15)
                    | (f3 << 12) | (R(a[0]) << 7) | 0x73]
        raise AsmError('line %d: 未知指令「%s」' % (ln, mn))

    def _target_off(self, pc, tgt, ln, what):
        """符號 = 絕對位址、數字 = 相對偏移(GAS 慣例)→ 帶符號偏移。"""
        off = parse_expr(tgt, ln).eval(self.symbols, pc, ln)
        if not _is_pure_num(tgt):
            off -= pc
        if off % 2:
            raise AsmError('line %d: %s 偏移未半字對齊:%d' % (ln, what, off))
        return off

    def _branch(self, pc, mn, rs1, rs2, tgt, ln):
        off = self._target_off(pc, tgt, ln, 'branch')
        if not -4096 <= off <= 4094:
            raise AsmError('line %d: branch 偏移超出 ±4KiB:%d' % (ln, off))
        imm13 = off & 0x1FFF
        hi = (imm13 >> 5) & 0x7F                                  # imm[10:5] → [30:25]
        lo = (((imm13 >> 1) & 0xF) << 1) | ((imm13 >> 11) & 1)    # imm[4:1]|imm[11] → [11:7]
        w31 = (imm13 >> 12) & 1                                   # imm[12] → [31]
        return [(w31 << 31) | (hi << 25) | (rs2 << 20) | (rs1 << 15)
                | (BRANCH[mn] << 12) | (lo << 7) | 0x63]

    def _jal(self, pc, rd, tgt, ln):
        off = self._target_off(pc, tgt, ln, 'jal')
        if not -(1 << 20) <= off <= (1 << 20) - 2:
            raise AsmError('line %d: jal 偏移超出 ±1MiB:%d' % (ln, off))
        imm = off & 0x1FFFFF
        w = (((imm >> 20) & 1) << 31) | (((imm >> 1) & 0x3FF) << 21) \
            | (((imm >> 11) & 1) << 20) | (((imm >> 12) & 0xFF) << 12)
        return [w | (rd << 7) | 0x6F]

    def _call_tail(self, pc, rd, tgt, ln):
        # call sym → auipc rd,%hi(delta);jalr rd,%lo(delta)(rd);delta = sym - pc
        base = self.symbols.get(tgt.strip())
        if base is None:
            raise AsmError('line %d: 未定義符號「%s」' % (ln, tgt))
        delta = base - pc
        h = (delta + 0x800) >> 12
        l = delta - (h << 12)
        return [((h & 0xFFFFF) << 12) | (rd << 7) | 0x17,
                ((l & 0xFFF) << 20) | (rd << 15) | (rd << 7) | 0x67]


# --- 輸出 --------------------------------------------------------------------
def emit_hex(words):
    """$readmemh 相容。子字資料攤進所屬 word(缺 byte 補 0);斷點插 @word-index。"""
    bmap = {}
    for addr, b in words:
        for i, byte in enumerate(b):
            bmap[addr + i] = byte
    if not bmap:
        return ''
    addrs = sorted(bmap)
    runs, start, prev = [], addrs[0], addrs[0]
    for a in addrs[1:]:
        if a == prev + 1:
            prev = a
            continue
        runs.append((start, prev))
        start = prev = a
    runs.append((start, prev))
    lines, wnext = [], None
    for s, e in runs:
        for w in range(s // 4, e // 4 + 1):
            if wnext != w:
                lines.append('@%x' % w)
            val = 0
            for i in range(4):
                val |= bmap.get(w * 4 + i, 0) << (i * 8)
            lines.append('%08x' % val)
            wnext = w + 1
    return '\n'.join(lines) + '\n'


def emit_bin(words):
    buf = bytearray()
    for addr, b in words:
        end = addr + len(b)
        if end > len(buf):
            buf.extend(b'\0' * (end - len(buf)))
        buf[addr:end] = b
    return bytes(buf)


def main(argv=None):
    ap = argparse.ArgumentParser(
        description='R0 RV32I/E 組譯器 → $readmemh hex / raw bin(離線,純 stdlib)')
    ap.add_argument('input', help='組合語言源檔')
    ap.add_argument('-o', '--output', required=True, help='輸出檔')
    ap.add_argument('--format', choices=['hex', 'bin'], default='hex')
    ap.add_argument('--rv32e', action='store_true',
                    help='RV32E:暫存器限縮 x0-x15(SERV)')
    args = ap.parse_args(argv)

    try:
        with open(args.input, 'r') as f:
            text = f.read()
    except OSError as e:
        print('rvasm: 無法讀取 %s:%s' % (args.input, e), file=sys.stderr)
        return 1

    asm = Assembler(rv32e=args.rv32e)
    try:
        asm.pass1(text)
        chunks = asm.pass2()
    except AsmError as e:
        print('rvasm: %s:%s' % (args.input, e), file=sys.stderr)
        return 1

    if args.format == 'hex':
        with open(args.output, 'w') as f:
            f.write(emit_hex(chunks))
    else:
        with open(args.output, 'wb') as f:
            f.write(emit_bin(chunks))
    return 0


if __name__ == '__main__':
    sys.exit(main())
