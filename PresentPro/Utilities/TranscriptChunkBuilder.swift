//
//  TranscriptChunkBuilder.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/29/26.
//

import Foundation

nonisolated enum TranscriptChunkBuilder {
    static func chunks(from record: TranscriptRecord, fullTextOverride: String? = nil) -> [TranscriptChunk] {
        chunks(fullText: fullTextOverride ?? record.fullText,
               tokens: record.tokens,
               durationSeconds: record.durationSeconds)
    }

    static func chunks(fullText: String,
                       tokens: [TranscriptToken],
                       durationSeconds: Int) -> [TranscriptChunk] {
        let normalizedTokens = normalizedTokens(tokens: tokens,
                                                fullText: fullText,
                                                durationSeconds: durationSeconds)
        guard !normalizedTokens.isEmpty else { return [] }

        let sortedTokens = normalizedTokens.sorted { $0.timeOffsetSeconds < $1.timeOffsetSeconds }
        var chunks: [TranscriptChunk] = []

        let maxChunkSpanSeconds: Double = 8.0
        let maxChunkWords = 26
        let pauseGapSeconds: Double = 1.25

        var currentStart: Double?
        var currentTokens: [String] = []
        var currentWordCount = 0
        var previousEnd: Double?

        func flush() {
            let text = currentTokens.joined(separator: " ").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty else { return }
            let start = currentStart ?? 0
            chunks.append(TranscriptChunk(startSeconds: start, text: text))
        }

        for token in sortedTokens {
            let tokenStart = token.timeOffsetSeconds
            let tokenEnd = token.timeOffsetSeconds + token.durationSeconds
            let gap = previousEnd.map { tokenStart - $0 } ?? 0

            let startedAt = currentStart ?? tokenStart
            let span = tokenStart - startedAt

            let shouldBreak = !currentTokens.isEmpty && (
                gap > pauseGapSeconds ||
                    span >= maxChunkSpanSeconds ||
                    currentWordCount >= maxChunkWords
            )

            if shouldBreak {
                flush()
                currentTokens = []
                currentStart = nil
                currentWordCount = 0
            }

            if currentStart == nil {
                currentStart = tokenStart
            }

            currentTokens.append(token.text)
            currentWordCount += max(1, token.text.split(whereSeparator: { $0.isWhitespace }).count)
            if let prev = previousEnd {
                previousEnd = max(prev, tokenEnd)
            } else {
                previousEnd = tokenEnd
            }

            if token.text.hasSuffix(".") || token.text.hasSuffix("?") || token.text.hasSuffix("!") {
                flush()
                currentTokens = []
                currentStart = nil
                currentWordCount = 0
            }
        }

        if !currentTokens.isEmpty {
            flush()
        }

        return chunks
    }
}

private extension TranscriptChunkBuilder {
    nonisolated static func normalizedTokens(tokens: [TranscriptToken],
                                             fullText: String,
                                             durationSeconds: Int) -> [TranscriptToken] {
        let fullTextWords = fullText.split(whereSeparator: { $0.isWhitespace }).map(String.init)

        if tokens.isEmpty {
            guard !fullTextWords.isEmpty else { return [] }
            return fallbackTokens(from: fullTextWords, durationSeconds: durationSeconds)
        }

        let tokenWordCount = tokens.lazy.reduce(0) { partial, token in
            partial + max(1, token.text.split(whereSeparator: { $0.isWhitespace }).count)
        }
        if !fullTextWords.isEmpty, tokenWordCount < Int(Double(fullTextWords.count) * 0.65) {
            return fallbackTokens(from: fullTextWords, durationSeconds: durationSeconds)
        }

        let maxOffset = tokens.map(\.timeOffsetSeconds).max() ?? 0
        if maxOffset <= 0.01, !fullTextWords.isEmpty {
            return fallbackTokens(from: fullTextWords, durationSeconds: durationSeconds)
        }

        return tokens
    }

    nonisolated static func fallbackTokens(from words: [String], durationSeconds: Int) -> [TranscriptToken] {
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
}
