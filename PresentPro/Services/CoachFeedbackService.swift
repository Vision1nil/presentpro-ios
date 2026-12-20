//
//  CoachFeedbackService.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/29/26.
//

import Foundation
import Supabase

nonisolated protocol CoachFeedbackServicing: Sendable {
    func generateFeedback(request: CoachFeedbackRequest) async throws -> CoachFeedbackResponse
}

actor CoachFeedbackService: CoachFeedbackServicing {
    private let client: SupabaseClient
    private let functionName: String

    init(client: SupabaseClient = SupabaseClient(supabaseURL: AppConfig.supabaseURL,
                                                 supabaseKey: AppConfig.supabaseKey,
                                                 options: SupabaseClientOptions(auth: .init(emitLocalSessionAsInitialSession: true))),
         functionName: String = "coach-feedback") {
        self.client = client
        self.functionName = functionName
    }

    func generateFeedback(request: CoachFeedbackRequest) async throws -> CoachFeedbackResponse {
        let options = FunctionInvokeOptions(method: .post, body: request)
        return try await client.functions.invoke(functionName, options: options)
    }
}
