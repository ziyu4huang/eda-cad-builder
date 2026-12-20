# Task: cvdp_agentic_nmea_gps_0008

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

The problem statement below is the upstream prompt, verbatim. It was written for an agent that had
shell file-operation tools, so it speaks of absolute `/code/…` paths and of reading / writing files
directly; read those as paths relative to `public/` and deliver as described above.

## Problem statement (upstream prompt, verbatim)
I have an` nmea_decoder` module available in the `rtl` directory and its specification in the `docs` directory. The existing `nmea_decoder` module implements a finite state machine (FSM) that parses NMEA sentences and extracts the first 2-character field after the sentence type $GPRMC.

Modify the code to:

- Add binary conversion logic by extracting numeric characters and converting the 2-character ASCII field to an 8-bit binary output (`data_out_bin`), with a `data_bin_valid` flag.

- Add watchdog timeout detection, enabled via the `watchdog_timeout_en` signal, which asserts `watchdog_timeout` if no carriage return  is received within a configurable cycle window.

- Add buffer overflow detection during sentence parsing. If the internal buffer exceeds its capacity, assert `error_overflow` and reset the parser.

The enhancements introduce robustness and reliability to the parser while retaining its original FSM-driven design. All outputs are updated synchronously and registered.
