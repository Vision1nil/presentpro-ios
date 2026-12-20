//
//  SignInViewModel.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import Combine
import Foundation

@MainActor
final class SignInViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var isLoading = false
    @Published var errorMessage: String?

    var canSubmit: Bool {
        !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        && !password.isEmpty
    }

    func signIn(using session: AppSession) async {
        errorMessage = nil
        guard canSubmit else {
            errorMessage = "Enter your email and password."
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            try await session.signIn(email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                                     password: password)
        } catch {
            errorMessage = "Sign in failed. Double-check your credentials and try again."
        }
    }
}
