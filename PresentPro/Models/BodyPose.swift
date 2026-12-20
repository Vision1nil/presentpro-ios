//
//  BodyPose.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 12/31/25.
//

import CoreGraphics
import Vision

struct BodyPose: Equatable {
    let points: [BodyJoint: CGPoint]
    let confidence: Float

    init(points: [BodyJoint: CGPoint], confidence: Float) {
        self.points = points
        self.confidence = confidence
    }

    static func from(_ observation: VNHumanBodyPoseObservation,
                     confidenceThreshold: Float,
                     mirrorX: Bool) -> BodyPose {
        var mapped: [BodyJoint: CGPoint] = [:]

        for jointName in BodyJoint.visionJointNames {
            guard let joint = BodyJoint(visionJoint: jointName),
                  let point = try? observation.recognizedPoint(jointName),
                  point.confidence >= confidenceThreshold else {
                continue
            }

            let normalized = normalize(point: CGPoint(x: point.x, y: point.y),
                                       mirrorX: mirrorX)
            mapped[joint] = normalized
        }

        return BodyPose(points: mapped, confidence: observation.confidence)
    }

    static func normalize(point: CGPoint, mirrorX: Bool) -> CGPoint {
        let flippedY = 1 - point.y
        let mirroredX = mirrorX ? (1 - point.x) : point.x
        return CGPoint(x: mirroredX, y: flippedY)
    }
}

enum BodyJoint: String, CaseIterable, Hashable {
    case nose
    case neck
    case leftEye
    case rightEye
    case leftEar
    case rightEar
    case leftShoulder
    case rightShoulder
    case leftElbow
    case rightElbow
    case leftWrist
    case rightWrist
    case leftHip
    case rightHip
    case leftKnee
    case rightKnee
    case leftAnkle
    case rightAnkle
    case root

    static let visionJointNames: [VNHumanBodyPoseObservation.JointName] = [
        .nose, .neck,
        .leftEye, .rightEye,
        .leftEar, .rightEar,
        .leftShoulder, .rightShoulder,
        .leftElbow, .rightElbow,
        .leftWrist, .rightWrist,
        .leftHip, .rightHip,
        .leftKnee, .rightKnee,
        .leftAnkle, .rightAnkle,
        .root
    ]

    init?(visionJoint: VNHumanBodyPoseObservation.JointName) {
        switch visionJoint {
        case .nose: self = .nose
        case .neck: self = .neck
        case .leftEye: self = .leftEye
        case .rightEye: self = .rightEye
        case .leftEar: self = .leftEar
        case .rightEar: self = .rightEar
        case .leftShoulder: self = .leftShoulder
        case .rightShoulder: self = .rightShoulder
        case .leftElbow: self = .leftElbow
        case .rightElbow: self = .rightElbow
        case .leftWrist: self = .leftWrist
        case .rightWrist: self = .rightWrist
        case .leftHip: self = .leftHip
        case .rightHip: self = .rightHip
        case .leftKnee: self = .leftKnee
        case .rightKnee: self = .rightKnee
        case .leftAnkle: self = .leftAnkle
        case .rightAnkle: self = .rightAnkle
        case .root: self = .root
        default:
            return nil
        }
    }
}
