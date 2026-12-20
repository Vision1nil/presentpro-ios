//
//  AppConfig.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import Foundation

enum AppConfig {
    nonisolated private static func cleaned(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.count >= 2, trimmed.hasPrefix("\""), trimmed.hasSuffix("\"") {
            return String(trimmed.dropFirst().dropLast()).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if trimmed.count >= 2, trimmed.hasPrefix("'"), trimmed.hasSuffix("'") {
            return String(trimmed.dropFirst().dropLast()).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return trimmed
    }

    nonisolated private static func setting(_ key: String) -> String {
        cleaned(Bundle.main.object(forInfoDictionaryKey: key) as? String ?? "")
    }

    nonisolated private static var configuredURL: URL? {
        let value = setting("SUPABASE_URL")
        guard let url = URL(string: value), let host = url.host, !host.isEmpty,
              !host.contains("your-project-ref"),
              url.scheme == "https" || (url.scheme == "http" && ["localhost", "127.0.0.1"].contains(host))
        else { return nil }
        return url
    }

    nonisolated static var supabaseKey: String {
        let key = setting("SUPABASE_PUBLISHABLE_KEY")
        return key.isEmpty ? setting("SUPABASE_ANON_KEY") : key
    }

    nonisolated static var isConfigured: Bool {
        configuredURL != nil && !supabaseKey.isEmpty && supabaseKey != "your-publishable-key"
    }

    nonisolated static var supabaseURL: URL {
        guard let url = configuredURL else {
            preconditionFailure("Configure Supabase before creating a client.")
        }
        return url
    }
}
