//
//  TranscriptTextNormalizationTests.swift
//  PresentProTests
//
//  Created by Harshit Agrawal on 1/29/26.
//

import Testing
@testable import PresentPro

struct TranscriptTextNormalizationTests {
    @Test
    func containsNormalizedIgnoresPunctuationAndCasing() {
        #expect(TranscriptTextNormalization.containsNormalized(haystack: "Hello, everyone! Today I’ll explain my idea.",
                                                              needle: "hello everyone today i'll explain my idea"))
    }

    @Test
    func containsNormalizedRejectsDifferentContent() {
        #expect(!TranscriptTextNormalization.containsNormalized(haystack: "Hello everyone today",
                                                               needle: "goodbye everyone today"))
    }

    @Test
    func normalizedWordsStripsEmptyTokens() {
        let words = TranscriptTextNormalization.normalizedWords(from: "  ...  ")
        #expect(words.isEmpty)
    }
}

