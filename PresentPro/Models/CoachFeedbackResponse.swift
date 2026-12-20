//
//  CoachFeedbackResponse.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/29/26.
//

import Foundation

nonisolated struct CoachFeedbackResponse: Codable, Equatable, Sendable {
    let conversationId: UUID?
    let assistantMessage: String
    let serverRequestId: String?
}
