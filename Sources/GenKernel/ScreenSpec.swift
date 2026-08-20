import simd

/// Screen archetypes the generator knows how to lay out.
public enum ScreenTemplate: String, Codable, Sendable, CaseIterable, Identifiable {
    case hero, cardGrid, dashboard, player

    public var id: String { rawValue }
}

/// Type-scale roles a text node references; tokens resolve them to sizes.
public enum TextRole: String, Codable, Sendable {
    case title, headline, body, caption
}

/// Button emphasis roles resolved against tokens.
public enum ButtonRole: String, Codable, Sendable {
    case primary, secondary
}

/// Cross-axis alignment for stacks (closed set shared by v/h stacks).
public enum StackAlignment: String, Codable, Sendable {
    case leading, center, trailing
}

/// Design tokens carried once per screen. Nodes reference roles (`.title`,
/// accent, …) rather than raw values, so re-theming is a token substitution
/// that leaves the node tree untouched (M2 brand ingestion).
public struct ScreenTokens: Codable, Sendable, Equatable {
    public var background: SIMD3<Float>
    public var surface: SIMD3<Float>
    public var textPrimary: SIMD3<Float>
    public var textSecondary: SIMD3<Float>
    public var accent: SIMD3<Float>
    public var titleSize: Float
    public var headlineSize: Float
    public var bodySize: Float
    public var captionSize: Float
    public var spacingUnit: Float
    public var cornerRadius: Float

    public init(background: SIMD3<Float>, surface: SIMD3<Float>,
                textPrimary: SIMD3<Float>, textSecondary: SIMD3<Float>,
                accent: SIMD3<Float>,
                titleSize: Float = 32, headlineSize: Float = 17,
                bodySize: Float = 14, captionSize: Float = 11,
                spacingUnit: Float = 8, cornerRadius: Float = 16) {
        self.background = background
        self.surface = surface
        self.textPrimary = textPrimary
        self.textSecondary = textSecondary
        self.accent = accent
        self.titleSize = titleSize
        self.headlineSize = headlineSize
        self.bodySize = bodySize
        self.captionSize = captionSize
        self.spacingUnit = spacingUnit
        self.cornerRadius = cornerRadius
    }

    public func fontSize(for role: TextRole) -> Float {
        switch role {
        case .title: titleSize
        case .headline: headlineSize
        case .body: bodySize
        case .caption: captionSize
        }
    }
}

/// The closed node vocabulary. A recursive enum keeps the interpreter and
/// exporter total: `switch` exhaustiveness is the schema validation, and an
/// unknown `type` fails decode rather than degrading at render time.
public indirect enum ViewNode: Sendable, Equatable {
    case vstack(spacing: Float, alignment: StackAlignment, children: [ViewNode])
    case hstack(spacing: Float, alignment: StackAlignment, children: [ViewNode])
    case zstack(children: [ViewNode])
    case text(content: String, role: TextRole)
    case button(label: String, role: ButtonRole)
    case card(child: ViewNode, fill: KernelSpec?)
    case spacer
    case shaderSurface(spec: KernelSpec, cornerRadius: Float, height: Float?)
}

extension ViewNode: Codable {
    private enum CodingKeys: String, CodingKey {
        case type, spacing, alignment, children, content, role, label, child
        case fill, spec, cornerRadius, height
    }

    private enum Kind: String, Codable {
        case vstack, hstack, zstack, text, button, card, spacer, shaderSurface
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        switch try c.decode(Kind.self, forKey: .type) {
        case .vstack:
            self = .vstack(spacing: try c.decode(Float.self, forKey: .spacing),
                           alignment: try c.decode(StackAlignment.self, forKey: .alignment),
                           children: try c.decode([ViewNode].self, forKey: .children))
        case .hstack:
            self = .hstack(spacing: try c.decode(Float.self, forKey: .spacing),
                           alignment: try c.decode(StackAlignment.self, forKey: .alignment),
                           children: try c.decode([ViewNode].self, forKey: .children))
        case .zstack:
            self = .zstack(children: try c.decode([ViewNode].self, forKey: .children))
        case .text:
            self = .text(content: try c.decode(String.self, forKey: .content),
                         role: try c.decode(TextRole.self, forKey: .role))
        case .button:
            self = .button(label: try c.decode(String.self, forKey: .label),
                           role: try c.decode(ButtonRole.self, forKey: .role))
        case .card:
            self = .card(child: try c.decode(ViewNode.self, forKey: .child),
                         fill: try c.decodeIfPresent(KernelSpec.self, forKey: .fill))
        case .spacer:
            self = .spacer
        case .shaderSurface:
            self = .shaderSurface(spec: try c.decode(KernelSpec.self, forKey: .spec),
                                  cornerRadius: try c.decode(Float.self, forKey: .cornerRadius),
                                  height: try c.decodeIfPresent(Float.self, forKey: .height))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case let .vstack(spacing, alignment, children):
            try c.encode(Kind.vstack, forKey: .type)
            try c.encode(spacing, forKey: .spacing)
            try c.encode(alignment, forKey: .alignment)
            try c.encode(children, forKey: .children)
        case let .hstack(spacing, alignment, children):
            try c.encode(Kind.hstack, forKey: .type)
            try c.encode(spacing, forKey: .spacing)
            try c.encode(alignment, forKey: .alignment)
            try c.encode(children, forKey: .children)
        case let .zstack(children):
            try c.encode(Kind.zstack, forKey: .type)
            try c.encode(children, forKey: .children)
        case let .text(content, role):
            try c.encode(Kind.text, forKey: .type)
            try c.encode(content, forKey: .content)
            try c.encode(role, forKey: .role)
        case let .button(label, role):
            try c.encode(Kind.button, forKey: .type)
            try c.encode(label, forKey: .label)
            try c.encode(role, forKey: .role)
        case let .card(child, fill):
            try c.encode(Kind.card, forKey: .type)
            try c.encode(child, forKey: .child)
            try c.encodeIfPresent(fill, forKey: .fill)
        case .spacer:
            try c.encode(Kind.spacer, forKey: .type)
        case let .shaderSurface(spec, cornerRadius, height):
            try c.encode(Kind.shaderSurface, forKey: .type)
            try c.encode(spec, forKey: .spec)
            try c.encode(cornerRadius, forKey: .cornerRadius)
            try c.encodeIfPresent(height, forKey: .height)
        }
    }
}

public extension ViewNode {
    /// Every `KernelSpec` embedded in this subtree (shader surfaces and card
    /// fills), in tree order. Shared by render validation and export.
    var embeddedKernelSpecs: [KernelSpec] {
        switch self {
        case let .vstack(_, _, children), let .hstack(_, _, children), let .zstack(children):
            children.flatMap(\.embeddedKernelSpecs)
        case let .card(child, fill):
            (fill.map { [$0] } ?? []) + child.embeddedKernelSpecs
        case let .shaderSurface(spec, _, _):
            [spec]
        case .text, .button, .spacer:
            []
        }
    }
}

/// Immutable description of one generated screen. Everything the interpreter
/// renders and the exporter emits is a pure function of this value.
public struct ScreenSpec: Codable, Sendable, Equatable {
    public var name: String
    public var template: ScreenTemplate
    public var tokens: ScreenTokens
    public var root: ViewNode

    public init(name: String, template: ScreenTemplate, tokens: ScreenTokens, root: ViewNode) {
        self.name = name
        self.template = template
        self.tokens = tokens
        self.root = root
    }
}
