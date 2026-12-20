# Task: cvdp_agentic_heavy_cheriot-ibex_0003

## Deliverable contract (read first)

This directory (`public/`) is the task's starting state. It mirrors the upstream `/code` working
directory: every starting file sits at its original relative path under that directory.

* Put the files you **create or modify** under `solution/`, keeping the same relative path they have,
  or should have, under `public/` — i.e. the part after `/code/` in the problem statement.
  Example: upstream `/code/rtl/top.sv` → `solution/rtl/top.sv`.
* Deliver only new or modified files, not unchanged starting files. A file in `solution/` with the same
  relative path as a starting file replaces it; any other file is added next to the starting files.
* Nothing else is graded: the evaluation compiles the upstream source list and runs the upstream
  test harness on (starting files + your `solution/`).
* `public/` carries a subset of the upstream repository: the files on the harness compile list (with
  their include files), the files the task asks you to change, and the paths the problem statement
  names. Other repository files are not included.

The problem statement below is the upstream prompt, verbatim. It was written for an agent that had
shell file-operation tools, so it speaks of absolute `/code/…` paths and of reading / writing files
directly; read those as paths relative to `public/` and deliver as described above.

## Problem statement (upstream prompt, verbatim)
Update the RTL to address the bug described below:

Many RISC-V hint instructions occupy encodings that correspond to regular instructions with no observable effect. This allows implementations like Ibex to ignore these hint encodings and treat them as normal instructions. However, some instructions—such as `c.addi x1, 0`—write to a non-zero destination register. On CHERIoT-Ibex, such instructions strip the capability metadata from the destination register. In contrast, the Sail model defines explicit encodings for hint instructions and treats them as true no-ops.

## Observed Behavior

A simple example running on verilated Sonata demonstrates this behavior. It places a capability in `c1`, executes the `c.addi` instruction (used here as a hint), and then checks the tag:

```
Time    Cycle   PC          Insn        Decoded instruction     Register and memory contents
   18     5     00100080    03d000db    CH.cspecialr c1, mtdc    x0: 0x00000000+0x000000000  x1 = 0x00000000+0x17e3e0000
   22     7     00100084    0081        c.addi x1, 0             x1: 0x00000000  x1 = 0x00000000
   26     9     00100086    fe40815b    CH.cgettag x2, c1        x1: 0x00000000+0x000000000  x2 = 0x00000000
```

## Expected Behavior

On Sail, the tag associated with the capability is preserved:

```
Running file ../notes/minimal.elf.
ELF Entry @ 0x100080
tohost located at 0x80001000
CSR mstatus <- 0x00001800 (input: 0x00000000)
mem[X,0x00100080] -> 0x00DB
mem[X,0x00100082] -> 0x03D0
[0] [M]: 0x00100080 (0x03D000DB) cspecialrw cra, mtdc, cnull
x1 <- 0x00000000 (v:1 0x00000000-0x100000000 l:0x100000000 o:0x0 p:G RWcmgl -- ---)
mem[X,0x00100084] -> 0x0081
[1] [M]: 0x00100084 (0x0081) c.addi.hint.ra
mem[X,0x00100086] -> 0x815B
mem[X,0x00100088] -> 0xFE40
[2] [M]: 0x00100086 (0xFE40815B) cgettag sp, cra
x2 <- 0x00000001 (v:0 0x00000000-0x000000000 l:0x000000000 o:0x0 p:- ------ -- ---)
```
