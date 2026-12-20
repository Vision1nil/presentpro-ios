//
//  UserShellView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import SwiftUI

struct UserShellView: View {
    let profile: UserProfile

    @EnvironmentObject private var session: AppSession
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var isMenuOpen = false
    @State private var destination: UserDestination = .home
    @State private var prefersTopBarHidden = false

    var body: some View {
        ZStack(alignment: .leading) {
            UserShellBackgroundView()

            Group {
                if prefersTopBarHidden {
                    destinationView
                } else {
                    destinationView
                        .safeAreaInset(edge: .top, spacing: 0) {
                            TopBarView(title: destination.title,
                                       leadingAction: toggleMenu,
                                       trailingAction: {
                                           destination = destination == .profile ? .home : .profile
                                       })
                        }
                }
            }
            .userShellPrefersTopBarHidden(false)
            .onPreferenceChange(UserShellTopBarHiddenPreferenceKey.self) { newValue in
                prefersTopBarHidden = newValue
                if newValue {
                    setMenuOpen(false)
                }
            }
                .offset(x: isMenuOpen ? menuWidth * 0.78 : 0)
                .scaleEffect(isMenuOpen ? 0.965 : 1.0)
                .overlay {
                    if isMenuOpen {
                        Color.black.opacity(0.55)
                            .ignoresSafeArea()
                            .onTapGesture { setMenuOpen(false) }
                            .accessibilityLabel("Close menu")
                            .accessibilityAddTraits(.isButton)
                    }
                }
                .animation(reduceMotion ? nil : .spring(response: 0.34, dampingFraction: 0.86), value: isMenuOpen)

            SideMenuView(profile: profile,
                         destination: $destination,
                         isOpen: $isMenuOpen,
                         signOut: {
                             Task { await session.signOut() }
                         })
                .frame(width: menuWidth)
                .offset(x: isMenuOpen ? 0 : -menuWidth)
                .animation(reduceMotion ? nil : .spring(response: 0.34, dampingFraction: 0.86), value: isMenuOpen)
        }
        .toolbar(.hidden, for: .navigationBar)
        .onChange(of: destination) { _, _ in
            setMenuOpen(false)
        }
    }

    private var menuWidth: CGFloat { 312 }

    @ViewBuilder
    private var destinationView: some View {
        switch destination {
        case .home:
            HomeDashboardView(profile: profile) { selection in
                destination = selection
            }
        case .realtimePractice:
            UserPracticeView(mode: .realtime)
        case .selfPractice:
            SelfPracticeFlowView(onUseRealtimePractice: {
                destination = .realtimePractice
            }, onDone: {
                destination = .home
            })
        case .scenarioPractice:
            ScenarioPracticeView()
        case .improve:
            ImproveView()
        case .profile:
            ProfileView(profile: profile)
        }
    }

    private func toggleMenu() {
        setMenuOpen(!isMenuOpen)
    }

    private func setMenuOpen(_ open: Bool) {
        isMenuOpen = open
    }
}

private struct TopBarView: View {
    let title: String
    let leadingAction: () -> Void
    let trailingAction: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: leadingAction) {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 16, weight: .semibold))
                    .frame(width: 40, height: 40)
                    .background(PresentProTheme.Colors.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Menu")

            Text(title)
                .font(.system(.headline, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            Spacer()

            Button(action: trailingAction) {
                Image(systemName: "person.crop.circle")
                    .font(.system(size: 18, weight: .semibold))
                    .frame(width: 40, height: 40)
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
                    .background(PresentProTheme.Colors.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Profile")
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .background(PresentProTheme.Colors.background.opacity(0.92).ignoresSafeArea(edges: .top))
        .overlay(
            Rectangle()
                .fill(PresentProTheme.Colors.textPrimary.opacity(0.05))
                .frame(height: 1),
            alignment: .bottom
        )
    }
}

private struct SideMenuView: View {
    let profile: UserProfile
    @Binding var destination: UserDestination
    @Binding var isOpen: Bool
    let signOut: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            header

            VStack(alignment: .leading, spacing: 8) {
                menuButton(.home)
                menuButton(.realtimePractice)
                menuButton(.selfPractice)
                menuButton(.scenarioPractice)
                menuButton(.improve)
            }

            Spacer()

            VStack(alignment: .leading, spacing: 10) {
                Divider()
                    .overlay(PresentProTheme.Colors.textPrimary.opacity(0.10))

                menuButton(.profile)

                Button(role: .destructive) {
                    signOut()
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "arrow.backward.square")
                            .frame(width: 22)
                        Text("Sign Out")
                            .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    }
                    .foregroundStyle(PresentProTheme.Colors.danger)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(PresentProTheme.Colors.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .safeAreaPadding(.top, 16)
        .safeAreaPadding(.bottom, 18)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(
            LinearGradient(colors: [
                PresentProTheme.Colors.backgroundTop.opacity(0.98),
                PresentProTheme.Colors.backgroundBottom.opacity(0.98)
            ], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
        )
        .overlay(
            Rectangle()
                .fill(PresentProTheme.Colors.textPrimary.opacity(0.08))
                .frame(width: 1),
            alignment: .trailing
        )
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            ZStack {
                Circle()
                    .fill(PresentProTheme.Colors.surfaceStrong)
                    .frame(width: 44, height: 44)
                Text(String(profile.displayName.prefix(1)).uppercased())
                    .font(.system(.headline, design: .rounded).weight(.bold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
            }
            .overlay(
                Circle()
                    .stroke(PresentProTheme.Colors.accent.opacity(0.35), lineWidth: 1)
            )

            VStack(alignment: .leading, spacing: 2) {
                Text(profile.displayName)
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
                    .lineLimit(1)

                Text(profile.email ?? "Signed in")
                    .font(.system(.caption, design: .rounded).weight(.medium))
                    .foregroundStyle(PresentProTheme.Colors.textSecondary)
                    .lineLimit(1)
            }

            Spacer()

            Button {
                isOpen = false
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .frame(width: 34, height: 34)
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
                    .background(PresentProTheme.Colors.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close menu")
        }
        .padding(.horizontal, 6)
        .padding(.top, 6)
    }

    private func menuButton(_ destination: UserDestination) -> some View {
        Button {
            self.destination = destination
            isOpen = false
        } label: {
            HStack(spacing: 12) {
                Image(systemName: destination.systemImage)
                    .font(.system(size: 15, weight: .semibold))
                    .frame(width: 22)
                Text(destination.title)
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
            }
            .foregroundStyle(self.destination == destination ? PresentProTheme.Colors.textPrimary : PresentProTheme.Colors.textSecondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(self.destination == destination ? PresentProTheme.Colors.accent.opacity(0.18) : PresentProTheme.Colors.surface)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(self.destination == destination ? PresentProTheme.Colors.accent.opacity(0.35) : PresentProTheme.Colors.textPrimary.opacity(0.08), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    UserShellView(profile: UserProfile(id: UUID(),
                                       email: "test@example.com",
                                       firstName: "Alex",
                                       lastName: "Rivera",
                                       dateOfBirth: nil,
                                       role: .user))
    .environmentObject(AppSession(supabaseService: AuthSupabaseServicePreview()))
}
