//
//  SupabaseService.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import Foundation
import Supabase

actor SupabaseService: SupabaseServicing {
    private let client: SupabaseClient

    init(client: SupabaseClient = SupabaseClient(supabaseURL: AppConfig.supabaseURL,
                                                 supabaseKey: AppConfig.supabaseKey,
                                                 options: SupabaseClientOptions(auth: .init(emitLocalSessionAsInitialSession: true)))) {
        self.client = client
    }

    func authStateChanges() async -> AsyncStream<SupabaseAuthStateChange> {
        AsyncStream { continuation in
            Task {
                for await change in client.auth.authStateChanges {
                    continuation.yield(SupabaseAuthStateChange(event: map(event: change.event),
                                                               sessionPresent: change.session != nil,
                                                               sessionIsExpired: change.session?.isExpired ?? false))
                }
                continuation.finish()
            }
        }
    }

    func signIn(email: String, password: String) async throws {
        _ = try await client.auth.signIn(email: email, password: password)
    }

    func signUp(firstName: String,
                lastName: String,
                dateOfBirth: Date,
                email: String,
                password: String) async throws {
        let metadata: [String: AnyJSON] = [
            "first_name": .string(firstName),
            "last_name": .string(lastName),
            "date_of_birth": .string(DateOnly.format(dateOfBirth))
        ]

        _ = try await client.auth.signUp(email: email,
                                         password: password,
                                         data: metadata)
    }

    func signOut() async throws {
        try await client.auth.signOut()
    }

    func fetchCurrentUserProfile() async throws -> UserProfile {
        guard let userId = client.auth.currentUser?.id else {
            throw SupabaseServiceError.userSessionMissing
        }

        let record: ProfileRecord = try await client
            .from("profiles")
            .select("id,email,first_name,last_name,date_of_birth,role")
            .eq("id", value: userId)
            .single()
            .execute()
            .value

        return record.toUserProfile()
    }

    func recordPracticeSession(mode: PracticeSessionMode,
                               durationSeconds: Int,
                               subject: PracticeSubject,
                               decaCluster: DecaCluster?,
                               stats: PracticeSpeechStats) async throws {
        guard let userId = client.auth.currentUser?.id else {
            throw SupabaseServiceError.userSessionMissing
        }

        let payload = PracticeSessionInsert(userId: userId,
                                            mode: mode.rawValue,
                                            durationSeconds: max(0, durationSeconds),
                                            subject: subject.rawValue,
                                            decaCluster: decaCluster?.rawValue,
                                            wordCount: stats.wordCount,
                                            fillerWordCount: stats.fillerWordCount,
                                            fillerEvents: stats.fillerEvents,
                                            weakLanguageCount: stats.weakLanguageCount,
                                            weakLanguageEvents: stats.weakLanguageEvents,
                                            averageWPM: stats.averageWPM,
                                            wpmSeries: stats.wpmSeries)

        try await client
            .from("practice_sessions")
            .insert(payload)
            .execute()
    }

    func fetchTotalPracticeSeconds() async throws -> Int {
        guard let userId = client.auth.currentUser?.id else {
            throw SupabaseServiceError.userSessionMissing
        }

        let rows: [PracticeDurationRow] = try await client
            .from("practice_sessions")
            .select("duration_seconds")
            .eq("user_id", value: userId)
            .execute()
            .value

        return rows.reduce(0) { partial, row in
            partial + max(0, row.durationSeconds)
        }
    }

    private func map(event: AuthChangeEvent) -> SupabaseAuthChangeEvent {
        switch event {
        case .initialSession:
            return .initialSession
        case .signedIn:
            return .signedIn
        case .signedOut:
            return .signedOut
        case .tokenRefreshed:
            return .tokenRefreshed
        case .userUpdated:
            return .userUpdated
        default:
            return .userUpdated
        }
    }
}

private struct PracticeSessionInsert: Encodable {
    let userId: UUID
    let mode: String
    let durationSeconds: Int
    let subject: String
    let decaCluster: String?
    let wordCount: Int
    let fillerWordCount: Int
    let fillerEvents: [SpeechLocationEvent]
    let weakLanguageCount: Int
    let weakLanguageEvents: [SpeechLocationEvent]
    let averageWPM: Double
    let wpmSeries: [WPMBucket]

    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case mode
        case durationSeconds = "duration_seconds"
        case subject
        case decaCluster = "deca_cluster"
        case wordCount = "word_count"
        case fillerWordCount = "filler_word_count"
        case fillerEvents = "filler_events"
        case weakLanguageCount = "weak_language_count"
        case weakLanguageEvents = "weak_language_events"
        case averageWPM = "avg_wpm"
        case wpmSeries = "wpm_series"
    }
}

private struct PracticeDurationRow: Decodable {
    let durationSeconds: Int

    enum CodingKeys: String, CodingKey {
        case durationSeconds = "duration_seconds"
    }
}
