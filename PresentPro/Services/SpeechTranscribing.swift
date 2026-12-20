//
//  SpeechTranscribing.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import Foundation

@MainActor
protocol SpeechTranscribing: AnyObject {
    func start() throws
    func stop()
    func finalize() async -> SpeechTranscriptionUpdate
    func reset()

    var onUpdate: ((SpeechTranscriptionUpdate) -> Void)? { get set }
    var onAvailabilityChange: ((Bool) -> Void)? { get set }
}
