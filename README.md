# metal-v0-swift

A macOS app that turns a prompt into SwiftUI source backed by compiled Metal shaders.

**Reviewed 2026-11-27** · 2026-08-20 → 2026-08-20 · 1 commit

- **What it is** — SwiftPM package with a pure generation kernel and a thin SwiftUI shell
- **Focus** — Prompt-driven UI that produces disposable images instead of code you own
- **Learning outcome** — Generate a whole screen, reseed variations with ⌘R, export SwiftUI, `.metal` and PNG
- **Innovation** — A total interpreter over a closed recursive `ViewNode` tree renders live; the same tree drives exports gated on `swiftc -parse`
- **Build** — one-day build, 1 commit

## Screenshots / evidence

No captured visual surface — shader frames come out of `swift test`, not the repo

## Run

```sh
swift run MetalV0
swift test
```

## Details

Seven element kinds (plasma, waves, voronoi, nebula, rings, aurora, shimmer), four screen templates. SplitMix64 and FNV-1a seeding makes artifacts reproducible from a spec.
