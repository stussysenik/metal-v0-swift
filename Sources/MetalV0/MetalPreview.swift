import SwiftUI
import MetalKit
import GenKernel

struct MetalPreview: NSViewRepresentable {
    let spec: KernelSpec
    let clock: RenderClock
    /// Applied to the MTKView's layer: SwiftUI masks over platform views are
    /// compositing-dependent, layer clipping is deterministic.
    var cornerRadius: CGFloat = 0

    func makeCoordinator() -> Renderer {
        Renderer(spec: spec, clock: clock)
    }

    func makeNSView(context: Context) -> MTKView {
        let view = MTKView(frame: .zero, device: context.coordinator.device)
        view.colorPixelFormat = .bgra8Unorm
        view.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        view.preferredFramesPerSecond = 60
        view.delegate = context.coordinator
        view.layer?.masksToBounds = true
        view.layer?.cornerRadius = cornerRadius
        view.layer?.cornerCurve = .continuous
        return view
    }

    func updateNSView(_ view: MTKView, context: Context) {
        context.coordinator.spec = spec
        view.layer?.cornerRadius = cornerRadius
    }
}
