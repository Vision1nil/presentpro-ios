//
//  SpeechTranscriptionUpdate.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import Foundation

struct SpeechTranscriptionUpdate: Sendable, Equatable {
    let fullText: String
    let tokens: [TranscriptToken]
    let isFinal: Bool
    let errorMessage: String?

    init(fullText: String = "",
         tokens: [TranscriptToken] = [],
         isFinal: Bool = false,
         errorMessage: String? = nil) {
        self.fullText = fullText
        self.tokens = tokens
        self.isFinal = isFinal
        self.errorMessage = errorMessage
    }
}

