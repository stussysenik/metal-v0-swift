import SwiftUI
import GenKernel

/// The shader-backed product components. The spec interpreter and the
/// Components gallery compose the same views, so what the gallery showcases
/// is exactly what generated screens use.

/// Capsule button; primary buttons glow with their fill color.
struct GlowButton: View {
    let label: String
    let fill: Color
    let text: Color
    var fontSize: CGFloat = 14
    var glows = true

    var body: some View {
        Button(label) {}
            .buttonStyle(.plain)
            .font(.system(size: fontSize, weight: .semibold))
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(fill, in: Capsule())
            .foregroundStyle(text)
            .shadow(color: glows ? fill.opacity(0.55) : .clear, radius: 12, y: 2)
    }
}

/// Rounded card with content pinned bottom-leading over an optional live
/// shader fill; falls back to the flat surface color.
struct ShaderCard<Content: View>: View {
    var fill: KernelSpec?
    let clock: RenderClock
    var cornerRadius: CGFloat = 16
    var surface: Color = .black.opacity(0.25)
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading) { content }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 96, alignment: .bottomLeading)
            .background {
                if let fill {
                    MetalPreview(spec: fill, clock: clock, cornerRadius: cornerRadius)
                } else {
                    surface
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

/// Full-bleed animated surface with content composited on top.
struct HeroSurface<Content: View>: View {
    let spec: KernelSpec
    let clock: RenderClock
    var cornerRadius: CGFloat = 20
    @ViewBuilder var content: Content

    var body: some View {
        ZStack {
            MetalPreview(spec: spec, clock: clock, cornerRadius: cornerRadius)
            content
        }
    }
}

/// Skeleton-loading placeholder row driven by the shimmer element.
struct ShimmerRow: View {
    let spec: KernelSpec
    let clock: RenderClock

    var body: some View {
        HStack(spacing: 12) {
            MetalPreview(spec: spec, clock: clock, cornerRadius: 8)
                .frame(width: 44, height: 44)
            VStack(alignment: .leading, spacing: 8) {
                MetalPreview(spec: spec, clock: clock, cornerRadius: 5)
                    .frame(height: 12)
                MetalPreview(spec: spec, clock: clock, cornerRadius: 5)
                    .frame(height: 12)
                    .padding(.trailing, 80)
            }
        }
    }
}
