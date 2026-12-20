//
//  FeedbackChatViewModel.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/29/26.
//

import Foundation
import Combine

@MainActor
final class FeedbackChatViewModel: ObservableObject {
    struct Message: Identifiable, Equatable {
        enum Role: Equatable {
            case assistant
            case user
        }

        enum Kind: Equatable {
            case intro
            case text
            case error
        }

        let id: UUID
        let role: Role
        let kind: Kind
        let text: String

        init(id: UUID = UUID(), role: Role, kind: Kind, text: String) {
            self.id = id
            self.role = role
            self.kind = kind
            self.text = text
        }
    }

    enum SendError: Error, Equatable {
        case missingConsent
        case emptyMessage
        case requestFailed(message: String)
    }

    let subject: PracticeSubject
    let decaCluster: DecaCluster?
    let prompt: String
    let durationSeconds: Int
    let transcriptText: String

    @Published var messages: [Message]
    @Published var isLoading = false
    @Published var composerText = ""
    @Published var isWhatWeSendPresented = false
    @Published var isConsentGiven = false

    private let coachFeedbackService: CoachFeedbackServicing
    private var conversationId: UUID?
    private let introMessageId = UUID()

    init(record: TranscriptRecord,
         transcriptText: String,
         coachFeedbackService: CoachFeedbackServicing = CoachFeedbackService()) {
        self.subject = record.subject
        self.decaCluster = record.decaCluster
        self.prompt = record.prompt
        self.durationSeconds = record.durationSeconds
        self.transcriptText = transcriptText
        self.coachFeedbackService = coachFeedbackService

        let intro = Message(id: introMessageId,
                            role: .assistant,
                            kind: .intro,
                            text: FeedbackChatCopy.intro(subjectTitle: record.subject.title))
        self.messages = [intro]
    }

    var subjectSubtitle: String {
        if subject == .deca, let decaCluster {
            return "\(subject.title) • \(decaCluster.title)"
        }
        return subject.title
    }

    var hasGeneratedFeedback: Bool {
        messages.contains { $0.role == .assistant && $0.kind == .text && $0.id != introMessageId }
    }

    var canShowComposer: Bool {
        hasGeneratedFeedback
    }

    var canSendMessage: Bool {
        !isLoading && composerText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
    }

    func openWhatWeSend() {
        isWhatWeSendPresented = true
    }

    func generateInitialFeedback() async {
        guard !isLoading else { return }
        let trimmedTranscript = transcriptText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTranscript.isEmpty else {
            appendError("There isn’t a transcript to review yet. Try another Self Practice session.")
            return
        }

        guard isConsentGiven else {
            isWhatWeSendPresented = true
            return
        }

        await requestFeedback(history: conversationTurnsForRequest())
    }

    func sendFollowUp() async {
        guard !isLoading else { return }
        let trimmed = composerText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        guard isConsentGiven else {
            isWhatWeSendPresented = true
            return
        }

        composerText = ""
        messages.append(Message(role: .user, kind: .text, text: trimmed))
        await requestFeedback(history: conversationTurnsForRequest())
    }

    func retryLastRequest() async {
        guard !isLoading else { return }
        guard isConsentGiven else {
            isWhatWeSendPresented = true
            return
        }

        await requestFeedback(history: conversationTurnsForRequest())
    }

    func clearErrors() {
        messages.removeAll { $0.kind == .error }
    }
}

private extension FeedbackChatViewModel {
    func requestFeedback(history: [CoachChatTurn]) async {
        clearErrors()
        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await coachFeedbackService.generateFeedback(request: buildRequest(history: history))
            conversationId = response.conversationId
            messages.append(Message(role: .assistant, kind: .text, text: response.assistantMessage))
        } catch {
            let message = FeedbackChatCopy.errorMessage(from: error)
            appendError(message)
        }
    }

    func appendError(_ text: String) {
        messages.append(Message(role: .assistant, kind: .error, text: text))
    }

    func buildRequest(history: [CoachChatTurn]) -> CoachFeedbackRequest {
        let normalizedTranscript = transcriptText.trimmingCharacters(in: .whitespacesAndNewlines)
        let recordForStats = TranscriptRecord(subject: subject,
                                              decaCluster: decaCluster,
                                              prompt: prompt,
                                              durationSeconds: durationSeconds,
                                              fullText: normalizedTranscript,
                                              tokens: [])
        let speechStats = SpeechStatsAnalyzer.analyze(record: recordForStats)
        let chunks = TranscriptChunkBuilder.chunks(from: recordForStats)
            .map { CoachFeedbackTranscriptChunk(startSeconds: $0.startSeconds, text: $0.text) }

        let scenario = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        let scenarioDescription = scenario.isEmpty ? nil : scenario

        return CoachFeedbackRequest(subject: subject.rawValue,
                                   conversationId: conversationId,
                                   messageHistory: history,
                                   sessionContext: CoachFeedbackSessionContext(durationSeconds: durationSeconds,
                                                                              scenarioDescription: scenarioDescription,
                                                                              decaCluster: decaCluster?.rawValue),
                                   transcript: CoachFeedbackTranscript(fullText: normalizedTranscript,
                                                                      chunks: chunks),
                                   metrics: CoachFeedbackMetrics(speech: speechStats,
                                                                body: nil),
                                   promptVersion: subject == .deca ? "deca_v1" : "general_v1",
                                   appVersion: FeedbackChatCopy.appVersionString)
    }

    func conversationTurnsForRequest() -> [CoachChatTurn] {
        let turns: [CoachChatTurn] = messages.compactMap { message -> CoachChatTurn? in
            guard message.kind == .text else { return nil }
            switch message.role {
            case .assistant:
                return CoachChatTurn(role: CoachChatRole.assistant, content: message.text)
            case .user:
                return CoachChatTurn(role: CoachChatRole.user, content: message.text)
            }
        }
        return Array(turns.suffix(16))
    }
}

private enum FeedbackChatCopy {
    static func intro(subjectTitle: String) -> String {
        """
        I can generate post-session Coach Notes for your \(subjectTitle) practice.

        Before we do, please review what we’ll send and confirm once. You stay in control.
        """
    }

    static var appVersionString: String? {
        let short = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String
        switch (short, build) {
        case (let short?, let build?):
            return "\(short) (\(build))"
        case (let short?, nil):
            return short
        case (nil, let build?):
            return build
        case (nil, nil):
            return nil
        }
    }

    static func errorMessage(from error: Error) -> String {
        if let error = error as? LocalizedError, let description = error.errorDescription {
            return "I couldn’t generate feedback. \(description) You can retry in a moment."
        }
        return "I couldn’t generate feedback. Please try again."
    }
}
