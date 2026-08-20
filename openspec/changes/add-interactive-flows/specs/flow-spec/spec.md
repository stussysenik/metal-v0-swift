# flow-spec — Spec Delta

## ADDED Requirements

### Requirement: Flow data model

`GenKernel` SHALL define `FlowSpec` — an immutable, `Codable`, `Sendable`,
`Equatable` value describing one interactive prototype: named screens
(id → `ScreenSpec`), an entry screen id, typed flow variables with finite
domains (bool, closed int enum), motion tokens, and interactions. A
single-screen `ScreenSpec` SHALL remain expressible as a one-node flow.

#### Scenario: Flow round-trips through JSON

- **WHEN** a `FlowSpec` containing screens, variables, and every interaction
  kind is encoded and decoded
- **THEN** the decoded value equals the original

### Requirement: Closed interaction vocabulary

Interactions SHALL be data: a closed `Trigger` enum (tap, appear,
delay(seconds)) paired with a closed `Action` enum (navigate(to:transition:),
back, toggle(key), setState(key, value)). Decoding an unknown trigger or
action SHALL fail. No scripting runtime is embedded; a future `script`
action case is the reserved extension point.

#### Scenario: Unknown action fails decode

- **WHEN** JSON containing an unrecognized action discriminator is decoded
- **THEN** decoding throws an error

### Requirement: Flows validate as state machines

`FlowSpec` SHALL provide validation that rejects dangling route targets,
screens unreachable from the entry screen, and references to undeclared
state variables. Generated and decoded flows SHALL be checkable before
rendering.

#### Scenario: Dangling route is rejected

- **WHEN** a flow whose navigate action targets a nonexistent screen id is
  validated
- **THEN** validation reports the dangling route

### Requirement: Motion rides tokens

Transition kinds and spring parameters SHALL live in `MotionTokens` on the
flow; interactions reference motion roles rather than raw curves, so motion
re-theming is a token substitution.

#### Scenario: Motion token swap leaves interactions untouched

- **WHEN** two flows share identical screens and interactions but different
  `MotionTokens`
- **THEN** both are valid and their interaction sets compare equal
