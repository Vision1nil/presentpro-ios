//
//  FeedbackChatTypingIndicatorView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/29/26.
//

import SwiftUI

struct FeedbackChatTypingIndicatorView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var phase = 0

    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            bubble
            Spacer(minLength: 24)
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                phase = 1
            }
        }
        .accessibilityLabel("Coach is typing")
    }

    private var bubble: some View {
        HStack(spacing: 6) {
            dot(index: 0)
            dot(index: 1)
            dot(index: 2)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(FeedbackChatStyle.assistantBubbleFill)
        .clipShape(RoundedRectangle(cornerRadius: FeedbackChatStyle.bubbleCornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: FeedbackChatStyle.bubbleCornerRadius, style: .continuous)
                .stroke(FeedbackChatStyle.outline, lineWidth: 1)
        )
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(FeedbackChatStyle.assistantStripe)
                .frame(width: 3)
                .padding(.vertical, 10)
                .padding(.leading, 8)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: UIScreen.main.bounds.width * 0.42, alignment: .leading)
    }

    private func dot(index: Int) -> some View {
        let localPhase = Double(index) * 0.2
        return Circle()
            .fill(PresentProTheme.Colors.textSecondary.opacity(0.85))
            .frame(width: 8, height: 8)
            .scaleEffect(reduceMotion ? 1 : (phase == 0 ? 0.86 : 1.12))
            .opacity(reduceMotion ? 1 : (phase == 0 ? 0.55 : 1.0 - localPhase))
            .animation(
                reduceMotion ? nil : .easeInOut(duration: 0.9).repeatForever(autoreverses: true).delay(localPhase),
                value: phase
            )
    }
}

