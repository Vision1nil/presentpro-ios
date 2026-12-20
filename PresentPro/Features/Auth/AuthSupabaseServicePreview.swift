//
//  AuthSupabaseServicePreview.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import Foundation

struct AuthSupabaseServicePreview: SupabaseServicing {
    func authStateChanges() async -> AsyncStream<SupabaseAuthStateChange> {
        AsyncStream { continuation in
            continuation.yield(SupabaseAuthStateChange(event: .initialSession,
                                                       sessionPresent: false,
                                                       sessionIsExpired: false))
            continuation.finish()
        }
    }

    func signIn(email: String, password: String) async throws {}
    func signUp(firstName: String, lastName: String, dateOfBirth: Date, email: String, password: String) async throws {}
    func signOut() async throws {}
    func fetchCurrentUserProfile() async throws -> UserProfile {
        UserProfile(id: UUID(), email: "test@example.com", firstName: "Alex", lastName: "Rivera", dateOfBirth: nil, role: .admin)
    }

    func recordPracticeSession(mode: PracticeSessionMode,
                               durationSeconds: Int,
                               subject: PracticeSubject,
                               decaCluster: DecaCluster?,
                               stats: PracticeSpeechStats) async throws {}

    func fetchTotalPracticeSeconds() async throws -> Int { 42 * 60 }
}
