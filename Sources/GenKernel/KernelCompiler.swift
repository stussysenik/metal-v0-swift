import Metal

public enum KernelError: Error, CustomStringConvertible {
    case noDevice
    case functionNotFound(String)
    case resourceCreationFailed(String)

    public var description: String {
        switch self {
        case .noDevice: "No Metal device available"
        case .functionNotFound(let name): "Generated library is missing function '\(name)'"
        case .resourceCreationFailed(let what): "Failed to create Metal resource: \(what)"
        }
    }
}

/// Compiles generated MSL source into a render pipeline on the given device.
public enum KernelCompiler {
    public static func makePipeline(kind: ElementKind,
                                    device: MTLDevice,
                                    pixelFormat: MTLPixelFormat = .bgra8Unorm) throws -> MTLRenderPipelineState {
        let library = try device.makeLibrary(source: MSLGenerator.source(for: kind), options: nil)
        guard let vertexFn = library.makeFunction(name: "vertexMain") else {
            throw KernelError.functionNotFound("vertexMain")
        }
        guard let fragmentFn = library.makeFunction(name: "fragmentMain") else {
            throw KernelError.functionNotFound("fragmentMain")
        }
        let descriptor = MTLRenderPipelineDescriptor()
        descriptor.label = "genkernel.\(kind.rawValue)"
        descriptor.vertexFunction = vertexFn
        descriptor.fragmentFunction = fragmentFn
        descriptor.colorAttachments[0].pixelFormat = pixelFormat
        return try device.makeRenderPipelineState(descriptor: descriptor)
    }
}
