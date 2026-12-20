//
//  PrimaryButton.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import SwiftUI

struct PrimaryButton: View {
    let title: String
    let isLoading: Bool
    let action: () -> Void

    init(_ title: String, isLoading: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.isLoading = isLoading
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: PresentProTheme.Metrics.cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(colors: [
                            PresentProTheme.Colors.accent,
                            PresentProTheme.Colors.accent2
                        ], startPoint: .leading, endPoint: .trailing)
                    )

                RoundedRectangle(cornerRadius: PresentProTheme.Metrics.cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.16), lineWidth: 1)

                HStack(spacing: 10) {
                    if isLoading {
                        ProgressView()
                            .tint(.white)
                    }
                    Text(title)
                        .font(.system(.body, design: .rounded).weight(.semibold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
            }
            .frame(height: 54)
            .contentShape(RoundedRectangle(cornerRadius: PresentProTheme.Metrics.cornerRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
    }
}

#Preview {
    VStack(spacing: 12) {
        PrimaryButton("Sign In", isLoading: false) {}
        PrimaryButton("Signing In…", isLoading: true) {}
    }
    .padding()
    .background(AuthBackgroundView())
}
