//
//  TranscriptChunk.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/29/26.
//

import Foundation

nonisolated struct TranscriptChunk: Codable, Equatable, Sendable, Identifiable {
    let id: UUID
    let startSeconds: Double
    let text: String

    init(id: UUID = UUID(), startSeconds: Double, text: String) {
        self.id = id
        self.startSeconds = startSeconds
        self.text = text
    }
}
