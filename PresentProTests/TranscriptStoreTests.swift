//
//  TranscriptStoreTests.swift
//  PresentProTests
//
//  Created by Codex on 1/29/26.
//

import Foundation
import SwiftData
import Testing
@testable import PresentPro

struct TranscriptStoreTests {
    @Test @MainActor func updateFullTextUpdatesStoredSession() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: TranscriptSession.self, configurations: config)
        let context = container.mainContext

        let record = TranscriptRecord(subject: .publicSpeaking,
                                      prompt: "",
                                      durationSeconds: 10,
                                      fullText: "Hello world",
                                      tokens: [])

        let store = TranscriptStore(modelContext: context)
        try store.save(record: record, retentionDays: 365)
        try store.updateFullText(sessionID: record.id, fullText: "Edited transcript")

        var descriptor = FetchDescriptor<TranscriptSession>(predicate: #Predicate { session in
            session.id == record.id
        })
        descriptor.fetchLimit = 1

        let session = try context.fetch(descriptor).first
        #expect(session != nil)
        #expect(session?.fullText == "Edited transcript")
    }
}

