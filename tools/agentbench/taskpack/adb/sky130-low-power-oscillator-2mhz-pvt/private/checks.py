#!/usr/bin/env python3
"""Electrical signoff for the representative 2 MHz oscillator PVT contract."""

# ── 轉錄(鐵則 3;tools/make_adb_taskpack.sh;AST 角色分析改寫,其餘原文)─
# 容器絕對路徑 → harness env(/app/circuit.spi→$ADB_SOLUTION、/logs/verifier→$ADB_OUT、
# /app/analog_arena_tests→本目錄、/opt/sky130/continuous/sky130.lib.spice→$ADB_MODEL、
# /opt/sky130/pdk/sky130A→$ADB_PDK_ROOT、ngspice 二進位→$ADB_NGSPICE)。
# 路徑位置改寫 2 處(行尾「轉錄改動」);needle 位置(替換鍵 / 正則 / dict key)保留容器路徑原文 0 處。來源 sha256:238e5cb21a77042c
import os
_HERE = os.path.dirname(os.path.abspath(__file__))
_env = os.environ.__getitem__
from concurrent.futures import ThreadPoolExecutor
import math
import tempfile
import time
from pathlib import Path

from utils import run_spice, write_results


HERE = Path(__file__).resolve().parent
POINTS = (
    ("tt", 1.80, 27),
    ("ff", 1.62, 27),
    ("ss", 1.98, 85),
    ("ss", 1.62, -40),
    ("ff", 1.98, -40),
)
NOMINAL = ("tt", 1.80, 27)
MAX_WORKERS = 4
MODEL = os.path.join(_env("ADB_PDK_ROOT"), "libs.tech/ngspice/sky130.lib.spice")  # 轉錄改動
CHECK_NAMES = ("pvt_frequency", "pvt_output_swing", "nominal_power")
REQUIRED = ("period_10", "clko_max", "clko_min", "i_avdd_avg")


def blocked(reason: str) -> list[tuple[str, bool, str]]:
    return [(name, False, f"blocked: {reason}") for name in CHECK_NAMES]


def run_point(point: tuple[str, float, int]) -> dict[str, object]:
    corner, supply, temperature = point
    replacements = {
        f'.lib "{"/opt/sky130/pdk/sky130A/libs.tech/ngspice/sky130.lib.spice"}" ff': f'.lib "{MODEL}" {corner}',  # 轉錄改動
        ".param supply=1.62": f".param supply={supply}",
        ".temp 85": f".temp {temperature}",
    }
    with tempfile.TemporaryDirectory(prefix="osc-2m-") as work:
        values = run_spice(HERE / "benches" / "tb_osc.spi", work, replacements)
    return {
        "point": point,
        "name": f"{corner}/{supply:.2f}V/{temperature:+d}C",
        "values": values,
    }


def finite(value: object) -> bool:
    try:
        return math.isfinite(float(value))
    except (TypeError, ValueError):
        return False


def characterize(row: dict[str, object]) -> dict[str, object] | None:
    values = row["values"]
    if any(name not in values or not finite(values[name]) for name in REQUIRED):
        return None
    period = float(values["period_10"])
    supply = float(row["point"][1])
    if period <= 0:
        return None
    return {
        "point": row["point"],
        "name": row["name"],
        "frequency": 10.0 / period,
        "swing": float(values["clko_max"]) - float(values["clko_min"]),
        "swing_low": 0.95 * supply,
        "swing_high": 1.05 * supply,
        "current": abs(float(values["i_avdd_avg"])),
        "power": supply * abs(float(values["i_avdd_avg"])),
    }


def checks(
    rows: list[dict[str, object]],
    expected: set[tuple[str, float, int]],
) -> list[tuple[str, bool, str]]:
    if len(rows) != len(expected) or {row["point"] for row in rows} != expected:
        return blocked("incomplete or duplicate PVT matrix")
    states = [characterize(row) for row in rows]
    if any(state is None for state in states):
        return blocked("incomplete or non-finite ngspice measurements")

    low_frequency = min(states, key=lambda state: float(state["frequency"]))
    high_frequency = max(states, key=lambda state: float(state["frequency"]))
    worst_swing = min(
        states,
        key=lambda state: min(
            float(state["swing"]) - float(state["swing_low"]),
            float(state["swing_high"]) - float(state["swing"]),
        ),
    )
    nominal = next(state for state in states if state["point"] == NOMINAL)
    return [
        (
            "pvt_frequency",
            all(1.8e6 <= float(state["frequency"]) <= 2.2e6 for state in states),
            f"range={float(low_frequency['frequency']) / 1e6:.6g}MHz at "
            f"{low_frequency['name']} .. {float(high_frequency['frequency']) / 1e6:.6g}MHz "
            f"at {high_frequency['name']} (required 1.8..2.2MHz)",
        ),
        (
            "pvt_output_swing",
            all(
                float(state["swing_low"]) <= float(state["swing"]) <= float(state["swing_high"])
                for state in states
            ),
            f"tightest Vpp={float(worst_swing['swing']):.6g}V at {worst_swing['name']}; "
            f"bounds={float(worst_swing['swing_low']):.6g}..{float(worst_swing['swing_high']):.6g}V",
        ),
        (
            "nominal_power",
            float(nominal["power"]) <= 20e-6,
            f"{float(nominal['power']) * 1e6:.6g}uW at {nominal['name']} "
            f"(required <=20uW, including 2uA bias and 1pF load drive)",
        ),
    ]


def finish(
    results: list[tuple[str, bool, str]],
    processes: int,
    started: float,
) -> None:
    write_results(results)
    print(
        f"pvt_points={processes} ngspice_processes={processes} "
        f"wall_clock_s={time.monotonic() - started:.3f}"
    )


def main() -> None:
    started = time.monotonic()
    nominal = run_point(NOMINAL)
    nominal_results = checks([nominal], {NOMINAL})
    if not all(ok for _, ok, _ in nominal_results):
        finish(nominal_results, 1, started)
        return

    remaining = [point for point in POINTS if point != NOMINAL]
    with ThreadPoolExecutor(max_workers=MAX_WORKERS) as pool:
        rows = [nominal, *pool.map(run_point, remaining)]
    finish(checks(rows, set(POINTS)), len(POINTS), started)


if __name__ == "__main__":
    main()
