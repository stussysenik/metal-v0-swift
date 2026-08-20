import Metal
import Testing
@testable import GenKernel

struct KernelEngineTests {
    /// End-to-end proof per element: generate MSL → compile on the real
    /// device → render a frame offscreen → output is non-degenerate.
    @Test(arguments: ElementKind.allCases)
    func `generated kernel compiles and renders`(kind: ElementKind) throws {
        let device = try #require(MTLCreateSystemDefaultDevice())
        let spec = KernelSpec.random(kind: kind, seed: 42)
        let bytes = try OffscreenRenderer.renderBGRA(
            spec: spec, width: 64, height: 64, time: 1.0, device: device)

        #expect(bytes.count == 64 * 64 * 4)
        #expect(Set(bytes).count > 8, "render should produce a varied image, not a flat fill")
    }

    @Test func `spec generation is deterministic per seed`() {
        #expect(KernelSpec.random(kind: .plasma, seed: 7) == KernelSpec.random(kind: .plasma, seed: 7))
        #expect(KernelSpec.random(kind: .plasma, seed: 7) != KernelSpec.random(kind: .plasma, seed: 8))
    }

    @Test func `shimmer sweep moves over time`() throws {
        let device = try #require(MTLCreateSystemDefaultDevice())
        let spec = KernelSpec.random(kind: .shimmer, seed: 42)
        let early = try OffscreenRenderer.renderBGRA(
            spec: spec, width: 64, height: 64, time: 0.5, device: device)
        let late = try OffscreenRenderer.renderBGRA(
            spec: spec, width: 64, height: 64, time: 1.5, device: device)
        #expect(early != late, "the highlight sweep should move between frames")
    }

    @Test func `generated source embeds engine entry points`() {
        for kind in ElementKind.allCases {
            let source = MSLGenerator.source(for: kind)
            #expect(source.contains("vertexMain"))
            #expect(source.contains("fragmentMain"))
        }
    }
}
