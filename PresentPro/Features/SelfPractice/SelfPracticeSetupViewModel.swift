//
//  SelfPracticeSetupViewModel.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import Combine
import AVFoundation
import Speech
import SwiftUI

@MainActor
final class SelfPracticeSetupViewModel: ObservableObject {
    static let warningWords = 25
    static let maximumWords = 30
    static let minimumMinutes = 3
    static let maximumMinutes = 15

    @Published var selectedSubject: PracticeSubject?
    @Published var selectedDecaCluster: DecaCluster?
    @Published var prompt = ""
    @Published var durationMinutes = 5

    @Published private(set) var cameraPermissionState: CameraPermissionState
    @Published private(set) var microphonePermissionState: MicrophonePermissionState
    @Published private(set) var speechPermissionState: SpeechPermissionState
    @Published private(set) var speechIsAvailable = true
    @Published private(set) var speechSupportsOnDevice = true

    private let cameraPermissionService: CameraPermissionServicing
    private let microphonePermissionService: MicrophonePermissionServicing
    private let speechPermissionService: SpeechPermissionServicing
    private let locale: Locale

    init(cameraPermissionService: CameraPermissionServicing? = nil,
         microphonePermissionService: MicrophonePermissionServicing? = nil,
         speechPermissionService: SpeechPermissionServicing? = nil,
         locale: Locale? = nil) {
        self.cameraPermissionService = cameraPermissionService ?? CameraPermissionService()
        self.microphonePermissionService = microphonePermissionService ?? MicrophonePermissionService()
        self.speechPermissionService = speechPermissionService ?? SpeechPermissionService()
        self.locale = locale ?? .current

        cameraPermissionState = CameraPermissionState(status: self.cameraPermissionService.authorizationStatus())
        microphonePermissionState = MicrophonePermissionState(permission: self.microphonePermissionService.recordPermission())
        speechPermissionState = SpeechPermissionState(status: self.speechPermissionService.authorizationStatus())
        refreshSpeechSupport()
    }

    var durationMinutesDouble: Double {
        get { Double(durationMinutes) }
        set { durationMinutes = Int(newValue.rounded()) }
    }

    var wordCount: Int {
        prompt.split(whereSeparator: { $0.isWhitespace }).count
    }

    var canStartSession: Bool {
        guard let subject = selectedSubject else { return false }
        if subject == .deca, selectedDecaCluster == nil { return false }

        return wordCount <= SelfPracticeSetupViewModel.maximumWords
        && cameraPermissionState.isAuthorized
        && microphonePermissionState.isAuthorized
        && speechBlockingMessage == nil
    }

    var speechPrimaryActionTitle: String {
        switch speechPermissionState {
        case .notDetermined:
            return "Enable Speech"
        case .authorized:
            return "Enable Speech"
        case .denied, .restricted:
            return "Open Settings"
        }
    }

    var speechBlockingMessage: String? {
        switch speechPermissionState {
        case .authorized:
            if !speechIsAvailable {
                return "Speech recognition isn’t available right now. Try again in a moment."
            }
            if !speechSupportsOnDevice {
                return "On-device transcription isn’t available for your current language yet."
            }
            return nil
        case .notDetermined:
            return "Turn on Speech Recognition to capture a transcript during your session."
        case .denied, .restricted:
            return "Speech Recognition is off. Enable it in Settings to use Self Practice."
        }
    }

    var microphoneBlockingMessage: String? {
        guard speechBlockingMessage == nil else { return nil }
        switch microphonePermissionState {
        case .authorized:
            return nil
        case .notDetermined:
            return "Self Practice needs microphone access to hear you."
        case .denied:
            return "Microphone access is blocked. Enable it in Settings to record a transcript."
        }
    }

    var cameraBlockingMessage: String? {
        guard speechBlockingMessage == nil, microphoneBlockingMessage == nil else { return nil }
        switch cameraPermissionState {
        case .authorized:
            return nil
        case .notDetermined:
            return "Self Practice uses the camera for real-time delivery feedback."
        case .denied, .restricted:
            return "Camera access is blocked. Enable it in Settings to practice."
        }
    }

    func refreshPermissionStates() {
        cameraPermissionState = CameraPermissionState(status: cameraPermissionService.authorizationStatus())
        microphonePermissionState = MicrophonePermissionState(permission: microphonePermissionService.recordPermission())
        speechPermissionState = SpeechPermissionState(status: speechPermissionService.authorizationStatus())
        refreshSpeechSupport()
    }

    func requestCamera() async {
        let granted = await cameraPermissionService.requestAccess()
        cameraPermissionState = granted ? .authorized : .denied
    }

    func requestMicrophone() async {
        let granted = await microphonePermissionService.requestPermission()
        microphonePermissionState = granted ? .authorized : .denied
    }

    /// Returns `true` if a permission prompt was shown; `false` if the user must use Settings.
    func requestSpeech() async -> Bool {
        let status = speechPermissionService.authorizationStatus()
        switch status {
        case .notDetermined:
            speechPermissionState = SpeechPermissionState(status: await speechPermissionService.requestAuthorization())
            refreshSpeechSupport()
            return true
        case .authorized:
            refreshSpeechSupport()
            return true
        case .denied, .restricted:
            speechPermissionState = SpeechPermissionState(status: status)
            refreshSpeechSupport()
            return false
        @unknown default:
            speechPermissionState = .denied
            refreshSpeechSupport()
            return false
        }
    }

    private func refreshSpeechSupport() {
        let recognizer = SFSpeechRecognizer(locale: locale)
        speechIsAvailable = recognizer?.isAvailable ?? false
        speechSupportsOnDevice = recognizer?.supportsOnDeviceRecognition ?? false
    }
}
