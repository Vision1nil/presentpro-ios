//
//  PoseFeatureEncoder.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/1/26.
//

import CoreGraphics

struct PoseFeatureEncoder {
    static let featureNames: [String] = {
        var columns: [String] = []
        columns.reserveCapacity((bodyOrder.count + handOrder.count * 2) * 3)

        for index in bodyOrder.indices {
            columns.append("body_x\(index)")
            columns.append("body_y\(index)")
            columns.append("body_v\(index)")
        }

        for index in handOrder.indices {
            columns.append("left_x\(index)")
            columns.append("left_y\(index)")
            columns.append("left_v\(index)")
        }

        for index in handOrder.indices {
            columns.append("right_x\(index)")
            columns.append("right_y\(index)")
            columns.append("right_v\(index)")
        }

        return columns
    }()

    static let bodyOrder: [BodyJoint] = [
        .nose,
        .neck,
        .leftEye,
        .rightEye,
        .leftEar,
        .rightEar,
        .leftShoulder,
        .rightShoulder,
        .leftElbow,
        .rightElbow,
        .leftWrist,
        .rightWrist,
        .leftHip,
        .rightHip,
        .root
    ]
    static let handOrder: [HandJoint] = [
        .wrist,
        .thumbCMC, .thumbMP, .thumbIP, .thumbTip,
        .indexMCP, .indexPIP, .indexDIP, .indexTip,
        .middleMCP, .middlePIP, .middleDIP, .middleTip,
        .ringMCP, .ringPIP, .ringDIP, .ringTip,
        .littleMCP, .littlePIP, .littleDIP, .littleTip
    ]

    static func encode(body: BodyPose?,
                       leftHand: HandPose?,
                       rightHand: HandPose?) -> [Float] {
        var features: [Float] = []
        features.reserveCapacity((bodyOrder.count + handOrder.count * 2) * 3)

        appendBody(body, to: &features)
        appendHand(leftHand, to: &features)
        appendHand(rightHand, to: &features)

        return features
    }

    static func csvHeader() -> String {
        (["label"] + featureNames).joined(separator: ",")
    }

    static func encodeDictionary(body: BodyPose?,
                                 leftHand: HandPose?,
                                 rightHand: HandPose?) -> [String: Double] {
        let values = encode(body: body, leftHand: leftHand, rightHand: rightHand)
        var dictionary: [String: Double] = [:]
        dictionary.reserveCapacity(min(values.count, featureNames.count))
        for (name, value) in zip(featureNames, values) {
            dictionary[name] = Double(value)
        }
        return dictionary
    }

    private static func appendBody(_ body: BodyPose?, to features: inout [Float]) {
        for joint in bodyOrder {
            let point = body?.points[joint]
            appendPoint(point, to: &features)
        }
    }

    private static func appendHand(_ hand: HandPose?, to features: inout [Float]) {
        for joint in handOrder {
            let point = hand?.points[joint]
            appendPoint(point, to: &features)
        }
    }

    private static func appendPoint(_ point: CGPoint?, to features: inout [Float]) {
        if let point {
            features.append(Float(point.x))
            features.append(Float(point.y))
            features.append(1)
        } else {
            features.append(0)
            features.append(0)
            features.append(0)
        }
    }
}
