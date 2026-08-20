import SwiftUI
import GenKernel

struct ControlsView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        HStack(alignment: .top, spacing: 28) {
            Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 8) {
                slider("Scale", value: $model.spec.scale, in: 0.5...8)
                slider("Speed", value: $model.spec.speed, in: 0...2)
                slider("Detail", value: $model.spec.complexity, in: 1...8, step: 1)
                slider("Distortion", value: $model.spec.distortion, in: 0...1)
            }
            .frame(maxWidth: 420)

            VStack(alignment: .leading, spacing: 6) {
                Text("Palette")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                HStack(spacing: 6) {
                    swatch(model.spec.palette.a)
                    swatch(model.spec.palette.b)
                    swatch(model.spec.palette.c)
                }
            }
            Spacer()
        }
        .padding()
    }

    private func slider(_ title: String,
                        value: Binding<Float>,
                        in range: ClosedRange<Float>,
                        step: Float? = nil) -> some View {
        GridRow {
            Text(title)
                .gridColumnAlignment(.trailing)
            if let step {
                Slider(value: value, in: range, step: step) { Text(title) }
                    .labelsHidden()
            } else {
                Slider(value: value, in: range) { Text(title) }
                    .labelsHidden()
            }
            Text(String(format: "%.2f", value.wrappedValue))
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(width: 40, alignment: .trailing)
        }
    }

    private func swatch(_ rgb: SIMD3<Float>) -> some View {
        RoundedRectangle(cornerRadius: 5)
            .fill(Color(red: Double(rgb.x), green: Double(rgb.y), blue: Double(rgb.z)))
            .frame(width: 34, height: 24)
            .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(.quaternary))
    }
}
