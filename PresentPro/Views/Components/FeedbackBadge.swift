//
//  FeedbackBadge.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 12/31/25.
//

import SwiftUI

struct FeedbackBadge: View {
    let message: String
    let isNegative: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: isNegative ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                .foregroundStyle(.white)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(isNegative ? Color.red.opacity(0.85) : Color.green.opacity(0.85))
        .clipShape(Capsule())
        .shadow(radius: 6)
    }
}

#Preview {
    VStack(spacing: 12) {
        FeedbackBadge(message: "Try opening your arms.", isNegative: true)
        FeedbackBadge(message: "Great open posture!", isNegative: false)
    }
    .padding()
    .background(Color.black)
}
