* ngspice e2e fixture:RC step 響應(tau = R*C = 1k * 1p = 1ns)
* 5 個 tau(t=5ns)後 v(out) ≈ 1-exp(-5) = 0.9933 — .measure 抽值斷言
V1 in 0 PULSE(0 1 0 1p 1p 50n 100n)
R1 in out 1k
C1 out 0 1p
.tran 10p 20n
.measure tran v_out_5tau FIND v(out) AT=5n
.end
