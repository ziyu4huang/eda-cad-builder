"""Select an initialized unequal-state negative check or the original theorem."""
import run_checked_negative_witness_fixed64_grouped_prefix_sec as original
import initialized_output_counterexample_sec as initialized


def verify(golden_json, revised_json, top, output, yosys, timeout=60):
    sources = [initialized.event.read(path)['modules'][top] for path in (golden_json, revised_json)]
    if initialized.eligible(sources):
        return initialized.verify(golden_json, revised_json, top, output, yosys, timeout=timeout)
    return original.verify(golden_json, revised_json, top, output, yosys, timeout=timeout)
