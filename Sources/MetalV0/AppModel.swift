import Foundation
import Observation
import GenKernel

/// Shared wall clock so the live preview and exported artifacts agree on time.
final class RenderClock {
    private let start = CFAbsoluteTimeGetCurrent()
    var elapsed: Float { Float(CFAbsoluteTimeGetCurrent() - start) }
}

enum Destination: Hashable {
    case generate
    case components
    case element(ElementKind)
}

@MainActor
@Observable
final class AppModel {
    var destination: Destination? = .generate {
        didSet {
            if case let .element(kind) = destination, kind != spec.kind {
                spec.kind = kind
            }
        }
    }

    // Element playground
    var spec: KernelSpec = .random(kind: .plasma, seed: 1)
    let clock = RenderClock()

    // Screen generation — depends only on the `ScreenGenerating` protocol,
    // so the M3 LLM client drops in without touching app code.
    var prompt = ""
    private(set) var screen: ScreenSpec?
    private(set) var generationError: String?
    private var variation = 0
    private let generator: any ScreenGenerating

    init(generator: any ScreenGenerating = RuleBasedScreenGenerator()) {
        self.generator = generator
    }

    func regenerate() {
        spec = .random(kind: spec.kind, seed: UInt64.random(in: .min ... .max))
    }

    /// `reseed` keeps the prompt but folds a variation counter into the text
    /// sent to the generator, so any implementation (rules today, LLM later)
    /// sees the same regenerate signal.
    func generateScreen(reseed: Bool = false) {
        let trimmed = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        variation = reseed ? variation + 1 : 0
        let effective = variation == 0 ? trimmed : "\(trimmed) (variation \(variation))"
        Task {
            do {
                screen = try await generator.generate(prompt: effective)
                generationError = nil
            } catch {
                generationError = "\(error)"
            }
        }
    }
}
