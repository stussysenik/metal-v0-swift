import SwiftUI
import GenKernel

/// The shader-backed components composed in ordinary SwiftUI layouts —
/// what generated screens are made of, shown in isolation.
struct ComponentsGalleryView: View {
    @Environment(AppModel.self) private var model

    private static let hero = KernelSpec.random(kind: .aurora, seed: 11)
    private static let cardA = KernelSpec.random(kind: .voronoi, seed: 5)
    private static let cardB = KernelSpec.random(kind: .nebula, seed: 8)
    private static let shimmer = KernelSpec.random(kind: .shimmer, seed: 3)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                section("Hero surface", detail: "aurora element as a product hero") {
                    HeroSurface(spec: Self.hero, clock: model.clock) {
                        VStack(spacing: 10) {
                            Text("Find your calm")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundStyle(.white)
                            GlowButton(label: "Get Started", fill: .white, text: .black)
                        }
                    }
                    .frame(height: 220)
                }

                section("Shader cards", detail: "live fills behind card content") {
                    HStack(spacing: 16) {
                        card(Self.cardA, name: "Featured", detail: "Curated weekly")
                        card(Self.cardB, name: "New In", detail: "Just arrived")
                    }
                }

                section("Glow buttons", detail: "primary glows, secondary stays quiet") {
                    HStack(spacing: 16) {
                        GlowButton(label: "Primary", fill: .indigo, text: .white)
                        GlowButton(label: "Secondary", fill: .gray.opacity(0.3),
                                   text: .primary, glows: false)
                    }
                }

                section("Shimmer skeleton", detail: "loading placeholders that actually move") {
                    VStack(alignment: .leading, spacing: 14) {
                        ShimmerRow(spec: Self.shimmer, clock: model.clock)
                        ShimmerRow(spec: Self.shimmer, clock: model.clock)
                    }
                    .frame(maxWidth: 420)
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func card(_ fill: KernelSpec, name: String, detail: String) -> some View {
        ShaderCard(fill: fill, clock: model.clock) {
            Text(name)
                .font(.headline)
                .foregroundStyle(.white)
            Text(detail)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.75))
        }
        .frame(width: 200)
    }

    private func section(_ title: String, detail: String,
                         @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(detail).font(.caption).foregroundStyle(.secondary)
            }
            content()
        }
    }
}
