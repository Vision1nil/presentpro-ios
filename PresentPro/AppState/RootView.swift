//
//  RootView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import SwiftUI
import SwiftData

struct RootView: View {
    @EnvironmentObject private var session: AppSession
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        Group {
            switch session.state {
            case .loading:
                ZStack {
                    AuthBackgroundView()
                    VStack(spacing: 10) {
                        Text("PresentPro")
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundStyle(PresentProTheme.Colors.textPrimary)
                        ProgressView()
                            .tint(.white)
                    }
                    .padding(24)
                }
            case .signedOut:
                AuthFlowView()
            case .signedIn(let profile):
                MainFlowView(profile: profile)
            case .profileError(let message):
                ZStack {
                    AuthBackgroundView()
                    VStack(spacing: 14) {
                        Text("Account Setup Issue")
                            .font(.headline)
                            .foregroundStyle(PresentProTheme.Colors.textPrimary)
                        Text(message)
                            .font(.subheadline)
                            .foregroundStyle(PresentProTheme.Colors.textSecondary)
                            .multilineTextAlignment(.center)

                        HStack(spacing: 12) {
                            Button("Retry") {
                                session.retryProfileLoad()
                            }
                            .buttonStyle(.bordered)

                            PrimaryButton("Sign Out") {
                                Task { await session.signOut() }
                            }
                        }
                    }
                    .padding(24)
                    .background(.thinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: PresentProTheme.Metrics.cornerRadius, style: .continuous))
                    .padding(.horizontal, 20)
                }
            }
        }
        .task {
            do {
                try TranscriptStore(modelContext: modelContext).prune(retentionDays: 7)
            } catch {
                print("PresentPro: Transcript prune failed: \(error)")
            }
        }
    }
}

private struct AuthFlowView: View {
    var body: some View {
        NavigationStack {
            SignInView()
                .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct MainFlowView: View {
    let profile: UserProfile
    @EnvironmentObject private var session: AppSession

    var body: some View {
        NavigationStack {
            Group {
                if profile.role == .admin {
                    AdminHomeView()
                } else {
                    UserShellView(profile: profile)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Sign Out") {
                        Task { await session.signOut() }
                    }
                }
            }
        }
    }
}

#Preview {
    RootView()
        .environmentObject(AppSession(supabaseService: AuthSupabaseServicePreview()))
}
