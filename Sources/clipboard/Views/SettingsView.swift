import SwiftUI

struct SettingsView: View {
    @ObservedObject var shortcutStore: ShortcutStore
    @State private var launchAtLogin = LoginItemManager.shared.isEnabled
    @State private var isRecording = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Préférences")
                .font(.system(size: 13, weight: .semibold))

            Toggle("Lancer au démarrage", isOn: $launchAtLogin)
                .font(.system(size: 12))
                .onChange(of: launchAtLogin) { newValue in
                    LoginItemManager.shared.setEnabled(newValue)
                }

            VStack(alignment: .leading, spacing: 6) {
                Text("Raccourci clavier")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)

                ZStack {
                    Button(action: { isRecording = true }) {
                        Text(isRecording ? "Appuyez sur une touche…" : shortcutStore.combo.displayString)
                            .font(.system(size: 12, design: .monospaced))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.bordered)

                    ShortcutRecorderView(isRecording: $isRecording) { combo in
                        shortcutStore.combo = combo
                    }
                    .frame(width: 0, height: 0)
                }
            }

            Spacer()
        }
        .padding(16)
        .frame(width: 260, height: 170)
    }
}
