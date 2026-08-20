import SwiftUI
import GenKernel

/// Prompt → live native screen. The demo loop of the whole project.
struct GenerateView: View {
    @Environment(AppModel.self) private var model

    private static let suggestions = [
        "Calm meditation onboarding",
        "Analytics dashboard",
        "Cosmic music player",
        "Botanical shop storefront",
    ]

    var body: some View {
        @Bindable var model = model
        VStack(spacing: 16) {
            HStack {
                TextField("Describe a screen — e.g. calm meditation onboarding",
                          text: $model.prompt)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit { model.generateScreen() }
                Button("Generate", systemImage: "wand.and.stars") {
                    model.generateScreen()
                }
                .disabled(model.prompt.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .frame(maxWidth: 520)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Self.suggestions, id: \.self) { suggestion in
                        Button(suggestion) {
                            model.prompt = suggestion
                            model.generateScreen()
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                }
            }
            .frame(maxWidth: 620)

            if let error = model.generationError {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            if let screen = model.screen {
                // Scale the fixed-size phone to fit whatever space is left so
                // short windows never push content into the title bar.
                GeometryReader { proxy in
                    let scale = min(1, proxy.size.height / 710, proxy.size.width / 400)
                    PhoneFrame {
                        SpecRenderer(spec: screen, clock: model.clock)
                    }
                    .scaleEffect(scale)
                    .frame(width: proxy.size.width, height: proxy.size.height)
                }
                Text("\(screen.name) · \(screen.template.rawValue) template")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                ContentUnavailableView(
                    "Describe a screen",
                    systemImage: "wand.and.stars",
                    description: Text("Prompt → native SwiftUI screen with live Metal surfaces, exportable as code you own."))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .padding()
    }
}
