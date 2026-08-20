/// The LLM socket (M3): a model client replaces the rule engine behind this
/// exact signature. App code depends only on this protocol, never on the
/// rule-based implementation below.
public protocol ScreenGenerating: Sendable {
    func generate(prompt: String) async throws -> ScreenSpec
}

/// Deterministic prompt → screen routing. Honestly a rule table with a
/// socket: keywords select template / texture / mood, and the seed is an
/// FNV-1a hash of the normalized prompt, so identical prompts reproduce
/// identical screens across launches.
public struct RuleBasedScreenGenerator: ScreenGenerating {
    public init() {}

    public func generate(prompt: String) async throws -> ScreenSpec {
        let words = Self.normalize(prompt)
        var rng = SplitMix64(seed: Self.fnv1a(words.joined(separator: " ")))
        let template = Self.match(words, in: Self.templateKeywords) ?? .hero
        let texture = Self.match(words, in: Self.textureKeywords) ?? Self.defaultTexture(for: template)
        let hue = Self.match(words, in: Self.moodKeywords) ?? Float.random(in: 0..<1, using: &rng)
        let tokens = Self.tokens(hue: hue)

        let root: ViewNode
        let name: String
        switch template {
        case .hero:
            name = "HeroScreen"
            root = Self.hero(texture: texture, hue: hue, tokens: tokens, rng: &rng)
        case .cardGrid:
            name = "StorefrontScreen"
            root = Self.cardGrid(texture: texture, hue: hue, tokens: tokens, rng: &rng)
        case .dashboard:
            name = "DashboardScreen"
            root = Self.dashboard(texture: texture, hue: hue, tokens: tokens, rng: &rng)
        case .player:
            name = "PlayerScreen"
            root = Self.player(texture: texture, hue: hue, tokens: tokens, rng: &rng)
        }
        return ScreenSpec(name: name, template: template, tokens: tokens, root: root)
    }

    // MARK: - Routing tables

    private static let templateKeywords: [String: ScreenTemplate] = [
        "onboarding": .hero, "welcome": .hero, "intro": .hero, "landing": .hero,
        "signup": .hero, "hero": .hero,
        "shop": .cardGrid, "store": .cardGrid, "storefront": .cardGrid,
        "market": .cardGrid, "browse": .cardGrid, "catalog": .cardGrid, "grid": .cardGrid,
        "dashboard": .dashboard, "analytics": .dashboard, "stats": .dashboard,
        "metrics": .dashboard, "finance": .dashboard, "insights": .dashboard, "tracker": .dashboard,
        "player": .player, "music": .player, "podcast": .player,
        "audio": .player, "radio": .player, "song": .player,
    ]

    private static let textureKeywords: [String: ElementKind] = [
        "plasma": .plasma, "fire": .plasma, "lava": .plasma,
        "waves": .waves, "wave": .waves, "ocean": .waves, "water": .waves,
        "meditation": .waves, "zen": .waves, "breath": .waves,
        "voronoi": .voronoi, "cells": .voronoi, "crystal": .voronoi, "mosaic": .voronoi,
        "nebula": .nebula, "space": .nebula, "cosmic": .nebula,
        "stars": .nebula, "galaxy": .nebula, "clouds": .nebula,
        "rings": .rings, "ripple": .rings, "orbit": .rings, "pulse": .rings,
        "aurora": .aurora, "gradient": .aurora, "glow": .aurora, "sky": .aurora,
        "shimmer": .shimmer, "skeleton": .shimmer,
    ]

    private static let moodKeywords: [String: Float] = [
        "calm": 0.55, "serene": 0.55, "peaceful": 0.55, "cool": 0.55,
        "energetic": 0.02, "bold": 0.02, "vibrant": 0.02, "hot": 0.02,
        "warm": 0.07, "sunset": 0.07, "cozy": 0.07,
        "fresh": 0.33, "nature": 0.33, "botanical": 0.33, "forest": 0.33,
        "night": 0.72, "deep": 0.72, "dream": 0.72, "mystic": 0.72,
        "golden": 0.12, "luxury": 0.12,
        "blue": 0.6, "teal": 0.48, "green": 0.33, "purple": 0.75,
        "pink": 0.9, "red": 0.0, "orange": 0.07,
    ]

    private static func defaultTexture(for template: ScreenTemplate) -> ElementKind {
        switch template {
        case .hero: .aurora
        case .cardGrid: .voronoi
        case .dashboard: .aurora
        case .player: .nebula
        }
    }

    /// First prompt word (in prompt order) that hits the table wins —
    /// deterministic and matches reading order.
    private static func match<T>(_ words: [String], in table: [String: T]) -> T? {
        for word in words {
            if let value = table[word] { return value }
        }
        return nil
    }

    // MARK: - Hashing / normalization

    static func normalize(_ prompt: String) -> [String] {
        prompt.lowercased()
            .split(whereSeparator: { !$0.isLetter && !$0.isNumber })
            .map(String.init)
    }

