//
//  PhaseOneTests.swift
//  PresentProTests
//
//  Created by Harshit Agrawal on 12/31/25.
//

import AVFoundation
import CoreMedia
import SwiftUI
import Testing
@testable import PresentPro

struct PhaseOneTests {

    @Test func permissionStateMapping() {
        #expect(CameraPermissionState(status: .authorized) == .authorized)
        #expect(CameraPermissionState(status: .denied) == .denied)
        #expect(CameraPermissionState(status: .restricted) == .restricted)
        #expect(CameraPermissionState(status: .notDetermined) == .notDetermined)
    }

    @Test func frameThrottlerHonorsInterval() {
        var throttler = FrameThrottler(minimumInterval: 0.1)
        let first = throttler.shouldProcessFrame(now: 0.0)
        let second = throttler.shouldProcessFrame(now: 0.05)
        let third = throttler.shouldProcessFrame(now: 0.12)
        #expect(first)
        #expect(!second)
        #expect(third)
    }

    @Test func normalizePointFlipsYAxis() {
        let point = CGPoint(x: 0.25, y: 0.2)
        let normalized = BodyPose.normalize(point: point, mirrorX: false)
        #expect(normalized.x == 0.25)
        #expect(normalized.y == 0.8)
    }

    @Test func normalizePointMirrorsXAxis() {
        let point = CGPoint(x: 0.1, y: 0.5)
        let normalized = BodyPose.normalize(point: point, mirrorX: true)
        #expect(normalized.x == 0.9)
        #expect(normalized.y == 0.5)
    }

    @Test func skeletonGraphHasCoreEdges() {
        let hasLeftArm = SkeletonGraph.bodyEdges.contains { edge in
            edge.0 == .leftShoulder && edge.1 == .leftElbow
        }
        let hasRightArm = SkeletonGraph.bodyEdges.contains { edge in
            edge.0 == .rightShoulder && edge.1 == .rightElbow
        }
        #expect(hasLeftArm)
        #expect(hasRightArm)
        #expect(!SkeletonGraph.handEdges.isEmpty)
    }

    @Test func poseSmootherAveragesBodyPoints() {
        let smoother = PoseSmoother(bufferSize: 2, maxMissingFrames: 0)
        let poseA = BodyPose(points: [.nose: CGPoint(x: 0.0, y: 0.0)], confidence: 1.0)
        let poseB = BodyPose(points: [.nose: CGPoint(x: 1.0, y: 1.0)], confidence: 1.0)

        _ = smoother.smooth(body: poseA, leftHand: nil, rightHand: nil)
        let result = smoother.smooth(body: poseB, leftHand: nil, rightHand: nil).0

        let averaged = result?.points[.nose]
        #expect(averaged?.x == 0.5)
        #expect(averaged?.y == 0.5)
    }

    @Test func poseSmootherKeepsHandForMissingFrames() {
        let smoother = PoseSmoother(bufferSize: 2, maxMissingFrames: 2)
        let hand = HandPose(points: [.wrist: CGPoint(x: 0.2, y: 0.3)], chirality: .left, confidence: 1.0)

        let first = smoother.smooth(body: nil, leftHand: hand, rightHand: nil).1
        #expect(first?.points[.wrist] != nil)

        let missing = smoother.smooth(body: nil, leftHand: nil, rightHand: nil).1
        #expect(missing?.points[.wrist] != nil)
    }

    @Test @MainActor func practiceViewModelStartsAndStopsSession() {
        let permission = MockPermissionService(status: .authorized)
        let camera = MockCameraService()
        let pose = MockPoseDetectionService()

        let viewModel = PracticeViewModel(permissionService: permission,
                                           cameraService: camera,
                                           poseService: pose)

        viewModel.startSession()
        #expect(viewModel.isSessionRunning)
        #expect(camera.startCallCount == 1)

        viewModel.stopSession()
        #expect(!viewModel.isSessionRunning)
        #expect(camera.stopCallCount == 1)
        #expect(pose.resetCallCount == 1)
    }

    @Test @MainActor func practiceViewModelAppliesZoomOnStart() {
        let permission = MockPermissionService(status: .authorized)
        let camera = MockCameraService()
        let pose = MockPoseDetectionService()

        let viewModel = PracticeViewModel(permissionService: permission,
                                           cameraService: camera,
                                           poseService: pose)

        viewModel.zoomFactor = 2.0
        viewModel.startSession()

        #expect(viewModel.zoomRange.lowerBound == 0.5)
        #expect(viewModel.zoomRange.upperBound == 3.0)
        #expect(camera.setZoomCallCount == 1)
        #expect(camera.lastZoomFactor == 2.0)
    }

