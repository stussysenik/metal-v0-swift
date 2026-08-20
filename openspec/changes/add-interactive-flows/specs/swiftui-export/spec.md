# swiftui-export — Spec Delta

## ADDED Requirements

### Requirement: Interactions export as working code

Exported source for a `FlowSpec` SHALL include the behavior: navigation
(`NavigationStack` or equivalent), `@State` flow variables, the reducer
inlined as plain Swift, and token-driven `withAnimation` transitions. The
exported prototype SHALL be operable when compiled — not a static rendering
of the entry screen.

#### Scenario: Exported onboarding advances on tap

- **WHEN** the exported source of an onboarding flow is compiled and run
- **THEN** tapping the primary button advances to the second screen

## MODIFIED Requirements

### Requirement: Exported source is syntactically valid

Exported source SHALL pass full `swiftc -typecheck` for every template and
flow — upgraded from the previous `swiftc -parse` floor now that full
typechecking is proven cheap and reliable locally. Full-compile-and-run
validation graduates to CI in a later change.

#### Scenario: swiftc typechecks exported source

- **WHEN** exported source is written to a file and checked with
  `swiftc -typecheck`
- **THEN** the check exits 0
