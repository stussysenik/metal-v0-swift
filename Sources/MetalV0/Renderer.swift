import MetalKit
import os
import GenKernel

/// MTKView delegate: renders the current spec every frame. Pipelines are
/// cached per element kind; parameters flow through uniforms so slider
/// changes never trigger a shader recompile.
final class Renderer: NSObject, MTKViewDelegate {
    var spec: KernelSpec
    let device: MTLDevice?

    private let clock: RenderClock
    private let queue: MTLCommandQueue?
    private var pipelines: [ElementKind: MTLRenderPipelineState] = [:]
    private var failedKinds: Set<ElementKind> = []
    private let log = Logger(subsystem: "metal-v0-swift", category: "Renderer")

    init(spec: KernelSpec, clock: RenderClock) {
        self.spec = spec
        self.clock = clock
        self.device = MTLCreateSystemDefaultDevice()
        self.queue = device?.makeCommandQueue()
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        guard let queue,
              let drawable = view.currentDrawable,
              let pass = view.currentRenderPassDescriptor,
              let pipeline = pipeline(for: spec.kind),
              let commands = queue.makeCommandBuffer(),
              let encoder = commands.makeRenderCommandEncoder(descriptor: pass) else { return }

        var uniforms = spec.uniforms(time: clock.elapsed,
                                     width: Float(view.drawableSize.width),
                                     height: Float(view.drawableSize.height))
        encoder.setRenderPipelineState(pipeline)
        encoder.setFragmentBytes(&uniforms, length: MemoryLayout<KernelUniforms>.stride, index: 0)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        encoder.endEncoding()
        commands.present(drawable)
        commands.commit()
    }

    private func pipeline(for kind: ElementKind) -> MTLRenderPipelineState? {
        if let cached = pipelines[kind] { return cached }
        guard let device, !failedKinds.contains(kind) else { return nil }
        do {
            let pipeline = try KernelCompiler.makePipeline(kind: kind, device: device)
            pipelines[kind] = pipeline
            return pipeline
        } catch {
            failedKinds.insert(kind)
            log.error("Kernel compile failed for \(kind.rawValue, privacy: .public): \(error)")
            return nil
        }
    }
}
