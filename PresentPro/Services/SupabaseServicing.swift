//
//  SupabaseServicing.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import Foundation

protocol SupabaseServicing: Sendable {
    func authStateChanges() async -> AsyncStream<SupabaseAuthStateChange>

    func signIn(email: String, password: String) async throws
    func signUp(firstName: String,
                lastName: String,
                dateOfBirth: Date,
                email: String,
                password: String) async throws
    func signOut() async throws

    func fetchCurrentUserProfile() async throws -> UserProfile

    func recordPracticeSession(mode: PracticeSessionMode,
                               durationSeconds: Int,
                               subject: PracticeSubject,
                               decaCluster: DecaCluster?,
                               stats: PracticeSpeechStats) async throws
    func fetchTotalPracticeSeconds() async throws -> Int
}
