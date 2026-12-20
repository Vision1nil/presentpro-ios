//
//  HandPose.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 12/31/25.
//

import CoreGraphics
import Vision

struct HandPose: Equatable {
    let points: [HandJoint: CGPoint]
    let chirality: Chirality
    let confidence: Float

    enum Chirality {
        case left
        case right
    }

    init(points: [HandJoint: CGPoint], chirality: Chirality, confidence: Float) {
        self.points = points
        self.chirality = chirality
        self.confidence = confidence
    }

    static func from(_ observation: VNHumanHandPoseObservation,
                     confidenceThreshold: Float,
                     mirrorX: Bool) -> HandPose {
        var mapped: [HandJoint: CGPoint] = [:]
        let recognizedPoints = (try? observation.recognizedPoints(.all)) ?? [:]

        for (jointName, point) in recognizedPoints {
            guard let joint = HandJoint(visionJoint: jointName),
                  point.confidence >= confidenceThreshold else {
                continue
            }

            let normalized = BodyPose.normalize(point: CGPoint(x: point.x, y: point.y),
                                                mirrorX: mirrorX)
            mapped[joint] = normalized
        }

        let chirality: Chirality = (observation.chirality == .left) ? .left : .right
        return HandPose(points: mapped, chirality: chirality, confidence: observation.confidence)
    }
}

enum HandJoint: String, CaseIterable, Hashable {
    case wrist
    case thumbCMC
    case thumbMP
    case thumbIP
    case thumbTip
    case indexMCP
    case indexPIP
    case indexDIP
    case indexTip
    case middleMCP
    case middlePIP
    case middleDIP
    case middleTip
    case ringMCP
    case ringPIP
    case ringDIP
    case ringTip
    case littleMCP
    case littlePIP
    case littleDIP
    case littleTip

    init?(visionJoint: VNHumanHandPoseObservation.JointName) {
        switch visionJoint {
        case .wrist: self = .wrist
        case .thumbCMC: self = .thumbCMC
        case .thumbMP: self = .thumbMP
        case .thumbIP: self = .thumbIP
        case .thumbTip: self = .thumbTip
        case .indexMCP: self = .indexMCP
        case .indexPIP: self = .indexPIP
        case .indexDIP: self = .indexDIP
        case .indexTip: self = .indexTip
        case .middleMCP: self = .middleMCP
        case .middlePIP: self = .middlePIP
        case .middleDIP: self = .middleDIP
        case .middleTip: self = .middleTip
        case .ringMCP: self = .ringMCP
        case .ringPIP: self = .ringPIP
        case .ringDIP: self = .ringDIP
        case .ringTip: self = .ringTip
        case .littleMCP: self = .littleMCP
        case .littlePIP: self = .littlePIP
        case .littleDIP: self = .littleDIP
        case .littleTip: self = .littleTip
        default:
            return nil
        }
    }
}
