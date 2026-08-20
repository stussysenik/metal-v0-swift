# swiftui-export — Spec Delta

## ADDED Requirements

### Requirement: SwiftUI source export

The system SHALL export any `ScreenSpec` as SwiftUI source code by walking
the same `ViewNode` tree the interpreter renders: token roles become
concrete style values, shader-surface nodes become a host view plus the
generated `.metal` source (already exported today). The artifact SHALL be
code the user owns — no runtime dependency on this project.

#### Scenario: Export produces source for every template

- **WHEN** a sample spec for each `ScreenTemplate` is exported
- **THEN** each yields non-empty SwiftUI source containing a `View`
  declaration and the screen's copy

### Requirement: Exported source is syntactically valid

Exported source SHALL pass `swiftc -parse` for every template — the
automated floor for export correctness (full-compile validation graduates
to CI in a later change).

#### Scenario: swiftc accepts exported source

- **WHEN** exported source is written to a file and checked with
  `swiftc -parse`
- **THEN** the check exits 0

### Requirement: Export is integrated with artifact export

The existing export flow (⌘E) SHALL include the SwiftUI source alongside
the current `.metal` + PNG artifact when a generated screen is active.

#### Scenario: One export, full artifact

- **WHEN** the user exports from the Generate destination
- **THEN** the artifact contains the SwiftUI source, the shader source, and
  a PNG render
