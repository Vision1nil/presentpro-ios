//
//  CoachFeedbackRequest.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/29/26.
//

import Foundation

nonisolated struct CoachFeedbackRequest: Codable, Equatable, Sendable {
    let subject: String
    let conversationId: UUID?
    let messageHistory: [CoachChatTurn]
    let sessionContext: CoachFeedbackSessionContext
    let transcript: CoachFeedbackTranscript
    let metrics: CoachFeedbackMetrics
    let promptVersion: String
    let appVersion: String?
}

nonisolated struct CoachFeedbackSessionContext: Codable, Equatable, Sendable {
    let durationSeconds: Int
    let scenarioDescription: String?
    let decaCluster: String?
}

nonisolated struct CoachFeedbackTranscript: Codable, Equatable, Sendable {
    let fullText: String
    let chunks: [CoachFeedbackTranscriptChunk]
}

nonisolated struct CoachFeedbackTranscriptChunk: Codable, Equatable, Sendable {
    let startSeconds: Double
    let text: String
}

nonisolated struct CoachFeedbackMetrics: Codable, Equatable, Sendable {
    let speech: PracticeSpeechStats?
    let body: CoachFeedbackBodyMetrics?
}

nonisolated struct CoachFeedbackBodyMetrics: Codable, Equatable, Sendable {
    let notes: String?
}
