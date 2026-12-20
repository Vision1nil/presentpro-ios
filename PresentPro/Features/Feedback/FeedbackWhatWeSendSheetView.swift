//
//  FeedbackWhatWeSendSheetView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/29/26.
//

import SwiftUI

struct FeedbackWhatWeSendSheetView: View {
    let subject: PracticeSubject
    let decaCluster: DecaCluster?
    let prompt: String
    let durationSeconds: Int
    let transcriptText: String
    @Binding var isConsentGiven: Bool

    @Environment(\.dismiss) private var dismiss
    @State private var showFullTranscript = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    headerCard
                    transcriptCard
                    sessionCard
                    metricsCard
                    consentCard
                }
                .padding(.horizontal, 18)
                .padding(.top, 18)
                .padding(.bottom, 28)
            }
            .navigationTitle("What we send")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .toolbarBackground(PresentProTheme.Colors.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .presentationDetents([.medium, .large])
        .presentationBackground(PresentProTheme.Colors.background)
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "lock.fill")
                    .foregroundStyle(PresentProTheme.Colors.accent2)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Only when you tap Generate")
                        .font(.system(.headline, design: .rounded).weight(.semibold))
                        .foregroundStyle(PresentProTheme.Colors.textPrimary)
                    Text("We send this data to create Coach Notes. It’s not used during live coaching.")
                        .font(.system(.subheadline, design: .rounded).weight(.medium))
                        .foregroundStyle(PresentProTheme.Colors.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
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
            HStack(alignment: .firstTextBaseline) {
                Text("Transcript")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
                Spacer()
                Button(showFullTranscript ? "Show less" : "Show more") {
                    showFullTranscript.toggle()
                }
                .font(.system(.caption, design: .rounded).weight(.bold))
                .foregroundStyle(PresentProTheme.Colors.accent2)
                .buttonStyle(.plain)
            }

            Text(transcriptText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "No transcript captured." : transcriptText)
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)
                .lineLimit(showFullTranscript ? nil : 6)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(PresentProTheme.Colors.background.opacity(0.35))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                )
        }
        .padding(16)
        .background(PresentProTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
        )
    }

    private var sessionCard: some View {
        let wordCount = transcriptText.split(whereSeparator: { $0.isWhitespace }).count
        let tokenEstimate = Int((Double(wordCount) * 1.3).rounded(.toNearestOrEven))
        let chunks = TranscriptChunkBuilder.chunks(fullText: transcriptText, tokens: [], durationSeconds: durationSeconds)

        return VStack(alignment: .leading, spacing: 12) {
            Text("Session")
                .font(.system(.headline, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            FeedbackWhatWeSendRow(title: "Subject", value: subject.title)
            if subject == .deca, let decaCluster {
                FeedbackWhatWeSendRow(title: "Cluster", value: decaCluster.title)
            }
            FeedbackWhatWeSendRow(title: subject == .deca ? "Scenario" : "Prompt",
                                  value: prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "—" : prompt)
            FeedbackWhatWeSendRow(title: "Duration", value: timeString(durationSeconds))
            FeedbackWhatWeSendRow(title: "Words", value: "\(wordCount)")
            FeedbackWhatWeSendRow(title: "Token estimate", value: "~\(max(0, tokenEstimate))")
            FeedbackWhatWeSendRow(title: "Transcript chunks", value: "\(chunks.count)")
        }
        .padding(16)
        .background(PresentProTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
        )
    }

    private var metricsCard: some View {
        let record = TranscriptRecord(subject: subject,
                                      prompt: prompt,
                                      durationSeconds: durationSeconds,
                                      fullText: transcriptText.trimmingCharacters(in: .whitespacesAndNewlines),
                                      tokens: [])
        let stats = SpeechStatsAnalyzer.analyze(record: record)

        return VStack(alignment: .leading, spacing: 12) {
            Text("Metrics")
                .font(.system(.headline, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            FeedbackWhatWeSendRow(title: "Average pace", value: "\(Int(stats.averageWPM.rounded())) wpm")
            FeedbackWhatWeSendRow(title: "Filler words", value: "\(stats.fillerWordCount)")
            FeedbackWhatWeSendRow(title: "Weak language", value: "\(stats.weakLanguageCount)")

            Text("Body-language metrics will appear here as PresentPro captures more posture + gesture duration stats.")
                .font(.system(.caption, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
        }
        .padding(16)
        .background(PresentProTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
        )
    }

    private var consentCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle(isOn: $isConsentGiven) {
                Text("I agree to send this to generate feedback")
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
            }
            .tint(PresentProTheme.Colors.accent2)

            Text("We don’t store your transcript on our servers. We send it only to generate feedback.")
                .font(.system(.caption, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .background(PresentProTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
        )
    }

    private func timeString(_ seconds: Int) -> String {
        let minutes = max(0, seconds) / 60
        let remainder = max(0, seconds) % 60
        return String(format: "%d:%02d", minutes, remainder)
    }
}

private struct FeedbackWhatWeSendRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(title)
                .font(.system(.caption, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)
                .frame(width: 118, alignment: .leading)

            Text(value)
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)

            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
        .accessibilityValue(value)
    }
}
