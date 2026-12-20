//
//  HomeDashboardView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import SwiftUI
import UIKit

struct HomeDashboardView: View {
    let profile: UserProfile
    let onSelectDestination: (UserDestination) -> Void

    @EnvironmentObject private var session: AppSession
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                header
                featureGrid
                statsSection
                tipsSection
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)
            .padding(.bottom, 28)
        }
        .accessibilityElement(children: .contain)
        .task {
            await session.refreshPracticeTotalSeconds()
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Welcome, \(firstName)")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)

                Text("Practice like it’s game day, without the nerves.")
                    .font(.system(.subheadline, design: .rounded).weight(.medium))
                    .foregroundStyle(PresentProTheme.Colors.textSecondary)
            }

            Spacer(minLength: 12)

            PracticeRingView(minutesPracticed: practicedMinutes, goalMinutes: 20)
                .accessibilityHidden(true)
        }
    }

    private var firstName: String {
        guard let raw = profile.firstName?.trimmingCharacters(in: .whitespacesAndNewlines),
              !raw.isEmpty else {
            return "there"
        }
        return raw
    }

    private var featureGrid: some View {
        LazyVGrid(columns: columns, spacing: 14) {
            FeatureTileView(title: "Real-time",
                            subtitle: "Live feedback",
                            systemImage: UserDestination.realtimePractice.systemImage,
                            tint: PresentProTheme.Colors.accent) {
                select(.realtimePractice)
            }

            FeatureTileView(title: "Self Practice",
                            subtitle: "Summary later",
                            systemImage: UserDestination.selfPractice.systemImage,
                            tint: PresentProTheme.Colors.accent2) {
                select(.selfPractice)
            }

            FeatureTileView(title: "Scenarios",
                            subtitle: "DECA sets",
                            systemImage: UserDestination.scenarioPractice.systemImage,
                            tint: PresentProTheme.Colors.accent) {
                select(.scenarioPractice)
            }

            FeatureTileView(title: "Improve",
                            subtitle: "Your prep plan",
                            systemImage: UserDestination.improve.systemImage,
                            tint: PresentProTheme.Colors.accent2) {
                select(.improve)
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your stats")
                .font(.system(.headline, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            HStack(spacing: 12) {
                StatCardView(title: "Time practiced",
                             value: practicedValueText,
                             detail: practicedDetailText) {
                    EmptyView()
                }

                StatCardView(title: "Improving",
                             value: "Soon",
                             detail: "Trends + streaks") {
                    EmptyView()
                }
            }
        }
    }

    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick boost")
                .font(.system(.headline, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            VStack(alignment: .leading, spacing: 10) {
                TipRowView(title: "Hands visible",
                           detail: "Confidence reads in your gestures.")
                TipRowView(title: "Slow your pace",
                           detail: "Aim for clarity over speed.")
                TipRowView(title: "Own the pause",
                           detail: "A beat makes your point land.")
            }
            .padding(16)
            .background(PresentProTheme.Colors.surface)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
            )
        }
    }

    private func select(_ destination: UserDestination) {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        if reduceMotion {
            onSelectDestination(destination)
            return
        }
        withAnimation(.spring(response: 0.34, dampingFraction: 0.86)) {
            onSelectDestination(destination)
        }
    }

    private var practicedMinutes: Int {
        max(0, (session.practiceTotalSeconds ?? 0) / 60)
    }

    private var practicedValueText: String {
        guard let totalSeconds = session.practiceTotalSeconds else { return "Not yet" }
        return formattedPracticeTime(totalSeconds: totalSeconds)
    }

    private var practicedDetailText: String {
        "All time"
    }

    private func formattedPracticeTime(totalSeconds: Int) -> String {
        let seconds = max(0, totalSeconds)
        let totalMinutes = seconds / 60
        if totalMinutes < 60 {
            return "\(totalMinutes)m"
        }
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if minutes == 0 {
            return "\(hours)h"
        }
        return "\(hours)h \(minutes)m"
    }
}

private struct FeatureTileView: View {
    let title: String
    let subtitle: String
    let systemImage: String
    let tint: Color
    let action: () -> Void

    @State private var isPressed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(tint.opacity(0.16))
                        .frame(width: 44, height: 44)
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(tint.opacity(0.30), lineWidth: 1)
                        )

                    Image(systemName: systemImage)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(tint)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(.headline, design: .rounded).weight(.semibold))
                        .foregroundStyle(PresentProTheme.Colors.textPrimary)
                        .lineLimit(1)

                    Text(subtitle)
                        .font(.system(.subheadline, design: .rounded).weight(.medium))
                        .foregroundStyle(PresentProTheme.Colors.textSecondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)
            }
            .padding(16)
            .frame(height: 152)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(tileBackground)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(PresentProTheme.Colors.textPrimary.opacity(isPressed ? 0.16 : 0.10), lineWidth: 1)
            )
            .scaleEffect(isPressed ? 0.985 : 1.0)
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.16), value: isPressed)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
        .accessibilityLabel(title)
        .accessibilityHint(subtitle)
    }

    private var tileBackground: some ShapeStyle {
        AnyShapeStyle(
            LinearGradient(colors: [
                PresentProTheme.Colors.surfaceStrong,
                PresentProTheme.Colors.surface
            ], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
    }
}

private struct StatCardView<Accessory: View>: View {
    let title: String
    let value: String
    let detail: String
    @ViewBuilder let accessory: () -> Accessory

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(.caption, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)

            Text(value)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            Text(detail)
                .font(.system(.caption, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textTertiary)

            accessory()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PresentProTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
        )
    }
}

private struct PracticeRingView: View {
    let minutesPracticed: Int
    let goalMinutes: Int

    private var progress: Double {
        guard goalMinutes > 0 else { return 0 }
        return min(1.0, Double(minutesPracticed) / Double(goalMinutes))
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.08), lineWidth: 7)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    AngularGradient(colors: [
                        PresentProTheme.Colors.accent,
                        PresentProTheme.Colors.accent2,
                        PresentProTheme.Colors.accent
                    ], center: .center),
                    style: StrokeStyle(lineWidth: 7, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))

            VStack(spacing: 2) {
                Text("\(minutesPracticed)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
                Text("min")
                    .font(.system(.caption2, design: .rounded).weight(.medium))
                    .foregroundStyle(PresentProTheme.Colors.textSecondary)
            }
        }
        .frame(width: 62, height: 62)
    }
}

private struct TipRowView: View {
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
        HomeDashboardView(profile: UserProfile(id: UUID(),
                                              email: "test@example.com",
                                              firstName: "Alex",
                                              lastName: "Rivera",
                                              dateOfBirth: nil,
                                              role: .user)) { _ in }
    }
    .environmentObject(AppSession(supabaseService: AuthSupabaseServicePreview()))
}
