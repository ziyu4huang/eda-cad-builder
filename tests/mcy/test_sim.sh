#!/bin/bash
# mcy mutation test:對突變後的 counter 跑模擬(iverilog),依輸出判定 PASS/FAIL
exec 2>&1
set -ex

## 產生突變設計(mcy 提供 $SCRIPTS)
bash $SCRIPTS/create_mutated.sh

## 用突變模組取代原模組跑 testbench
iverilog -o sim ../../counter_tb.v mutated.v
vvp -n sim > sim.out

## 依模擬輸出判定
if grep -q PASS sim.out && ! grep -q ERROR sim.out; then
    echo "1 PASS" > output.txt
elif ! grep -q PASS sim.out && grep -q ERROR sim.out; then
    echo "1 FAIL" > output.txt
else
    echo "1 ERROR" > output.txt
fi

exit 0
