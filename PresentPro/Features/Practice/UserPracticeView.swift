//
//  UserPracticeView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import SwiftUI
import UIKit

struct UserPracticeView: View {
    let mode: UserPracticeMode

    @StateObject private var viewModel = PracticeViewModel()
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                header
                cameraCard
                controlRow
                hintCard
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)
            .padding(.bottom, 26)
        }
        .safeAreaInset(edge: .bottom) {
            if viewModel.isSessionRunning,
               let message = viewModel.feedbackMessage {
                CoachFeedbackPill(message: message, isNegative: viewModel.feedbackIsNegative)
                    .padding(.horizontal, 18)
                    .padding(.bottom, 10)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .animation(reduceMotion ? nil : .easeInOut(duration: 0.20), value: viewModel.feedbackMessage)
            }
        }
        .onAppear {
            viewModel.refreshPermissionState()
            viewModel.showDebugHUD = false
            viewModel.showSkeleton = false
            viewModel.showFramingGuide = true
        }
        .onDisappear {
            viewModel.stopSession()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                viewModel.stopSession()
            } else {
                viewModel.refreshPermissionState()
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(mode.title)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            Text(mode.subtitle)
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var cameraCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(PresentProTheme.Colors.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                )

            if viewModel.permissionState.isAuthorized && viewModel.isSessionRunning {
                CameraPreviewView(session: viewModel.cameraService.session)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .overlay {
                        if viewModel.showSkeleton {
                            SkeletonOverlay(bodyPose: viewModel.bodyPose,
                                            leftHandPose: viewModel.leftHandPose,
                                            rightHandPose: viewModel.rightHandPose,
                                            orientation: .rotatedRight)
                            .allowsHitTesting(false)
                        }
                    }
                    .overlay(alignment: .topLeading) {
                        StatusPillView(isLive: viewModel.isSessionRunning)
                            .padding(12)
                    }
                    .overlay(alignment: .bottom) {
                        if mode == .selfPractice {
                            HintPillView(text: "Transcript + summary will appear here soon.")
                                .padding(.bottom, 14)
                                .padding(.horizontal, 12)
                        }
                    }

                if viewModel.showFramingGuide && !viewModel.isBodyVisible {
                    let message = viewModel.framingHint == .none ? FramingHint.moveBack.message : viewModel.framingHint.message
                    FramingGuideOverlay(message: message)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .padding(1)
                        .allowsHitTesting(false)
                }
            } else {
                emptyCameraState
                    .padding(18)
            }
        }
        .aspectRatio(9.0 / 16.0, contentMode: .fit)
        .frame(maxWidth: .infinity)
        .background(Color.black.opacity(0.20))
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
    }

    private var emptyCameraState: some View {
        VStack(spacing: 12) {
            Image(systemName: viewModel.permissionState.isAuthorized ? "camera.viewfinder" : "video.slash")
                .font(.system(size: 32, weight: .semibold))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            Text(viewModel.permissionState.isAuthorized ? "Ready when you are" : "Camera permission needed")
                .font(.system(.headline, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            Text(viewModel.permissionState.isAuthorized
                 ? "Tap Start to begin live coaching."
                 : "PresentPro runs on-device and needs camera access to track posture and gestures.")
            .font(.system(.subheadline, design: .rounded).weight(.medium))
            .foregroundStyle(PresentProTheme.Colors.textSecondary)
            .multilineTextAlignment(.center)

            if !viewModel.permissionState.isAuthorized {
                HStack(spacing: 10) {
                    Button {
                        Task { await viewModel.requestPermission() }
                    } label: {
                        Text("Enable Camera")
                    }
                    .buttonStyle(ActionButtonStyle(kind: .primary))

                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            openURL(url)
                        }
                    } label: {
                        Text("Settings")
                    }
                    .buttonStyle(ActionButtonStyle(kind: .secondary))
                }
                .padding(.top, 6)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var controlRow: some View {
        HStack(spacing: 12) {
            if !viewModel.isSessionRunning {
                Button {
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    viewModel.startSession()
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "play.fill")
                        Text("Start session")
                    }
                }
                .buttonStyle(ActionButtonStyle(kind: .primary))
                .disabled(!viewModel.permissionState.isAuthorized)
            }
        }
    }

    private var hintCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                if viewModel.isSessionRunning {
                    Button {
                        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                        viewModel.stopSession()
                    } label: {
                        Image(systemName: "stop.circle.fill")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(PresentProTheme.Colors.danger)
                            .frame(width: 32, height: 32)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("End session")
                } else {
                    Image(systemName: "waveform.path.ecg")
                        .foregroundStyle(PresentProTheme.Colors.accent)
                }
                Text("Live coaching is deterministic")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
            }

            Text("We prioritize real-time stability during practice. Richer insights (like transcripts and scoring) will show up after sessions in future updates.")
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PresentProTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
        )
    }
}

