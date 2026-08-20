# Add Generative Screens (Thesis M1)

## Why

The engine proves the loop for shaders only. THESIS.md M1 widens it to whole
screens: an AI-emittable data spec rendered live by a SwiftUI interpreter and
exported as real code. This is the load-bearing slice every later milestone
(brand ingestion, real LLM, OTA SDK) builds on, and it turns the repo from a
shader toy into the product demo: prompt → native screen in <1s → export.

## What Changes

- **shader-surfaces:** two product-grade element kinds in `GenKernel` —
  `aurora` (hero/mesh-gradient background) and `shimmer` (skeleton-loading
  sweep) — alongside the existing five.
- **screen-spec:** `ScreenSpec` — an immutable, Codable, seeded node tree
  (stacks, text, buttons, cards, spacers, shader surfaces) plus design tokens
  (palette, type scale, spacing, radii). Embeds `KernelSpec` as the shader
  surface payload.
- **screen-generation:** `ScreenGenerating` protocol (the LLM socket) with a
  deterministic `RuleBasedScreenGenerator` — keyword → template/surface/mood
  routing, prompt-hash seeding. Hard-coded AI, plumbed out in M3.
- **spec-renderer:** `SpecRenderer` — pure SwiftUI interpreter `UI = f(spec)`
  rendering any valid spec, previewed in a phone frame; app gains a Generate
  destination (prompt field → live screen) and a Components gallery.
- **swiftui-export:** exporter emitting compilable SwiftUI source (plus the
  existing `.metal` export) from a `ScreenSpec`.

## Impact

- Affected specs: `shader-surfaces`, `screen-spec`, `screen-generation`,
  `spec-renderer`, `swiftui-export` (all new capabilities)
- Affected code: `Sources/GenKernel/` (KernelSpec, MSLGenerator + new files),
  `Sources/MetalV0/` (AppModel, ContentView, MetalPreview + new views),
  `Tests/GenKernelTests/`
- No new dependencies; macOS-only app target unchanged.
