# spec-renderer — Spec Delta

## ADDED Requirements

### Requirement: Total SwiftUI interpreter

The app SHALL provide `SpecRenderer`, a SwiftUI view that renders any valid
`ScreenSpec` as native SwiftUI (`UI = f(spec)`): exhaustive over the
`ViewNode` vocabulary, resolving token roles to concrete styles, and
embedding live Metal previews for shader-surface nodes. A valid spec SHALL
never crash the renderer.

#### Scenario: Every template renders

- **WHEN** a sample spec for each `ScreenTemplate` is rendered by
  `SpecRenderer`
- **THEN** each produces a laid-out view without error

### Requirement: Shader surfaces clip deterministically

Shader-surface nodes with a corner radius SHALL clip via the Metal view's
layer (corner radius + masks-to-bounds), not SwiftUI masking, so clipping is
guaranteed for platform views.

#### Scenario: Rounded shader card shows rounded corners

- **WHEN** a `shaderSurface` node with nonzero corner radius renders
- **THEN** the live Metal content is clipped to the rounded rect

### Requirement: Generate destination

The app sidebar SHALL gain a Generate destination: a prompt field (with
suggestion chips) that calls the injected `ScreenGenerating` and shows the
resulting screen live inside a phone-shaped frame; regenerate reseeds the
variation while keeping the prompt.

#### Scenario: Prompt to live screen

- **WHEN** the user submits "calm meditation onboarding"
- **THEN** a hero screen with an animated shader background renders in the
  phone frame without a shader pipeline recompile stall on later parameter
  tweaks

### Requirement: Components gallery destination

The app SHALL provide a Components gallery destination showcasing the
shader-backed product components (hero surface, shader card, glow button,
shimmer skeleton row) composed within ordinary SwiftUI layouts.

#### Scenario: Gallery renders all components

- **WHEN** the Components destination is selected
- **THEN** all showcased components render with live animated shader fills
