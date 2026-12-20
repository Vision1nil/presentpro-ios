//
//  FeedbackChatGenerateFooterView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/29/26.
//

import SwiftUI

struct FeedbackChatGenerateFooterView: View {
    let isLoading: Bool
    let hasConsent: Bool
    let onGenerate: () -> Void
    let onReview: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            PrimaryButton("Generate feedback", isLoading: isLoading, action: onGenerate)

            HStack(alignment: .center, spacing: 10) {
                Button(action: onReview) {
                    HStack(spacing: 6) {
                        Image(systemName: "doc.text.magnifyingglass")
                        Text("What we send")
                    }
                    .font(.system(.caption, design: .rounded).weight(.bold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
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

                Spacer(minLength: 0)

                HStack(spacing: 8) {
                    Image(systemName: hasConsent ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                        .foregroundStyle(hasConsent ? PresentProTheme.Colors.success : PresentProTheme.Colors.textSecondary)
                    Text(hasConsent ? "Ready to send" : "Confirm once")
                        .foregroundStyle(PresentProTheme.Colors.textSecondary)
                }
                .font(.system(.caption, design: .rounded).weight(.semibold))
                .accessibilityElement(children: .combine)
                .accessibilityLabel(hasConsent ? "Consent confirmed" : "Consent not confirmed")
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 10)
        .padding(.bottom, 14)
        .background(
            PresentProTheme.Colors.background.opacity(0.92)
                .overlay(
                    LinearGradient(colors: [
                        .clear,
                        PresentProTheme.Colors.background.opacity(0.95),
                    ], startPoint: .top, endPoint: .bottom)
                )
                .ignoresSafeArea(edges: .bottom)
        )
        .overlay(
            Rectangle()
                .fill(PresentProTheme.Colors.textPrimary.opacity(0.06))
                .frame(height: 1),
            alignment: .top
        )
    }
}

