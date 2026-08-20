import SwiftUI
import GenKernel

extension Color {
    init(rgb: SIMD3<Float>) {
        self.init(red: Double(rgb.x), green: Double(rgb.y), blue: Double(rgb.z))
    }
}

/// Pure SwiftUI interpreter: `UI = f(spec)`. Total over the closed `ViewNode`
/// vocabulary — switch exhaustiveness is the schema validation, so any spec
/// that decodes also renders.
struct SpecRenderer: View {
    let spec: ScreenSpec
    let clock: RenderClock

    var body: some View {
        NodeView(node: spec.root, tokens: spec.tokens, clock: clock)
            .padding(isFullBleed ? 0 : CGFloat(spec.tokens.spacingUnit * 2))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(rgb: spec.tokens.background))
    }

    private var isFullBleed: Bool {
        if case .zstack = spec.root { return true }
        return false
    }
}

private struct NodeView: View {
    let node: ViewNode
    let tokens: ScreenTokens
    let clock: RenderClock

    var body: some View {
        switch node {
        case let .vstack(spacing, alignment, children):
            VStack(alignment: alignment.horizontal, spacing: CGFloat(spacing)) {
                childViews(children)
            }
        case let .hstack(spacing, alignment, children):
            HStack(alignment: alignment.vertical, spacing: CGFloat(spacing)) {
                childViews(children)
            }
        case let .zstack(children):
            ZStack { childViews(children) }
        case let .text(content, role):
            Text(content)
                .font(.system(size: CGFloat(tokens.fontSize(for: role)), weight: role.weight))
                .foregroundStyle(Color(rgb: role == .caption ? tokens.textSecondary : tokens.textPrimary))
                .multilineTextAlignment(.center)
        case let .button(label, role):
            GlowButton(label: label,
                       fill: Color(rgb: role == .primary ? tokens.accent : tokens.surface),
                       text: Color(rgb: role == .primary ? tokens.background : tokens.textPrimary),
                       fontSize: CGFloat(tokens.bodySize),
                       glows: role == .primary)
        case let .card(child, fill):
            ShaderCard(fill: fill, clock: clock,
                       cornerRadius: CGFloat(tokens.cornerRadius),
                       surface: Color(rgb: tokens.surface)) {
                NodeView(node: child, tokens: tokens, clock: clock)
            }
        case .spacer:
            Spacer()
        case let .shaderSurface(spec, cornerRadius, height):
            MetalPreview(spec: spec, clock: clock, cornerRadius: CGFloat(cornerRadius))
                .frame(height: height.map { CGFloat($0) })
        }
    }

    private func childViews(_ children: [ViewNode]) -> some View {
        ForEach(Array(children.enumerated()), id: \.offset) { _, child in
            NodeView(node: child, tokens: tokens, clock: clock)
        }
    }
}

private extension StackAlignment {
    var horizontal: HorizontalAlignment {
        switch self {
        case .leading: .leading
        case .center: .center
        case .trailing: .trailing
        }
    }

    var vertical: VerticalAlignment {
        switch self {
        case .leading: .top
        case .center: .center
        case .trailing: .bottom
        }
    }
}

private extension TextRole {
    var weight: Font.Weight {
        switch self {
        case .title: .bold
        case .headline: .semibold
        case .body, .caption: .regular
        }
    }
}

/// Phone-shaped container for generated-screen previews.
struct PhoneFrame<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .frame(width: 320, height: 660)
            .clipShape(RoundedRectangle(cornerRadius: 40, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 40, style: .continuous)
                    .strokeBorder(.black, lineWidth: 8)
            }
            .overlay(alignment: .top) {
                Capsule()
                    .fill(.black)
                    .frame(width: 88, height: 20)
                    .padding(.top, 14)
            }
            .shadow(color: .black.opacity(0.35), radius: 24, y: 12)
    }
}
