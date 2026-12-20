//
//  ProfileView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import SwiftData
import SwiftUI

struct ProfileView: View {
    let profile: UserProfile

    @EnvironmentObject private var session: AppSession
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TranscriptSession.createdAt, order: .reverse) private var transcripts: [TranscriptSession]

    @State private var showClearTranscriptsConfirm = false
    @State private var showDeleteTranscriptConfirm = false
    @State private var transcriptsErrorMessage: String?
    @State private var selectedTranscriptRecord: TranscriptRecord?
    @State private var transcriptPendingDelete: TranscriptSession?

    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                header
                detailsCard
                practiceStatsCard
                transcriptsCard
                transcriptHistoryCard
                footerCard
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)
            .padding(.bottom, 28)
        }
        .task {
            do {
                try TranscriptStore(modelContext: modelContext).prune(retentionDays: 7)
            } catch {
                transcriptsErrorMessage = error.localizedDescription
            }
            await session.refreshPracticeTotalSeconds()
        }
        .confirmationDialog("Clear all transcripts?",
                            isPresented: $showClearTranscriptsConfirm,
                            titleVisibility: .visible) {
            Button("Clear all transcripts", role: .destructive) {
                clearTranscripts()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This removes the transcript text stored on-device. This can’t be undone.")
        }
        .confirmationDialog("Delete transcript?",
                            isPresented: $showDeleteTranscriptConfirm,
                            titleVisibility: .visible) {
            Button("Delete transcript", role: .destructive) {
                deletePendingTranscript()
            }
            Button("Cancel", role: .cancel) {
                transcriptPendingDelete = nil
            }
        } message: {
            Text("This removes the selected transcript from this device.")
        }
        .sheet(item: $selectedTranscriptRecord) { record in
            ZStack {
                UserShellBackgroundView()
                TranscriptReviewView(record: record,
                                     doneTitle: "Close",
                                     onDone: { selectedTranscriptRecord = nil })
            }
            .presentationDragIndicator(.visible)
        }
        .overlay {
            if let message = transcriptsErrorMessage {
                VStack(spacing: 10) {
                    Text("Transcript storage issue")
                        .font(.system(.headline, design: .rounded).weight(.semibold))
                        .foregroundStyle(PresentProTheme.Colors.textPrimary)
                    Text(message)
                        .font(.system(.subheadline, design: .rounded).weight(.medium))
                        .foregroundStyle(PresentProTheme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(16)
                .background(PresentProTheme.Colors.surface)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                )
                .padding(18)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        transcriptsErrorMessage = nil
                    }
                }
            }
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 14) {
            ZStack {
                Circle()
                    .fill(PresentProTheme.Colors.surfaceStrong)
                    .frame(width: 64, height: 64)
                Text(String(profile.displayName.prefix(1)).uppercased())
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
            }
            .overlay(
                Circle()
                    .stroke(PresentProTheme.Colors.accent.opacity(0.35), lineWidth: 1)
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(profile.displayName)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
                    .lineLimit(1)

                Text(profile.email ?? "Signed in")
                    .font(.system(.subheadline, design: .rounded).weight(.medium))
                    .foregroundStyle(PresentProTheme.Colors.textSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)
        }
    }

    private var detailsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Account details")
                .font(.system(.headline, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            VStack(spacing: 10) {
                ProfileRowView(label: "First name", value: profile.firstName ?? "Not set")
                ProfileRowView(label: "Last name", value: profile.lastName ?? "Not set")
                ProfileRowView(label: "Date of birth", value: dateOfBirthText)
                ProfileRowView(label: "Role", value: profile.role.rawValue)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PresentProTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
        )
    }

    private var footerCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "lock.shield")
                    .foregroundStyle(PresentProTheme.Colors.accent)
                Text("Privacy-first by default")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
            }

            Text("Practice analysis runs on-device. We’ll add profile editing and more settings once the coaching flow is fully shipped.")
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PresentProTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
        )
    }

    private var dateOfBirthText: String {
        guard let date = profile.dateOfBirth else { return "Not set" }
        return dateFormatter.string(from: date)
    }

    private var transcriptsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "text.bubble")
                    .foregroundStyle(PresentProTheme.Colors.accent2)
                Text("Transcripts")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
            }

            VStack(alignment: .leading, spacing: 8) {
                ProfileRowView(label: "Saved", value: "\(transcripts.count)")
                ProfileRowView(label: "Retention", value: "7 days")
                ProfileRowView(label: "Latest", value: latestTranscriptText)
            }

            Button(role: .destructive) {
                showClearTranscriptsConfirm = true
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "trash")
                        .frame(width: 22)
                    Text("Clear all transcripts")
                        .font(.system(.subheadline, design: .rounded).weight(.semibold))
                }
                .foregroundStyle(PresentProTheme.Colors.danger)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(PresentProTheme.Colors.surface)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(.plain)
            .disabled(transcripts.isEmpty)

            Text("Transcripts stay on-device and are automatically deleted after 7 days.")
                .font(.system(.caption, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PresentProTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
        )
    }

    private var latestTranscriptText: String {
        guard let date = transcripts.first?.createdAt else { return "None yet" }
        return dateFormatter.string(from: date)
    }

    private var transcriptHistoryCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "clock.arrow.circlepath")
                    .foregroundStyle(PresentProTheme.Colors.accent)
                Text("Recent transcripts")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
                Spacer()
                Text("\(min(transcripts.count, 10)) / \(transcripts.count)")
                    .font(.system(.caption, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textSecondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(PresentProTheme.Colors.background.opacity(0.35))
                    .clipShape(Capsule())
            }

            if transcripts.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("No transcripts yet")
                        .font(.system(.subheadline, design: .rounded).weight(.semibold))
                        .foregroundStyle(PresentProTheme.Colors.textPrimary)
                    Text("Run a Self Practice session to record your first transcript.")
                        .font(.system(.subheadline, design: .rounded).weight(.medium))
                        .foregroundStyle(PresentProTheme.Colors.textSecondary)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(PresentProTheme.Colors.background.opacity(0.35))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                )
            } else {
                VStack(spacing: 10) {
                    ForEach(Array(transcripts.prefix(10).enumerated()), id: \.element.id) { index, session in
                        TranscriptHistoryRow(session: session,
                                             isFirst: index == 0,
                                             open: { openTranscript(session) },
                                             requestDelete: { requestDeleteTranscript(session) })
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PresentProTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
        )
    }

    private func clearTranscripts() {
        do {
            try TranscriptStore(modelContext: modelContext).clearAll()
        } catch {
            transcriptsErrorMessage = error.localizedDescription
        }
    }

    private func requestDeleteTranscript(_ session: TranscriptSession) {
        transcriptPendingDelete = session
        showDeleteTranscriptConfirm = true
    }

    private func deletePendingTranscript() {
        guard let session = transcriptPendingDelete else { return }
        transcriptPendingDelete = nil

        modelContext.delete(session)
        do {
            try modelContext.save()
        } catch {
            transcriptsErrorMessage = error.localizedDescription
        }
    }

    private func openTranscript(_ session: TranscriptSession) {
        do {
            let store = TranscriptStore(modelContext: modelContext)
            selectedTranscriptRecord = try store.record(from: session)
        } catch {
            transcriptsErrorMessage = error.localizedDescription
        }
    }

    private var practiceStatsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .foregroundStyle(PresentProTheme.Colors.accent)
                Text("Practice stats")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
            }

            VStack(alignment: .leading, spacing: 8) {
                ProfileRowView(label: "Time", value: practicedTimeText)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PresentProTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
        )
    }

    private var practicedTimeText: String {
        guard let totalSeconds = session.practiceTotalSeconds else { return "Not yet" }
        let minutes = max(0, totalSeconds) / 60
        if minutes < 60 {
            return "\(minutes) min"
        }
        let hours = minutes / 60
        let remainder = minutes % 60
        if remainder == 0 {
            return "\(hours) hr"
        }
        return "\(hours) hr \(remainder) min"
    }
}

