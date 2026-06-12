import Foundation

struct TranslationResult {
    let original: String
    let translated: String
}

struct JapaneseResult {
    let original: String
    let reading: String
    let translation: String
    let grammarPoints: [GrammarPoint]
}

struct GrammarPoint: Identifiable {
    let id = UUID()
    let title: String
    let explanation: String
}
