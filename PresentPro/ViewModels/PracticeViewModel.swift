//
//  PracticeViewModel.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 12/31/25.
//

import AVFoundation
import Combine
import CoreGraphics
import SwiftUI

final class PracticeViewModel: ObservableObject {
    @Published var permissionState: CameraPermissionState
    @Published var isSessionRunning = false
    @Published var showSkeleton = false
    @Published var bodyPose: BodyPose?
    @Published var leftHandPose: HandPose?
    @Published var rightHandPose: HandPose?
    @Published var errorMessage: String?
    @Published var debugFrameCount = 0
    @Published var debugVisionError: String?
    @Published var debugBodyObservations = 0
    @Published var debugHandObservations = 0
    @Published var debugBodyConfidence: Float?
    @Published var debugPoseUpdateCount = 0
    @Published var zoomRange: ClosedRange<CGFloat> = 0.5...3.0
    @Published var zoomFactor: CGFloat = 1.0
    @Published var showFramingGuide = true
    @Published var showDebugHUD = true
    @Published var framingHint: FramingHint = .moveBack
    @Published var isBodyVisible = false
    @Published var feedbackMessage: String?
    @Published var feedbackIsNegative = true
    @Published var activeGestures: String = "-"

    let cameraService: CameraFrameProviding
    private let permissionService: CameraPermissionServicing
    private let poseService: PoseDetecting
    private let posturePipeline = GesturePostureMLPipeline()
    private var thermalObserver: NSObjectProtocol?
    private var visibleFrameCount = 0
    private var missingFrameCount = 0
    private let visibleThresholdFrames = 5
    private let missingThresholdFrames = 8
    private let feedbackCooldownSeconds: TimeInterval = 3.0
    private var lastFeedbackSignature: String?
    private var lastFeedbackChangeTime: Date?

    init(permissionService: CameraPermissionServicing = CameraPermissionService(),
         cameraService: CameraFrameProviding = CameraService(),
         poseService: PoseDetecting = PoseDetectionService()) {
        self.permissionService = permissionService
        self.cameraService = cameraService
        self.poseService = poseService
        self.permissionState = CameraPermissionState(status: permissionService.authorizationStatus())

        self.cameraService.onFrame = { [weak self] sampleBuffer in
            guard let self else { return }
            DispatchQueue.main.async {
                self.debugFrameCount += 1
            }
            self.poseService.process(sampleBuffer: sampleBuffer)
        }

        self.poseService.onPoseUpdate = { [weak self] body, leftHand, rightHand in
            guard let self else { return }
            self.bodyPose = body
            self.leftHandPose = leftHand
            self.rightHandPose = rightHand
            self.debugPoseUpdateCount += 1

            let features = PoseFeatureEncoder.encodeDictionary(body: body,
                                                              leftHand: leftHand,
                                                              rightHand: rightHand)
            posturePipeline.submit(features: features) { [weak self] posture in
                guard let self else { return }
                if let posture {
                    self.applyPosturePrediction(posture)
                } else {
                    self.updateCoachFeedback(message: nil, isNegative: nil)
                    self.activeGestures = "-"
                }
            }

            self.updateFraming(for: body)
        }
        self.poseService.onError = { [weak self] error in
            guard let self else { return }
            self.debugVisionError = error.localizedDescription
        }
        self.poseService.onDebugUpdate = { [weak self] info in
            guard let self else { return }
            self.debugBodyObservations = info.bodyObservations
            self.debugHandObservations = info.handObservations
            self.debugBodyConfidence = info.bodyConfidence
        }

        updateThermalState()
        thermalObserver = NotificationCenter.default.addObserver(forName: ProcessInfo.thermalStateDidChangeNotification,
                                                                 object: nil,
                                                                 queue: .main) { [weak self] _ in
            self?.updateThermalState()
        }
    }

    deinit {
        if let thermalObserver {
            NotificationCenter.default.removeObserver(thermalObserver)
        }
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
            zoomFactor = min(max(zoomFactor, zoomRange.lowerBound), zoomRange.upperBound)
            cameraService.setZoomFactor(zoomFactor)
        } catch {
            errorMessage = (error as? CameraServiceError)?.errorDescription ?? error.localizedDescription
        }
    }

    func stopSession() {
        cameraService.stop()
        poseService.reset()
        lastFeedbackSignature = nil
        lastFeedbackChangeTime = nil
        feedbackMessage = nil
        activeGestures = "-"
        isSessionRunning = false
    }

    func updateZoomFactor(_ factor: CGFloat) {
        let clamped = min(max(factor, zoomRange.lowerBound), zoomRange.upperBound)
        zoomFactor = clamped
        cameraService.setZoomFactor(clamped)
    }

    func updateFraming(for body: BodyPose?) {
        guard let body else {
            visibleFrameCount = 0
            missingFrameCount += 1
            if missingFrameCount > missingThresholdFrames {
                isBodyVisible = false
                framingHint = .moveBack
            }
            return
        }

        if GestureRules.isBodyVisible(body) {
            visibleFrameCount += 1
            missingFrameCount = 0
            if visibleFrameCount > visibleThresholdFrames {
                isBodyVisible = true
                framingHint = .none
            }
        } else {
            missingFrameCount += 1
            visibleFrameCount = 0
            if missingFrameCount > missingThresholdFrames {
                isBodyVisible = false
                framingHint = GestureRules.framingHint(for: body)
            }
        }
    }

    private func updateThermalState() {
        let state = ProcessInfo.processInfo.thermalState
        let interval: Double
        switch state {
        case .nominal:
            interval = 1.0 / 15.0
        case .fair:
            interval = 1.0 / 10.0
        case .serious:
            interval = 1.0 / 6.0
        case .critical:
            interval = 1.0 / 4.0
        @unknown default:
            interval = 1.0 / 10.0
        }
        poseService.setMinimumInterval(interval)
    }

    private func updateCoachFeedback(message: String?, isNegative: Bool?) {
        let signature: String
        if let message {
            signature = "\((isNegative ?? false) ? "neg" : "pos")|\(message)"
        } else {
            signature = "none"
        }

        if signature != lastFeedbackSignature,
           let lastFeedbackChangeTime,
           Date().timeIntervalSince(lastFeedbackChangeTime) < feedbackCooldownSeconds {
            return
        }

        if signature != lastFeedbackSignature {
            lastFeedbackSignature = signature
            lastFeedbackChangeTime = Date()
        }

        feedbackMessage = message
        if let isNegative {
            feedbackIsNegative = isNegative
        }
    }

    private func applyPosturePrediction(_ posture: GesturePostureMLPipeline.Output) {
        if let message = posture.label.feedbackMessage {
            updateCoachFeedback(message: message, isNegative: posture.label.isNegative)
        } else {
            updateCoachFeedback(message: nil, isNegative: nil)
        }

        activeGestures = posture.label.displayName
    }
}
