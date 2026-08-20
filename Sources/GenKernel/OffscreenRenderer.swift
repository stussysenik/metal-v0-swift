import Metal

/// Renders one frame of a spec into BGRA8 bytes without a view.
/// Shared by artifact export (PNG) and the engine's smoke tests.
public enum OffscreenRenderer {
    public static func renderBGRA(spec: KernelSpec,
                                  width: Int,
                                  height: Int,
                                  time: Float,
                                  device: MTLDevice) throws -> [UInt8] {
        let pipeline = try KernelCompiler.makePipeline(kind: spec.kind, device: device)

        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .bgra8Unorm, width: width, height: height, mipmapped: false)
        descriptor.usage = .renderTarget
        descriptor.storageMode = device.hasUnifiedMemory ? .shared : .managed
        guard let texture = device.makeTexture(descriptor: descriptor) else {
            throw KernelError.resourceCreationFailed("texture")
        }
        guard let queue = device.makeCommandQueue(),
              let commands = queue.makeCommandBuffer() else {
            throw KernelError.resourceCreationFailed("command buffer")
        }

        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = texture
        pass.colorAttachments[0].loadAction = .clear
        pass.colorAttachments[0].storeAction = .store
        pass.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)

        guard let encoder = commands.makeRenderCommandEncoder(descriptor: pass) else {
            throw KernelError.resourceCreationFailed("render encoder")
        }
        var uniforms = spec.uniforms(time: time, width: Float(width), height: Float(height))
        encoder.setRenderPipelineState(pipeline)
        encoder.setFragmentBytes(&uniforms, length: MemoryLayout<KernelUniforms>.stride, index: 0)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        encoder.endEncoding()

        if !device.hasUnifiedMemory, let blit = commands.makeBlitCommandEncoder() {
            blit.synchronize(resource: texture)
            blit.endEncoding()
        }
        commands.commit()
        commands.waitUntilCompleted()

        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            texture.getBytes(buffer.baseAddress!,
                             bytesPerRow: width * 4,
                             from: MTLRegionMake2D(0, 0, width, height),
                             mipmapLevel: 0)
        }
        return bytes
    }
}
