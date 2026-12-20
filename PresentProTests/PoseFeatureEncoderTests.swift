//
//  PoseFeatureEncoderTests.swift
//  PresentProTests
//
//  Created by Harshit Agrawal on 1/1/26.
//

import CoreGraphics
import Testing
@testable import PresentPro

struct PoseFeatureEncoderTests {
    @Test func encodeProducesExpectedLength() {
        let features = PoseFeatureEncoder.encode(body: nil, leftHand: nil, rightHand: nil)
        let expected = (PoseFeatureEncoder.bodyOrder.count + PoseFeatureEncoder.handOrder.count * 2) * 3
        #expect(features.count == expected)
        #expect(features.allSatisfy { $0 == 0 })
    }

    @Test func encodeSetsVisibilityForKnownPoint() {
        let body = BodyPose(points: [.nose: CGPoint(x: 0.2, y: 0.3)], confidence: 1.0)
        let features = PoseFeatureEncoder.encode(body: body, leftHand: nil, rightHand: nil)

        #expect(abs(features[0] - 0.2) < 0.0001)
        #expect(abs(features[1] - 0.3) < 0.0001)
        #expect(features[2] == 1)
    }
}
