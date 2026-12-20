//
//  TranscriptStore.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import Foundation
import SwiftData

@MainActor
struct TranscriptStore {
    enum StoreError: LocalizedError {
        case unknownSubject(String)
        case missingSession(UUID)

        var errorDescription: String? {
            switch self {
            case .unknownSubject(let rawValue):
                return "Unknown subject: \(rawValue)"
            case .missingSession:
                return "Transcript not found."
            }
        }
    }

    let modelContext: ModelContext

    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    func save(record: TranscriptRecord, retentionDays: Int = 7) throws {
        let tokensData = try encoder.encode(record.tokens)
        let session = TranscriptSession(id: record.id,
                                        createdAt: record.createdAt,
                                        subjectRaw: record.subject.rawValue,
                                        decaClusterRaw: record.decaCluster?.rawValue,
                                        prompt: record.prompt,
                                        durationSeconds: record.durationSeconds,
                                        fullText: record.fullText,
                                        tokensData: tokensData)
        modelContext.insert(session)
        try deleteSessions(olderThan: cutoffDate(retentionDays: retentionDays))
        try modelContext.save()
    }

    func prune(retentionDays: Int = 7) throws {
        let deleted = try deleteSessions(olderThan: cutoffDate(retentionDays: retentionDays))
        if deleted > 0 {
            try modelContext.save()
        }
    }

    func updateFullText(sessionID: UUID, fullText: String) throws {
        var descriptor = FetchDescriptor<TranscriptSession>(predicate: #Predicate { session in
            session.id == sessionID
        })
        descriptor.fetchLimit = 1

        guard let session = try modelContext.fetch(descriptor).first else {
            throw StoreError.missingSession(sessionID)
        }

        session.fullText = fullText
        try modelContext.save()
    }

    func clearAll() throws {
        let sessions = try modelContext.fetch(FetchDescriptor<TranscriptSession>())
        guard !sessions.isEmpty else { return }
        sessions.forEach(modelContext.delete)
        try modelContext.save()
    }

    func record(from session: TranscriptSession) throws -> TranscriptRecord {
        guard let subject = PracticeSubject(rawValue: session.subjectRaw) else {
            throw StoreError.unknownSubject(session.subjectRaw)
        }
        let decaCluster: DecaCluster?
        if let clusterRaw = session.decaClusterRaw,
           let cluster = DecaCluster(rawValue: clusterRaw) {
            decaCluster = cluster
        } else {
            decaCluster = nil
        }
        let tokens = try decoder.decode([TranscriptToken].self, from: session.tokensData)
        return TranscriptRecord(id: session.id,
                                createdAt: session.createdAt,
                                subject: subject,
                                decaCluster: decaCluster,
                                prompt: session.prompt,
                                durationSeconds: session.durationSeconds,
                                fullText: session.fullText,
                                tokens: tokens)
    }

    @discardableResult
    private func deleteSessions(olderThan cutoffDate: Date) throws -> Int {
        let descriptor = FetchDescriptor<TranscriptSession>(predicate: #Predicate { session in
            session.createdAt < cutoffDate
        })
        let expired = try modelContext.fetch(descriptor)
        expired.forEach(modelContext.delete)
        return expired.count
    }

    private func cutoffDate(retentionDays: Int) -> Date {
        let days = max(0, retentionDays)
        if let cutoff = Calendar.current.date(byAdding: .day, value: -days, to: Date()) {
            return cutoff
        }
        return Date().addingTimeInterval(-Double(days) * 86_400)
    }
}
