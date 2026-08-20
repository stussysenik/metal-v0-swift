import SwiftUI

@main
struct MetalV0App: App {
    @State private var model = AppModel()

    var body: some Scene {
        WindowGroup("Metal v0 — Generation Kernel") {
            ContentView()
                .environment(model)
                .frame(minWidth: 820, minHeight: 560)
        }
    }
}
