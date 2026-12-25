/**
 * Shared state between the two entry points of @local/eda-sdl-loop:
 * `.` (preset-scoped worker seal) and `./status` (Host-level status tool).
 *
 * The two rows are imported through different Loader trees (the preset's
 * EntryTree and the Host's), and the Harness HMR may re-evaluate a managed
 * module graph on reload, so a plain module-level object is not guaranteed to
 * be the same instance on both sides. A process-global keyed by a well-known
 * symbol is.
 */
const KEY = Symbol.for('eda-sdl-loop/state')

/** Seal state. status: 'not-mounted' | 'armed' | 'applied' | 'failed'. */
function freshState() {
  return {
    workerPreset: 'sdl-worker',
    dispatchTool: 'sdl_dispatch',
    seal: { status: 'not-mounted' },
    /** Names the last seal allowed (the worker's whole catalog). */
    workerTools: [],
    agentsSealed: 0,
    lastSealAt: null,
    lastSealError: null,
  }
}

export const state = globalThis[KEY] ?? (globalThis[KEY] = freshState())
