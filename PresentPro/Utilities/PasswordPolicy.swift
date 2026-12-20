//
//  PasswordPolicy.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import Foundation

struct PasswordPolicy {
    struct Validation: Equatable {
        let lengthOK: Bool
        let hasUppercase: Bool
        let hasLowercase: Bool
        let hasNumber: Bool
        let hasSpecial: Bool

        var isValid: Bool {
            lengthOK && hasUppercase && hasLowercase && hasNumber && hasSpecial
        }
    }

    static let minimumLength = 8

    static func validate(_ password: String) -> Validation {
        let lengthOK = password.count >= minimumLength
        let hasUppercase = password.rangeOfCharacter(from: .uppercaseLetters) != nil
        let hasLowercase = password.rangeOfCharacter(from: .lowercaseLetters) != nil
        let hasNumber = password.rangeOfCharacter(from: .decimalDigits) != nil
        let hasSpecial = password.rangeOfCharacter(from: CharacterSet.alphanumerics.inverted) != nil

        return Validation(lengthOK: lengthOK,
                          hasUppercase: hasUppercase,
                          hasLowercase: hasLowercase,
                          hasNumber: hasNumber,
                          hasSpecial: hasSpecial)
    }
}

