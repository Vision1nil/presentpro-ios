//
//  FeedbackChatBubbleView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/29/26.
//

import SwiftUI

struct FeedbackChatBubbleView: View {
    enum Role {
        case assistant
        case user
    }

    let role: Role
    let text: String
    let isError: Bool
    let onRetry: (() -> Void)?
    let onReturnHome: (() -> Void)?

    init(role: Role,
         text: String,
         isError: Bool = false,
         onRetry: (() -> Void)? = nil,
         onReturnHome: (() -> Void)? = nil) {
        self.role = role
        self.text = text
        self.isError = isError
        self.onRetry = onRetry
        self.onReturnHome = onReturnHome
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            if role == .user {
                Spacer(minLength: 24)
            }

            bubble
                .frame(maxWidth: .infinity, alignment: role == .user ? .trailing : .leading)
                .frame(maxWidth: UIScreen.main.bounds.width * FeedbackChatStyle.bubbleMaxWidthRatio,
                       alignment: role == .user ? .trailing : .leading)

            if role == .assistant {
                Spacer(minLength: 24)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(role == .assistant ? "Coach message" : "Your message")
        .accessibilityValue(text)
    }

    private var bubble: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(text)
                .font(.system(.subheadline, design: .rounded).weight(role == .assistant ? .medium : .semibold))
                .foregroundStyle(foregroundColor)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)

            if isError, let onRetry, let onReturnHome {
                HStack(spacing: 10) {
                    Button("Retry") { onRetry() }
                        .buttonStyle(FeedbackChatActionButtonStyle(kind: .primary))
                    Button("Return home") { onReturnHome() }
                        .buttonStyle(FeedbackChatActionButtonStyle(kind: .secondary))
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(fill)
        .clipShape(RoundedRectangle(cornerRadius: FeedbackChatStyle.bubbleCornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: FeedbackChatStyle.bubbleCornerRadius, style: .continuous)
                .stroke(FeedbackChatStyle.outline, lineWidth: 1)
        )
        .overlay(alignment: .leading) {
            if role == .assistant && !isError {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(FeedbackChatStyle.assistantStripe)
                    .frame(width: 3)
                    .padding(.vertical, 10)
                    .padding(.leading, 8)
                    .accessibilityHidden(true)
            }
        }
    }

    private var fill: Color {
        if isError { return FeedbackChatStyle.errorBubbleFill }
        switch role {
        case .assistant:
            return FeedbackChatStyle.assistantBubbleFill
        case .user:
            return FeedbackChatStyle.userBubbleFill
        }
    }

    private var foregroundColor: Color {
        switch role {
        case .assistant:
            return PresentProTheme.Colors.textPrimary
        case .user:
            return .white
        }
    }
}

private struct FeedbackChatActionButtonStyle: ButtonStyle {
    enum Kind {
        case primary
        case secondary
    }

    let kind: Kind

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.caption, design: .rounded).weight(.bold))
            .foregroundStyle(foregroundColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(background(configuration.isPressed))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(borderColor.opacity(configuration.isPressed ? 0.55 : 0.30), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .animation(.easeInOut(duration: 0.14), value: configuration.isPressed)
    }

    private var foregroundColor: Color {
        switch kind {
        case .primary:
            return .white
        case .secondary:
            return PresentProTheme.Colors.textPrimary
        }
    }

    private var borderColor: Color {
        switch kind {
        case .primary:
            return PresentProTheme.Colors.accent2
        case .secondary:
            return PresentProTheme.Colors.textPrimary.opacity(0.16)
        }
    }

    private func background(_ pressed: Bool) -> AnyShapeStyle {
        switch kind {
        case .primary:
            return AnyShapeStyle(PresentProTheme.Colors.accent.opacity(pressed ? 0.75 : 0.92))
        case .secondary:
            return AnyShapeStyle(PresentProTheme.Colors.surface.opacity(pressed ? 0.85 : 1))
        }
    }
}

