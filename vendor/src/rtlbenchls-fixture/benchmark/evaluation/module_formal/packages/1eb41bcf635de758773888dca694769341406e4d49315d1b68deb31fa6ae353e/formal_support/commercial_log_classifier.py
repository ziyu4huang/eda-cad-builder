"""Native SEC classification shared with the versioned streaming runner."""

import re
from typing import Any


def positive_summary_count(text: str, label: str) -> int | None:
    matches = re.findall(
        rf"(?mi)^\s*(?:-\s*)?{re.escape(label)}\s*:?\s+(\d+)\s*$",
        text,
    )
    return int(matches[-1]) if matches else None

def classify_sec(text: str, helper_success: bool) -> dict[str, Any]:
    cex = positive_summary_count(text, "cex")
    ar_cex = positive_summary_count(text, "ar_cex")
    undetermined = positive_summary_count(text, "undetermined")
    unknown = positive_summary_count(text, "unknown")
    errors = positive_summary_count(text, "error")
    properties = positive_summary_count(text, "Properties Considered")
    counterexamples = (cex or 0) + (ar_cex or 0)
    explicit_counterexamples = len(
        re.findall(
            r"A counterexample\s+\((?:cex|ar_cex)\)",
            text,
            re.IGNORECASE,
        )
    )
    elaborated_tops = len(
        re.findall(r'Top module name is\s+"[^"]+"', text, re.IGNORECASE)
    )
    fatal_error = re.search(
        r"ERROR \(ENL034\)|problem encountered at line|too many errors",
        text,
        re.IGNORECASE,
    ) is not None
    proof_completed = "SUMMARY - SEC SSCP PROOF STRATEGY" in text
    # A concrete SEC counterexample after both designs elaborate is already
    # sufficient inequivalence evidence. Do not discard it merely because a
    # batch timeout prevented JasperGold from printing the final summary.
    if (
        explicit_counterexamples > 0
        and elaborated_tops >= 2
        and not fatal_error
    ):
        verdict = "non_equivalent"
    elif proof_completed and counterexamples > 0:
        verdict = "non_equivalent"
    elif helper_success and proof_completed:
        verdict = "equivalent"
    else:
        verdict = "inconclusive"
    return {
        "verdict": verdict,
        "properties_considered": properties,
        "cex": cex,
        "ar_cex": ar_cex,
        "undetermined": undetermined,
        "unknown": unknown,
        "errors": errors,
        "explicit_counterexamples": explicit_counterexamples,
        "elaborated_tops": elaborated_tops,
        "fatal_error": fatal_error,
        "proof_completed": proof_completed,
    }
