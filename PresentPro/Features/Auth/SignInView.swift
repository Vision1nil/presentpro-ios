//
//  SignInView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import SwiftUI

struct SignInView: View {
    @StateObject private var viewModel = SignInViewModel()
    @StateObject private var keyboardState = KeyboardState()
    @EnvironmentObject private var session: AppSession
    @State private var isPasswordVisible = false

    var body: some View {
        ZStack {
            AuthBackgroundView(scanlineEnabled: !keyboardState.isVisible)

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    formCard
                    footer
                }
                .padding(.horizontal, PresentProTheme.Metrics.horizontalPadding)
                .padding(.top, 54)
                .padding(.bottom, 28)
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("PresentPro")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            Text("Log in to access the coach.")
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)
        }
        .padding(.top, 8)
    }

    private var formCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            AuthField(title: "Email",
                      systemImage: "envelope",
                      textContentType: .emailAddress,
                      keyboardType: .emailAddress,
                      text: $viewModel.email)

            AuthField(title: "Password",
                      systemImage: "lock",
                      textContentType: .password,
                      isSecure: true,
                      showsSecureToggle: true,
                      secureTextVisible: $isPasswordVisible,
                      text: $viewModel.password)

            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(PresentProTheme.Colors.danger)
                    .padding(.top, 2)
            }

            PrimaryButton("Sign In", isLoading: viewModel.isLoading) {
                Task { await viewModel.signIn(using: session) }
            }
        }
        .padding(18)
        .background(cardBackgroundStyle)
        .clipShape(RoundedRectangle(cornerRadius: PresentProTheme.Metrics.cornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: PresentProTheme.Metrics.cornerRadius, style: .continuous)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
    }

    private var cardBackgroundStyle: AnyShapeStyle {
        keyboardState.isVisible ? AnyShapeStyle(PresentProTheme.Colors.fieldFill) : AnyShapeStyle(.thinMaterial)
    }

    private var footer: some View {
        HStack(spacing: 6) {
            Text("New here?")
                .foregroundStyle(PresentProTheme.Colors.textSecondary)
            NavigationLink("Create an account") {
                SignUpView()
            }
            .font(.system(.subheadline, design: .rounded).weight(.semibold))
        }
        .font(.system(.subheadline, design: .rounded))
        .padding(.top, 2)
    }
}

#Preview {
    NavigationStack {
        SignInView()
            .environmentObject(AppSession(supabaseService: AuthSupabaseServicePreview()))
    }
}
