#!/usr/bin/env python3
"""Electrical signoff for the representative unregulated charge-pump contract."""

# ── 轉錄(鐵則 3;tools/make_adb_taskpack.sh;AST 角色分析改寫,其餘原文)─
# 容器絕對路徑 → harness env(/app/circuit.spi→$ADB_SOLUTION、/logs/verifier→$ADB_OUT、
# /app/analog_arena_tests→本目錄、/opt/sky130/continuous/sky130.lib.spice→$ADB_MODEL、
# /opt/sky130/pdk/sky130A→$ADB_PDK_ROOT、ngspice 二進位→$ADB_NGSPICE)。
# 路徑位置改寫 2 處(行尾「轉錄改動」);needle 位置(替換鍵 / 正則 / dict key)保留容器路徑原文 0 處。來源 sha256:532f8478cedbe757
import os
_HERE = os.path.dirname(os.path.abspath(__file__))
_env = os.environ.__getitem__
import math
import tempfile
import time
from pathlib import Path

from utils import run_spice, write_results


HERE = Path(__file__).resolve().parent
MODEL = _env("ADB_MODEL")  # 轉錄改動
NOMINAL = ("tt", 40)
PVT = (
    NOMINAL,
    ("ss", -10),
    ("ss", 125),
    ("ff", -10),
    ("ff", 125),
    ("sf", -10),
    ("sf", 125),
    ("fs", 40),
)
CHECK_NAMES = (
    "pvt_loaded_output_voltage",
    "pvt_output_ripple",
    "pvt_enabled_current",
    "pvt_disabled_current",
)
REQUIRED = ("vout_en_avg", "vout_en_max", "vout_en_min", "i_avdd_en_avg", "i_avdd_pd_avg")


def blocked(reason: str) -> list[tuple[str, bool, str]]:
    return [(name, False, f"blocked: {reason}") for name in CHECK_NAMES]


def point_name(point: tuple[str, int]) -> str:
    corner, temperature = point
    return f"{corner}/1.8V/{temperature:+d}C"


def run_point(point: tuple[str, int]) -> dict[str, object]:
    corner, temperature = point
    replacements = {
        f'.lib "{"/opt/sky130/continuous/sky130.lib.spice"}" ff': f'.lib "{MODEL}" {corner}',  # 轉錄改動
        ".temp 40": f".temp {temperature}",
    }
    with tempfile.TemporaryDirectory(prefix="charge-pump-unregulated-enabled-") as work:
        enabled = run_spice(
            HERE / "benches" / "tb_charge_pump.spi",
            work,
            replacements,
        )
    with tempfile.TemporaryDirectory(prefix="charge-pump-unregulated-disabled-") as work:
        disabled = run_spice(
            HERE / "benches" / "tb_charge_pump_pd.spi",
            work,
            replacements,
        )
    return {"point": point, "name": point_name(point), **enabled, **disabled}


def finite(row: dict[str, object]) -> bool:
    return all(
        name in row and math.isfinite(float(row[name]))
        for name in REQUIRED
    )


def checks(
    rows: list[dict[str, object]],
    expected: set[tuple[str, int]],
) -> list[tuple[str, bool, str]]:
    observed = {row["point"] for row in rows}
    if (
        len(rows) != len(expected)
        or observed != expected
        or not all(finite(row) for row in rows)
    ):
        return blocked("incomplete, duplicate, or non-finite PVT matrix")

    for row in rows:
        row["ripple"] = float(row["vout_en_max"]) - float(row["vout_en_min"])
        row["enabled_current"] = abs(float(row["i_avdd_en_avg"]))
        row["disabled_current"] = abs(float(row["i_avdd_pd_avg"]))

    low_output = min(rows, key=lambda row: float(row["vout_en_avg"]))
    high_output = max(rows, key=lambda row: float(row["vout_en_avg"]))
    worst_ripple = max(rows, key=lambda row: float(row["ripple"]))
    worst_enabled = max(rows, key=lambda row: float(row["enabled_current"]))
    worst_disabled = max(rows, key=lambda row: float(row["disabled_current"]))

    low_value = float(low_output["vout_en_avg"])
    high_value = float(high_output["vout_en_avg"])
    ripple_value = float(worst_ripple["ripple"])
    enabled_value = float(worst_enabled["enabled_current"])
    disabled_value = float(worst_disabled["disabled_current"])
    return [
        (
            "pvt_loaded_output_voltage",
            low_value >= 2.2 and high_value <= 2.8,
            f"range={low_value:.6g}V at {low_output['name']} .. "
            f"{high_value:.6g}V at {high_output['name']} (required 2.2..2.8V)",
        ),
        (
            "pvt_output_ripple",
            0 <= ripple_value <= 5e-3,
            f"worst={ripple_value * 1e3:.6g}mVpp at "
            f"{worst_ripple['name']} (required <=5mVpp)",
        ),
        (
            "pvt_enabled_current",
            enabled_value <= 200e-6,
            f"worst={enabled_value * 1e6:.6g}uA at "
            f"{worst_enabled['name']} (required <=200uA)",
        ),
        (
            "pvt_disabled_current",
            disabled_value <= 100e-9,
            f"worst={disabled_value * 1e9:.6g}nA at "
            f"{worst_disabled['name']} (required <=100nA)",
        ),
    ]


def finish(
    results: list[tuple[str, bool, str]],
    processes: int,
    started: float,
) -> None:
    write_results(results)
    print(
        f"pvt_points={processes} enabled_transients={processes} "
        f"disabled_transients={processes} ngspice_processes={2 * processes} "
        f"wall_clock_s={time.monotonic() - started:.3f}"
    )


def main() -> None:
    started = time.monotonic()
    nominal = run_point(NOMINAL)
    nominal_checks = checks([nominal], {NOMINAL})
    if not all(result[1] for result in nominal_checks):
        failures = "; ".join(
            f"{name}: {message}"
            for name, passed, message in nominal_checks
            if not passed
        )
        finish(blocked(f"nominal functional gate failed: {failures}"), 1, started)
        return

    rows = [nominal]
    rows.extend(run_point(point) for point in PVT if point != NOMINAL)
    finish(checks(rows, set(PVT)), len(PVT), started)


if __name__ == "__main__":
    main()
