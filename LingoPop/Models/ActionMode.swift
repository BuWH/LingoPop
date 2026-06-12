import Foundation

enum ActionMode: String, CaseIterable, Identifiable {
    case translate = "translate"
    case japaneseHelper = "japanese"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .translate: return "Auto Translate"
        case .japaneseHelper: return "Japanese Helper"
        }
    }

    var icon: String {
        switch self {
        case .translate: return "text.book.closed"
        case .japaneseHelper: return "character.book.closed.ja"
        }
    }
}
