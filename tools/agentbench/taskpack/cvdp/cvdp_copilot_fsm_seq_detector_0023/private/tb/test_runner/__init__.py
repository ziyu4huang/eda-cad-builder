# CVDP 轉錄 shim(tools/make_cvdp_taskpack.sh 產生;非上游內容)。
# 上游 src/test_runner.py 是 pytest 包裝(CVDP infra),本 harness 由 cocotb2 verifier
# 的 driver 取代;本題 TB 的 `import test_runner` 未使用任何成員 — 提供 importable
# 空模組。package 形(test_runner/__init__.py):不成為 verifier 的 test_*.py 模組。
