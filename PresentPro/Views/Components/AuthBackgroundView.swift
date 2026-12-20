//
//  AuthBackgroundView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import SwiftUI

struct AuthBackgroundView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var scanlineOffset: CGFloat = -0.6
    let scanlineEnabled: Bool

    init(scanlineEnabled: Bool = true) {
        self.scanlineEnabled = scanlineEnabled
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [
                PresentProTheme.Colors.backgroundTop,
                PresentProTheme.Colors.backgroundBottom
            ], startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()

            RadialGradient(colors: [
                PresentProTheme.Colors.accent.opacity(0.40),
                .clear
            ], center: .topTrailing, startRadius: 0, endRadius: 380)
            .blendMode(.screen)
            .ignoresSafeArea()

            RadialGradient(colors: [
                PresentProTheme.Colors.accent2.opacity(0.22),
                .clear
            ], center: .bottomLeading, startRadius: 0, endRadius: 420)
            .blendMode(.screen)
            .ignoresSafeArea()

            if scanlineEnabled && !reduceMotion {
                Rectangle()
                    .fill(
                        LinearGradient(colors: [
                            .clear,
                            Color.white.opacity(0.10),
                            .clear
                        ], startPoint: .top, endPoint: .bottom)
                    )
                    .frame(width: 260, height: 420)
                    .rotationEffect(.degrees(20))
                    .offset(x: scanlineOffset * 500)
                    .blendMode(.screen)
                    .ignoresSafeArea()
                    .onAppear {
                        scanlineOffset = -0.6
                        withAnimation(.linear(duration: 3.2).repeatForever(autoreverses: false)) {
                            scanlineOffset = 0.8
                        }
                    }
            }
        }
    }
}

#Preview {
    AuthBackgroundView()
}
