# Problem 435: 4-Task Hardware Scheduler with Priority and Time-Slice

**Level**: 4 (System Design)
**Category**: system

## Description

Design a hardware scheduler that manages 4 tasks. The scheduler selects the highest-priority requesting task and runs it for up to `time_quantum` clock cycles before forcing a context switch to the next highest-priority task (if any).

## Module Interface

```verilog
module hw_scheduler_4(
    input clk,
    input rst,
    input [3:0] task_req,
    input [7:0] task_priority,
    input [7:0] time_quantum,
    output reg [1:0] active_task,
    output reg task_active,
    output reg context_switch
);
```

## Specification

### Priority Encoding

The 8-bit `task_priority` input encodes the priority for each of the 4 tasks, with 2 bits per task:
- `task_priority[1:0]` = priority of task 0
- `task_priority[3:2]` = priority of task 1
- `task_priority[5:4]` = priority of task 2
- `task_priority[7:6]` = priority of task 3

Priority value 3 is highest, 0 is lowest.

### Task Request

`task_req[i]` = 1 means task `i` is requesting to run. Tasks can assert/deassert their request at any time.

### Scheduling Algorithm

1. Among all requesting tasks (`task_req[i]` = 1), the scheduler selects the one with the highest priority.
2. If multiple requesting tasks have the same highest priority, the one with the lowest task index is selected (task 0 wins ties over task 1, etc.).
3. The selected task runs for up to `time_quantum` clock cycles.
4. After `time_quantum` cycles expire, a context switch occurs:
   - `context_switch` pulses high for one cycle.
   - The scheduler re-evaluates all requesting tasks and selects the highest priority one (which may be the same task if no other task of equal or higher priority is requesting).
5. If a higher-priority task starts requesting while a lower-priority task is running, the scheduler preempts immediately:
   - `context_switch` pulses high for one cycle.
   - The time-slice counter resets for the new task.
6. If the currently running task de-asserts its request (`task_req[active_task]` goes to 0), an immediate context switch occurs.

### Outputs

- `active_task`: The index (0-3) of the currently running task.
- `task_active`: 1 if any task is running, 0 if no tasks are requesting.
- `context_switch`: Pulses high for one clock cycle whenever the active task changes, or when the time-slice expires and a new selection is made.

### Reset

- On reset: `active_task` = 0, `task_active` = 0, `context_switch` = 0, time-slice counter = 0.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
