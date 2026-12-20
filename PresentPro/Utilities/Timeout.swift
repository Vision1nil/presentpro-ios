//
//  Timeout.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/25/26.
//

import Foundation

enum TimeoutError: Error {
    case timedOut
}

func withTimeout<T>(seconds: Double,
                    operation: @escaping @Sendable () async throws -> T) async throws -> T {
    try await withThrowingTaskGroup(of: T.self) { group in
        group.addTask {
            try await operation()
        }
        group.addTask {
            let duration = max(0, seconds)
            try await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            throw TimeoutError.timedOut
        }

        guard let first = try await group.next() else {
            throw TimeoutError.timedOut
        }
        group.cancelAll()
        return first
    }
}

