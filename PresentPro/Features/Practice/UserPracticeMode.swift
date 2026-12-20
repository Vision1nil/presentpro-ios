//
//  UserPracticeMode.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import Foundation

enum UserPracticeMode: String, Identifiable {
    case realtime
    case selfPractice

    var id: String { rawValue }

    var title: String {
        switch self {
        case .realtime:
            return "Real-time Practice"
        case .selfPractice:
            return "Self Practice"
        }
    }

    var subtitle: String {
        switch self {
        case .realtime:
            return "Live delivery coaching"
        case .selfPractice:
            return "Summary coming soon"
        }
    }
}

