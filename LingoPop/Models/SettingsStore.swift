import Foundation
import SwiftUI

final class SettingsStore: ObservableObject {
    @AppStorage("apiKey") var apiKey: String = ""
    @AppStorage("apiEndpoint") var apiEndpoint: String = "https://api.openai.com/v1"
    @AppStorage("apiModel") var apiModel: String = "gpt-4.1-mini"
    @AppStorage("targetLanguage") var targetLanguage: String = "zh-Hans"

    var isConfigured: Bool {
        !apiKey.isEmpty && !apiEndpoint.isEmpty && !apiModel.isEmpty
    }
}
