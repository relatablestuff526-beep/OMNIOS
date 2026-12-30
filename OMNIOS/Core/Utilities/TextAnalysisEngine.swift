import Foundation
import NaturalLanguage

public struct TextAnalysisResult {
    public let languageCode: String
    public let sentimentScore: Double // -1.0 ... +1.0
    public let wordCount: Int
    public let sentenceCount: Int
    public let characterCount: Int
    public let readingTimeSeconds: Int
    public let entities: [String]
    public let topWords: [(word: String, count: Int)]
}

public enum TextAnalysisEngine {
    public static func analyze(_ text: String) -> TextAnalysisResult {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return TextAnalysisResult(languageCode: "—", sentimentScore: 0, wordCount: 0, sentenceCount: 0, characterCount: 0, readingTimeSeconds: 0, entities: [], topWords: [])
        }

        // Dominant language
        let langRec = NLLanguageRecognizer()
        langRec.processString(trimmed)
        let lang = langRec.dominantLanguage?.rawValue.uppercased() ?? "UND"

        // Sentiment (-1..+1)
        let taggerSent = NLTagger(tagSchemes: [.sentimentScore])
        taggerSent.string = trimmed
        let (sentTag, _) = taggerSent.tag(at: trimmed.startIndex, unit: .paragraph, scheme: .sentimentScore)
        let sent = Double(sentTag?.rawValue ?? "0") ?? 0

        // Word count & freq
        let wordTokenizer = NLTokenizer(unit: .word)
        wordTokenizer.string = trimmed
        var words: [String] = []
        wordTokenizer.enumerateTokens(in: trimmed.startIndex..<trimmed.endIndex) { range, _ in
            words.append(String(trimmed[range]).lowercased())
            return true
        }
        let stopWords: Set<String> = ["the","a","an","and","or","of","to","in","is","it","for","on","with","as","at","by","be","this","that"]
        var freq: [String: Int] = [:]
        for w in words where w.count > 2 && !stopWords.contains(w) {
            freq[w, default: 0] += 1
        }
        let top = freq.sorted { $0.value > $1.value }.prefix(10).map { ($0.key, $0.value) }

        // Sentences
        let sentTokenizer = NLTokenizer(unit: .sentence)
        sentTokenizer.string = trimmed
        var sentCount = 0
        sentTokenizer.enumerateTokens(in: trimmed.startIndex..<trimmed.endIndex) { _, _ in
            sentCount += 1; return true
        }

        // Named entities
        let ner = NLTagger(tagSchemes: [.nameType])
        ner.string = trimmed
        var entities: [String] = []
        let options: NLTagger.Options = [.omitPunctuation, .omitWhitespace, .joinNames]
        ner.enumerateTags(in: trimmed.startIndex..<trimmed.endIndex, unit: .word, scheme: .nameType, options: options) { tag, range in
            if let tag, [.personalName, .placeName, .organizationName].contains(tag) {
                let entity = "\(trimmed[range]) (\(tag.rawValue))"
                if !entities.contains(entity) { entities.append(entity) }
            }
            return true
        }

        return TextAnalysisResult(
            languageCode: lang,
            sentimentScore: sent,
            wordCount: words.count,
            sentenceCount: max(1, sentCount),
            characterCount: trimmed.count,
            readingTimeSeconds: max(1, Int((Double(words.count) / 220.0) * 60.0)),
            entities: Array(entities.prefix(20)),
            topWords: top
        )
    }
}
