#!/usr/bin/env python3
# migen smoke:elaborate 8 位計數器 → 輸出 Verilog(給 yosys 消費)
# 用法: python3 migen_counter.py <output.v>
import sys

from migen import Module, Signal
from migen.fhdl.verilog import convert


class Counter(Module):
    def __init__(self):
        count = Signal(8, reset=0)
        self.sync += count.eq(count + 1)


def main():
    out = sys.argv[1]
    text = convert(Counter()).main_source
    with open(out, "w") as f:
        f.write(text)
    print(f"migen: Verilog written to {out} ({len(text)} bytes)")


if __name__ == "__main__":
    main()
