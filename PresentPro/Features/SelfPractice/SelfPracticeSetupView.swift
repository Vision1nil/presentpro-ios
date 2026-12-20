//
//  SelfPracticeSetupView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import SwiftUI
import UIKit

struct SelfPracticeSetupView: View {
    let onStart: (SelfPracticeConfig) -> Void
    let onUseRealtimePractice: () -> Void

    @StateObject private var viewModel = SelfPracticeSetupViewModel()
    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                header
                subjectCard
                if viewModel.selectedSubject == .deca {
                    decaClusterCard
                }
                promptCard
                durationCard
                startSection
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)
            .padding(.bottom, 28)
        }
        .onAppear { viewModel.refreshPermissionStates() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Self Practice")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            Text("Timed delivery + on-device transcript.")
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var subjectCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Subject")
                .font(.system(.headline, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            Menu {
                ForEach(PracticeSubject.allCases) { subject in
                    Button(subject.title) {
                        UISelectionFeedbackGenerator().selectionChanged()
                        viewModel.selectedSubject = subject
                        if subject != .deca {
                            viewModel.selectedDecaCluster = nil
                        }
                    }
                }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "tag.fill")
                        .foregroundStyle(PresentProTheme.Colors.accent)
                    Text(viewModel.selectedSubject?.title ?? "Choose one")
                        .font(.system(.subheadline, design: .rounded).weight(.semibold))
                        .foregroundStyle(viewModel.selectedSubject == nil ? PresentProTheme.Colors.textSecondary : PresentProTheme.Colors.textPrimary)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(PresentProTheme.Colors.textSecondary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(PresentProTheme.Colors.background.opacity(0.35))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)

            if viewModel.selectedSubject == nil {
                Text("Pick a subject to shape your future coaching plan.")
                    .font(.system(.caption, design: .rounded).weight(.medium))
                    .foregroundStyle(PresentProTheme.Colors.textTertiary)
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

    private var decaClusterCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("DECA cluster")
                .font(.system(.headline, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            Menu {
                ForEach(DecaCluster.allCases) { cluster in
                    Button(cluster.title) {
                        UISelectionFeedbackGenerator().selectionChanged()
                        viewModel.selectedDecaCluster = cluster
                    }
                }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "briefcase.fill")
                        .foregroundStyle(PresentProTheme.Colors.accent)
                    Text(viewModel.selectedDecaCluster?.title ?? "Choose one")
                        .font(.system(.subheadline, design: .rounded).weight(.semibold))
                        .foregroundStyle(viewModel.selectedDecaCluster == nil ? PresentProTheme.Colors.textSecondary : PresentProTheme.Colors.textPrimary)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(PresentProTheme.Colors.textSecondary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(PresentProTheme.Colors.background.opacity(0.35))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)

            if viewModel.selectedDecaCluster == nil {
                Text("Required for DECA feedback.")
                    .font(.system(.caption, design: .rounded).weight(.medium))
                    .foregroundStyle(PresentProTheme.Colors.textTertiary)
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

    private var promptCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("Prompt (optional)")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
                Spacer()
                wordCounter
            }

            ZStack(alignment: .topLeading) {
                if viewModel.prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text("What are you presenting? What question are you answering?")
                        .font(.system(.subheadline, design: .rounded).weight(.medium))
                        .foregroundStyle(PresentProTheme.Colors.textTertiary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .allowsHitTesting(false)
                }

                TextEditor(text: $viewModel.prompt)
                    .font(.system(.subheadline, design: .rounded).weight(.medium))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .frame(minHeight: 96, maxHeight: 120, alignment: .top)
            }
            .background(PresentProTheme.Colors.background.opacity(0.35))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(promptBorderColor, lineWidth: 1)
            )

            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .foregroundStyle(PresentProTheme.Colors.accent2)
                Text("Aim for 25–30 words. We’ll use this later for better feedback.")
                    .font(.system(.caption, design: .rounded).weight(.medium))
                    .foregroundStyle(PresentProTheme.Colors.textSecondary)
            }

            if viewModel.wordCount > SelfPracticeSetupViewModel.maximumWords {
                Text("Keep it under 30 words.")
                    .font(.system(.caption, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.danger)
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

    private var wordCounter: some View {
        Text("\(viewModel.wordCount) / \(SelfPracticeSetupViewModel.maximumWords)")
            .font(.system(.caption, design: .rounded).weight(.semibold))
            .foregroundStyle(wordCounterColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(PresentProTheme.Colors.background.opacity(0.35))
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(wordCounterColor.opacity(0.30), lineWidth: 1)
            )
            .accessibilityLabel("Word count \(viewModel.wordCount) out of \(SelfPracticeSetupViewModel.maximumWords)")
    }

    private var durationCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "timer")
                    .foregroundStyle(PresentProTheme.Colors.accent)
                Text("Duration")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
                Spacer()
                Text("\(viewModel.durationMinutes) min")
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textSecondary)
            }

            Slider(value: $viewModel.durationMinutesDouble,
                   in: Double(SelfPracticeSetupViewModel.minimumMinutes)...Double(SelfPracticeSetupViewModel.maximumMinutes),
                   step: 1)
            .tint(PresentProTheme.Colors.accent2)
            .onChange(of: viewModel.durationMinutes) { _, _ in
                UISelectionFeedbackGenerator().selectionChanged()
            }

            HStack {
                Text("\(SelfPracticeSetupViewModel.minimumMinutes)m")
                Spacer()
                Text("\(SelfPracticeSetupViewModel.maximumMinutes)m")
            }
            .font(.system(.caption, design: .rounded).weight(.medium))
            .foregroundStyle(PresentProTheme.Colors.textTertiary)
        }
        .padding(16)
        .background(PresentProTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
        )
    }

    private var startSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let speechBlock = viewModel.speechBlockingMessage {
                PermissionBlockCard(title: "Speech recognition required",
                                    message: speechBlock,
                                    primaryTitle: viewModel.speechPrimaryActionTitle,
                                    primaryAction: requestSpeechOrOpenSettings,
                                    secondaryTitle: "Use Real-time Practice",
                                    secondaryAction: onUseRealtimePractice)
            } else if let micBlock = viewModel.microphoneBlockingMessage {
                PermissionBlockCard(title: "Microphone required",
                                    message: micBlock,
                                    primaryTitle: "Enable microphone",
                                    primaryAction: {
                                        Task { await viewModel.requestMicrophone() }
                                    },
                                    secondaryTitle: "Use Real-time Practice",
                                    secondaryAction: onUseRealtimePractice)
            } else if let cameraBlock = viewModel.cameraBlockingMessage {
                PermissionBlockCard(title: "Camera required",
                                    message: cameraBlock,
                                    primaryTitle: "Enable camera",
                                    primaryAction: {
                                        Task { await viewModel.requestCamera() }
                                    },
                                    secondaryTitle: "Use Real-time Practice",
                                    secondaryAction: onUseRealtimePractice)
            }

            Button {
                guard let subject = viewModel.selectedSubject else { return }
                if subject == .deca, viewModel.selectedDecaCluster == nil { return }
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                onStart(SelfPracticeConfig(subject: subject,
                                          prompt: viewModel.prompt.trimmingCharacters(in: .whitespacesAndNewlines),
                                          durationSeconds: viewModel.durationMinutes * 60,
                                          decaCluster: viewModel.selectedDecaCluster))
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "play.fill")
                    Text("Start session")
                    Spacer()
                    Text("5s ready")
                        .font(.system(.caption, design: .rounded).weight(.semibold))
                        .foregroundStyle(.white.opacity(0.82))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.black.opacity(0.18))
                        .clipShape(Capsule())
                }
            }
            .buttonStyle(SetupPrimaryButtonStyle(isEnabled: viewModel.canStartSession))
            .disabled(!viewModel.canStartSession)
        }
    }

    private var wordCounterColor: Color {
        if viewModel.wordCount > SelfPracticeSetupViewModel.maximumWords {
            return PresentProTheme.Colors.danger
        }
        if viewModel.wordCount >= SelfPracticeSetupViewModel.warningWords {
            return PresentProTheme.Colors.accent2
        }
        return PresentProTheme.Colors.textSecondary
    }

    private var promptBorderColor: Color {
        if viewModel.wordCount > SelfPracticeSetupViewModel.maximumWords {
            return PresentProTheme.Colors.danger.opacity(0.45)
        }
        if viewModel.wordCount >= SelfPracticeSetupViewModel.warningWords {
            return PresentProTheme.Colors.accent2.opacity(0.45)
        }
        return PresentProTheme.Colors.textPrimary.opacity(0.10)
    }

    private func requestSpeechOrOpenSettings() {
        Task {
            let didRequest = await viewModel.requestSpeech()
            guard !didRequest, let url = URL(string: UIApplication.openSettingsURLString) else { return }
            openURL(url)
        }
    }
}

