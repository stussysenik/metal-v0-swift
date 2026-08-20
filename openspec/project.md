# Project Context

## Purpose

metal-v0-swift is the seed of a **generative UI runtime for Apple platforms**
("v0 for iOS") — see `THESIS.md` at repo root for the full product thesis.
Today it is a macOS SwiftUI app that generates Metal shader source at runtime,
compiles it on-device, renders it live, and exports artifacts. The roadmap
widens that loop from shaders to whole screens: AI-emitted data specs,
interpreted live by a native renderer, exported as real SwiftUI.

## Tech Stack

- Swift 6 toolchain, Swift 5 language mode, SwiftPM (no Xcode project)
- macOS 14+, SwiftUI + Observation for the shell
- Metal (runtime MSL compilation via `MTLDevice.makeLibrary(source:)`)
- Swift Testing (`@Test`/`#expect`) for tests, GPU-backed where relevant

## Project Conventions

- **Data-oriented:** everything rendered is a pure function of an immutable,
  `Codable`, `Sendable` spec value. No state hidden in objects.
- **Determinism:** seeded generation via `SplitMix64`; same seed → same spec.
  Never use unseeded randomness in the engine.
- **Uniforms over recompiles:** parameter changes flow through uniforms;
  shader pipelines recompile only when the element kind changes.
- **Two targets:** `GenKernel` (engine library — no AppKit/SwiftUI imports)
  and `MetalV0` (thin SwiftUI shell). Tests live in `GenKernelTests`.
- Small files, one type-cluster per file, match existing style.

## Domain Context

The engine's `KernelSpec` → generated MSL → pipeline → pixels loop is the
pattern all future capabilities follow: `spec → validate → render → export`.
AI/ML integration points are protocols with deterministic rule-based
implementations first; real model clients are plumbed in later behind the
same interface.

## Important Constraints

- Generated Swift cannot execute on iOS; runtime behavior must always be
  expressible as interpreted data (App Store guideline 2.5.2 — specs are data).
- GPU tests require a real Metal device (they run on developer Macs; guard
  accordingly).

## External Dependencies

None (SwiftPM, zero third-party packages — keep it that way unless a
proposal argues otherwise).
