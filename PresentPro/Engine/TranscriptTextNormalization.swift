//
//  TranscriptTextNormalization.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/29/26.
//

import Foundation

enum TranscriptTextNormalization {
    static func normalizedString(from text: String) -> String {
        normalizedWords(from: text).joined(separator: " ")
    }

    static func normalizedWords(from text: String) -> [String] {
        let canonical = text
            .replacingOccurrences(of: "’", with: "'")
            .replacingOccurrences(of: "‘", with: "'")
            .lowercased()

        let parts = canonical
            .split(whereSeparator: { $0.isWhitespace })
            .map(String.init)

        guard !parts.isEmpty else { return [] }

        return parts.compactMap { part in
            let trimmed = part.trimmingCharacters(in: .whitespacesAndNewlines)
            let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "'"))
            let cleaned = trimmed.trimmingCharacters(in: allowed.inverted)
            return cleaned.isEmpty ? nil : cleaned
        }
    }

    static func containsNormalized(haystack: String, needle: String) -> Bool {
        let haystackNorm = normalizedString(from: haystack)
        guard !haystackNorm.isEmpty else { return false }

        let needleNorm = normalizedString(from: needle)
        guard !needleNorm.isEmpty else { return false }

        return haystackNorm.localizedCaseInsensitiveContains(needleNorm)
    }
}
