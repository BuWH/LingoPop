import Foundation

enum JapaneseAction {
    private static let llm = LLMService()

    static func run(text: String, settings: SettingsStore) async throws -> JapaneseResult {
        let language = TextLanguage.detect(text)

        let systemPrompt: String
        switch language {
        case .japanese:
            systemPrompt = """
            You are a Japanese language learning assistant. The user selected Japanese text.
            Respond in the following JSON format exactly (no markdown, no code fences):
            {
              "reading": "the full text with furigana in parentheses after each kanji word, e.g. 食(た)べる",
              "translation": "Chinese translation of the text",
              "grammar": [
                {"title": "grammar point name", "explanation": "explanation in Chinese"},
                {"title": "grammar point name", "explanation": "explanation in Chinese"}
              ]
            }
            Provide 2-4 grammar points that appear in the text. Focus on the most educational ones.
            All explanations must be in Chinese (Simplified).
            """
        case .chinese, .other:
            systemPrompt = """
            You are a Japanese language learning assistant. The user selected Chinese (or other language) text and wants to learn how to say it in Japanese.
            Respond in the following JSON format exactly (no markdown, no code fences):
            {
              "reading": "the Japanese translation with furigana in parentheses after each kanji word, e.g. 食(た)べる",
              "translation": "the Japanese translation in plain text (without furigana)",
              "grammar": [
                {"title": "grammar point name", "explanation": "explanation in Chinese"},
                {"title": "grammar point name", "explanation": "explanation in Chinese"}
              ]
            }
            Provide 2-4 grammar points used in the Japanese translation. Focus on the most educational ones.
            All explanations must be in Chinese (Simplified).
            """
        }

        let userPrompt = text

        let raw = try await llm.complete(
            systemPrompt: systemPrompt,
            userPrompt: userPrompt,
            endpoint: settings.apiEndpoint,
            apiKey: settings.apiKey,
            model: settings.apiModel
        )

        return try parseJapaneseResponse(raw, original: text)
    }

    private static func parseJapaneseResponse(_ raw: String, original: String) throws -> JapaneseResult {
        // Strip potential markdown code fences
        let cleaned = raw
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let data = cleaned.data(using: .utf8) else {
            throw LLMError.parseError("Invalid UTF-8")
        }

        struct RawResponse: Decodable {
            let reading: String
            let translation: String
            let grammar: [RawGrammar]
        }

        struct RawGrammar: Decodable {
            let title: String
            let explanation: String
        }

        do {
            let parsed = try JSONDecoder().decode(RawResponse.self, from: data)
            let grammarPoints = parsed.grammar.map {
                GrammarPoint(title: $0.title, explanation: $0.explanation)
            }
            return JapaneseResult(
                original: original,
                reading: parsed.reading,
                translation: parsed.translation,
                grammarPoints: grammarPoints
            )
        } catch {
            throw LLMError.parseError(error.localizedDescription)
        }
    }
}
