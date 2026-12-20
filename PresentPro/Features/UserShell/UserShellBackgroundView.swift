//
//  UserShellBackgroundView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import SwiftUI

struct UserShellBackgroundView: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [
                PresentProTheme.Colors.backgroundTop,
                PresentProTheme.Colors.backgroundBottom
            ], startPoint: .topLeading, endPoint: .bottomTrailing)

            RadialGradient(colors: [
                PresentProTheme.Colors.accent.opacity(0.30),
                .clear
            ], center: .topTrailing, startRadius: 0, endRadius: 520)
            .blendMode(.screen)

            GridOverlay()
                .blendMode(.overlay)
                .opacity(0.70)
        }
        .ignoresSafeArea()
    }
}

private struct GridOverlay: View {
    private let spacing: CGFloat = 48

    var body: some View {
        Canvas { context, size in
            var path = Path()

            for x in stride(from: 0, through: size.width, by: spacing) {
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
            }

            for y in stride(from: 0, through: size.height, by: spacing) {
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
            }

            context.stroke(path,
                           with: .color(PresentProTheme.Colors.textPrimary.opacity(0.035)),
                           lineWidth: 1)
        }
        .ignoresSafeArea()
    }
}

#Preview {
    UserShellBackgroundView()
}

