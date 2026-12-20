//
//  FeedbackChatComposerView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/29/26.
//

import SwiftUI

struct FeedbackChatComposerView: View {
    @Binding var text: String
    let isInteractionEnabled: Bool
    let canSend: Bool
    let onSend: () -> Void

    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(alignment: .bottom, spacing: 12) {
            TextField("Ask a follow-up…", text: $text, axis: .vertical)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)
                .lineLimit(1...4)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(PresentProTheme.Colors.background.opacity(0.35))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                )
                .focused($isFocused)
                .disabled(!isInteractionEnabled)

            Button(action: onSend) {
                Image(systemName: "arrow.up")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(PresentProTheme.Colors.accent.opacity(canSend ? 0.92 : 0.45))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.white.opacity(0.16), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .disabled(!isInteractionEnabled || !canSend)
            .accessibilityLabel("Send")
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
