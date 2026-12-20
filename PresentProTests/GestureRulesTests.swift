//
//  GestureRulesTests.swift
//  PresentProTests
//
//  Created by Harshit Agrawal on 12/31/25.
//

import CoreGraphics
import Testing
@testable import PresentPro

struct GestureRulesTests {

    @Test func framingHintMovesCloserWhenSmall() {
        let body = makeBodyPose(points: [
            .leftShoulder: CGPoint(x: 0.45, y: 0.45),
            .rightShoulder: CGPoint(x: 0.55, y: 0.45),
            .leftHip: CGPoint(x: 0.46, y: 0.55),
            .rightHip: CGPoint(x: 0.54, y: 0.55),
            .neck: CGPoint(x: 0.5, y: 0.4),
            .root: CGPoint(x: 0.5, y: 0.6)
        ])

        #expect(GestureRules.framingHint(for: body) == .moveCloser)
    }

    @Test func movementAnalyzerVarianceIncreases() {
        let analyzer = MovementAnalyzer(windowSize: 5, minSamples: 2)
        let poseA = makeBodyPose(points: [.root: CGPoint(x: 0.2, y: 0.2)])
        let poseB = makeBodyPose(points: [.root: CGPoint(x: 0.8, y: 0.8)])

        _ = analyzer.update(body: poseA)
        let metrics = analyzer.update(body: poseB)
        #expect((metrics?.variance ?? 0) > 0)
    }

    private func makeBodyPose(points: [BodyJoint: CGPoint], confidence: Float = 1.0) -> BodyPose {
        BodyPose(points: points, confidence: confidence)
    }
}
