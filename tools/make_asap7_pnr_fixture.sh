#!/usr/bin/env bash
# make_asap7_pnr_fixture.sh — 產生 OpenROAD P&R e2e 的 asap7 fixture(tests/pnr/)
#
# 與 vendor.sh 同契約:在 NETWORKED 機器上執行;來源檔落地 vendor/src/asap7-pnr-fixture/
# (skip-if-exists),trim 後的成品(gz)進 tests/pnr/ 並 commit — 離線建置/驗證不碰網路。
#
# 來源:ORFS asap7 platform(master)
#   - lef/asap7_tech_1x_201209.lef(tech LEF:層/via 定義)
#   - lef/asap7sc7p5t_28_R_1x_220121a.lef(RVT std-cell LEF,含 site asap7sc7p5t)
#   - lib/NLDM/asap7sc7p5t_{INVBUF,SIMPLE,AO}_RVT_SS_nldm_*.lib.gz、_SEQ_RVT_SS_nldm_220123.lib
#     liberty 依 ORFS 慣例按功能分檔讀入(多 read_liberty,cell 名全 repo 唯一)
# trim:只保留目標 cell 子集(abc/dfflibmap/CTS 夠用),lib-level 屬性與
#   template 群組全留。輸出兩檔:
#   - asap7_pnr_cells_ss.lib:合併版 combinational(INVBUF header/templates +
#     INVBUF+SIMPLE+AO 白名單 cells)— yosys abc 的 -liberty 是單檔參數,
#     多檔逗號串在 yosys 0.44 不拆分(會整串當檔名),故必須預先合併
#   - asap7_pnr_seq_ss.lib:SEQ(DFFHQx4/DFFHQNx1)— dfflibmap 單檔使用
#   授權:來源 asap7 PDK,BSD-3-Clause(Arizona State University);檔頭授權
#   塊在 trim 時移除(yosys liberty parser 不吃前導註解),本註解即其聲明。
set -euo pipefail
cd "$(dirname "$0")/.."

SRC="vendor/src/asap7-pnr-fixture"
OUT="tests/pnr"
BASE="https://raw.githubusercontent.com/The-OpenROAD-Project/OpenROAD-flow-scripts/master/flow/platforms/asap7"
mkdir -p "$SRC" "$OUT"

fetch() { # <basename> <remote-path>
    if [ -s "$SRC/$1" ]; then
        echo "==> [skip] $1"
    else
        echo "==> [get] $1"
        curl -sfL --retry 3 "$BASE/$2" -o "$SRC/$1"
    fi
}

fetch asap7_tech_1x_201209.lef            lef/asap7_tech_1x_201209.lef
fetch asap7sc7p5t_28_R_1x_220121a.lef     lef/asap7sc7p5t_28_R_1x_220121a.lef
fetch asap7sc7p5t_INVBUF_RVT_SS_nldm_220122.lib.gz  lib/NLDM/asap7sc7p5t_INVBUF_RVT_SS_nldm_220122.lib.gz
fetch asap7sc7p5t_SIMPLE_RVT_SS_nldm_211120.lib.gz  lib/NLDM/asap7sc7p5t_SIMPLE_RVT_SS_nldm_211120.lib.gz
fetch asap7sc7p5t_AO_RVT_SS_nldm_211120.lib.gz      lib/NLDM/asap7sc7p5t_AO_RVT_SS_nldm_211120.lib.gz
fetch asap7sc7p5t_SEQ_RVT_SS_nldm_220123.lib        lib/NLDM/asap7sc7p5t_SEQ_RVT_SS_nldm_220123.lib

# ---- liberty trim(python stdlib;brace-matching,comment-aware)-------------
# 每個來源 lib 各自 trim:保留 lib header 屬性 + 非 cell 群組(template/
# operating_conditions 等)+ 白名單 cell。輸出「未壓縮」.lib — yosys(dfflibmap/
# abc)與 OpenROAD 的 liberty 讀取都不吃 gzip(僅 OpenSTA 有 zlib 支援)。
python3 - "$SRC" "$OUT" <<'PYEOF'
import os
import re
import sys

src_dir, out_dir = sys.argv[1], sys.argv[2]

