# metal-v0-swift

v0 generation kernel engine: a macOS SwiftUI app that **generates whole native
screens from a prompt** — an AI-emittable spec rendered live by a SwiftUI
interpreter over runtime-compiled Metal shaders, exportable as code you own
(SwiftUI source + `.metal` + PNG).

## Run

```sh
swift run MetalV0     # launches the app
swift test            # GPU-renders every element kind + generated screen surface,
                      # round-trips the spec model, swiftc-parses every export
```

## Architecture

The engine proves one loop, twice: **spec → validate → render → export**.

- **`GenKernel`** (library) — data + pure logic, no UI.
  - *Shaders:* `KernelSpec` is an immutable value describing one visual element
    (kind, scale, speed, complexity, distortion, seed, palette).
    `MSLGenerator` is a pure function `ElementKind → MSL source`;
    `KernelCompiler` turns that source into a render pipeline;
    `OffscreenRenderer` renders a spec to raw pixels (used by export and tests).
  - *Screens:* `ScreenSpec` is an immutable, Codable screen — a closed
    recursive `ViewNode` tree (stacks, text, buttons, cards, spacers, shader
    surfaces embedding `KernelSpec`) plus `ScreenTokens` (palette roles, type
    scale, spacing, radii). Nodes reference token roles, so re-theming is a
    token swap, not a tree rewrite.
  - *Generation:* `ScreenGenerating` is the LLM socket
    (`prompt → ScreenSpec`, async). `RuleBasedScreenGenerator` is the
    deterministic first implementation: keyword → template/texture/mood
    routing, seeded by an FNV-1a hash of the prompt.
  - *Export:* `SwiftUIExporter` walks the same `ViewNode` tree the interpreter
    renders and emits self-contained SwiftUI source (embedded MSL + a small
    runtime host view). Every export must pass `swiftc -parse`.
- **`MetalV0`** (app) — thin SwiftUI shell, `UI = f(spec)` at both levels.
  - *Generate:* prompt field → `SpecRenderer` (a total interpreter over
    `ViewNode`) renders the generated screen live in a phone frame; ⌘R
    reseeds a variation, ⌘E exports the screen artifact.
  - *Components:* the shader-backed product components (hero surface, shader
    card, glow button, shimmer skeleton row) in ordinary SwiftUI layouts.
  - *Elements:* the original shader playground — sliders feed uniforms (no
    recompile), ⌘R regenerates, ⌘E exports `.metal` + PNG.

Element kinds in v0: plasma, waves, voronoi, nebula (domain-warped fbm),
rings, aurora (hero backgrounds), shimmer (skeleton loading).
Screen templates: hero, card grid, dashboard, player.

Seeded generation is deterministic end to end (`SplitMix64`, FNV-1a prompt
hashing), so any artifact — shader or whole screen — can be reproduced from
its spec.
