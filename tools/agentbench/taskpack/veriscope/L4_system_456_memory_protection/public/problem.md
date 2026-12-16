# Problem 456: Memory Protection Unit (4 Regions)

**Level**: 4 (System Design)
**Category**: memory

## Description

Design a Memory Protection Unit (MPU) with 4 configurable memory regions. Each region has a base address, size, and permission bits. The MPU checks memory access requests against all configured regions.

## Module Interface

```verilog
module mpu_4region(
    input             clk,
    input             rst,
    input  [3:0]      cfg_addr,     // Configuration register address
    input  [31:0]     cfg_data,     // Configuration data
    input             cfg_we,       // Configuration write enable
    input  [15:0]     check_addr,   // Address to check
    input             check_write,  // 1=write access, 0=read access
    input             check_priv,   // 1=privileged, 0=unprivileged
    output            access_ok,    // Access permitted
    output            violation     // Access violation detected
);
```

## Specification

### Configuration Registers

Each region has 3 configuration registers (addressed by cfg_addr):

**Region 0** (cfg_addr 0-2):
- 0: Base address [15:0] (lower 16 bits of cfg_data)
- 1: Size [15:0] (region spans from base to base+size-1)
- 2: Control/Permission bits:
  - bit 0: Region enable (1=active, 0=disabled)
  - bit 1: Read permission (1=allowed)
  - bit 2: Write permission (1=allowed)
  - bit 3: Privileged-only (1=only privileged access allowed)

**Region 1** (cfg_addr 3-5): Same layout as region 0
**Region 2** (cfg_addr 6-8): Same layout as region 0
**Region 3** (cfg_addr 9-11): Same layout as region 0

### Access Check (combinational)

The check is performed combinationally based on current configuration:

1. For each enabled region, determine if `check_addr` falls within [base, base+size-1].
2. If the address matches a region:
   - If `check_priv=0` and the region's privileged-only bit is set: access denied.
   - If `check_write=1` and write permission is not set: access denied.
   - If `check_write=0` and read permission is not set: access denied.
   - Otherwise: access granted.
3. If the address matches multiple regions, access is granted if ANY matching region grants permission.
4. If the address does not match any enabled region:
   - `access_ok = 0`, `violation = 1` (default deny)
5. `access_ok = 1` means access permitted, `violation = 0`.
6. `access_ok = 0` and `violation = 1` means access denied.
7. If no regions are enabled, `access_ok = 0`, `violation = 0` (no check performed).

### Reset

- Synchronous active-high reset
- All regions disabled (control = 0)
- access_ok = 0, violation = 0