    @Test @MainActor func framingGuideDefaultsOn() {
        let viewModel = PracticeViewModel(permissionService: MockPermissionService(status: .notDetermined),
                                           cameraService: MockCameraService(),
                                           poseService: MockPoseDetectionService())
        #expect(viewModel.showFramingGuide)
    }

    @Test @MainActor func debugHUDDefaultsOn() {
        let viewModel = PracticeViewModel(permissionService: MockPermissionService(status: .notDetermined),
                                           cameraService: MockCameraService(),
                                           poseService: MockPoseDetectionService())
        #expect(viewModel.showDebugHUD)
    }

    @Test @MainActor func framingVisibilityUpdates() {
        let viewModel = PracticeViewModel(permissionService: MockPermissionService(status: .notDetermined),
                                           cameraService: MockCameraService(),
                                           poseService: MockPoseDetectionService())
        let visibleBody = BodyPose(points: [
            .neck: CGPoint(x: 0.5, y: 0.2),
            .leftShoulder: CGPoint(x: 0.4, y: 0.3),
            .rightShoulder: CGPoint(x: 0.6, y: 0.3),
            .leftHip: CGPoint(x: 0.45, y: 0.7),
            .rightHip: CGPoint(x: 0.55, y: 0.7),
            .leftWrist: CGPoint(x: 0.3, y: 0.5),
            .rightWrist: CGPoint(x: 0.7, y: 0.5),
            .leftElbow: CGPoint(x: 0.35, y: 0.4),
            .rightElbow: CGPoint(x: 0.65, y: 0.4),
            .root: CGPoint(x: 0.5, y: 0.7)
        ], confidence: 0.9)

        for _ in 0..<6 {
            viewModel.updateFraming(for: visibleBody)
        }
        #expect(viewModel.isBodyVisible)
        #expect(viewModel.framingHint == .none)

        let partialBody = BodyPose(points: [
            .leftShoulder: CGPoint(x: 0.45, y: 0.45),
            .rightShoulder: CGPoint(x: 0.55, y: 0.45)
        ], confidence: 0.2)

        for _ in 0..<9 {
            viewModel.updateFraming(for: partialBody)
        }
        #expect(!viewModel.isBodyVisible)
    }

    @Test @MainActor func requestPermissionUpdatesState() async {
        let permission = MockPermissionService(status: .notDetermined, requestResult: true)
        let viewModel = PracticeViewModel(permissionService: permission,
                                           cameraService: MockCameraService(),
                                           poseService: MockPoseDetectionService())

        #expect(viewModel.permissionState == .notDetermined)
        await viewModel.requestPermission()
        #expect(viewModel.permissionState == .authorized)
    }
}

private final class MockPermissionService: CameraPermissionServicing {
    private let status: AVAuthorizationStatus
    private let requestResult: Bool

    init(status: AVAuthorizationStatus, requestResult: Bool = true) {
        self.status = status
        self.requestResult = requestResult
    }

    func authorizationStatus() -> AVAuthorizationStatus {
        status
    }

    func requestAccess() async -> Bool {
        requestResult
    }
}

private final class MockCameraService: CameraFrameProviding {
    let session = AVCaptureSession()
    var onFrame: ((CMSampleBuffer) -> Void)?
    var zoomRange: ClosedRange<CGFloat> = 1.0...2.0

    private(set) var startCallCount = 0
    private(set) var stopCallCount = 0
    var shouldThrowOnStart = false
    private(set) var setZoomCallCount = 0
    private(set) var lastZoomFactor: CGFloat = 1.0

    func start() throws {
        startCallCount += 1
        if shouldThrowOnStart {
            throw CameraServiceError.cameraUnavailable
        }
    }

    func stop() {
        stopCallCount += 1
    }

    func setZoomFactor(_ factor: CGFloat) {
        setZoomCallCount += 1
        lastZoomFactor = factor
    }
}

private final class MockPoseDetectionService: PoseDetecting {
    var onPoseUpdate: ((BodyPose?, HandPose?, HandPose?) -> Void)?
    var onError: ((Error) -> Void)?
    var onDebugUpdate: ((PoseDebugInfo) -> Void)?
    private(set) var resetCallCount = 0
    private(set) var minimumInterval: Double?

    func process(sampleBuffer: CMSampleBuffer) {}

    func reset() {
        resetCallCount += 1
    }

    func setMinimumInterval(_ interval: Double) {
        minimumInterval = interval
    }
}