private struct TranscriptHistoryRow: View {
    let session: TranscriptSession
    let isFirst: Bool
    let open: () -> Void
    let requestDelete: () -> Void

    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button(action: open) {
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(subjectTitle)
                                .font(.system(.caption, design: .rounded).weight(.bold))
                                .foregroundStyle(PresentProTheme.Colors.textPrimary)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(PresentProTheme.Colors.accent.opacity(isFirst ? 0.24 : 0.16))
                                .clipShape(Capsule())

                            Spacer(minLength: 8)

                            Text(dateFormatter.string(from: session.createdAt))
                                .font(.system(.caption, design: .rounded).weight(.semibold))
                                .foregroundStyle(PresentProTheme.Colors.textSecondary)
                        }

                        Text(detailLine)
                            .font(.system(.subheadline, design: .rounded).weight(.semibold))
                            .foregroundStyle(PresentProTheme.Colors.textPrimary)
                            .lineLimit(1)

                        Text(snippetText)
                            .font(.system(.subheadline, design: .rounded).weight(.medium))
                            .foregroundStyle(PresentProTheme.Colors.textSecondary)
                            .lineLimit(2)
                    }

                    Spacer(minLength: 0)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(PresentProTheme.Colors.background.opacity(0.35))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)

            Button(role: .destructive, action: requestDelete) {
                Image(systemName: "trash")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(PresentProTheme.Colors.danger)
                    .frame(width: 36, height: 36)
                    .background(PresentProTheme.Colors.background.opacity(0.35))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Delete transcript")
        }
    }

    private var subjectTitle: String {
        PracticeSubject(rawValue: session.subjectRaw)?.title ?? "Self Practice"
    }

    private var detailLine: String {
        "\(timeString(session.durationSeconds)) • \(session.fullText.split(whereSeparator: { $0.isWhitespace }).count) words"
    }

    private var snippetText: String {
        let prompt = session.prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        if !prompt.isEmpty {
            return "Prompt: \(prompt)"
        }

        let trimmed = session.fullText.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return "No transcript captured."
        }
        return trimmed
    }

    private func timeString(_ seconds: Int) -> String {
        let minutes = max(0, seconds) / 60
        let remainder = max(0, seconds) % 60
        return String(format: "%d:%02d", minutes, remainder)
    }
}

private struct ProfileRowView: View {
    let label: String
    let value: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(label)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)
                .frame(width: 110, alignment: .leading)

            Text(value)
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(label)
        .accessibilityValue(value)
    }
}

#Preview {
    ZStack {
        UserShellBackgroundView()
        ProfileView(profile: UserProfile(id: UUID(),
                                         email: "test@example.com",
                                         firstName: "Alex",
                                         lastName: "Rivera",
                                         dateOfBirth: Date(),
                                         role: .user))
    }
    .environmentObject(AppSession(supabaseService: AuthSupabaseServicePreview()))
}
