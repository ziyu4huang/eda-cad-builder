"""Use the original event equations with proved known-history normalization."""

import run_unconstrained_event_sec_core as _core
from run_unconstrained_event_sec_core import *
from known_history_runtime import normalize_prepared_event as _normalize_prepared_event


def prepare_event(source_json, top, work, yosys, timeout):
    original = _core.prepare_event(source_json, top, work, yosys, timeout)
    return _normalize_prepared_event(original, source_json, top, work, yosys, timeout)
