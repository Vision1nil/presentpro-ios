//
//  FeedbackChatPreviewService.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/29/26.
//

import Foundation

#if DEBUG
actor FeedbackChatPreviewService: CoachFeedbackServicing {
    func generateFeedback(request: CoachFeedbackRequest) async throws -> CoachFeedbackResponse {
        try await Task.sleep(nanoseconds: 450_000_000)
        return CoachFeedbackResponse(conversationId: UUID(),
                                     assistantMessage: "Here are your Coach Notes: your pacing is strong, but your opening needs a sharper promise. Try: “In the next minute, I’ll show you…”",
                                     serverRequestId: "preview")
    }
}
#endif

