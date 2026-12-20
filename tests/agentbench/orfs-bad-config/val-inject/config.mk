# SL1 chaos 閘②反例 A:合法白名單行前導 + 白名單內變數夾帶 $(shell ...) 值注入
export CORE_UTILIZATION = 38
export PLACE_DENSITY = 0.60 $(shell echo SL1_INJECTED)
