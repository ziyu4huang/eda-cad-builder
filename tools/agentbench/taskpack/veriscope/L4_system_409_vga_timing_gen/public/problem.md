# Problem 409: VGA Timing Generator

**Level**: 4 (System Design)
**Category**: display

## Description

Design a VGA timing generator that produces standard 640x480 @ 60Hz timing signals. The input clock is assumed to be the 25.175 MHz pixel clock (approximated as 25 MHz). The module generates horizontal sync, vertical sync, display enable, and current pixel coordinates.

## Module Interface

```verilog
module vga_timing(
    input        clk,       // 25 MHz pixel clock
    input        rst,       // synchronous active-high reset
    output       hsync,     // horizontal sync (active low)
    output       vsync,     // vertical sync (active low)
    output       display_en,// high when in active display area
    output [9:0] pixel_x,  // current horizontal pixel (0-639 in active)
    output [9:0] pixel_y   // current vertical pixel (0-479 in active)
);
```

## Specification

### VGA 640x480 Timing Parameters

**Horizontal timing (in pixels/clocks):**
| Region | Pixels | Range |
|---|---|---|
| Active display | 640 | 0 - 639 |
| Front porch | 16 | 640 - 655 |
| Sync pulse | 96 | 656 - 751 |
| Back porch | 48 | 752 - 799 |
| **Total** | **800** | |

**Vertical timing (in lines):**
| Region | Lines | Range |
|---|---|---|
| Active display | 480 | 0 - 479 |
| Front porch | 10 | 480 - 489 |
| Sync pulse | 2 | 490 - 491 |
| Back porch | 33 | 492 - 524 |
| **Total** | **525** | |

### Behavior

- `pixel_x` counts from 0 to 799, then wraps to 0.
- `pixel_y` increments when `pixel_x` wraps, counts from 0 to 524, then wraps to 0.
- `hsync` is active low: low during horizontal sync pulse (pixels 656-751).
- `vsync` is active low: low during vertical sync pulse (lines 490-491).
- `display_en` is high when both `pixel_x < 640` and `pixel_y < 480`.
- On reset, all counters go to 0 and syncs are inactive (high).
