import simd

/// The visual element families the kernel engine knows how to generate.
public enum ElementKind: String, CaseIterable, Codable, Sendable, Identifiable {
    case plasma, waves, voronoi, nebula, rings, aurora, shimmer

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .plasma: "Plasma"
        case .waves: "Waves"
        case .voronoi: "Voronoi"
        case .nebula: "Nebula"
        case .rings: "Rings"
        case .aurora: "Aurora"
        case .shimmer: "Shimmer"
        }
    }

    public var symbolName: String {
        switch self {
        case .plasma: "flame"
        case .waves: "water.waves"
        case .voronoi: "circle.hexagongrid"
        case .nebula: "cloud"
        case .rings: "circle.circle"
        case .aurora: "moon.haze"
        case .shimmer: "rays"
        }
    }
}

/// Three-stop color palette baked into a generated artifact.
public struct Palette: Codable, Sendable, Equatable {
    public var a: SIMD3<Float>
    public var b: SIMD3<Float>
    public var c: SIMD3<Float>

    public init(a: SIMD3<Float>, b: SIMD3<Float>, c: SIMD3<Float>) {
        self.a = a
        self.b = b
        self.c = c
    }

    public static func random(using rng: inout some RandomNumberGenerator) -> Palette {
        themed(hue: Float.random(in: 0..<1, using: &rng), using: &rng)
    }

    /// Like `random`, but anchored to a hue family (mood-directed generation).
    public static func themed(hue: Float, using rng: inout some RandomNumberGenerator) -> Palette {
        let base = hsv(hue,
                       Float.random(in: 0.5...0.85, using: &rng),
                       Float.random(in: 0.06...0.18, using: &rng))
        let mid = hsv((hue + Float.random(in: 0.05...0.16, using: &rng)).truncatingRemainder(dividingBy: 1),
                      Float.random(in: 0.55...0.9, using: &rng),
                      Float.random(in: 0.45...0.75, using: &rng))
        let accent = hsv((hue + Float.random(in: 0.4...0.6, using: &rng)).truncatingRemainder(dividingBy: 1),
                         Float.random(in: 0.35...0.8, using: &rng),
                         Float.random(in: 0.85...1.0, using: &rng))
        return Palette(a: base, b: mid, c: accent)
    }

    static func hsv(_ h: Float, _ s: Float, _ v: Float) -> SIMD3<Float> {
        let i = (h * 6).rounded(.down)
        let f = h * 6 - i
        let p = v * (1 - s)
        let q = v * (1 - f * s)
        let t = v * (1 - (1 - f) * s)
        switch Int(i) % 6 {
        case 0: return [v, t, p]
        case 1: return [q, v, p]
        case 2: return [p, v, t]
        case 3: return [p, q, v]
        case 4: return [t, p, v]
        default: return [v, p, q]
        }
    }
}

/// Immutable description of one generated visual element.
/// Everything the engine renders is a pure function of this value.
public struct KernelSpec: Codable, Sendable, Equatable {
    public var kind: ElementKind
    public var scale: Float       // spatial zoom, 0.5...8
    public var speed: Float       // animation rate, 0...2
    public var complexity: Float  // octaves / iterations, 1...8
    public var distortion: Float  // domain warp amount, 0...1
    public var seed: Float        // spatial offset baked into the field
    public var palette: Palette

    public init(kind: ElementKind, scale: Float, speed: Float, complexity: Float,
                distortion: Float, seed: Float, palette: Palette) {
        self.kind = kind
        self.scale = scale
        self.speed = speed
        self.complexity = complexity
        self.distortion = distortion
        self.seed = seed
        self.palette = palette
    }

    /// Deterministic: the same seed always yields the same spec.
    public static func random(kind: ElementKind, seed: UInt64) -> KernelSpec {
        var rng = SplitMix64(seed: seed)
        return KernelSpec(
            kind: kind,
            scale: Float.random(in: 1.0...4.0, using: &rng),
            speed: Float.random(in: 0.3...1.2, using: &rng),
            complexity: Float.random(in: 2...6, using: &rng).rounded(),
            distortion: Float.random(in: 0.1...0.8, using: &rng),
            seed: Float.random(in: 0...100, using: &rng),
            palette: .random(using: &rng)
        )
    }
}

/// Uniform block shared with the generated MSL. SIMD4-only members keep the
/// Swift and Metal layouts identical (16-byte aligned, 80-byte stride).
public struct KernelUniforms: Sendable {
    public var timeRes: SIMD4<Float>  // time, width, height, seed
    public var params: SIMD4<Float>   // scale, speed, complexity, distortion
    public var colorA: SIMD4<Float>
    public var colorB: SIMD4<Float>
    public var colorC: SIMD4<Float>
}

public extension KernelSpec {
    func uniforms(time: Float, width: Float, height: Float) -> KernelUniforms {
        KernelUniforms(
            timeRes: [time, width, height, seed],
            params: [scale, speed, complexity, distortion],
            colorA: [palette.a.x, palette.a.y, palette.a.z, 1],
            colorB: [palette.b.x, palette.b.y, palette.b.z, 1],
            colorC: [palette.c.x, palette.c.y, palette.c.z, 1]
        )
    }
}

/// Tiny deterministic RNG so seeded generation is reproducible across runs.
public struct SplitMix64: RandomNumberGenerator {
    private var state: UInt64

    public init(seed: UInt64) { state = seed }

    public mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}
