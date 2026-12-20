//
//  SpeechPermissionService.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import Speech

enum SpeechPermissionState: Equatable {
    case notDetermined
    case authorized
    case denied
    case restricted

    init(status: SFSpeechRecognizerAuthorizationStatus) {
        switch status {
        case .authorized:
            self = .authorized
        case .denied:
            self = .denied
        case .restricted:
            self = .restricted
        case .notDetermined:
            self = .notDetermined
        @unknown default:
            self = .denied
        }
    }

    var isAuthorized: Bool { self == .authorized }
}

protocol SpeechPermissionServicing {
    func authorizationStatus() -> SFSpeechRecognizerAuthorizationStatus
    func requestAuthorization() async -> SFSpeechRecognizerAuthorizationStatus
}

struct SpeechPermissionService: SpeechPermissionServicing {
    func authorizationStatus() -> SFSpeechRecognizerAuthorizationStatus {
        SFSpeechRecognizer.authorizationStatus()
    }

    func requestAuthorization() async -> SFSpeechRecognizerAuthorizationStatus {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status)
            }
        }
    }
}

