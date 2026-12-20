/// A timed fragment of the speech recognizer's transcript.
nonisolated struct TranscriptToken: Codable, Equatable, Sendable {
    let timeOffsetSeconds: Double
    let durationSeconds: Double
    let text: String
}
