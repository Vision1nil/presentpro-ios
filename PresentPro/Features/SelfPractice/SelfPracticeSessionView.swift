//
//  SelfPracticeSessionView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import SwiftUI
import UIKit

struct SelfPracticeSessionView: View {
    let config: SelfPracticeConfig
    let onFinish: (TranscriptRecord) -> Void
    let onCancel: () -> Void

    @ObservedObject private var practiceViewModel: PracticeViewModel
    @StateObject private var viewModel: SelfPracticeSessionViewModel
    @Environment(\.scenePhase) private var scenePhase

    init(config: SelfPracticeConfig,
         onFinish: @escaping (TranscriptRecord) -> Void,
         onCancel: @escaping () -> Void) {
        self.config = config
        self.onFinish = onFinish
        self.onCancel = onCancel

        let practiceViewModel = PracticeViewModel()
        _practiceViewModel = ObservedObject(wrappedValue: practiceViewModel)
        _viewModel = StateObject(wrappedValue: SelfPracticeSessionViewModel(config: config,
                                                                            practiceViewModel: practiceViewModel,
                                                                            onFinish: onFinish))
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            cameraStage

            SessionTopBarView(subject: config.subject.title,
                              timeText: timeString(viewModel.remainingSeconds),
                              isLive: viewModel.phase == .running,
                              isStopEnabled: viewModel.phase != .finalizing && viewModel.phase != .finished) {
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                viewModel.endSession()
            }
                .frame(maxHeight: .infinity, alignment: .top)

            if case .countdown(let remaining) = viewModel.phase {
                CountdownOverlayView(remaining: remaining)
                    .transition(.opacity.combined(with: .scale))
            }

            if viewModel.phase == .finalizing {
                FinalizingOverlayView()
                    .transition(.opacity)
            }

            VStack(spacing: 12) {
                Spacer()

                if case .error(let message) = viewModel.phase {
                    SessionErrorCard(message: message) {
                        onCancel()
                    }
                    .padding(.horizontal, 18)
                }
            }
        }
        .onAppear {
            practiceViewModel.showDebugHUD = false
            practiceViewModel.showSkeleton = false
            practiceViewModel.showFramingGuide = true
            viewModel.startIfNeeded()
        }
        .onDisappear {
            viewModel.stop()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                viewModel.handleAppBecameInactive()
            }
        }
    }

    private var cameraStage: some View {
        ZStack {
            if practiceViewModel.permissionState.isAuthorized && practiceViewModel.isSessionRunning {
                CameraPreviewView(session: practiceViewModel.cameraService.session)
                    .overlay {
                        if practiceViewModel.showSkeleton {
                            SkeletonOverlay(bodyPose: practiceViewModel.bodyPose,
                                            leftHandPose: practiceViewModel.leftHandPose,
                                            rightHandPose: practiceViewModel.rightHandPose,
                                            orientation: .rotatedRight)
                            .allowsHitTesting(false)
                        }
                    }
                    .overlay(alignment: .bottom) {
                        if let feedback = practiceViewModel.feedbackMessage {
                            SessionFeedbackPill(message: feedback, isNegative: practiceViewModel.feedbackIsNegative)
                                .padding(.horizontal, 12)
                                .padding(.bottom, 14)
                        }
                    }

                if practiceViewModel.showFramingGuide && !practiceViewModel.isBodyVisible {
                    let message = practiceViewModel.framingHint == .none ? FramingHint.moveBack.message : practiceViewModel.framingHint.message
                    FramingGuideOverlay(message: message)
                        .allowsHitTesting(false)
                }
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "video.slash")
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundStyle(.white)
                    Text("Camera inactive")
                        .font(.system(.headline, design: .rounded).weight(.semibold))
                        .foregroundStyle(.white)
                    Text("Enable camera access to start.")
                        .font(.system(.subheadline, design: .rounded).weight(.medium))
                        .foregroundStyle(.white.opacity(0.75))
                }
                .padding(18)
            }
        }
        .ignoresSafeArea()
    }

    private func timeString(_ seconds: Int) -> String {
        let minutes = max(0, seconds) / 60
        let remainder = max(0, seconds) % 60
        return String(format: "%d:%02d", minutes, remainder)
    }
}

