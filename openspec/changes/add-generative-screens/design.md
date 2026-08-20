# Design — add-generative-screens

## Context

The repo's proven pattern is `spec → validate → render → export` for shaders.
This change applies the identical pattern one level up (screens) without
breaking the two-target boundary: all data types and pure logic in
`GenKernel`, all SwiftUI in `MetalV0`.

## Goals / Non-Goals

**Goals:** AI-emittable screen model; total interpreter (any valid spec
renders, never crashes); deterministic generation; compilable export; the
demo loop prompt → pixels → source.

**Non-Goals (later milestones):** brand/design-system ingestion (M2), real
LLM client (M3), iOS/SDK packaging + OTA (M4), persistence, undo, multi-screen
flows.

## Decisions

### D1 — Spec shape: closed enum node tree, not open vocabulary

`ViewNode` is a recursive Swift enum with associated values
(`vstack/hstack/zstack`, `text`, `button`, `card`, `spacer`,
`shaderSurface(KernelSpec, …)`), codable via a discriminated `type` field.
A closed enum keeps the renderer **total** — `switch` exhaustiveness is the
schema validation. Unknown node types fail decode, not render.
*Alternative rejected:* stringly-typed open nodes (Airbnb-style SDUI) —
flexible but pushes validity checking to runtime and makes the exporter
unsound. Extensibility arrives in M2 as an explicit custom-component node.

### D2 — Tokens ride the spec, not the nodes

`ScreenTokens` (palette roles, type scale, spacing unit, corner radii) live
once on `ScreenSpec`; nodes reference roles (`.title`, `.accent`) rather than
raw values. This is what makes M2 brand ingestion a token-swap instead of a
tree rewrite, and keeps generated output consistent by construction.

### D3 — Generation is a protocol; rules are the first implementation

`ScreenGenerating` is `async throws` even though the rule engine is sync —
the signature is the LLM contract. `RuleBasedScreenGenerator` routes
keywords → template (hero / cardGrid / dashboard / player), texture words →
`ElementKind`, mood words → palette hue; seed = FNV-1a of the normalized
prompt so identical prompts reproduce identical screens. No fake latency,
no fake "AI" naming — it is honestly a rule table with a socket.

### D4 — Interpreter clips shaders via layer, not SwiftUI masks

`MetalPreview` gains a corner-radius parameter applied to the `MTKView`
layer (`cornerRadius` + `masksToBounds`). SwiftUI `.clipShape`/`.mask` over
`NSViewRepresentable` content is compositing-dependent and not guaranteed;
layer clipping is deterministic. Each shader surface is its own MTKView —
acceptable for v0 scene counts (single-digit surfaces per screen at 60fps
fullscreen-triangle cost).

### D5 — Export is template emission from the same tree walk

`SwiftUIExporter` walks `ViewNode` and emits source; shader surfaces export
as the existing `.metal` source plus a small host view. Correctness gate:
the test pipes exported source through `swiftc -parse` (syntactic validity
without needing a full app target). Full-compile validation graduates to CI
in a later change.

## Risks / Trade-offs

- **Enum rigidity:** every new node type is a source change. Accepted — the
  wedge surfaces (onboarding, paywall, dashboard, player) need a small
  vocabulary; M2 adds the escape hatch.
- **Multiple MTKViews:** N live views per generated screen. Fine at v0 scale;
  if profiling ever disagrees, the fix is a shared-drawable compositor behind
  the same `ViewNode` contract.
- **`swiftc -parse` < full compile:** parse-valid but type-broken output is
  possible; mitigated by also snapshot-testing the interpreter render of the
  same spec (both consumers walk the same tree, divergence is the bug).

## Migration

Purely additive. Existing element playground, export, and tests unchanged;
new sidebar destinations sit alongside the current element list.
