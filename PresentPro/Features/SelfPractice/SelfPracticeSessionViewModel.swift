//
//  SelfPracticeSessionViewModel.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import Combine
import Foundation

@MainActor
final class SelfPracticeSessionViewModel: ObservableObject {
    enum Phase: Equatable {
        case countdown(remaining: Int)
        case running
        case finalizing
        case finished
        case error(message: String)
    }

    let config: SelfPracticeConfig

    @Published private(set) var phase: Phase = .countdown(remaining: 5)
    @Published private(set) var remainingSeconds: Int
    @Published private(set) var transcriptText: String = ""
    @Published private(set) var transcriptTokens: [TranscriptToken] = []

    private let practiceViewModel: PracticeViewModel
    private let speechService: SpeechTranscribing
    private let onFinish: (TranscriptRecord) -> Void
    private var countdownTask: Task<Void, Never>?
    private var timerTask: Task<Void, Never>?
    private var started = false
    private var isFinishing = false
    private var runningStartedUptime: TimeInterval?
    private var latestTranscriptText: String = ""
    private var latestTranscriptTokens: [TranscriptToken] = []

    init(config: SelfPracticeConfig,
         practiceViewModel: PracticeViewModel,
         speechService: SpeechTranscribing? = nil,
         onFinish: @escaping (TranscriptRecord) -> Void) {
        self.config = config
        self.practiceViewModel = practiceViewModel
        self.speechService = speechService ?? SpeechTranscriptionService()
        self.onFinish = onFinish
        self.remainingSeconds = config.durationSeconds

        self.speechService.onUpdate = { [weak self] update in
            guard let self else { return }
            self.latestTranscriptText = update.fullText
            self.latestTranscriptTokens = update.tokens

            if update.isFinal || self.phase != .running {
                self.transcriptText = update.fullText
                self.transcriptTokens = update.tokens
            }
            if let error = update.errorMessage {
                self.handleSpeechFailure(message: error)
            }
        }
    }

    func startIfNeeded() {
        guard !started else { return }
        started = true

        practiceViewModel.refreshPermissionState()
        if !practiceViewModel.permissionState.isAuthorized {
            phase = .error(message: "Camera permission is required to start a session.")
            return
        }

        practiceViewModel.startSession()
        if !practiceViewModel.isSessionRunning {
            phase = .error(message: practiceViewModel.errorMessage ?? "We couldn’t start the camera. Try again in a moment.")
            return
        }
        beginCountdown()
    }

    func endSession() {
        Task { await finishSession() }
    }

    func handleAppBecameInactive() {
        switch phase {
        case .running:
            endSession()
            return
        case .finalizing, .finished, .error:
            return
        case .countdown:
            break
        }

        stop()
        phase = .error(message: "Session paused because the app went to background. Start again when you’re ready.")
    }

    func stop() {
        countdownTask?.cancel()
        timerTask?.cancel()
        countdownTask = nil
        timerTask = nil
        speechService.stop()
        practiceViewModel.stopSession()
    }

    private func beginCountdown() {
        countdownTask?.cancel()
        countdownTask = Task { [weak self] in
            guard let self else { return }
            for remaining in stride(from: 5, through: 0, by: -1) {
                if Task.isCancelled { return }
                phase = .countdown(remaining: remaining)
                if remaining == 0 { break }
                try? await Task.sleep(nanoseconds: 1_000_000_000)
            }
            if Task.isCancelled { return }
            startSpeechAndTimer()
        }
    }

    private func startSpeechAndTimer() {
        do {
            try speechService.start()
        } catch {
            practiceViewModel.stopSession()
            phase = .error(message: error.localizedDescription)
            return
        }

        runningStartedUptime = ProcessInfo.processInfo.systemUptime
        remainingSeconds = config.durationSeconds
        phase = .running

        timerTask?.cancel()
        timerTask = Task { [weak self] in
            guard let self else { return }
            while remainingSeconds > 0 {
                if Task.isCancelled { return }
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                remainingSeconds -= 1
            }
            if Task.isCancelled { return }
            await finishSession()
        }
    }

    private func finishSession() async {
        guard !isFinishing else { return }
        isFinishing = true

        let usedSeconds = usedDurationSeconds()

        countdownTask?.cancel()
        timerTask?.cancel()
        countdownTask = nil
        timerTask = nil

        practiceViewModel.stopSession()

        phase = .finalizing

        let finalUpdate = await speechService.finalize()
        latestTranscriptText = finalUpdate.fullText
        latestTranscriptTokens = finalUpdate.tokens
        transcriptText = finalUpdate.fullText
        transcriptTokens = finalUpdate.tokens

        if let error = finalUpdate.errorMessage,
           finalUpdate.fullText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            handleSpeechFailure(message: error)
            return
        }

        phase = .finished

        let record = TranscriptRecord(subject: config.subject,
                                      decaCluster: config.decaCluster,
                                      prompt: config.prompt,
                                      durationSeconds: usedSeconds,
                                      fullText: latestTranscriptText,
                                      tokens: latestTranscriptTokens)
        onFinish(record)
    }

    private func handleSpeechFailure(message: String) {
        countdownTask?.cancel()
        timerTask?.cancel()
        countdownTask = nil
        timerTask = nil
        speechService.stop()
        practiceViewModel.stopSession()
        phase = .error(message: message)
    }

    private func usedDurationSeconds() -> Int {
        let usedFromRemaining = max(0, config.durationSeconds - remainingSeconds)

        guard let runningStartedUptime else { return usedFromRemaining }
        let elapsed = max(0, ProcessInfo.processInfo.systemUptime - runningStartedUptime)
        let usedFromClock = Int(elapsed.rounded(.down))

        return min(config.durationSeconds, max(usedFromRemaining, usedFromClock))
    }
}