private struct StatusPillView: View {
    let isLive: Bool

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(isLive ? PresentProTheme.Colors.accent : PresentProTheme.Colors.textTertiary)
                .frame(width: 8, height: 8)
                .shadow(color: PresentProTheme.Colors.accent.opacity(isLive ? 0.35 : 0), radius: 8)

            Text(isLive ? "LIVE" : "OFF")
                .font(.system(.caption, design: .rounded).weight(.bold))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(PresentProTheme.Colors.background.opacity(0.65))
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.12), lineWidth: 1)
        )
    }
}

private struct CoachFeedbackPill: View {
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

private struct HintPillView: View {
    let text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "sparkles")
                .foregroundStyle(PresentProTheme.Colors.accent2)
            Text(text)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .background(PresentProTheme.Colors.background.opacity(0.60))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
        )
    }
}

private struct ActionButtonStyle: ButtonStyle {
    enum Kind {
        case primary
        case secondary
        case secondaryIcon
        case danger
    }

    let kind: Kind

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.subheadline, design: .rounded).weight(.semibold))
            .foregroundStyle(foregroundColor)
            .frame(maxWidth: kind == .secondaryIcon ? nil : .infinity)
            .frame(height: 48)
            .padding(.horizontal, kind == .secondaryIcon ? 0 : 14)
            .background(background(for: configuration))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(borderColor.opacity(configuration.isPressed ? 0.28 : 0.16), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .animation(.easeInOut(duration: 0.14), value: configuration.isPressed)
    }

    private var foregroundColor: Color {
        switch kind {
        case .primary, .danger:
            return .white
        case .secondary, .secondaryIcon:
            return PresentProTheme.Colors.textPrimary
        }
    }

    private var borderColor: Color {
        switch kind {
        case .primary:
            return PresentProTheme.Colors.accent
        case .danger:
            return PresentProTheme.Colors.danger
        case .secondary, .secondaryIcon:
            return PresentProTheme.Colors.textPrimary
        }
    }

    private func background(for configuration: Configuration) -> some ShapeStyle {
        switch kind {
        case .primary:
            return AnyShapeStyle(
                LinearGradient(colors: [
                    PresentProTheme.Colors.accent,
                    PresentProTheme.Colors.accent2
                ], startPoint: .leading, endPoint: .trailing)
                .opacity(configuration.isPressed ? 0.85 : 1)
            )
        case .danger:
            return AnyShapeStyle(PresentProTheme.Colors.danger.opacity(configuration.isPressed ? 0.75 : 0.92))
        case .secondary:
            return AnyShapeStyle(PresentProTheme.Colors.surfaceStrong.opacity(configuration.isPressed ? 0.85 : 1))
        case .secondaryIcon:
            return AnyShapeStyle(PresentProTheme.Colors.surface.opacity(configuration.isPressed ? 0.85 : 1))
        }
    }
}

#Preview {
    ZStack {
        UserShellBackgroundView()
        UserPracticeView(mode: .realtime)
    }
}
