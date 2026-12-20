//
//  GestureDataCollectionViewModel.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/1/26.
//

import AVFoundation
import Combine
import SwiftUI

final class GestureDataCollectionViewModel: ObservableObject {
    @Published var permissionState: CameraPermissionState
    @Published var isSessionRunning = false
    @Published var bodyPose: BodyPose?
    @Published var leftHandPose: HandPose?
    @Published var rightHandPose: HandPose?
    @Published var errorMessage: String?
    @Published var selectedLabel: GestureLabel = .neutral {
        didSet { updateCounts() }
    }
    @Published var countdownRemaining: Int?
    @Published var isCapturing = false
    @Published var captureProgress = 0
    @Published var totalSamples = 0
    @Published var selectedLabelSamples = 0

    let cameraService: CameraFrameProviding
    private let permissionService: CameraPermissionServicing
    private let poseService: PoseDetecting
    private let sampleStore = GestureSampleStore()
    private var captureTimer: Timer?
    private var pendingSamples = 0
    private var activeCaptureLabel: GestureLabel?
    private var captureHistory: [Int] = []
    private var activeCaptureCount = 0

    private let samplesPerCapture = 10
    private let countdownSeconds = 3

    init(permissionService: CameraPermissionServicing = CameraPermissionService(),
         cameraService: CameraFrameProviding = CameraService(),
         poseService: PoseDetecting = PoseDetectionService()) {
        self.permissionService = permissionService
        self.cameraService = cameraService
        self.poseService = poseService
        self.permissionState = CameraPermissionState(status: permissionService.authorizationStatus())

        self.cameraService.onFrame = { [weak self] sampleBuffer in
            self?.poseService.process(sampleBuffer: sampleBuffer)
        }

        self.poseService.onPoseUpdate = { [weak self] body, leftHand, rightHand in
            guard let self else { return }
            self.bodyPose = body
            self.leftHandPose = leftHand
            self.rightHandPose = rightHand
            self.captureIfNeeded(body: body, leftHand: leftHand, rightHand: rightHand)
        }

        updateCounts()
    }

    func refreshPermissionState() {
        permissionState = CameraPermissionState(status: permissionService.authorizationStatus())
    }

    func requestPermission() async {
        let granted = await permissionService.requestAccess()
        permissionState = granted ? .authorized : .denied
    }

    func startSession() {
        guard permissionState.isAuthorized else { return }
        do {
            try cameraService.start()
            isSessionRunning = true
        } catch {
            errorMessage = (error as? CameraServiceError)?.errorDescription ?? error.localizedDescription
        }
    }

    func stopSession() {
        cameraService.stop()
        poseService.reset()
        isSessionRunning = false
        cancelCapture()
    }

    func startTimedCapture() {
        guard isSessionRunning, countdownRemaining == nil, !isCapturing else { return }

        activeCaptureLabel = selectedLabel
        countdownRemaining = countdownSeconds
        captureTimer?.invalidate()

        captureTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self else { return }
            guard let remaining = self.countdownRemaining else {
                timer.invalidate()
                return
            }

            if remaining <= 1 {
                timer.invalidate()
                self.countdownRemaining = nil
                self.beginCapture()
            } else {
                self.countdownRemaining = remaining - 1
            }
        }
    }

    func exportSamples() -> URL? {
        do {
            return try GestureExport.exportCSV(samples: sampleStore.samples)
        } catch {
            errorMessage = (error as? GestureExportError)?.errorDescription ?? error.localizedDescription
            return nil
        }
    }

    private func beginCapture() {
        pendingSamples = samplesPerCapture
        captureProgress = 0
        isCapturing = true
        activeCaptureCount = 0
    }

    private func captureIfNeeded(body: BodyPose?, leftHand: HandPose?, rightHand: HandPose?) {
        guard isCapturing, pendingSamples > 0 else { return }
        let label = activeCaptureLabel ?? selectedLabel
        let features = PoseFeatureEncoder.encode(body: body, leftHand: leftHand, rightHand: rightHand)
        sampleStore.append(GestureSample(label: label, features: features))

        pendingSamples -= 1
        activeCaptureCount += 1
        captureProgress = samplesPerCapture - pendingSamples
        updateCounts()

        if pendingSamples == 0 {
            isCapturing = false
            activeCaptureLabel = nil
            if activeCaptureCount > 0 {
                captureHistory.append(activeCaptureCount)
            }
        }
    }

    private func cancelCapture() {
        captureTimer?.invalidate()
        captureTimer = nil
        countdownRemaining = nil
        isCapturing = false
        pendingSamples = 0
        captureProgress = 0
        activeCaptureLabel = nil
        activeCaptureCount = 0
    }

    private func updateCounts() {
        totalSamples = sampleStore.samples.count
        selectedLabelSamples = sampleStore.count(for: selectedLabel)
    }

    func undoLastCapture() {
        guard !isCapturing, countdownRemaining == nil, let lastCount = captureHistory.popLast() else { return }
        sampleStore.removeLast(lastCount)
        updateCounts()
    }
}