private struct SetupPrimaryButtonStyle: ButtonStyle {
    let isEnabled: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, design: .rounded).weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(background.opacity(configuration.isPressed ? 0.82 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(border.opacity(configuration.isPressed ? 0.55 : 0.35), lineWidth: 1)
            )
            .shadow(color: PresentProTheme.Colors.accent.opacity(isEnabled ? 0.22 : 0), radius: 16, y: 12)
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .animation(.easeInOut(duration: 0.14), value: configuration.isPressed)
    }

    private var background: Color {
        isEnabled ? PresentProTheme.Colors.accent : PresentProTheme.Colors.textTertiary.opacity(0.55)
    }

    private var border: Color {
        isEnabled ? PresentProTheme.Colors.accent2 : PresentProTheme.Colors.textPrimary.opacity(0.10)
    }
}

private struct PermissionBlockCard: View {
    let title: String
    let message: String
    let primaryTitle: String
    let primaryAction: () -> Void
    let secondaryTitle: String
    let secondaryAction: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(.headline, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            Text(message)
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)

            HStack(spacing: 12) {
                Button(primaryTitle, action: primaryAction)
                    .buttonStyle(PermissionButtonStyle(kind: .primary))
                Button(secondaryTitle, action: secondaryAction)
                    .buttonStyle(PermissionButtonStyle(kind: .secondary))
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
}

private struct PermissionButtonStyle: ButtonStyle {
    enum Kind {
        case primary
        case secondary
    }

    let kind: Kind

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.subheadline, design: .rounded).weight(.semibold))
            .foregroundStyle(foreground)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(background.opacity(configuration.isPressed ? 0.82 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(border.opacity(configuration.isPressed ? 0.45 : 0.22), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .animation(.easeInOut(duration: 0.14), value: configuration.isPressed)
    }

    private var foreground: Color {
        switch kind {
        case .primary:
            return .white
        case .secondary:
            return PresentProTheme.Colors.textPrimary
        }
    }

    private var background: Color {
        switch kind {
        case .primary:
            return PresentProTheme.Colors.accent
        case .secondary:
            return PresentProTheme.Colors.background.opacity(0.35)
        }
    }

    private var border: Color {
        switch kind {
        case .primary:
            return PresentProTheme.Colors.accent2
        case .secondary:
            return PresentProTheme.Colors.textPrimary.opacity(0.14)
        }
    }
}

#Preview {
    ZStack {
        UserShellBackgroundView()
        SelfPracticeSetupView(onStart: { _ in }, onUseRealtimePractice: {})
    }
}
