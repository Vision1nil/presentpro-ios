//
//  SpeechTranscriptionService.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import AVFoundation
import Foundation
import Speech

@MainActor
final class SpeechTranscriptionService: NSObject, SpeechTranscribing {
    enum ServiceError: LocalizedError {
        case recognizerUnavailable
        case onDeviceNotSupported
        case microphoneUnavailable
        case invalidAudioFormat

        var errorDescription: String? {
            switch self {
            case .recognizerUnavailable:
                return "Speech recognition isn’t available right now."
            case .onDeviceNotSupported:
                return "On-device speech recognition isn’t available for this language."
            case .microphoneUnavailable:
                return "Microphone input isn’t available right now."
            case .invalidAudioFormat:
                return "Couldn’t start audio capture for transcription."
            }
        }
    }

    var onUpdate: ((SpeechTranscriptionUpdate) -> Void)?
    var onAvailabilityChange: ((Bool) -> Void)?

    private let audioSession: AVAudioSession
    private let audioEngine = AVAudioEngine()
    private let locale: Locale
    private var recognizer: SFSpeechRecognizer?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var lastUpdateAt: CFAbsoluteTime = 0
    private var latestUpdate = SpeechTranscriptionUpdate()
    private var accumulatedTokens: [TranscriptToken] = []
    private var accumulatedFullText: String = ""
    private var recognitionTimeBase: Double = 0
    private var startedUptime: TimeInterval?
    private var activeRecognitionSessionID: UUID?
    private var finalizeContinuation: CheckedContinuation<SpeechTranscriptionUpdate, Never>?
    private var isFinalizing = false
    private var audioSessionIsActive = false
    private var shouldResumeAfterInterruption = false
    private var isRestartingForAudioChange = false
    private var lastSessionConfigurationUptime: TimeInterval = 0
    nonisolated(unsafe) private var routeChangeObserver: NSObjectProtocol?
    nonisolated(unsafe) private var interruptionObserver: NSObjectProtocol?

    init(audioSession: AVAudioSession = .sharedInstance(), locale: Locale = .current) {
        self.audioSession = audioSession
        self.locale = locale
        super.init()
        startObservingAudioSession()
    }

    deinit {
        stopObservingAudioSession()
    }

    func reset() {
        latestUpdate = SpeechTranscriptionUpdate()
        accumulatedTokens = []
        accumulatedFullText = ""
        recognitionTimeBase = 0
    }

    func start() throws {
        try startInternal(resetTranscript: true)
    }

    private func startInternal(resetTranscript: Bool) throws {
        stop()
        if resetTranscript {
            reset()
        } else {
            recognitionTimeBase = max(recognitionTimeBase, maxEndTime(accumulatedTokens) + 0.05)
        }

        let sessionID = UUID()
        activeRecognitionSessionID = sessionID

        let recognizer = SFSpeechRecognizer(locale: locale)
        guard let recognizer else {
            throw ServiceError.recognizerUnavailable
        }
        guard recognizer.isAvailable else {
            onAvailabilityChange?(false)
            throw ServiceError.recognizerUnavailable
        }

        if !recognizer.supportsOnDeviceRecognition {
            throw ServiceError.onDeviceNotSupported
        }

        onAvailabilityChange?(true)
        self.recognizer = recognizer

        try configureAudioSession()

        guard audioSession.isInputAvailable else {
            throw ServiceError.microphoneUnavailable
        }

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.requiresOnDeviceRecognition = true
        request.taskHint = .dictation
        if #available(iOS 16.0, *) {
            request.addsPunctuation = true
        }
        self.request = request

        let inputNode = audioEngine.inputNode
        let recordingFormat = try makeTapFormat(for: inputNode)
        inputNode.removeTap(onBus: 0)
        let bufferRequest = request
        inputNode.installTap(onBus: 0, bufferSize: 2048, format: recordingFormat) { buffer, _ in
            bufferRequest.append(buffer)
        }

        audioEngine.prepare()
        try audioEngine.start()
        startedUptime = ProcessInfo.processInfo.systemUptime

        recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            guard let self else { return }

