# shader-surfaces — Spec Delta

## ADDED Requirements

### Requirement: Aurora element kind

The engine SHALL provide an `aurora` element kind that generates compilable
MSL rendering a slow, soft, domain-warped gradient field suitable as a
product hero background, driven by the standard `KernelUniforms` (scale,
speed, complexity, distortion, palette) without pipeline recompilation.

#### Scenario: Aurora compiles and renders

- **WHEN** a seeded `KernelSpec` with kind `aurora` is rendered offscreen on
  a real Metal device
- **THEN** the generated MSL compiles and produces a non-degenerate image
  (more than a flat fill)

### Requirement: Shimmer element kind

The engine SHALL provide a `shimmer` element kind that generates compilable
MSL rendering a periodic diagonal highlight sweep over a subtle noise base,
suitable for skeleton-loading placeholders, driven by the standard
`KernelUniforms`.

#### Scenario: Shimmer compiles and renders

- **WHEN** a seeded `KernelSpec` with kind `shimmer` is rendered offscreen
  on a real Metal device
- **THEN** the generated MSL compiles and produces a non-degenerate image

#### Scenario: Shimmer animates over time

- **WHEN** the same `shimmer` spec is rendered at two different time values
- **THEN** the rendered outputs differ (the sweep moves)

### Requirement: New kinds are first-class element kinds

`aurora` and `shimmer` SHALL be cases of `ElementKind` (with display name and
SF Symbol), so existing spec randomization, pipeline caching, export, and
`allCases`-parameterized tests cover them without modification.

#### Scenario: Element playground includes new kinds

- **WHEN** the app sidebar lists `ElementKind.allCases`
- **THEN** Aurora and Shimmer appear and render in the live preview like any
  existing kind
