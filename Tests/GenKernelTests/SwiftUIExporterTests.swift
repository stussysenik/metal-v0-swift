import Foundation
import Testing
@testable import GenKernel

struct SwiftUIExporterTests {
    /// One routed prompt per template so export exercises the real
    /// generate → export path.
    private static let prompts: [(ScreenTemplate, String)] = [
        (.hero, "calm meditation onboarding"),
        (.cardGrid, "botanical shop storefront"),
        (.dashboard, "analytics dashboard"),
        (.player, "cosmic music player"),
    ]

    @Test(arguments: prompts.map(\.1))
    func `export emits a View declaration with the screen's copy`(prompt: String) async throws {
        let spec = try await RuleBasedScreenGenerator().generate(prompt: prompt)
        let source = SwiftUIExporter.source(for: spec)
        #expect(source.contains("struct \(spec.name): View"))
        // Every text node's copy must survive into the artifact.
        for case let .text(content, _) in spec.root.flattened {
            #expect(source.contains(content))
        }
    }

    @Test(arguments: prompts)
    func `exported source passes swiftc -parse`(template: ScreenTemplate, prompt: String) async throws {
        let spec = try await RuleBasedScreenGenerator().generate(prompt: prompt)
        #expect(spec.template == template)
        let source = SwiftUIExporter.source(for: spec)

        let file = FileManager.default.temporaryDirectory
            .appendingPathComponent("export-\(template.rawValue)-\(UUID().uuidString).swift")
        try source.write(to: file, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: file) }

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
        process.arguments = ["swiftc", "-parse", file.path]
        let stderr = Pipe()
        process.standardError = stderr
        try process.run()
        process.waitUntilExit()

        let diagnostics = String(data: stderr.fileHandleForReading.readDataToEndOfFile(),
                                 encoding: .utf8) ?? ""
        #expect(process.terminationStatus == 0, "swiftc -parse failed:\n\(diagnostics)")
    }
}

private extension ViewNode {
    /// Depth-first flattening for test assertions over the whole tree.
    var flattened: [ViewNode] {
        switch self {
        case let .vstack(_, _, children), let .hstack(_, _, children), let .zstack(children):
            [self] + children.flatMap(\.flattened)
        case let .card(child, _):
            [self] + child.flattened
        default:
            [self]
        }
    }
}
