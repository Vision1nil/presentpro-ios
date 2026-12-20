//
//  PracticeView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 12/31/25.
//

import SwiftUI
import UIKit

struct PracticeView: View {
    @StateObject private var viewModel = PracticeViewModel()
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                if viewModel.permissionState.isAuthorized && viewModel.isSessionRunning {
                    CameraPreviewView(session: viewModel.cameraService.session)
                    if viewModel.showSkeleton {
                        SkeletonOverlay(bodyPose: viewModel.bodyPose,
                                        leftHandPose: viewModel.leftHandPose,
                                        rightHandPose: viewModel.rightHandPose,
                                        orientation: .rotatedRight)
                            .allowsHitTesting(false)
                    }
                    if viewModel.showFramingGuide && !viewModel.isBodyVisible {
                        let message = viewModel.framingHint == .none ? FramingHint.moveBack.message : viewModel.framingHint.message
                        FramingGuideOverlay(message: message)
                    }

                    DebugOverlay(bodyCount: viewModel.bodyPose?.points.count ?? 0,
                                 leftHandCount: viewModel.leftHandPose?.points.count ?? 0,
                                 rightHandCount: viewModel.rightHandPose?.points.count ?? 0,
                                 frameCount: viewModel.debugFrameCount,
                                 visionError: viewModel.debugVisionError,
                                 bodyObservations: viewModel.debugBodyObservations,
                                 handObservations: viewModel.debugHandObservations,
                                 bodyConfidence: viewModel.debugBodyConfidence,
                                 poseUpdates: viewModel.debugPoseUpdateCount,
                                 isBodyVisible: viewModel.isBodyVisible,
                                 framingHint: viewModel.framingHint,
                                 activeGestures: viewModel.activeGestures)
                    .opacity(viewModel.showDebugHUD ? 1 : 0)
                    .animation(.easeInOut(duration: 0.2), value: viewModel.showDebugHUD)
                    .allowsHitTesting(false)

                    if let feedback = viewModel.feedbackMessage {
                        FeedbackBadge(message: feedback, isNegative: viewModel.feedbackIsNegative)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                            .padding(.bottom, 12)
                    }
                } else {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.black.opacity(0.9))
                        .overlay(
                            VStack(spacing: 8) {
                                Image(systemName: "video.slash")
                                    .font(.system(size: 28))
                                    .foregroundStyle(.white)
                                Text("Camera preview inactive")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                Text("Enable access and start a session to begin.")
                                    .font(.subheadline)
                                    .foregroundStyle(.white.opacity(0.8))
                                    .multilineTextAlignment(.center)
                            }
                                .padding(.horizontal, 24)
                        )
                        .frame(maxWidth: .infinity)
                }
            }
            .aspectRatio(9.0 / 16.0, contentMode: .fit)
            .frame(maxWidth: .infinity)
            .background(Color.black)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal, 16)

            permissionSection

            if viewModel.permissionState.isAuthorized {
                sessionControls
            }

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .padding(.horizontal, 16)
            }

            Spacer()
        }
        .padding(.top, 8)
        .navigationTitle("Practice")
        .onAppear { viewModel.refreshPermissionState() }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                viewModel.stopSession()
            } else {
                viewModel.refreshPermissionState()
            }
        }
    }

    @ViewBuilder
    private var permissionSection: some View {
        switch viewModel.permissionState {
        case .notDetermined:
            PermissionCard(title: "Camera Access Needed",
                           message: "PresentPro uses the camera to analyze posture and gestures.") {
                Task { await viewModel.requestPermission() }
            } actionTitle: {
                Text("Enable Camera")
            }
        case .denied, .restricted:
            PermissionCard(title: "Camera Access Blocked",
                           message: "Enable camera access in Settings to practice.") {
                if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                    openURL(settingsURL)
                }
            } actionTitle: {
                Text("Open Settings")
            }
        case .authorized:
            EmptyView()
        }
    }

    private var sessionControls: some View {
        VStack(spacing: 12) {
            Button {
                viewModel.isSessionRunning ? viewModel.stopSession() : viewModel.startSession()
            } label: {
                Text(viewModel.isSessionRunning ? "Stop Session" : "Start Session")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal, 24)

            Toggle("Skeleton Overlay", isOn: $viewModel.showSkeleton)
                .padding(.horizontal, 24)

            Toggle("Framing Guide", isOn: $viewModel.showFramingGuide)
                .padding(.horizontal, 24)
            Toggle("Debug HUD", isOn: $viewModel.showDebugHUD)
                .padding(.horizontal, 24)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Zoom")
                    Spacer()
                    Text(String(format: "%.1fx", viewModel.zoomFactor))
                        .foregroundStyle(.secondary)
                }
                Slider(value: $viewModel.zoomFactor,
                       in: viewModel.zoomRange,
                       step: 0.05)
                .onChange(of: viewModel.zoomFactor) { _, newValue in
                    viewModel.updateZoomFactor(newValue)
                }
            }
            .padding(.horizontal, 24)
        }
    }
}

private struct DebugOverlay: View {
    let bodyCount: Int
    let leftHandCount: Int
    let rightHandCount: Int
    let frameCount: Int
    let visionError: String?
    let bodyObservations: Int
    let handObservations: Int
    let bodyConfidence: Float?
    let poseUpdates: Int
    let isBodyVisible: Bool
    let framingHint: FramingHint
    let activeGestures: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Body joints: \(bodyCount)")
            Text("Left hand: \(leftHandCount)")
            Text("Right hand: \(rightHandCount)")
            Text("Frames: \(frameCount)")
            Text("Body observations: \(bodyObservations)")
            Text("Hand observations: \(handObservations)")
            Text("Pose updates: \(poseUpdates)")
            Text("Body visible: \(isBodyVisible ? "yes" : "no")")
            Text("Gestures: \(activeGestures)")
            if framingHint != .none {
                Text("Hint: \(framingHint.message)")
            }
            if let bodyConfidence {
                Text(String(format: "Body confidence: %.2f", bodyConfidence))
            }
            if let visionError {
                Text("Vision error: \(visionError)")
            }
        }
        .font(.caption2)
        .foregroundStyle(.white)
        .padding(8)
        .background(Color.black.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(12)
    }
}

private struct PermissionCard<ActionTitle: View>: View {
    let title: String
    let message: String
    let action: () -> Void
    @ViewBuilder let actionTitle: () -> ActionTitle

    var body: some View {
        VStack(spacing: 12) {
            Text(title)
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button(action: action, label: actionTitle)
                .buttonStyle(.bordered)
        }
        .padding(16)
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 16)
    }
}

#Preview {
    NavigationStack {
        PracticeView()
    }
}
