//
//  ScenarioSessionView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import Combine
import SwiftUI
import UIKit

struct ScenarioSessionView: View {
    let scenario: PracticeScenario

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var durationSeconds: Int
    @State private var remainingSeconds: Int
    @State private var isRunning = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    init(scenario: PracticeScenario) {
        self.scenario = scenario
        let seconds = max(60, scenario.defaultMinutes * 60)
        _durationSeconds = State(initialValue: seconds)
        _remainingSeconds = State(initialValue: seconds)
    }

    var body: some View {
        ZStack {
            UserShellBackgroundView()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    promptCard
                    timerCard
                    scoringCard
                    startPracticeCard
                }
                .padding(.horizontal, 18)
                .padding(.top, 22)
                .padding(.bottom, 28)
            }
        }
        .onReceive(timer) { _ in
            guard isRunning else { return }
            guard remainingSeconds > 0 else {
                isRunning = false
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                return
            }
            remainingSeconds -= 1
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(scenario.title)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)

                HStack(spacing: 8) {
                    Image(systemName: scenario.category.systemImage)
                        .foregroundStyle(PresentProTheme.Colors.accent2)
                    Text(scenario.category.title)
                        .font(.system(.subheadline, design: .rounded).weight(.semibold))
                        .foregroundStyle(PresentProTheme.Colors.textSecondary)
                }
            }

            Spacer(minLength: 0)

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .frame(width: 40, height: 40)
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
                    .background(PresentProTheme.Colors.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close")
        }
    }

    private var promptCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Prompt")
                .font(.system(.headline, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            Text(scenario.prompt)
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)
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

    private var timerCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "timer")
                    .foregroundStyle(PresentProTheme.Colors.accent)
                Text("Timer")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
                Spacer()
                Text(timeString(remainingSeconds))
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textSecondary)
            }

            HStack(spacing: 16) {
                CountdownRingView(progress: progress, timeText: timeString(remainingSeconds))
                    .frame(width: 112, height: 112)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Duration")
                        .font(.system(.caption, design: .rounded).weight(.semibold))
                        .foregroundStyle(PresentProTheme.Colors.textSecondary)

                    DurationChipsView(selectedSeconds: $durationSeconds,
                                      isLocked: isRunning,
                                      onChange: { seconds in
                                          remainingSeconds = seconds
                                      })

                    HStack(spacing: 10) {
                        Button {
                            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                            isRunning.toggle()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: isRunning ? "pause.fill" : "play.fill")
                                Text(isRunning ? "Pause" : "Start")
                            }
                        }
                        .buttonStyle(SessionButtonStyle(kind: .primary))

                        Button {
                            UISelectionFeedbackGenerator().selectionChanged()
                            isRunning = false
                            remainingSeconds = durationSeconds
                        } label: {
                            Text("Reset")
                        }
                        .buttonStyle(SessionButtonStyle(kind: .secondary))
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PresentProTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
        )
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.18), value: isRunning)
    }

    private var scoringCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "chart.bar.fill")
                    .foregroundStyle(PresentProTheme.Colors.accent2)
                Text("Scoring (coming soon)")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
            }

            VStack(spacing: 10) {
                ScorePlaceholderRowView(title: "Confidence")
                ScorePlaceholderRowView(title: "Clarity")
                ScorePlaceholderRowView(title: "Structure")
            }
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

    private var startPracticeCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Practice")
                .font(.system(.headline, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            Text("Camera coaching inside scenarios is next. For v0, use Real-time Practice from the home dashboard.")
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)

            Button {
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "camera.viewfinder")
                    Text("Start practice (soon)")
                    Spacer()
                    Image(systemName: "lock.fill")
                        .font(.system(size: 12, weight: .bold))
                }
            }
            .buttonStyle(SessionButtonStyle(kind: .disabled))
            .disabled(true)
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

    private var progress: Double {
        guard durationSeconds > 0 else { return 0 }
        return 1.0 - (Double(remainingSeconds) / Double(durationSeconds))
    }

    private func timeString(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let remainder = seconds % 60
        return String(format: "%d:%02d", minutes, remainder)
    }
}

private struct CountdownRingView: View {
    let progress: Double
    let timeText: String

    var body: some View {
        ZStack {
            Circle()
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.08), lineWidth: 8)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    AngularGradient(colors: [
                        PresentProTheme.Colors.accent,
                        PresentProTheme.Colors.accent2,
                        PresentProTheme.Colors.accent
                    ], center: .center),
                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))

            Text(timeText)
                .font(.system(.headline, design: .rounded).weight(.bold))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)
        }
    }
}

private struct DurationChipsView: View {
    @Binding var selectedSeconds: Int
    let isLocked: Bool
    let onChange: (Int) -> Void

    private let minuteOptions = [3, 4, 5, 6, 8]

    var body: some View {
        HStack(spacing: 8) {
            ForEach(minuteOptions, id: \.self) { minutes in
                let seconds = minutes * 60
                Button {
                    selectedSeconds = seconds
                    onChange(seconds)
                } label: {
                    Text("\(minutes)m")
                        .font(.system(.caption, design: .rounded).weight(.semibold))
                        .foregroundStyle(selectedSeconds == seconds ? PresentProTheme.Colors.textPrimary : PresentProTheme.Colors.textSecondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(selectedSeconds == seconds ? PresentProTheme.Colors.accent.opacity(0.22) : PresentProTheme.Colors.background.opacity(0.35))
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(selectedSeconds == seconds ? PresentProTheme.Colors.accent.opacity(0.38) : PresentProTheme.Colors.textPrimary.opacity(0.08), lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
                .disabled(isLocked)
                .opacity(isLocked && selectedSeconds != seconds ? 0.55 : 1)
            }
        }
        .accessibilityElement(children: .contain)
    }
}

private struct ScorePlaceholderRowView: View {
    let title: String

    var body: some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)
                .frame(width: 96, alignment: .leading)

            RoundedRectangle(cornerRadius: 999, style: .continuous)
                .fill(PresentProTheme.Colors.background.opacity(0.35))
                .frame(height: 10)
                .overlay(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 999, style: .continuous)
                        .fill(PresentProTheme.Colors.accent.opacity(0.18))
                        .frame(width: 72, height: 10)
                }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue("Coming soon")
    }
}

private struct SessionButtonStyle: ButtonStyle {
    enum Kind {
        case primary
        case secondary
        case disabled
    }

    let kind: Kind

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.subheadline, design: .rounded).weight(.semibold))
            .foregroundStyle(foreground)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(background.opacity(configuration.isPressed ? 0.85 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(border.opacity(configuration.isPressed ? 0.45 : 0.28), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .animation(.easeInOut(duration: 0.14), value: configuration.isPressed)
    }

    private var foreground: Color {
        switch kind {
        case .primary:
            return .white
        case .secondary:
            return PresentProTheme.Colors.textPrimary
        case .disabled:
            return PresentProTheme.Colors.textSecondary
        }
    }

    private var background: Color {
        switch kind {
        case .primary:
            return PresentProTheme.Colors.accent.opacity(0.90)
        case .secondary:
            return PresentProTheme.Colors.background.opacity(0.35)
        case .disabled:
            return PresentProTheme.Colors.background.opacity(0.25)
        }
    }

    private var border: Color {
        switch kind {
        case .primary:
            return PresentProTheme.Colors.accent
        case .secondary:
            return PresentProTheme.Colors.textPrimary.opacity(0.14)
        case .disabled:
            return PresentProTheme.Colors.textPrimary.opacity(0.08)
        }
    }
}

#Preview {
    ScenarioSessionView(scenario: PracticeScenario.samples[0])
}
