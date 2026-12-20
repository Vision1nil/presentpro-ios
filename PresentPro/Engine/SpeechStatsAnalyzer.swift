//
//  SpeechStatsAnalyzer.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/17/26.
//

import Foundation

nonisolated struct PracticeSpeechStats: Codable, Equatable, Sendable {
    let wordCount: Int
    let fillerWordCount: Int
    let fillerEvents: [SpeechLocationEvent]
    let weakLanguageCount: Int
    let weakLanguageEvents: [SpeechLocationEvent]
    let averageWPM: Double
    let wpmSeries: [WPMBucket]
}

nonisolated struct SpeechLocationEvent: Codable, Equatable, Sendable {
    let t: Double
    let phrase: String
}

nonisolated struct WPMBucket: Codable, Equatable, Sendable {
    let t0: Int
    let t1: Int
    let wpm: Double
}

enum SpeechStatsAnalyzer {
    static func analyze(record: TranscriptRecord,
                        wpmBucketSeconds: Int = 10) -> PracticeSpeechStats {
        let trimmed = record.fullText.trimmingCharacters(in: .whitespacesAndNewlines)
        let wordCount = trimmed.isEmpty ? 0 : trimmed.split(whereSeparator: { $0.isWhitespace }).count

        let tokens = normalizedTokens(for: record)
        let timedWords = explode(tokens: tokens)
        let fillerEvents = detectFillerEvents(in: timedWords)
        let weakEvents = detectWeakLanguageEvents(in: timedWords)

        let averageWPM = calculateAverageWPM(wordCount: wordCount,
                                            durationSeconds: record.durationSeconds)

        let series = calculateWPMSeries(words: timedWords,
                                        durationSeconds: record.durationSeconds,
                                        bucketSeconds: wpmBucketSeconds)

        return PracticeSpeechStats(wordCount: wordCount,
                                   fillerWordCount: fillerEvents.count,
                                   fillerEvents: fillerEvents,
                                   weakLanguageCount: weakEvents.count,
                                   weakLanguageEvents: weakEvents,
                                   averageWPM: averageWPM,
                                   wpmSeries: series)
    }
}

private struct TimedWord: Equatable, Sendable {
    let t: Double
    let raw: String
    let normalized: String
}

private extension SpeechStatsAnalyzer {
    static func normalizedTokens(for record: TranscriptRecord) -> [TranscriptToken] {
        let fullTextWords = record.fullText.split(whereSeparator: { $0.isWhitespace }).map(String.init)

        if record.tokens.isEmpty {
            guard !fullTextWords.isEmpty else { return [] }
            return fallbackTokens(from: fullTextWords, durationSeconds: record.durationSeconds)
        }

        let tokenWordCount = record.tokens.lazy.reduce(0) { partial, token in
            partial + max(1, token.text.split(whereSeparator: { $0.isWhitespace }).count)
        }
        if !fullTextWords.isEmpty, tokenWordCount < Int(Double(fullTextWords.count) * 0.65) {
            return fallbackTokens(from: fullTextWords, durationSeconds: record.durationSeconds)
        }

        let maxOffset = record.tokens.map(\.timeOffsetSeconds).max() ?? 0
        if maxOffset <= 0.01, !fullTextWords.isEmpty {
            return fallbackTokens(from: fullTextWords, durationSeconds: record.durationSeconds)
        }

        return record.tokens
    }

    static let fillerSingles: Set<String> = ["um", "uh", "uhm", "umm"]
    static let weakPhrasePatterns: [([String], String)] = [
        (["i", "think"], "i think"),
        (["i", "believe"], "i believe"),
        (["i", "guess"], "i guess"),
        (["maybe"], "maybe"),
        (["kind", "of"], "kind of"),
        (["sort", "of"], "sort of"),
    ]

    static let pronouns: Set<String> = ["i", "we", "you", "they", "he", "she", "it"]
    static let wouldLikePreceders: Set<String> = ["would", "could", "should", "will", "i'd", "we'd", "you'd", "they'd"]
    static let comparisonFollowers: Set<String> = [
        "a", "an", "the", "this", "that", "these", "those",
        "my", "your", "our", "their", "his", "her", "its",
    ]
    static let comparisonPreceders: Set<String> = ["looks", "looked", "look", "seems", "seemed", "seem", "sounds", "sound", "sounded", "felt", "feel", "feels"]
    static let beVerbs: Set<String> = ["is", "was", "were", "am", "are", "be", "been", "being", "it's", "its", "i'm", "im"]
    static let intensifiers: Set<String> = ["really", "basically", "actually", "super", "so", "just", "literally"]

    static func explode(tokens: [TranscriptToken]) -> [TimedWord] {
        tokens.flatMap { token in
            token.text.split(whereSeparator: { $0.isWhitespace }).compactMap { part in
                let raw = String(part)
                let normalized = normalizeWord(raw)
                guard !normalized.isEmpty else { return nil }
                return TimedWord(t: max(0, token.timeOffsetSeconds),
                                 raw: raw,
                                 normalized: normalized)
            }
        }
    }

