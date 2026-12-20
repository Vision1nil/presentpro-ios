//
//  SignUpViewModel.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import Combine
import Foundation

@MainActor
final class SignUpViewModel: ObservableObject {
    @Published var firstName = ""
    @Published var lastName = ""
    @Published var dateOfBirth = Calendar.current.date(byAdding: .year, value: -16, to: Date()) ?? Date()
    @Published var email = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    @Published var isLoading = false
    @Published var errorMessage: String?

    var passwordValidation: PasswordPolicy.Validation {
        PasswordPolicy.validate(password)
    }

    var canSubmit: Bool {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        return !firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        && !lastName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        && !trimmedEmail.isEmpty
        && passwordValidation.isValid
        && password == confirmPassword
    }

    func signUp(using session: AppSession) async {
        errorMessage = nil

        let trimmedFirst = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedLast = lastName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedFirst.isEmpty else { errorMessage = "Enter your first name."; return }
        guard !trimmedLast.isEmpty else { errorMessage = "Enter your last name."; return }
        guard !trimmedEmail.isEmpty else { errorMessage = "Enter your email."; return }
        guard passwordValidation.isValid else { errorMessage = "Password doesn't meet requirements."; return }
        guard password == confirmPassword else { errorMessage = "Passwords do not match."; return }

        isLoading = true
        defer { isLoading = false }

        do {
            try await session.signUp(firstName: trimmedFirst,
                                     lastName: trimmedLast,
                                     dateOfBirth: dateOfBirth,
                                     email: trimmedEmail,
                                     password: password)
        } catch {
            errorMessage = "Sign up failed. Try again in a moment."
        }
    }
}
