import SwiftUI
import GenKernel

struct ContentView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        NavigationSplitView {
            List(selection: $model.destination) {
                Section("Studio") {
                    Label("Generate", systemImage: "wand.and.stars")
                        .tag(Destination.generate)
                    Label("Components", systemImage: "square.grid.2x2")
                        .tag(Destination.components)
                }
                Section("Elements") {
                    ForEach(ElementKind.allCases) { kind in
                        Label(kind.displayName, systemImage: kind.symbolName)
                            .tag(Destination.element(kind))
                    }
                }
            }
            .navigationSplitViewColumnWidth(min: 170, ideal: 200)
        } detail: {
            switch model.destination {
            case .generate, nil:
                GenerateView()
            case .components:
                ComponentsGalleryView()
            case .element:
                VStack(spacing: 0) {
                    MetalPreview(spec: model.spec, clock: model.clock)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    Divider()
                    ControlsView()
                }
            }
        }
        .toolbar {
            ToolbarItemGroup {
                Button("Regenerate", systemImage: "dice") {
                    if case .generate = model.destination {
                        model.generateScreen(reseed: true)
                    } else {
                        model.regenerate()
                    }
                }
                .keyboardShortcut("r")
                .disabled(regenerateDisabled)
                .help("Generate a new variation (⌘R)")

                Button("Export Artifact", systemImage: "square.and.arrow.up") {
                    if case .generate = model.destination, let screen = model.screen {
                        ExportService.exportScreen(screen, time: model.clock.elapsed)
                    } else {
                        ExportService.exportArtifact(spec: model.spec, time: model.clock.elapsed)
                    }
                }
                .keyboardShortcut("e")
                .disabled(exportDisabled)
                .help("Export generated source and a PNG render (⌘E)")
            }
        }
    }

    private var regenerateDisabled: Bool {
        switch model.destination {
        case .generate: model.screen == nil
        case .components: true
        default: false
        }
    }

    private var exportDisabled: Bool {
        switch model.destination {
        case .generate: model.screen == nil
        case .components: true
        default: false
        }
    }
}
