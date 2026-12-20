//
//  SignUpView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import SwiftUI

struct SignUpView: View {
    @StateObject private var viewModel = SignUpViewModel()
    @StateObject private var keyboardState = KeyboardState()
    @EnvironmentObject private var session: AppSession
    @State private var visiblePasswordField: VisiblePasswordField?

    var body: some View {
        ZStack {
            AuthBackgroundView(scanlineEnabled: !keyboardState.isVisible)

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    formCard
                }
                .padding(.horizontal, PresentProTheme.Metrics.horizontalPadding)
                .padding(.top, 54)
                .padding(.bottom, 28)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Create account")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            Text("We’ll set up your profile for future session history.")
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)
        }
        .padding(.top, 8)
    }

    private var formCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 14) {
                AuthField(title: "First name",
                          systemImage: "person",
                          textContentType: .givenName,
                          text: $viewModel.firstName)

                AuthField(title: "Last name",
                          systemImage: "person",
                          textContentType: .familyName,
                          text: $viewModel.lastName)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Date of birth")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textSecondary)

                DatePicker("Date of birth",
                           selection: $viewModel.dateOfBirth,
                           in: ...Date(),
                           displayedComponents: [.date])
                .datePickerStyle(.compact)
                .labelsHidden()
                .padding(.horizontal, 14)
                .frame(height: PresentProTheme.Metrics.fieldHeight)
                .background(PresentProTheme.Colors.fieldFill)
                .clipShape(RoundedRectangle(cornerRadius: PresentProTheme.Metrics.cornerRadius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: PresentProTheme.Metrics.cornerRadius, style: .continuous)
                        .stroke(PresentProTheme.Colors.fieldStroke, lineWidth: 1)
                )
            }

            AuthField(title: "Email",
                      systemImage: "envelope",
                      textContentType: .emailAddress,
                      keyboardType: .emailAddress,
                      text: $viewModel.email)

            AuthField(title: "Password",
                      systemImage: "lock",
                      textContentType: .newPassword,
                      isSecure: true,
                      showsSecureToggle: true,
                      secureTextVisible: passwordVisible,
                      text: $viewModel.password)

            passwordRequirements

            AuthField(title: "Confirm password",
                      systemImage: "lock.rotation",
                      textContentType: .newPassword,
                      isSecure: true,
                      showsSecureToggle: true,
                      secureTextVisible: confirmPasswordVisible,
                      text: $viewModel.confirmPassword)

            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(PresentProTheme.Colors.danger)
                    .padding(.top, 2)
            }

            PrimaryButton("Create Account", isLoading: viewModel.isLoading) {
                Task { await viewModel.signUp(using: session) }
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

    private enum VisiblePasswordField {
        case password
        case confirmPassword
    }

    private var passwordVisible: Binding<Bool> {
        Binding(get: { visiblePasswordField == .password },
                set: { newValue in
                    if newValue {
                        visiblePasswordField = .password
                    } else if visiblePasswordField == .password {
                        visiblePasswordField = nil
                    }
                })
    }

    private var confirmPasswordVisible: Binding<Bool> {
        Binding(get: { visiblePasswordField == .confirmPassword },
                set: { newValue in
                    if newValue {
                        visiblePasswordField = .confirmPassword
                    } else if visiblePasswordField == .confirmPassword {
                        visiblePasswordField = nil
                    }
                })
    }

    private var passwordRequirements: some View {
        let validation = viewModel.passwordValidation

        return VStack(alignment: .leading, spacing: 8) {
            Text("Password requirements")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)

            VStack(alignment: .leading, spacing: 6) {
                RequirementRow(text: "8+ characters", satisfied: validation.lengthOK)
                RequirementRow(text: "Uppercase + lowercase", satisfied: validation.hasUppercase && validation.hasLowercase)
                RequirementRow(text: "At least 1 number", satisfied: validation.hasNumber)
                RequirementRow(text: "At least 1 special character", satisfied: validation.hasSpecial)
            }
            .font(.footnote)
        }
    }
}

private struct RequirementRow: View {
    let text: String
    let satisfied: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: satisfied ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(satisfied ? PresentProTheme.Colors.success : PresentProTheme.Colors.textSecondary)
            Text(text)
                .foregroundStyle(PresentProTheme.Colors.textSecondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(text)
        .accessibilityValue(satisfied ? "met" : "not met")
    }
}

#Preview {
    NavigationStack {
        SignUpView()
            .environmentObject(AppSession(supabaseService: AuthSupabaseServicePreview()))
    }
}
