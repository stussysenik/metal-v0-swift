# screen-generation — Spec Delta

## ADDED Requirements

### Requirement: Generation protocol (LLM socket)

`GenKernel` SHALL define a `ScreenGenerating` protocol —
`func generate(prompt: String) async throws -> ScreenSpec` on a `Sendable`
type — as the single seam where a model client replaces the rule engine in a
later change. App code SHALL depend only on the protocol.

#### Scenario: Generator is swappable

- **WHEN** the app model is constructed with any `ScreenGenerating`
  implementation
- **THEN** the generate flow works unchanged (no rule-engine types referenced
  outside the implementation)

### Requirement: Deterministic rule-based generator

A `RuleBasedScreenGenerator` SHALL map prompts to specs deterministically:
the seed derives from a stable hash (FNV-1a) of the normalized prompt, so an
identical prompt always yields an identical `ScreenSpec` across launches.

#### Scenario: Same prompt, same screen

- **WHEN** `generate(prompt:)` is called twice with the same prompt in
  different process runs
- **THEN** both calls return equal `ScreenSpec` values

### Requirement: Keyword routing

The rule engine SHALL route recognizable intent keywords to structure:
domain words select the `ScreenTemplate` (e.g. onboarding/welcome → hero,
shop/store → card grid, stats/analytics/finance → dashboard,
music/podcast/player → media player); texture words select the background
`ElementKind`; mood words select the palette hue family. Unrecognized
prompts SHALL still produce a valid hero-template screen (no failure path
for arbitrary text).

#### Scenario: Domain keyword selects template

- **WHEN** the prompt contains "analytics dashboard"
- **THEN** the generated spec uses the dashboard template

#### Scenario: Arbitrary prompt still generates

- **WHEN** the prompt contains no recognized keywords
- **THEN** a valid hero-template `ScreenSpec` is returned

### Requirement: Generated specs are renderable

Every spec the generator emits SHALL be renderable: embedded `KernelSpec`
values compile and render offscreen, and the node tree uses only the closed
`ViewNode` vocabulary.

#### Scenario: Generated shader surfaces render on the GPU

- **WHEN** the background and accent `KernelSpec`s of a generated screen are
  rendered via `OffscreenRenderer` on a real Metal device
- **THEN** both produce non-degenerate images
