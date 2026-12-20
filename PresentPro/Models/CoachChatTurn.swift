//
//  CoachChatTurn.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/29/26.
//

import Foundation

nonisolated enum CoachChatRole: String, Codable, Sendable {
    case user
    case assistant
}

nonisolated struct CoachChatTurn: Codable, Equatable, Sendable {
    let role: CoachChatRole
    let content: String
}
