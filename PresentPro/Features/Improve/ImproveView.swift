//
//  ImproveView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import SwiftUI
import UIKit

struct ImproveView: View {
    @State private var isShowingPlan = false
    @EnvironmentObject private var session: AppSession

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                header
                planCard
                tipsCard
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)
            .padding(.bottom, 28)
        }
        .sheet(isPresented: $isShowingPlan) {
            PersonalizedPlanPlaceholderView()
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Improve")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            Text("Small reps. Big confidence.")
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var planCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "clock.fill")
                    .foregroundStyle(PresentProTheme.Colors.accent)
                Text("Time practiced")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
                Spacer()
                Text(practicedTimeText)
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textSecondary)
            }

            Text("Your personalized plan will use your practice history to guide what to work on next.")
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)

            Button {
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                isShowingPlan = true
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "sparkles")
                    Text("Personalized plan")
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                }
            }
            .buttonStyle(PlanButtonStyle())
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PresentProTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
        )
    }

    private var tipsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "lightbulb.fill")
                    .foregroundStyle(PresentProTheme.Colors.accent2)
                Text("General tips")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
            }

            VStack(alignment: .leading, spacing: 10) {
                TipLineView(title: "Start strong",
                            detail: "Lead with one crisp sentence that states your point.")
                TipLineView(title: "Use purposeful hands",
                            detail: "Keep them visible and move only to emphasize.")
                TipLineView(title: "Vary your pace",
                            detail: "Slow down for key ideas, speed up for transitions.")
            }
            .padding(14)
            .background(PresentProTheme.Colors.background.opacity(0.35))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(PresentProTheme.Colors.textPrimary.opacity(0.08), lineWidth: 1)
            )
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PresentProTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
        )
    }

    private var practicedTimeText: String {
        guard let totalSeconds = session.practiceTotalSeconds else { return "Not yet" }
        let minutes = max(0, totalSeconds) / 60
        if minutes < 60 {
            return "\(minutes) min"
        }
        let hours = minutes / 60
        let remainder = minutes % 60
        if remainder == 0 {
            return "\(hours) hr"
        }
        return "\(hours) hr \(remainder) min"
    }
}

private struct PlanButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.subheadline, design: .rounded).weight(.semibold))
            .foregroundStyle(PresentProTheme.Colors.textPrimary)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                LinearGradient(colors: [
                    PresentProTheme.Colors.accent.opacity(0.40),
                    PresentProTheme.Colors.accent2.opacity(0.25)
                ], startPoint: .leading, endPoint: .trailing)
                .opacity(configuration.isPressed ? 0.85 : 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(PresentProTheme.Colors.accent.opacity(configuration.isPressed ? 0.45 : 0.30), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .animation(.easeInOut(duration: 0.14), value: configuration.isPressed)
    }
}

private struct TipLineView: View {
    let title: String
    let detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)
            Text(detail)
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)
        }
    }
}

private struct PersonalizedPlanPlaceholderView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            UserShellBackgroundView()

            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Personalized plan")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(PresentProTheme.Colors.textPrimary)
                    Spacer()
                    Button("Done") { dismiss() }
                        .font(.system(.subheadline, design: .rounded).weight(.semibold))
                        .foregroundStyle(PresentProTheme.Colors.accent2)
                }

                Text("This will guide your practice with a step-by-step prep plan based on your sessions.")
                    .font(.system(.subheadline, design: .rounded).weight(.medium))
                    .foregroundStyle(PresentProTheme.Colors.textSecondary)

                VStack(alignment: .leading, spacing: 10) {
                    PlaceholderStepView(title: "Warm-up (2 min)", detail: "Loosen posture + breathe.")
                    PlaceholderStepView(title: "Clarity (4 min)", detail: "Answer with a tight structure.")
                    PlaceholderStepView(title: "Delivery (4 min)", detail: "Pace + hands + pauses.")
                }
                .padding(14)
                .background(PresentProTheme.Colors.surface)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                )

                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.top, 22)
            .padding(.bottom, 28)
        }
    }
}

private struct PlaceholderStepView: View {
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Circle()
                .fill(PresentProTheme.Colors.accent.opacity(0.22))
                .frame(width: 10, height: 10)
                .overlay(
                    Circle()
                        .fill(PresentProTheme.Colors.accent)
                        .frame(width: 4, height: 4)
                )
                .padding(.top, 6)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
                Text(detail)
                    .font(.system(.subheadline, design: .rounded).weight(.medium))
                    .foregroundStyle(PresentProTheme.Colors.textSecondary)
            }

            Spacer(minLength: 0)
        }
    }
}

#Preview {
    ZStack {
        UserShellBackgroundView()
        ImproveView()
            .environmentObject(AppSession(supabaseService: AuthSupabaseServicePreview()))
    }
}
