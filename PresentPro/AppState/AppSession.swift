//
//  AppSession.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import Combine
import Foundation

@MainActor
final class AppSession: ObservableObject {
    private let supabaseService: SupabaseServicing
    private var authTask: Task<Void, Never>?
    private var profileLoadTask: Task<Void, Never>?

    enum State: Equatable {
        case loading
        case signedOut
        case signedIn(profile: UserProfile)
        case profileError(message: String)
    }

    @Published private(set) var state: State = .signedOut
    @Published private(set) var practiceTotalSeconds: Int?

    init(supabaseService: SupabaseServicing? = nil) {
        self.supabaseService = supabaseService ?? SupabaseService()
        listenForAuthChanges()
    }

    func signIn(email: String, password: String) async throws {
        try await supabaseService.signIn(email: email, password: password)
    }

    func signUp(firstName: String,
                lastName: String,
                dateOfBirth: Date,
                email: String,
                password: String) async throws {
        try await supabaseService.signUp(firstName: firstName,
                                         lastName: lastName,
                                         dateOfBirth: dateOfBirth,
                                         email: email,
                                         password: password)
    }

    func signOut() async {
        do {
            try await supabaseService.signOut()
        } catch {
            state = .signedOut
        }
    }

    func updateStateForSignedOut() {
        state = .signedOut
        practiceTotalSeconds = nil
    }

    func retryProfileLoad() {
        profileLoadTask?.cancel()
        state = .loading
        profileLoadTask = Task { [weak self] in
            await self?.loadProfile()
        }
    }

    func recordPracticeSession(mode: PracticeSessionMode,
                               durationSeconds: Int,
                               subject: PracticeSubject,
                               decaCluster: DecaCluster?,
                               stats: PracticeSpeechStats) async {
        do {
            try await supabaseService.recordPracticeSession(mode: mode,
                                                           durationSeconds: durationSeconds,
                                                           subject: subject,
                                                           decaCluster: decaCluster,
                                                           stats: stats)
            if let practiceTotalSeconds {
                self.practiceTotalSeconds = practiceTotalSeconds + max(0, durationSeconds)
            } else {
                self.practiceTotalSeconds = max(0, durationSeconds)
            }
        } catch {
            print("PresentPro: Failed to record practice session: \(error)")
        }
    }

    func refreshPracticeTotalSeconds() async {
        do {
            practiceTotalSeconds = try await supabaseService.fetchTotalPracticeSeconds()
        } catch {
            print("PresentPro: Failed to fetch practice total seconds: \(error)")
        }
    }

    private func listenForAuthChanges() {
        authTask?.cancel()
        authTask = Task { [weak self] in
            guard let self else { return }
            for await change in await supabaseService.authStateChanges() {
                await self.handleAuthChange(event: change.event,
                                            sessionPresent: change.sessionPresent,
                                            sessionIsExpired: change.sessionIsExpired)
            }
        }
    }

    private func handleAuthChange(event: SupabaseAuthChangeEvent,
                                  sessionPresent: Bool,
                                  sessionIsExpired: Bool) async {
        if sessionPresent, sessionIsExpired {
            state = .signedOut
            practiceTotalSeconds = nil
            return
        }

        switch (event, sessionPresent) {
        case (_, false), (.signedOut, _):
            state = .signedOut
            practiceTotalSeconds = nil
        case (.initialSession, true), (.signedIn, true), (.tokenRefreshed, true), (.userUpdated, true):
            state = .loading
            profileLoadTask?.cancel()
            profileLoadTask = Task { [weak self] in
                await self?.loadProfile()
            }
        default:
            break
        }
    }

    private func loadProfile() async {
        do {
            let service = supabaseService
            let profile = try await withTimeout(seconds: 12) {
                try await service.fetchCurrentUserProfile()
            }
            state = .signedIn(profile: profile)
            Task { [weak self] in
                await self?.refreshPracticeTotalSeconds()
            }
        } catch TimeoutError.timedOut {
            state = .profileError(message: "We couldn't load your profile in time. Check your internet connection, then try again.")
        } catch {
            state = .profileError(message: "We couldn't load your profile. Please make sure the Supabase `profiles` table + trigger migration has been applied, then try again.\n\nDetails: \(error.localizedDescription)")
        }
    }
}
