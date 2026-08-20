# Tasks — add-generative-screens

## 1. Shader surfaces (GenKernel)

- [x] 1.1 Add `aurora` and `shimmer` cases to `ElementKind` (display name, symbol)
- [x] 1.2 Add MSL bodies in `MSLGenerator` (aurora: slow domain-warped fbm
      gradient; shimmer: diagonal highlight sweep over subtle noise)
- [x] 1.3 Verify: `swift test` — existing `allCases`-parameterized GPU tests
      cover both new kinds (compile + non-degenerate render)

## 2. Screen spec model (GenKernel)

- [x] 2.1 `ScreenSpec.swift`: `ScreenTokens` (palette roles, type scale,
      spacing, radii), recursive `ViewNode` enum with discriminated-type
      Codable conformance, `ScreenTemplate` enum, `ScreenSpec` root
- [x] 2.2 Tests: JSON round-trip equality for every node kind; decode of an
      unknown node type fails (schema is closed); seeded spec equality

## 3. Rule-based generation (GenKernel)

- [x] 3.1 `ScreenGenerating` protocol (`async throws`, Sendable) —
      documented as the LLM socket for M3
- [x] 3.2 `RuleBasedScreenGenerator`: FNV-1a prompt hashing; keyword tables
      (template, texture → ElementKind, mood → palette hue); copy templates
      per screen template
- [x] 3.3 Tests: same prompt → identical spec; keyword routing (e.g.
      "meditation onboarding" → hero + waves, "analytics dashboard" →
      dashboard); every generated background/accent spec renders offscreen
      via `OffscreenRenderer`

## 4. Spec renderer (MetalV0)

- [x] 4.1 `MetalPreview`: optional corner radius applied to the MTKView layer
- [x] 4.2 `SpecRenderer.swift`: total SwiftUI interpreter over `ViewNode` +
      tokens; `PhoneFrame` container for previews
- [x] 4.3 Shader-backed components used by the interpreter and gallery:
      hero surface, shader card, glow button, shimmer skeleton row
- [x] 4.4 Verify: `swift build` clean; every `ScreenTemplate` sample spec
      renders in the interpreter (ImageRenderer smoke test in app target or
      manual run)

## 5. App integration (MetalV0)

- [x] 5.1 `AppModel`: sidebar `Destination` enum (generate / components /
      element), generation state (prompt, screen, generator behind the
      protocol)
- [x] 5.2 `GenerateView`: prompt field + suggestion chips → generated screen
      in `PhoneFrame`; regenerate keeps prompt, reseeds
- [x] 5.3 `ComponentsGalleryView`: the shader components composed in real
      SwiftUI layouts
- [x] 5.4 `ContentView`: sectioned sidebar (Generate, Components, Elements);
      existing element playground untouched
- [x] 5.5 Verify: `swift run MetalV0` — prompt → live screen; ⌘R variation

## 6. SwiftUI export (MetalV0 or GenKernel-adjacent)

- [x] 6.1 `SwiftUIExporter`: `ScreenSpec` → SwiftUI source string; wire into
      `ExportService` alongside `.metal` + PNG
- [x] 6.2 Test: exported source for each template passes `swiftc -parse`

## 7. Validation gate

- [x] 7.1 `swift test` fully green; `swift build` warning-clean for touched files
- [x] 7.2 Update `README.md` architecture section (spec → interpret/export loop)
- [x] 7.3 `openspec validate add-generative-screens --strict` still passes
