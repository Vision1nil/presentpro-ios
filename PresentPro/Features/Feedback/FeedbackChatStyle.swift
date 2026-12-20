//
//  FeedbackChatStyle.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/29/26.
//

import SwiftUI

enum FeedbackChatStyle {
    static let bubbleCornerRadius: CGFloat = 18
    static let bubbleMaxWidthRatio: CGFloat = 0.82
    static let headerHeight: CGFloat = 64

    static let assistantBubbleFill = PresentProTheme.Colors.surfaceStrong
    static let userBubbleFill = PresentProTheme.Colors.accent.opacity(0.88)
    static let errorBubbleFill = PresentProTheme.Colors.danger.opacity(0.28)

    static let outline = PresentProTheme.Colors.textPrimary.opacity(0.10)
    static let assistantStripe = LinearGradient(colors: [
        PresentProTheme.Colors.accent.opacity(0.95),
        PresentProTheme.Colors.accent2.opacity(0.70),
        PresentProTheme.Colors.accent.opacity(0.35),
    ], startPoint: .top, endPoint: .bottom)
}

