//
//  UserDestination.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import Foundation

enum UserDestination: String, CaseIterable, Identifiable {
    case home
    case realtimePractice
    case selfPractice
    case scenarioPractice
    case improve
    case profile

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home:
            return "Home"
        case .realtimePractice:
            return "Real-time Practice"
        case .selfPractice:
            return "Self Practice"
        case .scenarioPractice:
            return "Scenarios"
        case .improve:
            return "Improve"
        case .profile:
            return "Profile"
        }
    }

    var systemImage: String {
        switch self {
        case .home:
            return "square.grid.2x2.fill"
        case .realtimePractice:
            return "camera.viewfinder"
        case .selfPractice:
            return "sparkles.tv"
        case .scenarioPractice:
            return "timer"
        case .improve:
            return "chart.line.uptrend.xyaxis"
        case .profile:
            return "person.crop.circle"
        }
    }
}

