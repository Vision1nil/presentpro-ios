//
//  TranscriptReviewView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import SwiftUI
import SwiftData
import UIKit

struct TranscriptReviewView: View {
    let record: TranscriptRecord
    let doneTitle: String
    let onDone: () -> Void
    let onPracticeAgain: (() -> Void)?
    let onGetFeedback: ((String) -> Void)?

    init(record: TranscriptRecord,
         doneTitle: String = "Done",
         onDone: @escaping () -> Void,
         onPracticeAgain: (() -> Void)? = nil,
         onGetFeedback: ((String) -> Void)? = nil) {
        self.record = record
        self.doneTitle = doneTitle
        self.onDone = onDone
        self.onPracticeAgain = onPracticeAgain
        self.onGetFeedback = onGetFeedback
        let chunks = TranscriptTimestampChunkBuilder.chunks(from: record)
        _cachedChunks = State(initialValue: chunks)

        let trimmed = record.fullText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            _transcriptText = State(initialValue: record.fullText)
        } else {
            _transcriptText = State(initialValue: chunks.map(\.text).joined(separator: " "))
        }
    }

    @Environment(\.modelContext) private var modelContext

    @State private var toastText: String?
    @State private var cachedChunks: [TranscriptTimestampChunk]
    @State private var transcriptText: String
    @State private var transcriptDraft: String = ""
    @State private var isEditingTranscript = false
    @State private var saveErrorMessage: String?
    @FocusState private var transcriptEditorFocused: Bool

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                header
                metaCard
                transcriptCard
                actions
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)
            .padding(.bottom, 28)
        }
        .overlay(alignment: .bottom) {
            if let toastText {
                ToastView(text: toastText)
                    .padding(.horizontal, 18)
                    .padding(.bottom, 18)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.18), value: toastText)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Transcript")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            Text(record.subject.title)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var metaCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "timer")
                    .foregroundStyle(PresentProTheme.Colors.accent)
                Text("Duration")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
                Spacer()
                Text(timeString(record.durationSeconds))
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textSecondary)
            }

            if !record.prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Prompt")
                        .font(.system(.caption, design: .rounded).weight(.semibold))
                        .foregroundStyle(PresentProTheme.Colors.textSecondary)
                    Text(record.prompt)
                        .font(.system(.subheadline, design: .rounded).weight(.medium))
                        .foregroundStyle(PresentProTheme.Colors.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(12)
                .background(PresentProTheme.Colors.background.opacity(0.35))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                )
            }
        }
        .padding(16)
        .background(PresentProTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
        )
    }

    private var transcriptCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Text("What you said")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)

                Spacer()

                if isEditingTranscript {
                    Button {
                        cancelEditingTranscript()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(PresentProTheme.Colors.textPrimary)
                            .frame(width: 36, height: 36)
                            .background(PresentProTheme.Colors.background.opacity(0.35))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Cancel editing transcript")

                    Button {
                        saveEditedTranscript()
                    } label: {
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(PresentProTheme.Colors.textPrimary)
                            .frame(width: 36, height: 36)
                            .background(PresentProTheme.Colors.background.opacity(0.35))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Save transcript")
                    .disabled(transcriptDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                } else {
                    Button {
                        copyTranscript()
                    } label: {
                        Image(systemName: "doc.on.doc")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(PresentProTheme.Colors.textPrimary)
                            .frame(width: 36, height: 36)
                            .background(PresentProTheme.Colors.background.opacity(0.35))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Copy transcript")

                    Button {
                        beginEditingTranscript()
                    } label: {
                        Image(systemName: "pencil")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(PresentProTheme.Colors.textPrimary)
                            .frame(width: 36, height: 36)
                            .background(PresentProTheme.Colors.background.opacity(0.35))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Edit transcript")
                }
            }

            if isEditingTranscript {
                TextEditor(text: $transcriptDraft)
                    .font(.system(.subheadline, design: .rounded).weight(.medium))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
                    .frame(minHeight: 220)
                    .padding(10)
                    .background(PresentProTheme.Colors.background.opacity(0.35))
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                    )
                    .focused($transcriptEditorFocused)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                            transcriptEditorFocused = true
                        }
                    }

                if let saveErrorMessage {
                    Text(saveErrorMessage)
                        .font(.system(.caption, design: .rounded).weight(.medium))
                        .foregroundStyle(PresentProTheme.Colors.danger)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                Text(transcriptText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "No transcript captured." : transcriptText)
                    .font(.system(.subheadline, design: .rounded).weight(.medium))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(PresentProTheme.Colors.background.opacity(0.35))
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                    )

                if !timestampedChunks.isEmpty {
                    DisclosureGroup {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(timestampedChunks) { chunk in
                                TimestampedLineView(time: timeString(Int(chunk.startSeconds)),
                                                    text: chunk.text)
                            }
                        }
                        .padding(.top, 10)
                    } label: {
                        Text("Show timestamps")
                            .font(.system(.caption, design: .rounded).weight(.semibold))
                            .foregroundStyle(PresentProTheme.Colors.textSecondary)
                    }
                    .padding(12)
                    .background(PresentProTheme.Colors.background.opacity(0.20))
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(PresentProTheme.Colors.textPrimary.opacity(0.08), lineWidth: 1)
                    )
                }
            }
        }
        .padding(16)
        .background(PresentProTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
        )
    }

    private var actions: some View {
        HStack(spacing: 12) {
            if let onGetFeedback {
                Button(doneTitle) {
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    onDone()
                }
                .buttonStyle(ReviewButtonStyle(kind: .secondary))

                Button("Get feedback") {
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    onGetFeedback(transcriptText)
                }
                .buttonStyle(ReviewButtonStyle(kind: .primary))
                .disabled(transcriptText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            } else {
                if let onPracticeAgain {
                    Button("Practice again") {
                        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                        onPracticeAgain()
                    }
                    .buttonStyle(ReviewButtonStyle(kind: .secondary))
                }

                Button(doneTitle) {
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    onDone()
                }
                .buttonStyle(ReviewButtonStyle(kind: .primary))
            }
        }
    }

    private func copyTranscript() {
        let trimmed = transcriptText.trimmingCharacters(in: .whitespacesAndNewlines)
        let text = trimmed.isEmpty ? timestampedChunks.map { "\($0.timeString)  \($0.text)" }.joined(separator: "\n") : transcriptText
        UIPasteboard.general.string = text
        showToast(text: "Copied transcript")
    }

    private func beginEditingTranscript() {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        saveErrorMessage = nil
        transcriptDraft = transcriptText
        isEditingTranscript = true
    }

    private func cancelEditingTranscript() {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        saveErrorMessage = nil
        isEditingTranscript = false
        transcriptDraft = ""
        transcriptEditorFocused = false
    }

    private func saveEditedTranscript() {
        let normalized = transcriptDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return }

        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        do {
            try TranscriptStore(modelContext: modelContext).updateFullText(sessionID: record.id,
                                                                          fullText: normalized)
            transcriptText = normalized
            saveErrorMessage = nil
            isEditingTranscript = false
            transcriptDraft = ""
            transcriptEditorFocused = false
            showToast(text: "Saved transcript")
        } catch {
            saveErrorMessage = error.localizedDescription
        }
    }

    private func showToast(text: String) {
        toastText = text
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
            toastText = nil
        }
    }

    private func timeString(_ seconds: Int) -> String {
        let minutes = max(0, seconds) / 60
        let remainder = max(0, seconds) % 60
        return String(format: "%d:%02d", minutes, remainder)
    }

    private var timestampedChunks: [TranscriptTimestampChunk] {
        cachedChunks
    }
}

