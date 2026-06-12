import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var settings: SettingsStore

    var body: some View {
        Form {
            Section("API Configuration") {
                SecureField("API Key", text: $settings.apiKey)
                TextField("API Endpoint", text: $settings.apiEndpoint)
                    .textFieldStyle(.roundedBorder)
                TextField("Model", text: $settings.apiModel)
                    .textFieldStyle(.roundedBorder)
            }

            Section("Translation") {
                Picker("Target Language", selection: $settings.targetLanguage) {
                    Text("Chinese Simplified").tag("zh-Hans")
                    Text("Chinese Traditional").tag("zh-Hant")
                    Text("English").tag("en")
                    Text("Japanese").tag("ja")
                    Text("Korean").tag("ko")
                    Text("French").tag("fr")
                    Text("German").tag("de")
                    Text("Spanish").tag("es")
                }
            }

            Section("Shortcut") {
                HStack {
                    Text("Trigger")
                    Spacer()
                    Text("Cmd + Shift + T")
                        .font(.system(size: 12, design: .monospaced))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.primary.opacity(0.08))
                        )
                }
            }

            Section("About") {
                HStack {
                    Text("LingoPop")
                        .font(.headline)
                    Spacer()
                    Text("v1.0.0")
                        .foregroundStyle(.secondary)
                }
                Text("Select text anywhere, press Cmd+Shift+T to translate or study Japanese.")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .frame(width: 450, height: 420)
    }
}
