//
//  SupabaseAuthStateChange.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import Foundation

nonisolated struct SupabaseAuthStateChange: Sendable {
    let event: SupabaseAuthChangeEvent
    let sessionPresent: Bool
    let sessionIsExpired: Bool
}
