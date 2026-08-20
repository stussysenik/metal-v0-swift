# Design — add-interactive-flows

## Context

M1 proved `spec → validate → render → export` for static screens. This change
adds the third axis every real prototype tool has: **behavior**. Reference
points: Framer (variants + gesture transitions), ProtoPie (trigger →
response tables), Play (SwiftUI-native, state as first-class data). All three
converge on the same shape: interactions are *data*, not code.

## Goals / Non-Goals

**Goals:** clickable prototypes (tap → navigate/back/toggle); directionality
(multi-screen flows as a graph); animatability (transition + spring tokens,
state-driven variants); generator emits flows; export stays compilable and
owned; hostile-input and layout robustness.

**Non-Goals:** embedded scripting runtimes (see D1), gesture recognizers
beyond tap (drag/scroll-linked → M2+), data binding to real backends,
multi-flow projects, undo/persistence.

## Decisions

### D1 — Actions as data, not Lua

Interactivity is a closed `Interaction` vocabulary:
`trigger` (tap, appear, delay) → `action` (navigate(to:transition:), back,
toggle(key), setState(key, value)). *Lua/JS embedding rejected for this
milestone:* (1) a VM is a real dependency and an unbounded behavior space —
the interpreter stops being total, and validity stops being decidable at
decode time; (2) the exporter cannot honestly emit "code you own" if that
code needs a bundled Lua runtime — it breaks the no-runtime-dependency spec
requirement; (3) the LLM socket gets *harder*, not easier — models emit
structured actions far more reliably than correct scripts; (4) ProtoPie
ships trigger→response as data and passes any sniff test. The escape hatch
is reserved: a future `script` action case slots into the same enum without
reshaping the tree (M3, alongside the real LLM client).

### D2 — FlowSpec is a finite state machine

`FlowSpec` = screens (nodes) + typed state variables (bool/int enum — finite
domains only) + interactions (edges). Impossible states are unrepresentable:
routes reference screen IDs checked at validation, state keys are declared up
front, and a reachability check (every screen reachable from entry, every
route target exists) runs at generation and decode time. This is §2 of the
mandate applied to behavior.

### D3 — Transitions are tokens

`MotionTokens` (transition kind: push/fade/scale/hero; spring response +
damping) ride `ScreenTokens`' sibling on the flow. Nodes and interactions
reference motion roles, never raw curves — same reasoning as D2 in M1:
re-theming motion is a token swap (M2 brand ingestion includes motion).

### D4 — Interpreter is a reducer, not a controller

`FlowRenderer` holds one `@State`: the current `FlowState` value (screen ID,
navigation stack, variable values). Actions are pure reductions
`(FlowState, Action) → FlowState`; SwiftUI renders `f(spec, state)` and
transitions animate via `withAnimation` driven by motion tokens. No
imperative navigation, no side channels — the reducer is unit-testable in
GenKernel without UI.

### D5 — Export upgrades to full typecheck

Exported source gains `NavigationStack` + `@State` + the same reducer inlined
as plain Swift. The M1 gate (`swiftc -parse`) is upgraded to
`swiftc -typecheck`: M1 verification already proved full typecheck passes
locally and it is cheap (<2s/file). Parse-valid-but-type-broken output is no
longer an accepted risk.

### D6 — Robustness gates are tests, not intentions

- **Decode fuzz:** corpus of malformed specs (unknown types, cycles, missing
  targets, truncations, deep nesting) — decoder must throw, never crash/hang.
- **Layout matrix:** interpreter smoke test across a window-size grid
  (320×400 → 1600×1000); no template may overflow its container (the M1
  title-bar collision becomes a pinned regression test).
- **Flow validity:** generated flows pass reachability + route-resolution
  checks; property test over the prompt corpus.

## Risks / Trade-offs

- **Closed action vocabulary limits expressiveness.** Accepted: the wedge
  demos (onboarding progression, player toggle, card→detail) need exactly
  these five actions; the enum grows by case, and D1 reserves the scripting
  slot.
- **Reducer in GenKernel, rendering in MetalV0** widens the API surface
  between targets. Accepted: it keeps behavior testable headlessly, which is
  the whole point.
- **Export size grows** (navigation + state scaffolding). Accepted: still a
  single self-contained file; if it crosses ~600 lines, split emission into
  Screen+Flow files in the same artifact.

## Migration

Additive. `ScreenSpec` remains valid as a single-screen flow (implicit
one-node FlowSpec); M1 tests and the element playground are untouched.
