//
//  GestureLabel.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/1/26.
//

import Foundation

enum GestureCategory: String {
    case negative
    case positive
    case caution
    case neutral
}

enum GestureLabel: String, CaseIterable, Identifiable {
    // Negative (alert)
    case armsCrossed = "arms_crossed"
    case handsInPockets = "hands_in_pockets_lap"
    case handsBehindBack = "hands_behind_back"
    case selfTouchFace = "self_touch_face"
    case selfTouchNeck = "self_touch_neck"
    case armGripping = "arm_gripping"
    case slouching = "slouching"
    case headDown = "head_down"

    // Positive (reinforce)
    case openPosture = "open_posture"
    case steeple = "steeple"
    case openPalms = "open_palms"
    case referringToItem = "referring_to_item"

    // Caution (contextual)
    case pointing = "pointing"
    case fist = "fist"

    // Neutral (baseline)
    case neutral = "neutral"

    var id: String { rawValue }

    var category: GestureCategory {
        switch self {
        case .armsCrossed,
             .handsInPockets,
             .handsBehindBack,
             .selfTouchFace,
             .selfTouchNeck,
             .armGripping,
             .slouching,
             .headDown:
            return .negative
        case .openPosture,
             .steeple,
             .openPalms,
             .referringToItem:
            return .positive
        case .pointing,
             .fist:
            return .caution
        case .neutral:
            return .neutral
        }
    }

    var displayName: String {
        switch self {
        case .armsCrossed: return "Arms Crossed"
        case .handsInPockets: return "Hands in Pockets/Lap"
        case .handsBehindBack: return "Hands Behind Back"
        case .selfTouchFace: return "Self Touch Face/Chin"
        case .selfTouchNeck: return "Self Touch Neck"
        case .armGripping: return "Arm Gripping"
        case .slouching: return "Slouching"
        case .headDown: return "Head Down"
        case .openPosture: return "Open Posture"
        case .steeple: return "Steeple"
        case .openPalms: return "Open Palms"
        case .referringToItem: return "Referring to Item"
        case .pointing: return "Pointing"
        case .fist: return "Fist"
        case .neutral: return "Neutral"
        }
    }

    var isNegative: Bool {
        category == .negative
    }

    var feedbackMessage: String? {
        switch self {
        case .armsCrossed:
            return "Uncross your arms to look more open and confident."
        case .handsInPockets:
            return "Keep your hands visible—use small, purposeful gestures."
        case .handsBehindBack:
            return "Bring your hands forward so your gestures feel more engaged."
        case .selfTouchFace:
            return "Avoid touching your face—keep your hands relaxed and purposeful."
        case .selfTouchNeck:
            return "Try to keep your hands away from your neck to reduce fidgeting."
        case .armGripping:
            return "Relax your arms—avoid gripping your upper arm."
        case .slouching:
            return "Stand tall—roll your shoulders back and lift your chest."
        case .headDown:
            return "Lift your head and re-connect with the audience."
        case .openPosture:
            return "Good—open posture reads confident."
        case .steeple:
            return "Nice—steepling can signal confidence when used sparingly."
        case .openPalms:
            return "Great—open palms feel transparent and trustworthy."
        case .referringToItem:
            return "Good—referencing your visual helps guide attention."
        case .pointing:
            return "Pointing can feel harsh—try an open-hand gesture instead."
        case .fist:
            return "A tight fist can read tense—relax your hands."
        case .neutral:
            return nil
        }
    }
}