            if let result {
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    guard self.activeRecognitionSessionID == sessionID else { return }
                    self.handleRecognitionResult(result)
                }
            }

            if let error {
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    guard self.activeRecognitionSessionID == sessionID else { return }

                    let nsError = error as NSError
                    if nsError.domain == "kAFAssistantErrorDomain", nsError.code == 216 {
                        self.completeFinalizationIfNeeded()
                        return
                    }

                    self.latestUpdate = SpeechTranscriptionUpdate(fullText: self.latestUpdate.fullText,
                                                                  tokens: self.latestUpdate.tokens,
                                                                  isFinal: true,
                                                                  errorMessage: error.localizedDescription)
                    self.onUpdate?(self.latestUpdate)
                    self.completeFinalizationIfNeeded()
                    self.stop()
                }
            }
        }
    }

    func stop() {
        stopCapture(clearResumeFlag: true)
    }

    private func stopCapture(clearResumeFlag: Bool) {
        if clearResumeFlag {
            shouldResumeAfterInterruption = false
        }

        activeRecognitionSessionID = nil
        completeFinalizationIfNeeded()
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        audioEngine.inputNode.removeTap(onBus: 0)

        request?.endAudio()
        recognitionTask?.cancel()
        recognitionTask = nil
        request = nil
        startedUptime = nil
        isFinalizing = false

        if audioSessionIsActive {
            try? audioSession.setActive(false, options: .notifyOthersOnDeactivation)
            audioSessionIsActive = false
        }
    }

    func finalize() async -> SpeechTranscriptionUpdate {
        guard request != nil || recognitionTask != nil || audioEngine.isRunning else {
            return latestUpdate
        }

        if isFinalizing, finalizeContinuation != nil {
            let update = await waitForFinalization()
            stop()
            return update
        }

        isFinalizing = true

        if audioEngine.isRunning {
            audioEngine.stop()
        }
        audioEngine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        recognitionTask?.finish()

        if latestUpdate.isFinal {
            let update = finalUpdateSnapshot()
            stop()
            return update
        }

        let update = await waitForFinalization()
        stop()
        return update
    }

    private func configureAudioSession() throws {
        let options: AVAudioSession.CategoryOptions = [.defaultToSpeaker, .allowBluetooth, .allowBluetoothA2DP]
        try audioSession.setCategory(.playAndRecord,
                                     mode: .measurement,
                                     options: options)
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        audioSessionIsActive = true
        lastSessionConfigurationUptime = ProcessInfo.processInfo.systemUptime
        try? setPreferredBluetoothInput()
    }

    private func makeTapFormat(for inputNode: AVAudioInputNode) throws -> AVAudioFormat {
        let hardwareFormat = inputNode.outputFormat(forBus: 0)
        let sampleRate: Double
        if hardwareFormat.sampleRate > 0 {
            sampleRate = hardwareFormat.sampleRate
        } else if audioSession.sampleRate > 0 {
            sampleRate = audioSession.sampleRate
        } else {
            sampleRate = 44_100
        }

        if let mono = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1) {
            return mono
        }

        throw ServiceError.invalidAudioFormat
    }

    private func startObservingAudioSession() {
        guard routeChangeObserver == nil, interruptionObserver == nil else { return }

        routeChangeObserver = NotificationCenter.default.addObserver(forName: AVAudioSession.routeChangeNotification,
                                                                     object: audioSession,
                                                                     queue: .main) { [weak self] notification in
            guard let self else { return }
            self.handleRouteChange(notification)
        }

        interruptionObserver = NotificationCenter.default.addObserver(forName: AVAudioSession.interruptionNotification,
                                                                      object: audioSession,
                                                                      queue: .main) { [weak self] notification in
            guard let self else { return }
            self.handleInterruption(notification)
        }
    }

    nonisolated private func stopObservingAudioSession() {
        if let routeChangeObserver {
            NotificationCenter.default.removeObserver(routeChangeObserver)
            self.routeChangeObserver = nil
        }
        if let interruptionObserver {
            NotificationCenter.default.removeObserver(interruptionObserver)
            self.interruptionObserver = nil
        }
    }

    private func handleRouteChange(_ notification: Notification) {
        guard !isFinalizing, finalizeContinuation == nil else { return }
        guard request != nil || recognitionTask != nil || audioEngine.isRunning else { return }

        let uptime = ProcessInfo.processInfo.systemUptime
        if uptime - lastSessionConfigurationUptime < 0.8 {
            return
        }

        let reasonRaw = (notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt) ?? 0
        let reason = AVAudioSession.RouteChangeReason(rawValue: reasonRaw)

        switch reason {
        case .newDeviceAvailable,
             .oldDeviceUnavailable,
             .categoryChange,
             .override,
             .routeConfigurationChange,
             .noSuitableRouteForCategory,
             .wakeFromSleep,
             .unknown,
             nil:
            restartAfterAudioChange()
        @unknown default:
            restartAfterAudioChange()
        }
    }

    private func handleInterruption(_ notification: Notification) {
        guard !isFinalizing, finalizeContinuation == nil else { return }

        let info = notification.userInfo ?? [:]
        let typeRaw = (info[AVAudioSessionInterruptionTypeKey] as? UInt) ?? 0
        guard let type = AVAudioSession.InterruptionType(rawValue: typeRaw) else { return }

        switch type {
        case .began:
            shouldResumeAfterInterruption = (request != nil || recognitionTask != nil || audioEngine.isRunning)
            stopCapture(clearResumeFlag: false)
        case .ended:
            let optionsRaw = (info[AVAudioSessionInterruptionOptionKey] as? UInt) ?? 0
            let options = AVAudioSession.InterruptionOptions(rawValue: optionsRaw)
            guard shouldResumeAfterInterruption, options.contains(.shouldResume) else {
                shouldResumeAfterInterruption = false
                return
            }

            shouldResumeAfterInterruption = false
            restartAfterAudioChange()
        @unknown default:
            break
        }
    }

    private func restartAfterAudioChange() {
        guard !isRestartingForAudioChange else { return }
        isRestartingForAudioChange = true

        Task { @MainActor [weak self] in
            guard let self else { return }
            defer { self.isRestartingForAudioChange = false }
            guard !self.isFinalizing, self.finalizeContinuation == nil else { return }

            do {
                try self.startInternal(resetTranscript: false)
            } catch {
                self.latestUpdate = SpeechTranscriptionUpdate(fullText: self.latestUpdate.fullText,
                                                             tokens: self.latestUpdate.tokens,
                                                             isFinal: true,
                                                             errorMessage: error.localizedDescription)
                self.onUpdate?(self.latestUpdate)
                self.stop()
            }
        }
    }

    private func setPreferredBluetoothInput() throws {
        guard let inputs = audioSession.availableInputs, !inputs.isEmpty else { return }

        if let bluetooth = inputs.first(where: { input in
            input.portType == .bluetoothHFP || input.portType == .bluetoothLE
        }) {
            try audioSession.setPreferredInput(bluetooth)
            return
        }

        if let builtIn = inputs.first(where: { $0.portType == .builtInMic }) {
            try audioSession.setPreferredInput(builtIn)
        }
    }

    private func waitForFinalization() async -> SpeechTranscriptionUpdate {
        await withCheckedContinuation { continuation in
            finalizeContinuation = continuation

            Task { [weak self] in
                guard let self else { return }
                try? await Task.sleep(nanoseconds: 12_000_000_000)
                await MainActor.run { self.completeFinalizationIfNeeded() }
            }
        }
    }

    private func completeFinalizationIfNeeded() {
        guard let finalizeContinuation else { return }
        self.finalizeContinuation = nil
        isFinalizing = false
        finalizeContinuation.resume(returning: finalUpdateSnapshot())
    }

    private func handleRecognitionResult(_ result: SFSpeechRecognitionResult) {
        let formatted = result.bestTranscription.formattedString
        let segmentTokens = makeTokens(from: result.bestTranscription.segments)
        let tokens = normalizeTokens(segmentTokens, fullText: formatted)

        accumulate(fullText: formatted, tokens: tokens)

        latestUpdate = SpeechTranscriptionUpdate(fullText: accumulatedFullText,
                                                 tokens: accumulatedTokens,
                                                 isFinal: result.isFinal,
                                                 errorMessage: nil)

        emitThrottledUpdate(isFinal: result.isFinal)

        if result.isFinal, isFinalizing {
            completeFinalizationIfNeeded()
        }
    }

    private func makeTokens(from segments: [SFTranscriptionSegment]) -> [TranscriptToken] {
        let timeBase = recognitionTimeBase
        let directTokens = segments.map { segment in
            TranscriptToken(timeOffsetSeconds: segment.timestamp,
                            durationSeconds: segment.duration,
                            text: segment.substring)
        }

        let hasTiming = segments.contains { segment in
            segment.timestamp > 0.001 && segment.duration >= 0
        }
        guard !directTokens.isEmpty, !hasTiming else {
            return applyTimeBase(timeBase, to: directTokens)
        }

        let elapsedSeconds: TimeInterval
        if let startedUptime {
            elapsedSeconds = max(0, ProcessInfo.processInfo.systemUptime - startedUptime)
        } else {
            elapsedSeconds = 0
        }

        let fallback = fallbackTokens(from: directTokens.map { $0.text }, elapsedSeconds: elapsedSeconds)
        return applyTimeBase(timeBase, to: fallback)
    }

    private func normalizeTokens(_ tokens: [TranscriptToken], fullText: String) -> [TranscriptToken] {
        let words = fullText.split(whereSeparator: { $0.isWhitespace }).map(String.init)
        guard !words.isEmpty else { return tokens }

        let tokenWordCount = tokens.lazy.reduce(0) { partial, token in
            partial + max(1, token.text.split(whereSeparator: { $0.isWhitespace }).count)
        }

        if tokens.isEmpty || tokenWordCount < Int(Double(words.count) * 0.65) {
            let elapsedSeconds: TimeInterval
            if let startedUptime {
                elapsedSeconds = max(0, ProcessInfo.processInfo.systemUptime - startedUptime)
            } else {
                elapsedSeconds = 0
            }
            let fallback = fallbackTokens(from: words, elapsedSeconds: elapsedSeconds)
            return applyTimeBase(recognitionTimeBase, to: fallback)
        }

        return tokens
    }

    private func accumulate(fullText: String, tokens: [TranscriptToken]) {
        let trimmedText = fullText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedText.isEmpty || !tokens.isEmpty else { return }

        guard !accumulatedTokens.isEmpty else {
            accumulatedTokens = tokens
            accumulatedFullText = trimmedText
            return
        }

        let candidateWordCount = trimmedText.isEmpty ? 0 : trimmedText.split(whereSeparator: { $0.isWhitespace }).count
        let currentWordCount = accumulatedFullText.isEmpty ? 0 : accumulatedFullText.split(whereSeparator: { $0.isWhitespace }).count

        let candidateMaxEnd = maxEndTime(tokens)
        let currentMaxEnd = maxEndTime(accumulatedTokens)
        let candidateMinStart = minStartTime(tokens)

        if candidateWordCount >= currentWordCount, candidateMaxEnd >= currentMaxEnd - 0.4 {
            accumulatedTokens = tokens
            accumulatedFullText = trimmedText
            return
        }

        if candidateMinStart > 0.8, candidateMaxEnd >= currentMaxEnd - 0.4 {
            let cutoff = candidateMinStart - 0.25
            let prefix = accumulatedTokens.prefix { max(0, $0.timeOffsetSeconds + $0.durationSeconds) <= cutoff }
            accumulatedTokens = Array(prefix) + tokens
            accumulatedFullText = joinTokens(accumulatedTokens)
            return
        }

        if candidateMaxEnd < currentMaxEnd - 2.0 {
            if !trimmedText.isEmpty,
               TranscriptTextNormalization.containsNormalized(haystack: accumulatedFullText,
                                                             needle: trimmedText) {
                return
            }

            let shift = currentMaxEnd + 0.05
            let shifted = tokens.map { token in
                TranscriptToken(timeOffsetSeconds: token.timeOffsetSeconds + shift,
                                durationSeconds: token.durationSeconds,
                                text: token.text)
            }
            accumulatedTokens.append(contentsOf: shifted)
            accumulatedFullText = joinTokens(accumulatedTokens)
            return
        }

        if currentWordCount == 0, candidateWordCount > 0 {
            accumulatedTokens = tokens
            accumulatedFullText = trimmedText
            return
        }

        // Otherwise keep the longest-running transcript to avoid regressions.
    }

    private func joinTokens(_ tokens: [TranscriptToken]) -> String {
        tokens.map(\.text)
            .joined(separator: " ")
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func maxEndTime(_ tokens: [TranscriptToken]) -> Double {
        tokens.map { max(0, $0.timeOffsetSeconds + $0.durationSeconds) }.max() ?? 0
    }

    private func minStartTime(_ tokens: [TranscriptToken]) -> Double {
        tokens.map { max(0, $0.timeOffsetSeconds) }.min() ?? 0
    }

    private func finalUpdateSnapshot() -> SpeechTranscriptionUpdate {
        let text = accumulatedFullText.isEmpty ? latestUpdate.fullText : accumulatedFullText
        let tokens = accumulatedTokens.isEmpty ? latestUpdate.tokens : accumulatedTokens
        return SpeechTranscriptionUpdate(fullText: text,
                                         tokens: tokens,
                                         isFinal: true,
                                         errorMessage: latestUpdate.errorMessage)
    }

    private func applyTimeBase(_ base: Double, to tokens: [TranscriptToken]) -> [TranscriptToken] {
        guard base > 0.0001 else { return tokens }
        return tokens.map { token in
            TranscriptToken(timeOffsetSeconds: token.timeOffsetSeconds + base,
                            durationSeconds: token.durationSeconds,
                            text: token.text)
        }
    }

    private func fallbackTokens(from words: [String], elapsedSeconds: TimeInterval) -> [TranscriptToken] {
        guard !words.isEmpty else { return [] }

        let wordsPerSecond = 2.4
        let estimatedSpeechSeconds = Double(words.count) / wordsPerSecond
        let effectiveSeconds = max(0.8, min(elapsedSeconds, estimatedSpeechSeconds))

        let perWord = max(0.12, effectiveSeconds / Double(words.count))
        return words.enumerated().map { index, word in
            TranscriptToken(timeOffsetSeconds: Double(index) * perWord,
                            durationSeconds: perWord,
                            text: word)
        }
    }

    private func emitThrottledUpdate(isFinal: Bool) {
        let now = CFAbsoluteTimeGetCurrent()
        if isFinal || now - lastUpdateAt > 0.22 {
            lastUpdateAt = now
            onUpdate?(latestUpdate)
        }
    }
}
