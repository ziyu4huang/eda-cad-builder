# CorrectBench 拒收題留痕

靜態拒收(轉錄時 fail-closed;形態不明或資料缺陷):

(無)

動態拒收表(DYNAMIC_REJECT;正控不過、整題不產出;`--selftest` 驗表新鮮):

- `2014_q3fsm`: NO_DISCRIM:golden TB 對全部 10 個 kept mutant 判 pass(Mismatches: 0 in 1414 samples,log _builds/correctbench-selftest/log-2014_q3fsm-stub.txt;mutant 全為功能等效變體;stub 負控 PASS;2026-12-20 darwin/arm64)
- `review2015_fancytimer`: NO_DISCRIM:golden TB 對全部 kept mutant 判 pass(Mismatches: 0 in 235447 samples,同上 log;stub 負控 PASS;2026-12-20 darwin/arm64)
- `zero`: NO_DISCRIM:golden TB 對全部 5 個 kept mutant 判 pass(Mismatches: 0 in 20 samples,同上 log;mutant 全為功能等效變體;stub 負控 PASS;2026-12-20 darwin/arm64)
