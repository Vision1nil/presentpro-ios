//
//  FeedbackChatView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/29/26.
//

import SwiftUI
import UIKit

struct FeedbackChatView: View {
    let onBack: () -> Void
    let onReturnHome: () -> Void

    @StateObject private var viewModel: FeedbackChatViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let bottomAnchorId = "feedback-chat-bottom"

    init(record: TranscriptRecord,
         transcriptText: String,
         onBack: @escaping () -> Void,
         onReturnHome: @escaping () -> Void,
         coachFeedbackService: CoachFeedbackServicing = CoachFeedbackService()) {
        self.onBack = onBack
        self.onReturnHome = onReturnHome
        _viewModel = StateObject(wrappedValue: FeedbackChatViewModel(record: record,
                                                                     transcriptText: transcriptText,
                                                                     coachFeedbackService: coachFeedbackService))
    }

    var body: some View {
        VStack(spacing: 0) {
            FeedbackChatHeaderView(subtitle: viewModel.subjectSubtitle,
                                   hasConsent: viewModel.isConsentGiven,
                                   onBack: {
                                       UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                                       onBack()
                                   },
                                   onOpenPrivacy: {
                                       UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                                       viewModel.openWhatWeSend()
                                   })

            chatBody

            if viewModel.canShowComposer {
                FeedbackChatComposerView(text: $viewModel.composerText,
                                         isInteractionEnabled: !viewModel.isLoading,
                                         canSend: viewModel.canSendMessage) {
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    Task { await viewModel.sendFollowUp() }
                }
            } else {
                FeedbackChatGenerateFooterView(isLoading: viewModel.isLoading,
                                               hasConsent: viewModel.isConsentGiven,
                                               onGenerate: {
                                                   UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                                                   Task { await viewModel.generateInitialFeedback() }
                                               },
                                               onReview: {
                                                   UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                                                   viewModel.openWhatWeSend()
                                               })
            }
        }
        .userShellPrefersTopBarHidden(true)
        .sheet(isPresented: $viewModel.isWhatWeSendPresented) {
            FeedbackWhatWeSendSheetView(subject: viewModel.subject,
                                        decaCluster: viewModel.decaCluster,
                                        prompt: viewModel.prompt,
                                        durationSeconds: viewModel.durationSeconds,
                                        transcriptText: viewModel.transcriptText,
                                        isConsentGiven: $viewModel.isConsentGiven)
        }
    }

    private var chatBody: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                LazyVStack(alignment: .leading, spacing: 12) {
                    ForEach(viewModel.messages) { message in
                        switch (message.role, message.kind) {
                        case (.assistant, .error):
                            FeedbackChatBubbleView(role: .assistant,
                                                   text: message.text,
                                                   isError: true,
                                                   onRetry: {
                                                       UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                                                       Task { await viewModel.retryLastRequest() }
                                                   },
                                                   onReturnHome: {
                                                       UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                                                       onReturnHome()
                                                   })
                        case (.assistant, _):
                            FeedbackChatBubbleView(role: .assistant, text: message.text)
                        case (.user, _):
                            FeedbackChatBubbleView(role: .user, text: message.text)
                        }
                    }

                    if viewModel.isLoading {
                        FeedbackChatTypingIndicatorView()
                            .transition(.opacity)
                    }

                    Color.clear
                        .frame(height: 1)
                        .id(bottomAnchorId)
                }
                .padding(.horizontal, 18)
                .padding(.top, 16)
                .padding(.bottom, 18)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: viewModel.messages.count) { _, _ in
                scrollToBottom(proxy)
            }
            .onChange(of: viewModel.isLoading) { _, _ in
                scrollToBottom(proxy)
            }
            .onAppear {
                scrollToBottom(proxy, animated: false)
            }
        }
    }

    private func scrollToBottom(_ proxy: ScrollViewProxy, animated: Bool = true) {
        let animation = reduceMotion || !animated ? nil : Animation.easeInOut(duration: 0.22)
        if let animation {
            withAnimation(animation) {
                proxy.scrollTo(bottomAnchorId, anchor: .bottom)
            }
        } else {
            proxy.scrollTo(bottomAnchorId, anchor: .bottom)
        }
    }
}

#Preview {
    let record = TranscriptRecord(subject: .publicSpeaking,
                                  prompt: "Give a quick 1-minute intro about yourself.",
                                  durationSeconds: 5 * 60,
                                  fullText: "Hello everyone, today I’ll explain my idea…",
                                  tokens: [])

    ZStack {
        UserShellBackgroundView()
        FeedbackChatView(record: record,
                         transcriptText: record.fullText,
                         onBack: {},
                         onReturnHome: {},
                         coachFeedbackService: FeedbackChatPreviewService())
    }
}
