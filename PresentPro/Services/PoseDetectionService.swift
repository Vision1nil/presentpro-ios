//
//  PoseDetectionService.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 12/31/25.
//

import AVFoundation
import ImageIO
import Vision

protocol PoseDetecting: AnyObject {
    var onPoseUpdate: ((BodyPose?, HandPose?, HandPose?) -> Void)? { get set }
    var onError: ((Error) -> Void)? { get set }
    var onDebugUpdate: ((PoseDebugInfo) -> Void)? { get set }
    func process(sampleBuffer: CMSampleBuffer)
    func reset()
    func setMinimumInterval(_ interval: Double)
}

struct PoseDebugInfo: Equatable {
    let bodyObservations: Int
    let handObservations: Int
    let bodyConfidence: Float?
}

final class PoseDetectionService: PoseDetecting {
    var onPoseUpdate: ((BodyPose?, HandPose?, HandPose?) -> Void)?
    var onError: ((Error) -> Void)?
    var onDebugUpdate: ((PoseDebugInfo) -> Void)?

    private let processingQueue = DispatchQueue(label: "presentpro.pose.processing")
    private let bodyRequest = VNDetectHumanBodyPoseRequest()
    private let handRequest = VNDetectHumanHandPoseRequest()
    private var throttler = FrameThrottler(minimumInterval: 1.0 / 15.0)
    private let smoother = PoseSmoother(bufferSize: 5, maxMissingFrames: 3)

    private let confidenceThreshold: Float = 0.1
    private let mirrorXForOverlay: Bool
    private let orientation: CGImagePropertyOrientation

    init(orientation: CGImagePropertyOrientation = .right,
         mirrorXForOverlay: Bool = true) {
        self.orientation = orientation
        self.mirrorXForOverlay = mirrorXForOverlay
        handRequest.maximumHandCount = 2
    }

    func process(sampleBuffer: CMSampleBuffer) {
        guard throttler.shouldProcessFrame() else { return }

        processingQueue.async { [weak self] in
            guard let self else { return }

            do {
                let handler = VNImageRequestHandler(cmSampleBuffer: sampleBuffer,
                                                    orientation: self.orientation,
                                                    options: [:])
                try handler.perform([self.bodyRequest, self.handRequest])
                self.emitDebugInfo()
                let bodyPose = self.extractBodyPose()
                let (leftHand, rightHand) = self.extractHandPoses()
                let smoothed = self.smoother.smooth(body: bodyPose,
                                                    leftHand: leftHand,
                                                    rightHand: rightHand)

                DispatchQueue.main.async {
                    self.onPoseUpdate?(smoothed.0, smoothed.1, smoothed.2)
                }
            } catch {
                DispatchQueue.main.async {
                    self.onError?(error)
                }
            }
        }
    }

    func reset() {
        smoother.reset()
        DispatchQueue.main.async {
            self.onPoseUpdate?(nil, nil, nil)
        }
    }

    func setMinimumInterval(_ interval: Double) {
        processingQueue.async { [weak self] in
            self?.throttler.minimumInterval = interval
        }
    }

    private func extractBodyPose() -> BodyPose? {
        guard let observation = bodyRequest.results?.first else { return nil }
        return BodyPose.from(observation,
                             confidenceThreshold: confidenceThreshold,
                             mirrorX: mirrorXForOverlay)
    }

    private func extractHandPoses() -> (HandPose?, HandPose?) {
        guard let observations = handRequest.results else { return (nil, nil) }
        var left: HandPose?
        var right: HandPose?

        for observation in observations {
            let pose = HandPose.from(observation,
                                     confidenceThreshold: confidenceThreshold,
                                     mirrorX: mirrorXForOverlay)
            switch pose.chirality {
            case .left:
                left = pose
            case .right:
                right = pose
            }
        }

        return (left, right)
    }

    private func emitDebugInfo() {
        let bodyCount = bodyRequest.results?.count ?? 0
        let handCount = handRequest.results?.count ?? 0
        let bodyConfidence = bodyRequest.results?.first?.confidence
        DispatchQueue.main.async { [bodyCount, handCount, bodyConfidence, weak self] in
            self?.onDebugUpdate?(PoseDebugInfo(bodyObservations: bodyCount,
                                               handObservations: handCount,
                                               bodyConfidence: bodyConfidence))
        }
    }

    // Phase 1 is portrait-only, so we use a fixed orientation for consistency.
}
