#!/usr/bin/env bash
# sby(SymbiYosys)— 形式驗證前端(純 python;bin/sby + share/yosys/python3/sby_*.py)
# 腳本以 __file__ 相對路徑找模組、以 PATH 找 yosys/solver → 天然可搬遷
set -e
cd "$(prepare_src sby)"

make install PREFIX=/ DESTDIR="$OUTPUT_DIR"

# shebang 保持 #!/usr/bin/env python3;environment 把套件 bin 放 PATH 最前
head -1 "$OUTPUT_DIR/bin/sby"
# smoke 用套件 python(run_component 的 PATH 沒有 stage bin,別依賴 env python3)
"$STAGE_ROOT/bin/python3" "$OUTPUT_DIR/bin/sby" --help | head -3
