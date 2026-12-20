//
//  SupabaseAuthChangeEvent.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import Foundation

nonisolated enum SupabaseAuthChangeEvent: Equatable, Sendable {
    case initialSession
    case signedIn
    case signedOut
    case tokenRefreshed
    case userUpdated
}
