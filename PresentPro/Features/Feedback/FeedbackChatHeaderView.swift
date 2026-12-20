//
//  FeedbackChatHeaderView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/29/26.
//

import SwiftUI

struct FeedbackChatHeaderView: View {
    let subtitle: String
    let hasConsent: Bool
    let onBack: () -> Void
    let onOpenPrivacy: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
                    .frame(width: 40, height: 40)
                    .background(PresentProTheme.Colors.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back")

            VStack(alignment: .leading, spacing: 2) {
                Text("Coach Notes")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)

                Text(subtitle)
                    .font(.system(.caption, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)

            Button(action: onOpenPrivacy) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(hasConsent ? PresentProTheme.Colors.success : PresentProTheme.Colors.textTertiary)
                        .frame(width: 8, height: 8)
                        .shadow(color: PresentProTheme.Colors.success.opacity(hasConsent ? 0.35 : 0),
                                radius: 8)
                    Image(systemName: "lock.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(PresentProTheme.Colors.textPrimary)
                    Text("Privacy")
                        .font(.system(.caption, design: .rounded).weight(.bold))
                        .foregroundStyle(PresentProTheme.Colors.textPrimary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(PresentProTheme.Colors.background.opacity(0.55))
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(PresentProTheme.Colors.textPrimary.opacity(0.12), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("What we send")
        }
        .padding(.horizontal, 18)
        .padding(.top, 10)
        .padding(.bottom, 12)
        .background(
            PresentProTheme.Colors.background.opacity(0.92)
                .overlay(
                    LinearGradient(colors: [
                        PresentProTheme.Colors.accent.opacity(0.16),
                        .clear,
                    ], startPoint: .topTrailing, endPoint: .bottomLeading)
                    .blendMode(.screen)
                )
                .ignoresSafeArea(edges: .top)
        )
        .overlay(
            Rectangle()
                .fill(PresentProTheme.Colors.textPrimary.opacity(0.05))
                .frame(height: 1),
            alignment: .bottom
        )
    }
}