    static func fnv1a(_ string: String) -> UInt64 {
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in string.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x0000_0100_0000_01b3
        }
        return hash
    }

    // MARK: - Tokens & surfaces

    private static func tokens(hue: Float) -> ScreenTokens {
        ScreenTokens(
            background: Palette.hsv(hue, 0.45, 0.07),
            surface: Palette.hsv(hue, 0.35, 0.14),
            textPrimary: Palette.hsv(hue, 0.05, 0.98),
            textSecondary: Palette.hsv(hue, 0.14, 0.72),
            accent: Palette.hsv(hue, 0.68, 0.95)
        )
    }

    /// A product-grade surface: slow, soft motion tuned for backgrounds and
    /// fills rather than the playground's full parameter range.
    private static func surface(_ kind: ElementKind, hue: Float,
                                rng: inout SplitMix64) -> KernelSpec {
        KernelSpec(
            kind: kind,
            scale: Float.random(in: 1.2...2.4, using: &rng),
            speed: Float.random(in: 0.25...0.5, using: &rng),
            complexity: Float.random(in: 3...6, using: &rng).rounded(),
            distortion: Float.random(in: 0.25...0.6, using: &rng),
            seed: Float.random(in: 0...100, using: &rng),
            palette: .themed(hue: hue, using: &rng)
        )
    }

    private static func pick<T>(_ options: [T], rng: inout SplitMix64) -> T {
        options[Int.random(in: 0..<options.count, using: &rng)]
    }

    // MARK: - Templates

    private static func hero(texture: ElementKind, hue: Float,
                             tokens: ScreenTokens, rng: inout SplitMix64) -> ViewNode {
        let unit = tokens.spacingUnit
        let title = pick(["Find your calm", "Begin the journey",
                          "A quieter mind", "Made for this moment"], rng: &rng)
        let subtitle = pick(["A few minutes a day is all it takes.",
                             "Everything you need, nothing you don't.",
                             "Designed around the way you live."], rng: &rng)
        let cta = pick(["Get Started", "Begin", "Continue"], rng: &rng)
        return .zstack(children: [
            .shaderSurface(spec: surface(texture, hue: hue, rng: &rng), cornerRadius: 0, height: nil),
            .vstack(spacing: unit * 1.5, alignment: .center, children: [
                .spacer,
                .text(content: title, role: .title),
                .text(content: subtitle, role: .body),
                .spacer,
                .button(label: cta, role: .primary),
                .text(content: "No account required", role: .caption),
            ]),
        ])
    }

    private static func cardGrid(texture: ElementKind, hue: Float,
                                 tokens: ScreenTokens, rng: inout SplitMix64) -> ViewNode {
        let unit = tokens.spacingUnit
        let names = ["Featured", "New In", "Popular", "For You"]
        let details = ["Curated weekly", "Just arrived", "Loved by many", "Picked for you"]
        let cards = zip(names, details).map { name, detail in
            ViewNode.card(
                child: .vstack(spacing: unit * 0.5, alignment: .leading, children: [
                    .text(content: name, role: .headline),
                    .text(content: detail, role: .caption),
                ]),
                fill: surface(texture, hue: hue, rng: &rng))
        }
        return .vstack(spacing: unit * 2, alignment: .leading, children: [
            .text(content: pick(["Discover", "Browse", "The Shop"], rng: &rng), role: .title),
            .text(content: "Fresh picks, updated daily", role: .caption),
            .hstack(spacing: unit * 1.5, alignment: .center, children: [cards[0], cards[1]]),
            .hstack(spacing: unit * 1.5, alignment: .center, children: [cards[2], cards[3]]),
            .spacer,
        ])
    }

    private static func dashboard(texture: ElementKind, hue: Float,
                                  tokens: ScreenTokens, rng: inout SplitMix64) -> ViewNode {
        let unit = tokens.spacingUnit
        let stats: [(String, String)] = [
            ("Active now", "\(Int.random(in: 800...9800, using: &rng))"),
            ("Growth", "+\(Int.random(in: 4...36, using: &rng))%"),
            ("Sessions", { let t = Int.random(in: 11...98, using: &rng); return "\(t / 10).\(t % 10)k" }()),
            ("Retention", "\(Int.random(in: 61...97, using: &rng))%"),
        ]
        func statCard(_ stat: (String, String)) -> ViewNode {
            .card(child: .vstack(spacing: unit * 0.5, alignment: .leading, children: [
                .text(content: stat.1, role: .headline),
                .text(content: stat.0, role: .caption),
            ]), fill: nil)
        }
        var shimmer = surface(.shimmer, hue: hue, rng: &rng)
        shimmer.speed = 1.0
        return .vstack(spacing: unit * 2, alignment: .leading, children: [
            .hstack(spacing: unit, alignment: .center, children: [
                .text(content: "Overview", role: .title),
                .spacer,
                .button(label: "This Week", role: .secondary),
            ]),
            .shaderSurface(spec: surface(texture, hue: hue, rng: &rng),
                           cornerRadius: tokens.cornerRadius, height: 150),
            .hstack(spacing: unit * 1.5, alignment: .center, children: [statCard(stats[0]), statCard(stats[1])]),
            .hstack(spacing: unit * 1.5, alignment: .center, children: [statCard(stats[2]), statCard(stats[3])]),
            .shaderSurface(spec: shimmer, cornerRadius: tokens.cornerRadius * 0.5, height: 40),
            .spacer,
        ])
    }

    private static func player(texture: ElementKind, hue: Float,
                               tokens: ScreenTokens, rng: inout SplitMix64) -> ViewNode {
        let unit = tokens.spacingUnit
        let track = pick(["Midnight Bloom", "Solar Winds", "Low Tide",
                          "Glass Gardens", "Afterglow"], rng: &rng)
        let artist = pick(["Iris Vale", "The North Room", "Cassia",
                           "Field Notes", "Juno Park"], rng: &rng)
        return .vstack(spacing: unit * 2, alignment: .center, children: [
            .spacer,
            .shaderSurface(spec: surface(texture, hue: hue, rng: &rng),
                           cornerRadius: tokens.cornerRadius * 1.5, height: 240),
            .vstack(spacing: unit * 0.5, alignment: .center, children: [
                .text(content: track, role: .headline),
                .text(content: artist, role: .caption),
            ]),
            .hstack(spacing: unit * 2, alignment: .center, children: [
                .button(label: "Back", role: .secondary),
                .button(label: "Play", role: .primary),
                .button(label: "Next", role: .secondary),
            ]),
            .spacer,
        ])
    }
}
