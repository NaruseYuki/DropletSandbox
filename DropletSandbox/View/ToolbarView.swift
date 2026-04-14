import SwiftUI

struct ToolbarView: View {
    @Binding var selectedColor: DropletColor
    let onClear: () -> Void

    var body: some View {
        HStack {
            HStack(spacing: 12) {
                ForEach(Array(PresetColors.all.enumerated()), id: \.offset) { _, preset in
                    Circle()
                        .fill(preset.swiftUIColor)
                        .frame(width: 32, height: 32)
                        .overlay(
                            Circle()
                                .stroke(Color.white, lineWidth: selectedColor == preset ? 2.5 : 0)
                        )
                        .onTapGesture {
                            selectedColor = preset
                        }
                }
            }

            Spacer()

            Button(action: onClear) {
                Image(systemName: "trash.circle.fill")
                    .font(.title2)
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .background(.ultraThinMaterial.opacity(0.5))
    }
}
