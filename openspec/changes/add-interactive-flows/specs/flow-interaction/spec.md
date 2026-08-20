# flow-interaction — Spec Delta

## ADDED Requirements

### Requirement: Pure flow reducer

`GenKernel` SHALL define `FlowState` (current screen, navigation stack,
variable values) and a pure reducer `(FlowState, Action) → FlowState`.
Illegal actions (back at root, undeclared key) SHALL be no-ops, never traps.
The reducer SHALL be testable without any UI framework.

#### Scenario: Navigation sequence reduces predictably

- **WHEN** navigate, navigate, back are applied from the entry state
- **THEN** the resulting state's screen equals the first navigation target
  and the stack depth is one

### Requirement: Interactive interpreter

The app SHALL provide `FlowRenderer`: it renders the current screen via the
spec interpreter, dispatches interactions through the reducer, and animates
screen changes using the flow's motion tokens. `UI = f(spec, flowState)` —
a valid flow SHALL never crash the renderer and every displayed interactive
node SHALL visibly respond to interaction (pressed state, cursor).

#### Scenario: Tap advances an onboarding flow

- **WHEN** the primary button of a generated onboarding flow's first screen
  is tapped
- **THEN** the second screen renders with an animated transition, and back
  returns to the first

### Requirement: Layout robustness across window sizes

The interpreter SHALL keep all generated content within its container across
a defined window-size matrix (small laptop split to full screen). Content
SHALL never overflow into the title bar or clip interactive affordances.

#### Scenario: Small window keeps CTA visible

- **WHEN** a generated hero flow renders in a 640×430 content area
- **THEN** the primary button remains fully visible and clickable

### Requirement: Hostile specs fail safely

The system SHALL fail safely on malformed flow input (truncated JSON,
unknown nodes, cyclic or dangling routes, deeply nested trees): a thrown
error or validation failure — never a crash, hang, or partial render.

#### Scenario: Fuzz corpus never crashes the decoder

- **WHEN** each document in the malformed-spec corpus is decoded and
  validated
- **THEN** every case returns an error and the process stays healthy
