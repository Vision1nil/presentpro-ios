//
//  TranscriptSession.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import Foundation
import SwiftData

@Model
final class TranscriptSession {
    @Attribute(.unique) var id: UUID
    var createdAt: Date
    var subjectRaw: String
    var decaClusterRaw: String?
    var prompt: String
    var durationSeconds: Int
    var fullText: String
    var tokensData: Data

    init(id: UUID = UUID(),
         createdAt: Date = Date(),
         subjectRaw: String,
         decaClusterRaw: String? = nil,
         prompt: String,
         durationSeconds: Int,
         fullText: String,
         tokensData: Data) {
        self.id = id
        self.createdAt = createdAt
        self.subjectRaw = subjectRaw
        self.decaClusterRaw = decaClusterRaw
        self.prompt = prompt
        self.durationSeconds = durationSeconds
        self.fullText = fullText
        self.tokensData = tokensData
    }
}
