import Foundation

enum TranslateAction {
    private static let llm = LLMService()

    static func run(text: String, targetLang: String, settings: SettingsStore) async throws -> TranslationResult {
        let systemPrompt = """
        You are a professional translator. Provide accurate, natural-sounding translations.
        Preserve the original paragraph structure and line breaks.
        Only return the translated text without any additional explanation, commentary, or markdown formatting.
        """
        let userPrompt = "Translate the following text to \(targetLang):\n\n\(text)"

        let translated = try await llm.complete(
            systemPrompt: systemPrompt,
            userPrompt: userPrompt,
            endpoint: settings.apiEndpoint,
            apiKey: settings.apiKey,
            model: settings.apiModel
        )
        return TranslationResult(original: text, translated: translated)
    }
}