private struct SessionTopBarView: View {
    let subject: String
    let timeText: String
    let isLive: Bool
    let isStopEnabled: Bool
    let onStop: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            HStack(spacing: 8) {
                Circle()
                    .fill(isLive ? PresentProTheme.Colors.accent : PresentProTheme.Colors.textTertiary)
                    .frame(width: 8, height: 8)
                Text(isLive ? "LIVE" : "READY")
                    .font(.system(.caption, design: .rounded).weight(.bold))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.black.opacity(0.45))
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
            )

            Spacer(minLength: 12)

            VStack(spacing: 2) {
                Text(timeText)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text(subject)
                    .font(.system(.caption, design: .rounded).weight(.semibold))
                    .foregroundStyle(.white.opacity(0.80))
                    .lineLimit(1)
            }

            Spacer(minLength: 12)

            Button(action: onStop) {
                Image(systemName: "stop.circle.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(PresentProTheme.Colors.danger)
                    .frame(width: 40, height: 40)
                    .background(Color.black.opacity(0.45))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Color.white.opacity(0.14), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .disabled(!isStopEnabled)
            .accessibilityLabel("End session")
        }
        .padding(.horizontal, 18)
        .safeAreaPadding(.top, 8)
        .padding(.bottom, 10)
        .background(Color.black.opacity(0.25).ignoresSafeArea(edges: .top))
    }
}

private struct CountdownOverlayView: View {
    let remaining: Int

    private var progress: Double {
        Double(max(0, remaining)) / 5.0
    }

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.18), lineWidth: 10)

                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        AngularGradient(colors: [
                            PresentProTheme.Colors.accent,
                            PresentProTheme.Colors.accent2,
                            PresentProTheme.Colors.accent
                        ], center: .center),
                        style: StrokeStyle(lineWidth: 10, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))

                Text("\(max(0, remaining))")
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .frame(width: 132, height: 132)

            VStack(spacing: 4) {
                Text("Get ready")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(.white)
                Text("Find your frame. We’ll start in a moment.")
                    .font(.system(.subheadline, design: .rounded).weight(.medium))
                    .foregroundStyle(.white.opacity(0.78))
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: 260)
        }
        .padding(18)
        .background(Color.black.opacity(0.60))
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.16), lineWidth: 1)
        )
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }
}

private struct FinalizingOverlayView: View {
    var body: some View {
        VStack(spacing: 14) {
            ProgressView()
                .tint(.white)
                .scaleEffect(1.2)

            Text("Finalizing transcript…")
                .font(.system(.headline, design: .rounded).weight(.semibold))
                .foregroundStyle(.white)

            Text("This can take a few seconds.")
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(.white.opacity(0.78))
        }
        .padding(20)
        .background(Color.black.opacity(0.55))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
        .padding(.horizontal, 18)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Finalizing transcript")
    }
}

private struct SessionStopButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, design: .rounded).weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(PresentProTheme.Colors.danger.opacity(configuration.isPressed ? 0.75 : 0.92))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .animation(.easeInOut(duration: 0.14), value: configuration.isPressed)
    }
}

private struct SessionFeedbackPill: View {
    let message: String
    let isNegative: Bool

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: isNegative ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                .foregroundStyle(.white)
            Text(message)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(2)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .background(isNegative ? PresentProTheme.Colors.danger.opacity(0.86) : PresentProTheme.Colors.accent.opacity(0.82))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.25), radius: 10, y: 8)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(message)
    }
}

private struct SessionErrorCard: View {
    let message: String
    let onExit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(PresentProTheme.Colors.danger)
                Text("Session issue")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
                Spacer()
            }

            Text(message)
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)

            Button("Back") { onExit() }
                .buttonStyle(SessionErrorButtonStyle())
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

private struct SessionErrorButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.subheadline, design: .rounded).weight(.semibold))
            .foregroundStyle(PresentProTheme.Colors.textPrimary)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(PresentProTheme.Colors.background.opacity(configuration.isPressed ? 0.30 : 0.35))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
            )
    }
}

#Preview {
    SelfPracticeSessionView(config: SelfPracticeConfig(subject: .publicSpeaking,
                                                      prompt: "Explain your main point in one sentence.",
                                                      durationSeconds: 5 * 60,
                                                      decaCluster: nil),
                            onFinish: { _ in },
                            onCancel: {})
}