# 白名單:abc(單檔限制,yosys 0.44 的 -liberty 不拆逗號串)用「合併版」
# combinational lib = INVBUF header/templates + INVBUF+SIMPLE+AO 白名單 cells;
# dfflibmap 與 OpenROAD 另讀 SEQ lib。ORFS 同款做法(merge 後單檔進 abc)。
INV = ["INVx1_ASAP7_75t_R", "INVx2_ASAP7_75t_R", "BUFx2_ASAP7_75t_R", "BUFx4_ASAP7_75t_R"]
SIMPLE = ["AND2x2_ASAP7_75t_R", "NAND2x1_ASAP7_75t_R", "NAND3x1_ASAP7_75t_R",
          "NOR2x1_ASAP7_75t_R", "NOR3x1_ASAP7_75t_R", "OR2x2_ASAP7_75t_R",
          "XOR2x2_ASAP7_75t_R", "XNOR2x1_ASAP7_75t_R",
          # SERV 基線新增:tie cells(yosys hilomap 把常數映射成真實 cell;
          # 沒有 tie cell 時常數 assign 會被 OpenROAD reader 標成 GROUND net,
          # detailed_route 拒絕(DRT-0305))
          "TIEHIx1_ASAP7_75t_R", "TIELOx1_ASAP7_75t_R"]
AO = ["AOI21x1_ASAP7_75t_R", "AOI211x1_ASAP7_75t_R"]
SEQ = ["DFFHQx4_ASAP7_75t_R", "DFFHQNx1_ASAP7_75t_R"]

F_INV = "asap7sc7p5t_INVBUF_RVT_SS_nldm_220122.lib.gz"
F_SIMPLE = "asap7sc7p5t_SIMPLE_RVT_SS_nldm_211120.lib.gz"
F_AO = "asap7sc7p5t_AO_RVT_SS_nldm_211120.lib.gz"
F_SEQ = "asap7sc7p5t_SEQ_RVT_SS_nldm_220123.lib"

def read_lib(path):
    if path.endswith(".gz"):
        import gzip
        with gzip.open(path, "rt") as f:
            return f.read()
    with open(path, "r") as f:
        return f.read()

# 註解與字串:regex 一次抓出 span(braces 在 span 內不計深度)
SPAN_RE = re.compile(r'/\*.*?\*/|//[^\n]*|"(?:\\.|[^"\\])*"', re.S)

def effective_braces(text):
    """回傳 [(idx, char)] — 剔除註解/字串內的 braces(regex 批次 + 指標掃描)。"""
    spans = [(m.start(), m.end()) for m in SPAN_RE.finditer(text)]
    out, si = [], 0
    for m in re.finditer(r"[{}]", text):
        idx = m.start()
        while si < len(spans) and spans[si][1] <= idx:
            si += 1
        if si < len(spans) and spans[si][0] < idx:
            continue                        # 在註解/字串內
        out.append((idx, m.group()))
    return out

def group_start(text, brace_idx):
    """從 '{' 位置往回找群組開頭:略過空白與平衡的 (...) 後取識別字起點。"""
    i = brace_idx - 1
    while i >= 0 and text[i] in " \t\r\n":
        i -= 1
    if i >= 0 and text[i] == ")":          # word (args) {
        depth = 0
        while i >= 0:
            if text[i] == ")":
                depth += 1
            elif text[i] == "(":
                depth -= 1
                if depth == 0:
                    i -= 1
                    break
            i -= 1
        while i >= 0 and text[i] in " \t\r\n":
            i -= 1
    end = i + 1                            # 識別字尾(不含)
    while i >= 0 and (text[i].isalnum() or text[i] in "_.$[]"):
        i -= 1
    gs = i + 1
    while gs > 0 and text[gs - 1] in " \t":  # 保留前導縮排(輸出排版)
        gs -= 1
    return gs, end