    static func fallbackTokens(from words: [String], durationSeconds: Int) -> [TranscriptToken] {
        guard !words.isEmpty else { return [] }

        let wordsPerSecond = 2.4
        let estimatedSpeechSeconds = Double(words.count) / wordsPerSecond
        let effectiveSeconds = max(0.8, min(Double(durationSeconds), estimatedSpeechSeconds))
        let perWord = max(0.12, effectiveSeconds / Double(words.count))

        return words.enumerated().map { index, word in
            TranscriptToken(timeOffsetSeconds: Double(index) * perWord,
                            durationSeconds: perWord,
                            text: word)
        }
    }

    static func normalizeWord(_ word: String) -> String {
        let trimmed = word.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "'"))
        return trimmed.trimmingCharacters(in: allowed.inverted)
    }

    static func detectFillerEvents(in words: [TimedWord]) -> [SpeechLocationEvent] {
        guard !words.isEmpty else { return [] }

        var events: [SpeechLocationEvent] = []
        events.reserveCapacity(min(words.count, 12))

        for index in words.indices {
            let word = words[index]
            if fillerSingles.contains(word.normalized) {
                events.append(SpeechLocationEvent(t: word.t, phrase: word.normalized))
                continue
            }

            if word.normalized == "like", isFillerLike(at: index, in: words) {
                events.append(SpeechLocationEvent(t: word.t, phrase: "like"))
            }
        }

        return events
    }

    static func isFillerLike(at index: Int, in words: [TimedWord]) -> Bool {
        guard words.indices.contains(index), words[index].normalized == "like" else { return false }
        let previous = (index > 0) ? words[index - 1] : nil
        let next = (index + 1 < words.count) ? words[index + 1] : nil

        if words[index].raw.hasSuffix(",") || (previous?.raw.hasSuffix(",") ?? false) || (next?.raw.hasPrefix(",") ?? false) {
            return true
        }

        if let prev = previous?.normalized, fillerSingles.contains(prev) {
            return true
        }

        if let prev = previous?.normalized, let next = next?.normalized, next == "to", wouldLikePreceders.contains(prev) {
            return false
        }

        if let prev = previous?.normalized, pronouns.contains(prev) {
            return false
        }

        if let prev = previous?.normalized, comparisonPreceders.contains(prev) {
            return false
        }

        if let next = next?.normalized {
            if comparisonFollowers.contains(next) { return false }
            if next.unicodeScalars.allSatisfy({ CharacterSet.decimalDigits.contains($0) }) { return false }
        }

        if let prev = previous?.normalized, beVerbs.contains(prev),
           let next = next?.normalized, intensifiers.contains(next) {
            return true
        }

        return false
    }

    static func detectWeakLanguageEvents(in words: [TimedWord]) -> [SpeechLocationEvent] {
        guard !words.isEmpty else { return [] }

        let patterns = weakPhrasePatterns.sorted { $0.0.count > $1.0.count }
        var events: [SpeechLocationEvent] = []
        events.reserveCapacity(8)

        var index = 0
        while index < words.count {
            var matched = false
            for (parts, phrase) in patterns {
                guard index + parts.count <= words.count else { continue }
                let slice = words[index..<(index + parts.count)].map(\.normalized)
                if slice == parts {
                    events.append(SpeechLocationEvent(t: words[index].t, phrase: phrase))
                    index += parts.count
                    matched = true
                    break
                }
            }

            if !matched {
                index += 1
            }
        }

        return events
    }

    static func calculateAverageWPM(wordCount: Int, durationSeconds: Int) -> Double {
        guard wordCount > 0, durationSeconds > 0 else { return 0 }
        let wpm = (Double(wordCount) / Double(durationSeconds)) * 60.0
        return roundToTenths(wpm)
    }

    static func calculateWPMSeries(words: [TimedWord],
                                  durationSeconds: Int,
                                  bucketSeconds: Int) -> [WPMBucket] {
        let duration = max(0, durationSeconds)
        let bucketSize = max(1, bucketSeconds)
        guard duration > 0 else { return [] }

        let bucketCount = Int(ceil(Double(duration) / Double(bucketSize)))
        var buckets: [WPMBucket] = []
        buckets.reserveCapacity(bucketCount)

        for bucketIndex in 0..<bucketCount {
            let t0 = bucketIndex * bucketSize
            let t1 = min(duration, t0 + bucketSize)
            let seconds = max(1, t1 - t0)
            let wordCount = words.lazy.filter { word in
                word.t >= Double(t0) && word.t < Double(t1)
            }.count
            let wpm = roundToTenths((Double(wordCount) / Double(seconds)) * 60.0)
            buckets.append(WPMBucket(t0: t0, t1: t1, wpm: wpm))
        }

        return buckets
    }

    static func roundToTenths(_ value: Double) -> Double {
        (value * 10).rounded() / 10
    }
}
