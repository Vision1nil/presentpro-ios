//
//  MicrophonePermissionService.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import AVFoundation

enum MicrophonePermissionState: Equatable {
    case notDetermined
    case authorized
    case denied

    init(permission: AVAudioSession.RecordPermission) {
        switch permission {
        case .granted:
            self = .authorized
        case .denied:
            self = .denied
        case .undetermined:
            self = .notDetermined
        @unknown default:
            self = .denied
        }
    }

    var isAuthorized: Bool { self == .authorized }
}

protocol MicrophonePermissionServicing {
    func recordPermission() -> AVAudioSession.RecordPermission
    func requestPermission() async -> Bool
}

struct MicrophonePermissionService: MicrophonePermissionServicing {
    func recordPermission() -> AVAudioSession.RecordPermission {
        switch AVAudioApplication.shared.recordPermission {
        case .granted:
            return .granted
        case .denied:
            return .denied
        case .undetermined:
            return .undetermined
        @unknown default:
            return .denied
        }
    }

    func requestPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            AVAudioApplication.requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }
}
