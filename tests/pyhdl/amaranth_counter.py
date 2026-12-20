#!/usr/bin/env python3
# amaranth smoke:elaborate 8 位計數器 → 輸出 RTLIL(給 yosys 消費)
# 用法: python3 amaranth_counter.py <output.il>
import sys

from amaranth import Elaboratable, Module, Signal
from amaranth.hdl._ir import Fragment
from amaranth.back import rtlil


class Counter(Elaboratable):
    def __init__(self):
        self.count = Signal(8, init=0)

    def elaborate(self, platform):
        m = Module()
        m.d.sync += self.count.eq(self.count + 1)
        return m


def main():
    out = sys.argv[1]
    frag = Fragment.get(Counter(), None)
    text, _ = rtlil.convert_fragment(frag, name="amaranth_counter")
    with open(out, "w") as f:
        f.write(text)
    print(f"amaranth: RTLIL written to {out} ({len(text)} bytes)")


if __name__ == "__main__":
    main()
