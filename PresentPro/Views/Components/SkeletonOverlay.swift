//
//  SkeletonOverlay.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 12/31/25.
//

import SwiftUI

enum OverlayOrientation {
    case portrait
    case rotatedLeft
    case rotatedRight
}

struct SkeletonOverlay: View {
    let bodyPose: BodyPose?
    let leftHandPose: HandPose?
    let rightHandPose: HandPose?
    let orientation: OverlayOrientation

    init(bodyPose: BodyPose?,
         leftHandPose: HandPose?,
         rightHandPose: HandPose?,
         orientation: OverlayOrientation = .portrait) {
        self.bodyPose = bodyPose
        self.leftHandPose = leftHandPose
        self.rightHandPose = rightHandPose
        self.orientation = orientation
    }

    var body: some View {
        GeometryReader { geometry in
            Canvas { context, size in
                if let bodyPose {
                    drawBody(pose: bodyPose, in: size, context: &context)
                }
                if let leftHandPose {
                    drawHand(pose: leftHandPose, in: size, context: &context, color: .blue)
                }
                if let rightHandPose {
                    drawHand(pose: rightHandPose, in: size, context: &context, color: .orange)
                }
            }
        }
    }

    private func drawBody(pose: BodyPose, in size: CGSize, context: inout GraphicsContext) {
        let color = Color.green
        for edge in SkeletonGraph.bodyEdges {
            if let start = pose.points[edge.0], let end = pose.points[edge.1] {
                let path = Path { path in
                    path.move(to: point(start, in: size))
                    path.addLine(to: point(end, in: size))
                }
                context.stroke(path, with: .color(color), lineWidth: 3)
            }
        }

        for jointPoint in pose.points.values {
            let rect = CGRect(origin: point(jointPoint, in: size), size: CGSize(width: 8, height: 8))
            let circle = Path(ellipseIn: rect.offsetBy(dx: -4, dy: -4))
            context.fill(circle, with: .color(.white.opacity(0.9)))
        }

        if let root = pose.points[.root] {
            let rootPoint = point(root, in: size)
            let cross = Path { path in
                path.move(to: CGPoint(x: rootPoint.x - 6, y: rootPoint.y))
                path.addLine(to: CGPoint(x: rootPoint.x + 6, y: rootPoint.y))
                path.move(to: CGPoint(x: rootPoint.x, y: rootPoint.y - 6))
                path.addLine(to: CGPoint(x: rootPoint.x, y: rootPoint.y + 6))
            }
            context.stroke(cross, with: .color(.yellow), lineWidth: 2)
        }
    }

    private func drawHand(pose: HandPose, in size: CGSize, context: inout GraphicsContext, color: Color) {
        for edge in SkeletonGraph.handEdges {
            if let start = pose.points[edge.0], let end = pose.points[edge.1] {
                let path = Path { path in
                    path.move(to: point(start, in: size))
                    path.addLine(to: point(end, in: size))
                }
                context.stroke(path, with: .color(color), lineWidth: 2)
            }
        }

        for jointPoint in pose.points.values {
            let rect = CGRect(origin: point(jointPoint, in: size), size: CGSize(width: 6, height: 6))
            let circle = Path(ellipseIn: rect.offsetBy(dx: -3, dy: -3))
            context.fill(circle, with: .color(color.opacity(0.9)))
        }
    }

    private func point(_ normalized: CGPoint, in size: CGSize) -> CGPoint {
        let mapped = mapNormalized(normalized)
        return CGPoint(x: mapped.x * size.width, y: mapped.y * size.height)
    }

    private func mapNormalized(_ normalized: CGPoint) -> CGPoint {
        switch orientation {
        case .portrait:
            return normalized
        case .rotatedLeft:
            return CGPoint(x: normalized.y, y: 1 - normalized.x)
        case .rotatedRight:
            return CGPoint(x: 1 - normalized.y, y: normalized.x)
        }
    }
}

enum SkeletonGraph {
    static let bodyEdges: [(BodyJoint, BodyJoint)] = [
        (.nose, .neck),
        (.neck, .leftShoulder),
        (.neck, .rightShoulder),
        (.leftShoulder, .rightShoulder),
        (.leftShoulder, .leftElbow),
        (.leftElbow, .leftWrist),
        (.rightShoulder, .rightElbow),
        (.rightElbow, .rightWrist),
        (.leftShoulder, .leftHip),
        (.rightShoulder, .rightHip),
        (.leftHip, .rightHip),
        (.leftHip, .leftKnee),
        (.leftKnee, .leftAnkle),
        (.rightHip, .rightKnee),
        (.rightKnee, .rightAnkle)
    ]

    static let handEdges: [(HandJoint, HandJoint)] = [
        (.wrist, .thumbCMC),
        (.thumbCMC, .thumbMP),
        (.thumbMP, .thumbIP),
        (.thumbIP, .thumbTip),
        (.wrist, .indexMCP),
        (.indexMCP, .indexPIP),
        (.indexPIP, .indexDIP),
        (.indexDIP, .indexTip),
        (.wrist, .middleMCP),
        (.middleMCP, .middlePIP),
        (.middlePIP, .middleDIP),
        (.middleDIP, .middleTip),
        (.wrist, .ringMCP),
        (.ringMCP, .ringPIP),
        (.ringPIP, .ringDIP),
        (.ringDIP, .ringTip),
        (.wrist, .littleMCP),
        (.littleMCP, .littlePIP),
        (.littlePIP, .littleDIP),
        (.littleDIP, .littleTip)
    ]
}
