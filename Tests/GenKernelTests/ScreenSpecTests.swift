import Foundation
import Metal
import Testing
@testable import GenKernel

struct ScreenSpecTests {
    /// A spec exercising every ViewNode kind at least once.
    private static var kitchenSink: ScreenSpec {
        let kernel = KernelSpec.random(kind: .aurora, seed: 9)
        return ScreenSpec(
            name: "KitchenSink",
            template: .hero,
            tokens: ScreenTokens(background: [0.02, 0.03, 0.06], surface: [0.08, 0.09, 0.14],
                                 textPrimary: [0.98, 0.98, 1], textSecondary: [0.7, 0.72, 0.8],
                                 accent: [0.4, 0.75, 1]),
            root: .zstack(children: [
                .shaderSurface(spec: kernel, cornerRadius: 12, height: 200),
                .vstack(spacing: 8, alignment: .center, children: [
                    .text(content: "Title", role: .title),
                    .hstack(spacing: 4, alignment: .leading, children: [
                        .button(label: "Go", role: .primary),
                        .spacer,
                        .card(child: .text(content: "Card", role: .caption), fill: kernel),
                        .card(child: .spacer, fill: nil),
                    ]),
                ]),
            ]))
    }

    @Test func `screen spec round-trips through JSON for every node kind`() throws {
        let spec = Self.kitchenSink
        let data = try JSONEncoder().encode(spec)
        let decoded = try JSONDecoder().decode(ScreenSpec.self, from: data)
        #expect(decoded == spec)
    }

    @Test func `unknown node type fails decode`() {
        let json = Data(#"{"type": "hologram"}"#.utf8)
        #expect(throws: (any Error).self) {
            try JSONDecoder().decode(ViewNode.self, from: json)
        }
    }

    @Test func `token swap re-themes without touching the tree`() {
        var themed = Self.kitchenSink
        themed.tokens.accent = [1, 0, 0]
        themed.tokens.background = [0, 0, 0]
        #expect(themed.root == Self.kitchenSink.root)
        #expect(themed.tokens != Self.kitchenSink.tokens)
    }

    @Test func `embedded kernel specs are collected from the whole tree`() {
        #expect(Self.kitchenSink.root.embeddedKernelSpecs.count == 2)
    }
}

struct ScreenGeneratorTests {
    private let generator = RuleBasedScreenGenerator()

    @Test func `same prompt yields identical spec`() async throws {
        let a = try await generator.generate(prompt: "Calm meditation onboarding")
        let b = try await generator.generate(prompt: "Calm meditation onboarding")
        #expect(a == b)
    }

    @Test func `different prompts yield different specs`() async throws {
        let a = try await generator.generate(prompt: "calm meditation onboarding")
        let b = try await generator.generate(prompt: "cosmic music player")
        #expect(a != b)
    }

    @Test func `keywords route template and texture`() async throws {
        let meditation = try await generator.generate(prompt: "meditation onboarding")
        #expect(meditation.template == .hero)
        #expect(meditation.root.embeddedKernelSpecs.first?.kind == .waves)

        let dashboard = try await generator.generate(prompt: "analytics dashboard")
        #expect(dashboard.template == .dashboard)

        let shop = try await generator.generate(prompt: "botanical shop storefront")
        #expect(shop.template == .cardGrid)

        let player = try await generator.generate(prompt: "cosmic music player")
        #expect(player.template == .player)
        #expect(player.root.embeddedKernelSpecs.first?.kind == .nebula)
    }

    @Test func `arbitrary prompt still produces a valid hero screen`() async throws {
        let spec = try await generator.generate(prompt: "xylophone quux blorp")
        #expect(spec.template == .hero)
        #expect(!spec.root.embeddedKernelSpecs.isEmpty)
    }

    /// Every kernel spec a generated screen embeds must compile and render —
    /// the generator is not allowed to emit shader configs the engine rejects.
    @Test(arguments: ["calm meditation onboarding", "analytics dashboard",
                      "botanical shop storefront", "cosmic music player"])
    func `generated surfaces render offscreen`(prompt: String) async throws {
        let device = try #require(MTLCreateSystemDefaultDevice())
        let spec = try await generator.generate(prompt: prompt)
        let surfaces = spec.root.embeddedKernelSpecs
        #expect(!surfaces.isEmpty)
        for surface in surfaces {
            let bytes = try OffscreenRenderer.renderBGRA(
                spec: surface, width: 32, height: 32, time: 1.0, device: device)
            #expect(Set(bytes).count > 8, "surface \(surface.kind) should not be a flat fill")
        }
    }
}
