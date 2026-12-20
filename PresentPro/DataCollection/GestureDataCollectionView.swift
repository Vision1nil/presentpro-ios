//
//  GestureDataCollectionView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/1/26.
//

import SwiftUI
import UIKit

struct GestureDataCollectionView: View {
    @StateObject private var viewModel = GestureDataCollectionViewModel()
    @Environment(\.openURL) private var openURL
    @State private var exportURL: URL?
    @State private var showingShareSheet = false

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                if viewModel.permissionState.isAuthorized && viewModel.isSessionRunning {
                    CameraPreviewView(session: viewModel.cameraService.session)
                    SkeletonOverlay(bodyPose: viewModel.bodyPose,
                                    leftHandPose: viewModel.leftHandPose,
                                    rightHandPose: viewModel.rightHandPose,
                                    orientation: .rotatedRight)
                        .allowsHitTesting(false)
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
                                Text("Enable access and start a session to capture data.")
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
                controlsSection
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
        .navigationTitle("Data Collection")
        .onAppear { viewModel.refreshPermissionState() }
        .onDisappear { viewModel.stopSession() }
        .sheet(isPresented: $showingShareSheet) {
            if let exportURL {
                ShareSheet(items: [exportURL])
            }
        }
    }

    @ViewBuilder
    private var permissionSection: some View {
        switch viewModel.permissionState {
        case .notDetermined:
            PermissionCard(title: "Camera Access Needed",
                           message: "PresentPro uses the camera to capture training data.") {
                Task { await viewModel.requestPermission() }
            } actionTitle: {
                Text("Enable Camera")
            }
        case .denied, .restricted:
            PermissionCard(title: "Camera Access Blocked",
                           message: "Enable camera access in Settings to collect data.") {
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

    private var controlsSection: some View {
        VStack(spacing: 12) {
            Button {
                viewModel.isSessionRunning ? viewModel.stopSession() : viewModel.startSession()
            } label: {
                Text(viewModel.isSessionRunning ? "Stop Session" : "Start Session")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal, 24)

            Picker("Gesture", selection: $viewModel.selectedLabel) {
                ForEach(GestureLabel.allCases) { label in
                    Text(label.displayName).tag(label)
                }
            }
            .pickerStyle(.menu)
            .padding(.horizontal, 24)
            .disabled(viewModel.isCapturing || viewModel.countdownRemaining != nil)

            VStack(spacing: 6) {
                HStack {
                    Text("Samples for \(viewModel.selectedLabel.displayName)")
                    Spacer()
                    Text("\(viewModel.selectedLabelSamples)")
                        .foregroundStyle(.secondary)
                }

                HStack {
                    Text("Total samples")
                    Spacer()
                    Text("\(viewModel.totalSamples)")
                        .foregroundStyle(.secondary)
                }
            }
            .font(.footnote)
            .padding(.horizontal, 24)

            if let countdown = viewModel.countdownRemaining {
                Text("Capturing in \(countdown)s")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            if viewModel.isCapturing {
                ProgressView(value: Double(viewModel.captureProgress),
                             total: Double(10))
                    .padding(.horizontal, 24)
            }

            Button {
                viewModel.startTimedCapture()
            } label: {
                Text(viewModel.isCapturing ? "Capturing..." : "Capture 10 Samples")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .padding(.horizontal, 24)
            .disabled(!viewModel.isSessionRunning
                      || viewModel.isCapturing
                      || viewModel.countdownRemaining != nil)

            Button {
                viewModel.undoLastCapture()
            } label: {
                Text("Undo Last Capture")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .padding(.horizontal, 24)
            .disabled(viewModel.totalSamples == 0
                      || viewModel.isCapturing
                      || viewModel.countdownRemaining != nil)

            Button {
                exportURL = viewModel.exportSamples()
                showingShareSheet = exportURL != nil
            } label: {
                Text("Export CSV")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .padding(.horizontal, 24)
            .disabled(viewModel.totalSamples == 0)
        }
    }
}

private struct PermissionCard<ActionTitle: View>: View {
    let title: String
    let message: String
    let action: () -> Void
    @ViewBuilder let actionTitle: () -> ActionTitle

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Button(action: action) {
                actionTitle()
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(.horizontal, 24)
    }
}

#Preview {
    NavigationStack {
        GestureDataCollectionView()
    }
}
