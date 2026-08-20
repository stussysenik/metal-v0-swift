# Tasks — add-interactive-flows

## 1. Flow spec model (GenKernel)

- [ ] 1.1 `FlowSpec.swift`: screens (id → ScreenSpec), entry screen, typed
      `FlowVariable` declarations (bool / finite int enum), `MotionTokens`
- [ ] 1.2 `Interaction` vocabulary: `Trigger` (tap, appear, delay) →
      `Action` (navigate(to:transition:), back, toggle, setState);
      attach-by-node-path or node id on interactive nodes
- [ ] 1.3 Validation: route targets resolve, every screen reachable from
      entry, state keys declared; `FlowSpec.validate() -> [FlowError]`
- [ ] 1.4 Tests: JSON round-trip; unknown action/trigger fails decode;
      unreachable-screen and dangling-route specs fail validation

## 2. Flow reducer (GenKernel)

- [ ] 2.1 `FlowState` value (current screen, nav stack, variable values) +
      pure reducer `(FlowState, Action) → FlowState`
- [ ] 2.2 Tests: navigation push/back sequences, toggle/setState, illegal
      actions are no-ops (never trap), reducer property test over random
      action sequences

## 3. Interactive generation (GenKernel)

- [ ] 3.1 Rule engine emits flows: onboarding → 3-step directed flow;
      player → play/pause toggle variant; storefront → card → detail push;
      dashboard stays single-screen (filter chip toggles range state)
- [ ] 3.2 Tests: determinism holds for flows; every generated flow passes
      `validate()`; routing keywords still hold

## 4. Flow renderer (MetalV0)

- [ ] 4.1 `FlowRenderer`: owns `FlowState`, renders `SpecRenderer` per
      current screen, dispatches actions, animates transitions from
      `MotionTokens` via `withAnimation`
- [ ] 4.2 Buttons/cards with interactions get pressed states and cursor
      affordances; back gesture/button on pushed screens
- [ ] 4.3 GenerateView shows the flow (phone frame navigates live); ⌘R
      variation preserved
- [ ] 4.4 Verify: harness screenshot sequence — tap CTA on generated
      onboarding advances screens with animated transition

## 5. Interactive export (GenKernel + MetalV0)

- [ ] 5.1 `SwiftUIExporter` emits flow: `NavigationStack`, `@State` flow
      variables, inlined reducer, `withAnimation` transitions
- [ ] 5.2 Gate upgrade: every exported template passes `swiftc -typecheck`
      (replaces -parse in tests)

## 6. Hardening

- [ ] 6.1 Decode fuzz corpus test: malformed/truncated/hostile spec JSON
      throws cleanly (no crash, no hang) — includes cyclic route attempts
- [ ] 6.2 Layout matrix smoke test: all templates × window-size grid
      (320×400…1600×1000) render without container overflow (pins the M1
      title-bar collision as a regression)
- [ ] 6.3 Flow property test: N seeded prompts → generate → validate() green

## 7. Validation gate

- [ ] 7.1 `swift test` fully green; `swift build` warning-clean
- [ ] 7.2 README: flows section (spec → reduce/render → export)
- [ ] 7.3 `openspec validate add-interactive-flows --strict` passes
