import SwiftUI

struct ActionPickerView: View {
    let text: String
    let settings: SettingsStore
    let onSelect: (ActionMode) -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 4) {
            ForEach(ActionMode.allCases) { mode in
                Button(action: { onSelect(mode) }) {
                    HStack(spacing: 8) {
                        Image(systemName: mode.icon)
                            .font(.system(size: 14))
                            .frame(width: 20)
                        Text(mode.label)
                            .font(.system(size: 13))
                        Spacer()
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.primary.opacity(0.05))
                )
            }
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(.ultraThinMaterial)
        )
        .onExitCommand { onDismiss() }
    }
}
