# screen-spec — Spec Delta

## ADDED Requirements

### Requirement: Screen spec data model

`GenKernel` SHALL define `ScreenSpec` — an immutable, `Codable`, `Sendable`,
`Equatable` value describing one screen: a `ScreenTemplate` discriminator, a
recursive `ViewNode` tree, and `ScreenTokens`. Everything the interpreter
renders and the exporter emits SHALL be a pure function of this value.

#### Scenario: Round-trips through JSON

- **WHEN** a `ScreenSpec` containing every `ViewNode` kind is encoded to
  JSON and decoded back
- **THEN** the decoded value equals the original

### Requirement: Closed node vocabulary

`ViewNode` SHALL be a closed recursive enum covering at minimum: `vstack`,
`hstack`, `zstack` (with spacing/alignment), `text` (with type-scale role),
`button` (label + style role), `card` (child + optional shader fill),
`spacer`, and `shaderSurface` (embedding a `KernelSpec` plus corner radius).
Decoding an unknown node type SHALL fail rather than degrade silently.

#### Scenario: Unknown node type fails decode

- **WHEN** JSON containing a node with an unrecognized `type` discriminator
  is decoded as a `ViewNode`
- **THEN** decoding throws an error

### Requirement: Design tokens ride the spec

`ScreenTokens` SHALL carry palette roles, a type scale, a spacing unit, and
corner radii once per screen; nodes SHALL reference token roles rather than
raw values, so re-theming a screen is a token substitution that leaves the
node tree untouched.

#### Scenario: Token swap re-themes without tree changes

- **WHEN** two `ScreenSpec` values share an identical node tree but different
  `ScreenTokens`
- **THEN** both are valid and their node trees compare equal
