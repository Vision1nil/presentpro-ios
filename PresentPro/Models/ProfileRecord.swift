//
//  ProfileRecord.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import Foundation

nonisolated struct ProfileRecord: Decodable, Sendable {
    let id: UUID
    let email: String?
    let firstName: String?
    let lastName: String?
    let dateOfBirth: String?
    let role: UserProfile.Role

    enum CodingKeys: String, CodingKey {
        case id
        case email
        case firstName = "first_name"
        case lastName = "last_name"
        case dateOfBirth = "date_of_birth"
        case role
    }

    func toUserProfile() -> UserProfile {
        UserProfile(id: id,
                    email: email,
                    firstName: firstName,
                    lastName: lastName,
                    dateOfBirth: dateOfBirth.flatMap(DateOnly.parse),
                    role: role)
    }
}
