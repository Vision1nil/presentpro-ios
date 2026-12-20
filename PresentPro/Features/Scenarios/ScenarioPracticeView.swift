//
//  ScenarioPracticeView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import SwiftUI
import UIKit

struct ScenarioPracticeView: View {
    @State private var selectedCategory: ScenarioCategory = .roleplay
    @State private var selectedScenario: PracticeScenario?

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                header
                categoryRow
                scenarioList
                footerHint
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)
            .padding(.bottom, 28)
        }
        .sheet(item: $selectedScenario) { scenario in
            ScenarioSessionView(scenario: scenario)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Scenarios")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            Text("DECA-style prompts with timers and scoring (v0).")
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var categoryRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(ScenarioCategory.allCases) { category in
                    CategoryChipView(title: category.title,
                                     isSelected: category == selectedCategory) {
                        UISelectionFeedbackGenerator().selectionChanged()
                        selectedCategory = category
                    }
                }
            }
            .padding(.vertical, 2)
        }
        .accessibilityElement(children: .contain)
    }

    private var scenarioList: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(PracticeScenario.samples.filter { $0.category == selectedCategory }) { scenario in
                ScenarioCardView(scenario: scenario) {
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    selectedScenario = scenario
                }
            }
        }
    }

    private var footerHint: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "timer")
                    .foregroundStyle(PresentProTheme.Colors.accent)
                Text("Hardcoded for v0")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
            }

            Text("Next: richer scoring + feedback based on your delivery metrics.")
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
}

private struct CategoryChipView: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundStyle(isSelected ? PresentProTheme.Colors.textPrimary : PresentProTheme.Colors.textSecondary)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(isSelected ? PresentProTheme.Colors.accent.opacity(0.22) : PresentProTheme.Colors.surface)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(isSelected ? PresentProTheme.Colors.accent.opacity(0.40) : PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

private struct ScenarioCardView: View {
    let scenario: PracticeScenario
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(scenario.title)
                        .font(.system(.headline, design: .rounded).weight(.semibold))
                        .foregroundStyle(PresentProTheme.Colors.textPrimary)
                        .lineLimit(1)

                    Spacer(minLength: 0)

                    Text("\(scenario.defaultMinutes) min")
                        .font(.system(.caption, design: .rounded).weight(.semibold))
                        .foregroundStyle(PresentProTheme.Colors.textSecondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(PresentProTheme.Colors.background.opacity(0.35))
                        .clipShape(Capsule())
                }

                Text(scenario.prompt)
                    .font(.system(.subheadline, design: .rounded).weight(.medium))
                    .foregroundStyle(PresentProTheme.Colors.textSecondary)
                    .lineLimit(3)
                    .frame(maxWidth: .infinity, alignment: .leading)

                HStack(spacing: 8) {
                    Image(systemName: scenario.category.systemImage)
                        .foregroundStyle(PresentProTheme.Colors.accent2)
                    Text(scenario.category.title)
                        .font(.system(.caption, design: .rounded).weight(.semibold))
                        .foregroundStyle(PresentProTheme.Colors.textTertiary)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(PresentProTheme.Colors.textSecondary)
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
        .buttonStyle(.plain)
    }
}

enum ScenarioCategory: String, CaseIterable, Identifiable {
    case roleplay
    case pitch
    case qna

    var id: String { rawValue }

    var title: String {
        switch self {
        case .roleplay:
            return "Roleplay"
        case .pitch:
            return "Pitch"
        case .qna:
            return "Q&A"
        }
    }

    var systemImage: String {
        switch self {
        case .roleplay:
            return "person.2.fill"
        case .pitch:
            return "megaphone.fill"
        case .qna:
            return "questionmark.bubble.fill"
        }
    }
}

struct PracticeScenario: Identifiable, Equatable {
    let id: UUID
    let category: ScenarioCategory
    let title: String
    let prompt: String
    let defaultMinutes: Int

    static let samples: [PracticeScenario] = [
        PracticeScenario(id: UUID(),
                         category: .roleplay,
                         title: "Customer Objection",
                         prompt: "A customer is hesitant about your product’s price. Respond confidently, clarify value, and ask for the next step.",
                         defaultMinutes: 6),
        PracticeScenario(id: UUID(),
                         category: .roleplay,
                         title: "Time-Crunch Pitch",
                         prompt: "You have 90 seconds to explain your idea to a judge. Lead with impact, then structure your support.",
                         defaultMinutes: 4),
        PracticeScenario(id: UUID(),
                         category: .pitch,
                         title: "Elevator Pitch",
                         prompt: "Introduce your business concept, who it’s for, and why it matters, then close with a crisp ask.",
                         defaultMinutes: 3),
        PracticeScenario(id: UUID(),
                         category: .pitch,
                         title: "Sponsor Ask",
                         prompt: "Ask a sponsor for support. Explain ROI, audience, and what you’ll deliver in return.",
                         defaultMinutes: 5),
        PracticeScenario(id: UUID(),
                         category: .qna,
                         title: "Judge Follow-up",
                         prompt: "Answer three rapid questions: clarify, give one example, then tie back to your main point.",
                         defaultMinutes: 4),
        PracticeScenario(id: UUID(),
                         category: .qna,
                         title: "Pressure Question",
                         prompt: "A judge challenges your assumptions. Acknowledge, reframe, and respond with evidence.",
                         defaultMinutes: 5),
    ]
}

#Preview {
    ZStack {
        UserShellBackgroundView()
        ScenarioPracticeView()
    }
}
