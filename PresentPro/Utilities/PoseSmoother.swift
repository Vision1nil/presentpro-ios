//
//  PoseSmoother.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 12/31/25.
//

import CoreGraphics

final class PoseSmoother {
    private let bufferSize: Int
    private let maxMissingFrames: Int

    private var bodyHistory: [[BodyJoint: CGPoint]] = []
    private var leftHandHistory: [[HandJoint: CGPoint]] = []
    private var rightHandHistory: [[HandJoint: CGPoint]] = []

    private var missingBodyFrames = 0
    private var missingLeftHandFrames = 0
    private var missingRightHandFrames = 0

    private var lastBodyConfidence: Float = 0
    private var lastLeftHandConfidence: Float = 0
    private var lastRightHandConfidence: Float = 0

    init(bufferSize: Int = 5, maxMissingFrames: Int = 3) {
        self.bufferSize = max(1, bufferSize)
        self.maxMissingFrames = max(0, maxMissingFrames)
    }

    func smooth(body: BodyPose?,
                leftHand: HandPose?,
                rightHand: HandPose?) -> (BodyPose?, HandPose?, HandPose?) {
        let smoothedBody = smoothBody(body)
        let smoothedLeft = smoothHand(leftHand,
                                      history: &leftHandHistory,
                                      missingFrames: &missingLeftHandFrames,
                                      lastConfidence: &lastLeftHandConfidence,
                                      chirality: .left)
        let smoothedRight = smoothHand(rightHand,
                                       history: &rightHandHistory,
                                       missingFrames: &missingRightHandFrames,
                                       lastConfidence: &lastRightHandConfidence,
                                       chirality: .right)
        return (smoothedBody, smoothedLeft, smoothedRight)
    }

    func reset() {
        bodyHistory.removeAll()
        leftHandHistory.removeAll()
        rightHandHistory.removeAll()
        missingBodyFrames = 0
        missingLeftHandFrames = 0
        missingRightHandFrames = 0
        lastBodyConfidence = 0
        lastLeftHandConfidence = 0
        lastRightHandConfidence = 0
    }

    private func smoothBody(_ body: BodyPose?) -> BodyPose? {
        if let body {
            missingBodyFrames = 0
            lastBodyConfidence = body.confidence
            append(body.points, to: &bodyHistory)
            let averaged = averagePoints(history: bodyHistory, joints: BodyJoint.allCases)
            return BodyPose(points: averaged, confidence: lastBodyConfidence)
        }

        missingBodyFrames += 1
        guard missingBodyFrames <= maxMissingFrames, !bodyHistory.isEmpty else {
            return nil
        }
        let averaged = averagePoints(history: bodyHistory, joints: BodyJoint.allCases)
        return BodyPose(points: averaged, confidence: lastBodyConfidence)
    }

    private func smoothHand(_ hand: HandPose?,
                            history: inout [[HandJoint: CGPoint]],
                            missingFrames: inout Int,
                            lastConfidence: inout Float,
                            chirality: HandPose.Chirality) -> HandPose? {
        if let hand {
            missingFrames = 0
            lastConfidence = hand.confidence
            append(hand.points, to: &history)
            let averaged = averagePoints(history: history, joints: HandJoint.allCases)
            return HandPose(points: averaged, chirality: hand.chirality, confidence: lastConfidence)
        }

        missingFrames += 1
        guard missingFrames <= maxMissingFrames, !history.isEmpty else {
            return nil
        }
        let averaged = averagePoints(history: history, joints: HandJoint.allCases)
        return HandPose(points: averaged, chirality: chirality, confidence: lastConfidence)
    }

    private func append<T>(_ points: [T: CGPoint], to history: inout [[T: CGPoint]]) {
        history.append(points)
        if history.count > bufferSize {
            history.removeFirst()
        }
    }

    private func averagePoints<T: Hashable>(history: [[T: CGPoint]], joints: [T]) -> [T: CGPoint] {
        var averaged: [T: CGPoint] = [:]

        for joint in joints {
            let points = history.compactMap { $0[joint] }
            guard !points.isEmpty else { continue }
            let total = points.reduce(CGPoint.zero) { partial, next in
                CGPoint(x: partial.x + next.x, y: partial.y + next.y)
            }
            let count = CGFloat(points.count)
            averaged[joint] = CGPoint(x: total.x / count, y: total.y / count)
        }

        return averaged
    }
}
