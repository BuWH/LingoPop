import Foundation

enum TextLanguage {
    case chinese
    case japanese
    case other

    static func detect(_ text: String) -> TextLanguage {
        var chineseCount = 0
        var japaneseCount = 0
        let scalars = text.unicodeScalars

        for scalar in scalars {
            let value = scalar.value
            // Hiragana
            if value >= 0x3040 && value <= 0x309F {
                japaneseCount += 1
                continue
            }
            // Katakana
            if value >= 0x30A0 && value <= 0x30FF {
                japaneseCount += 1
                continue
            }
            // CJK Unified Ideographs (shared by Chinese and Japanese)
            if value >= 0x4E00 && value <= 0x9FFF {
                chineseCount += 1
                continue
            }
        }

        // If there are kana characters, it's Japanese
        if japaneseCount > 0 {
            return .japanese
        }
        // If there are CJK characters but no kana, it's Chinese
        if chineseCount > 0 {
            return .chinese
        }
        return .other
    }
}