def split_lib(text, keep):
    """把 liberty 拆成 (header, kept_segs, close, removed, kept_names):
    header = `library (...) {` + library-level 屬性(至第一個 depth-1 群組前)
    kept_segs = 白名單 cells + 非 cell 群組(template/operating_conditions)逐段
    close = library 收尾 `}` 之後的原文。"""
    m = re.search(r"\blibrary\s*\(", text)
    if not m:
        raise SystemExit("no library group found")
    braces = effective_braces(text)        # [(idx, '{'|'}')]
    # library 的開 '{' 與配對 '}'
    bi = next(k for k, (idx, ch) in enumerate(braces) if idx > m.start() and ch == "{")
    depth, lib_open = 0, None
    for idx, ch in braces[bi:]:
        depth += 1 if ch == "{" else -1
        if depth == 0:
            lib_open = idx
            break
    if lib_open is None:
        raise SystemExit("unbalanced library group")

    lb = braces[bi][0]
    groups = []                            # (start, end, kind, name)
    stack = []                             # 每層開 brace 的 (gs, tok_end)
    depth = 0
    for idx, ch in braces[bi + 1:]:        # 從 body 第一個 brace 起(library 本身不算)
        if idx >= lib_open:
            break
        if ch == "{":
            if depth == 0:                 # depth-1 群組開頭
                stack.append(group_start(text, idx))
            else:
                stack.append(None)
            depth += 1
        else:
            depth -= 1
            opener = stack.pop() if stack else None
            if depth == 0 and opener is not None:
                gs, tok_end = opener
                nm = re.search(r"\(\s*([^)\s]+)\s*\)", text[tok_end:idx + 1])
                name = nm.group(1) if nm else "?"
                groups.append((gs, idx + 1, text[gs:tok_end].strip(), name))

    kept, removed, kept_names = [], [], []
    for gs, ge, kind_name, name in groups:
        kind = kind_name.split()[0] if kind_name else "?"
        if kind == "cell" and name not in keep:
            removed.append(name)
            continue
        seg = text[gs:ge]
        if not seg.endswith("\n"):
            seg += "\n"
        kept.append(seg)
        if kind == "cell":
            kept_names.append(name)

    # 從 library 群組本身起:前導註解(授權塊)會讓 yosys dfflibmap 的
    # liberty parser 在 line 1 報 syntax error;授權資訊改記於 docs。
    header = text[m.start():lb + 1]
    if not header.endswith("\n"):
        header += "\n"
    if groups:                          # library-level 屬性(units/nom_/default_)不可丟
        header += text[lb + 1:groups[0][0]]
    return header, "".join(kept), text[lib_open:], removed, kept_names

def require(found, want, fname):
    missing = set(want) - set(found)
    if missing:
        raise SystemExit(f"{fname}: 白名單 cell 不在來源檔: {sorted(missing)}")

# INVBUF 提供 header/templates(各 lib 的 template 名相同,只取一份避免重複)
h_i, s_i, c_i, rem_i, n_i = split_lib(read_lib(os.path.join(src_dir, F_INV)), set(INV))
h_s, s_s, c_s, rem_s, n_s = split_lib(read_lib(os.path.join(src_dir, F_SIMPLE)), set(SIMPLE))
h_a, s_a, c_a, rem_a, n_a = split_lib(read_lib(os.path.join(src_dir, F_AO)), set(AO))
h_q, s_q, c_q, rem_q, n_q = split_lib(read_lib(os.path.join(src_dir, F_SEQ)), set(SEQ))

require(n_i, INV, F_INV); require(n_s, SIMPLE, F_SIMPLE)
require(n_a, AO, F_AO);   require(n_q, SEQ, F_SEQ)

merged = h_i + s_i + s_s + s_a + c_i      # 合併版 combinational lib(abc 單檔限制)
seq = h_q + s_q + c_q

with open(os.path.join(out_dir, "asap7_pnr_cells_ss.lib"), "w") as f:
    f.write(merged)
with open(os.path.join(out_dir, "asap7_pnr_seq_ss.lib"), "w") as f:
    f.write(seq)
print(f"    asap7_pnr_cells_ss.lib: {len(INV)+len(SIMPLE)+len(AO)} cells 合併(來源 3 檔)")
print(f"    asap7_pnr_seq_ss.lib: {len(SEQ)} cells")
PYEOF

# ---- LEF 原樣進 fixture ------------------------------------------------------
cp -f "$SRC/asap7_tech_1x_201209.lef" "$OUT/"
cp -f "$SRC/asap7sc7p5t_28_R_1x_220121a.lef" "$OUT/"

echo "==> tests/pnr/:"
ls -la "$OUT"
echo "==> done(fixture 進 git;vendor/src/asap7-pnr-fixture/ 留作來源快取)"
