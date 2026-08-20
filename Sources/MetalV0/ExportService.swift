import AppKit
import Metal
import UniformTypeIdentifiers
import GenKernel

/// Writes a generated artifact to disk: the runtime-generated .metal source
/// plus a high-resolution PNG rendered offscreen at the current time.
@MainActor
enum ExportService {
    static func exportArtifact(spec: KernelSpec, time: Float) {
        let panel = NSSavePanel()
        panel.title = "Export Metal Artifact"
        panel.nameFieldStringValue = "\(spec.kind.rawValue)-artifact"
        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            do {
                try write(to: url.deletingPathExtension(), spec: spec, time: time)
            } catch {
                let alert = NSAlert()
                alert.messageText = "Export failed"
                alert.informativeText = "\(error)"
                alert.runModal()
            }
        }
    }

    /// Full screen artifact: the SwiftUI source (with embedded shaders) plus
    /// the background surface's .metal + PNG, same as element artifacts.
    static func exportScreen(_ screen: ScreenSpec, time: Float) {
        let panel = NSSavePanel()
        panel.title = "Export Screen Artifact"
        panel.nameFieldStringValue = screen.name
        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            do {
                let base = url.deletingPathExtension()
                try SwiftUIExporter.source(for: screen)
                    .write(to: base.appendingPathExtension("swift"), atomically: true, encoding: .utf8)
                if let background = screen.root.embeddedKernelSpecs.first {
                    try write(to: base, spec: background, time: time)
                }
            } catch {
                let alert = NSAlert()
                alert.messageText = "Export failed"
                alert.informativeText = "\(error)"
                alert.runModal()
            }
        }
    }

    private static func write(to base: URL, spec: KernelSpec, time: Float) throws {
        try MSLGenerator.source(for: spec.kind)
            .write(to: base.appendingPathExtension("metal"), atomically: true, encoding: .utf8)

        guard let device = MTLCreateSystemDefaultDevice() else { throw KernelError.noDevice }
        let size = 1600
        let bytes = try OffscreenRenderer.renderBGRA(
            spec: spec, width: size, height: size, time: time, device: device)
        try pngData(bgra: bytes, width: size, height: size)
            .write(to: base.appendingPathExtension("png"))
    }

    private static func pngData(bgra: [UInt8], width: Int, height: Int) throws -> Data {
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedFirst.rawValue
            | CGBitmapInfo.byteOrder32Little.rawValue)
        guard let provider = CGDataProvider(data: Data(bgra) as CFData),
              let image = CGImage(width: width, height: height,
                                  bitsPerComponent: 8, bitsPerPixel: 32,
                                  bytesPerRow: width * 4,
                                  space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: bitmapInfo,
                                  provider: provider,
                                  decode: nil, shouldInterpolate: false,
                                  intent: .defaultIntent) else {
            throw KernelError.resourceCreationFailed("CGImage")
        }
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(
            data, UTType.png.identifier as CFString, 1, nil) else {
            throw KernelError.resourceCreationFailed("PNG destination")
        }
        CGImageDestinationAddImage(destination, image, nil)
        guard CGImageDestinationFinalize(destination) else {
            throw KernelError.resourceCreationFailed("PNG encode")
        }
        return data as Data
    }
}