private struct TranscriptTimestampChunk: Identifiable, Equatable {
    let id: UUID
    let startSeconds: Double
    let timeString: String
    let text: String

    init(startSeconds: Double, timeString: String, text: String) {
        self.id = UUID()
        self.startSeconds = startSeconds
        self.timeString = timeString
        self.text = text
    }
}

private enum TranscriptTimestampChunkBuilder {
    static func chunks(from record: TranscriptRecord) -> [TranscriptTimestampChunk] {
        let tokens = normalizedTokens(from: record)
        guard !tokens.isEmpty else { return [] }

        let sortedTokens = tokens.sorted { $0.timeOffsetSeconds < $1.timeOffsetSeconds }
        var chunks: [TranscriptTimestampChunk] = []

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
            let timeString = timeStringForSeconds(Int(start))
            chunks.append(TranscriptTimestampChunk(startSeconds: start, timeString: timeString, text: text))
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

    private static func normalizedTokens(from record: TranscriptRecord) -> [TranscriptToken] {
        guard !record.tokens.isEmpty else { return [] }

        let fullTextWords = record.fullText.split(whereSeparator: { $0.isWhitespace }).map(String.init)
        if !fullTextWords.isEmpty {
            let tokenWordCount = record.tokens.lazy.reduce(0) { partial, token in
                partial + max(1, token.text.split(whereSeparator: { $0.isWhitespace }).count)
            }
            if tokenWordCount < Int(Double(fullTextWords.count) * 0.65) {
                return fallbackTokens(from: fullTextWords, durationSeconds: record.durationSeconds)
            }
        }

        let maxOffset = record.tokens.map(\.timeOffsetSeconds).max() ?? 0
        if maxOffset > 0.01 {
            return record.tokens
        }

        guard !fullTextWords.isEmpty else {
            return record.tokens
        }

        return fallbackTokens(from: fullTextWords, durationSeconds: record.durationSeconds)
    }

    private static func fallbackTokens(from words: [String], durationSeconds: Int) -> [TranscriptToken] {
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

    private static func timeStringForSeconds(_ seconds: Int) -> String {
        let minutes = max(0, seconds) / 60
        let remainder = max(0, seconds) % 60
        return String(format: "%d:%02d", minutes, remainder)
    }
}

private struct TimestampedLineView: View {
    let time: String
    let text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(time)
                .font(.system(.caption, design: .rounded).weight(.bold))
                .foregroundStyle(PresentProTheme.Colors.accent2)
                .frame(width: 54, alignment: .leading)

            Text(text)
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)

            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(time)
        .accessibilityValue(text)
    }
}

