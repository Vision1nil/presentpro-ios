//
//  MovementAnalyzer.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 12/31/25.
//

import CoreGraphics

final class MovementAnalyzer {
    private let windowSize: Int
    private let minSamples: Int
    private var history: [CGPoint] = []

    init(windowSize: Int = 15, minSamples: Int = 5) {
        self.windowSize = max(1, windowSize)
        self.minSamples = max(1, minSamples)
    }

    func update(body: BodyPose?) -> MovementMetrics? {
        guard let body else { return nil }
        guard let point = keyPoint(from: body) else { return nil }

        history.append(point)
        if history.count > windowSize {
            history.removeFirst()
        }

        guard history.count >= minSamples else { return nil }

        let variance = MovementAnalyzer.variance(points: history)
        return MovementMetrics(variance: variance)
    }

    func reset() {
        history.removeAll()
    }

    private func keyPoint(from body: BodyPose) -> CGPoint? {
        if let lw = body.points[.leftWrist], let rw = body.points[.rightWrist] {
            return CGPoint(x: (lw.x + rw.x) / 2, y: (lw.y + rw.y) / 2)
        }
        if let ls = body.points[.leftShoulder], let rs = body.points[.rightShoulder] {
            return CGPoint(x: (ls.x + rs.x) / 2, y: (ls.y + rs.y) / 2)
        }
        return body.points[.root]
    }

    static func variance(points: [CGPoint]) -> CGFloat {
        guard points.count > 1 else { return 0 }
        let meanX = points.map(\.x).reduce(0, +) / CGFloat(points.count)
        let meanY = points.map(\.y).reduce(0, +) / CGFloat(points.count)

        let total = points.reduce(CGFloat(0)) { sum, point in
            let dx = point.x - meanX
            let dy = point.y - meanY
            return sum + (dx * dx + dy * dy)
        }
        return total / CGFloat(points.count)
    }
}

struct MovementMetrics: Equatable {
    let variance: CGFloat
}
