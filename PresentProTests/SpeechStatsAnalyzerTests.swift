//
//  SpeechStatsAnalyzerTests.swift
//  PresentProTests
//
//  Created by Harshit Agrawal on 1/17/26.
//

import Foundation
import Testing
@testable import PresentPro

struct SpeechStatsAnalyzerTests {
    @Test func wordCountAndAverageWPM() {
        let record = TranscriptRecord(subject: .jobInterviewPrep,
                                      prompt: "",
                                      durationSeconds: 30,
                                      fullText: "Hello world",
                                      tokens: [])

        let stats = SpeechStatsAnalyzer.analyze(record: record)

        #expect(stats.wordCount == 2)
        #expect(stats.averageWPM == 4.0)
    }

    @Test func detectsUmAsFillerWithTimestamp() {
        let tokens = [
            TranscriptToken(timeOffsetSeconds: 0.5, durationSeconds: 0.1, text: "um"),
            TranscriptToken(timeOffsetSeconds: 0.8, durationSeconds: 0.1, text: "hello"),
        ]
        let record = TranscriptRecord(subject: .publicSpeaking,
                                      prompt: "",
                                      durationSeconds: 10,
                                      fullText: "um hello",
                                      tokens: tokens)

        let stats = SpeechStatsAnalyzer.analyze(record: record)

        #expect(stats.fillerWordCount == 1)
        #expect(stats.fillerEvents.first?.phrase == "um")
        #expect(stats.fillerEvents.first?.t == 0.5)
    }

    @Test func likeVerbUsageIsNotCountedAsFiller() {
        let tokens = [
            TranscriptToken(timeOffsetSeconds: 0.0, durationSeconds: 0.1, text: "I"),
            TranscriptToken(timeOffsetSeconds: 0.1, durationSeconds: 0.1, text: "like"),
            TranscriptToken(timeOffsetSeconds: 0.2, durationSeconds: 0.1, text: "apples"),
        ]
        let record = TranscriptRecord(subject: .classPresentation,
                                      prompt: "",
                                      durationSeconds: 10,
                                      fullText: "I like apples",
                                      tokens: tokens)

        let stats = SpeechStatsAnalyzer.analyze(record: record)

        #expect(stats.fillerWordCount == 0)
        #expect(stats.fillerEvents.isEmpty)
    }

    @Test func likeInCasualConstructionIsCountedAsFiller() {
        let tokens = [
            TranscriptToken(timeOffsetSeconds: 0.0, durationSeconds: 0.1, text: "It"),
            TranscriptToken(timeOffsetSeconds: 0.2, durationSeconds: 0.1, text: "was"),
            TranscriptToken(timeOffsetSeconds: 0.4, durationSeconds: 0.1, text: "like"),
            TranscriptToken(timeOffsetSeconds: 0.5, durationSeconds: 0.1, text: "really"),
            TranscriptToken(timeOffsetSeconds: 0.7, durationSeconds: 0.1, text: "hard"),
        ]
        let record = TranscriptRecord(subject: .deca,
                                      prompt: "",
                                      durationSeconds: 10,
                                      fullText: "It was like really hard",
                                      tokens: tokens)

        let stats = SpeechStatsAnalyzer.analyze(record: record)

        #expect(stats.fillerWordCount == 1)
        #expect(stats.fillerEvents.first?.phrase == "like")
        #expect(stats.fillerEvents.first?.t == 0.4)
    }

    @Test func detectsWeakLanguagePhrasesWithTimestamp() {
        let tokens = [
            TranscriptToken(timeOffsetSeconds: 1.0, durationSeconds: 0.1, text: "I"),
            TranscriptToken(timeOffsetSeconds: 1.1, durationSeconds: 0.1, text: "think"),
            TranscriptToken(timeOffsetSeconds: 1.3, durationSeconds: 0.1, text: "this"),
            TranscriptToken(timeOffsetSeconds: 1.4, durationSeconds: 0.1, text: "works"),
        ]
        let record = TranscriptRecord(subject: .jobInterviewPrep,
                                      prompt: "",
                                      durationSeconds: 10,
                                      fullText: "I think this works",
                                      tokens: tokens)

        let stats = SpeechStatsAnalyzer.analyze(record: record)

        #expect(stats.weakLanguageCount == 1)
        #expect(stats.weakLanguageEvents.first?.phrase == "i think")
        #expect(stats.weakLanguageEvents.first?.t == 1.0)
    }

    @Test func computesWPMSeriesInTenSecondBuckets() {
        let tokens = [
            TranscriptToken(timeOffsetSeconds: 0.0, durationSeconds: 0.1, text: "one"),
            TranscriptToken(timeOffsetSeconds: 1.0, durationSeconds: 0.1, text: "two"),
            TranscriptToken(timeOffsetSeconds: 2.0, durationSeconds: 0.1, text: "three"),
            TranscriptToken(timeOffsetSeconds: 3.0, durationSeconds: 0.1, text: "four"),
            TranscriptToken(timeOffsetSeconds: 4.0, durationSeconds: 0.1, text: "five"),
            TranscriptToken(timeOffsetSeconds: 11.0, durationSeconds: 0.1, text: "six"),
            TranscriptToken(timeOffsetSeconds: 12.0, durationSeconds: 0.1, text: "seven"),
        ]
        let record = TranscriptRecord(subject: .publicSpeaking,
                                      prompt: "",
                                      durationSeconds: 20,
                                      fullText: "one two three four five six seven",
                                      tokens: tokens)

        let stats = SpeechStatsAnalyzer.analyze(record: record, wpmBucketSeconds: 10)

        #expect(stats.wpmSeries.count == 2)
        #expect(stats.wpmSeries[0].t0 == 0)
        #expect(stats.wpmSeries[0].t1 == 10)
        #expect(stats.wpmSeries[0].wpm == 30.0)
        #expect(stats.wpmSeries[1].t0 == 10)
        #expect(stats.wpmSeries[1].t1 == 20)
        #expect(stats.wpmSeries[1].wpm == 12.0)
    }
}