private struct ReviewButtonStyle: ButtonStyle {
    enum Kind {
        case primary
        case secondary
    }

    let kind: Kind

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, design: .rounded).weight(.semibold))
            .foregroundStyle(foregroundColor)
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(backgroundColor.opacity(configuration.isPressed ? 0.82 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(borderColor.opacity(configuration.isPressed ? 0.55 : 0.30), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .animation(.easeInOut(duration: 0.14), value: configuration.isPressed)
    }

    private var foregroundColor: Color {
        switch kind {
        case .primary:
            return .white
        case .secondary:
            return PresentProTheme.Colors.textPrimary
        }
    }

    private var backgroundColor: Color {
        switch kind {
        case .primary:
            return PresentProTheme.Colors.accent
        case .secondary:
            return PresentProTheme.Colors.background.opacity(0.35)
        }
    }

    private var borderColor: Color {
        switch kind {
        case .primary:
            return PresentProTheme.Colors.accent2
        case .secondary:
            return PresentProTheme.Colors.textPrimary.opacity(0.14)
        }
    }
}

private struct ToastView: View {
    let text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(PresentProTheme.Colors.accent2)
            Text(text)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .background(PresentProTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.25), radius: 14, y: 10)
    }
}

#Preview {
    let tokens = [
        TranscriptToken(timeOffsetSeconds: 0.0, durationSeconds: 0.2, text: "Hello"),
        TranscriptToken(timeOffsetSeconds: 0.25, durationSeconds: 0.2, text: "everyone,"),
        TranscriptToken(timeOffsetSeconds: 1.4, durationSeconds: 0.2, text: "today"),
        TranscriptToken(timeOffsetSeconds: 1.7, durationSeconds: 0.2, text: "I’ll"),
        TranscriptToken(timeOffsetSeconds: 2.0, durationSeconds: 0.2, text: "explain"),
        TranscriptToken(timeOffsetSeconds: 2.4, durationSeconds: 0.2, text: "my"),
        TranscriptToken(timeOffsetSeconds: 2.6, durationSeconds: 0.2, text: "idea."),
        TranscriptToken(timeOffsetSeconds: 6.2, durationSeconds: 0.2, text: "First,"),
        TranscriptToken(timeOffsetSeconds: 6.6, durationSeconds: 0.2, text: "the"),
        TranscriptToken(timeOffsetSeconds: 6.8, durationSeconds: 0.2, text: "problem."),
    ]

    let record = TranscriptRecord(subject: .deca,
                                  prompt: "Explain your solution in 30 seconds.",
                                  durationSeconds: 5 * 60,
                                  fullText: "Hello everyone, today I’ll explain my idea. First, the problem.",
                                  tokens: tokens)

    ZStack {
        UserShellBackgroundView()
        TranscriptReviewView(record: record, onDone: {}, onPracticeAgain: {})
    }
}
