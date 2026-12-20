//
//  UserProfile.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import Foundation

nonisolated struct UserProfile: Equatable, Codable, Identifiable, Sendable {
    enum Role: String, Codable, Sendable {
        case admin
        case user
    }

    let id: UUID
    let email: String?
    let firstName: String?
    let lastName: String?
    let dateOfBirth: Date?
    let role: Role

    var displayName: String {
        let parts = [firstName, lastName].compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
        if !parts.isEmpty {
            return parts.joined(separator: " ")
        }
        return email ?? "there"
    }
}
