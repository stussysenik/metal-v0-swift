# Add Interactive Flows (Thesis M1.5)

## Why

M1 screens are live but static — posters, not prototypes. The product bar
(user directive, 2026-07-03) is Framer/ProtoPie-class: generated apps must be
**clickable, directional, and animatable**, and the whole pipeline must pass
a FANG-grade robustness sniff test. A prompt should yield a small *app* — a
navigable multi-screen flow with real state (play/pause toggles, onboarding
progression) — that still exports as code the user owns.

## What Changes

- **flow-spec:** `FlowSpec` — a finite-state-machine value: named screens
  (nodes), typed flow state variables, and a closed `Interaction` vocabulary
  (trigger → action) attached to nodes. Transitions and springs become
  tokens. Buttons stop being decoration.
- **flow-interaction:** the interpreter grows a dispatch loop —
  `UI = f(spec, flowState)`; taps navigate (push/back with animated
  transitions), toggle and set state, and state binds to node visibility and
  variants. Still total: any valid flow renders, no dead ends (every screen
  reachable, every route resolves).
- **screen-generation:** the rule engine emits flows, not single screens —
  onboarding becomes a 3-step directed flow, player gets a working
  play/pause state, storefront cards push detail screens.
- **swiftui-export:** exported source includes the interactions
  (`NavigationStack`, `@State`, `withAnimation`) and the correctness gate is
  upgraded from `swiftc -parse` to full `swiftc -typecheck` (proven feasible
  in M1 verification).
- **Hardening (across specs):** decoder fuzzing (malformed/truncated/hostile
  JSON never crashes), a window-size layout matrix for the interpreter
  (no safe-area overflow at any size — regression from M1), and
  reachability validation on generated flows.

**Explicitly deferred (design D1):** embedded scripting (Lua or otherwise).
Actions-as-data covers click/navigate/toggle/animate — the ProtoPie model —
without a VM dependency, and it keeps export sound (a Lua runtime cannot be
emitted into SwiftUI source the user owns). A `script` action slot behind the
same closed vocabulary is the M3 escape hatch if data-driven actions prove
insufficient.

## Impact

- Affected specs: `flow-spec`, `flow-interaction` (new); `screen-spec`,
  `screen-generation`, `spec-renderer`, `swiftui-export` (extended)
- Affected code: `Sources/GenKernel/` (FlowSpec, interactions, generator),
  `Sources/MetalV0/` (FlowRenderer/dispatch, GenerateView), tests
- No new dependencies; macOS-only app target unchanged.
