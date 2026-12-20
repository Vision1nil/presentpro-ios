//
//  GesturePostureMLPipeline.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/27/26.
//

import Foundation

final class GesturePostureMLPipeline {
    struct Output: Equatable {
        let label: GestureLabel
        let confidence: Double
    }

    private let classifier: GesturePostureMLClassifier?
    private var throttler = FrameThrottler(minimumInterval: 1.0 / 10.0)

    private var window: [Output] = []
    private let windowSize = 5

    private var candidate: GestureLabel?
    private var candidateCount = 0

    private let minFrameConfidence = 0.25
    private let stableWindowWeightThreshold = 0.65
    private let requiredStablePredictions = 3

    private let queue = DispatchQueue(label: "presentpro.gestureposture.ml")

    init() {
        do {
            self.classifier = try GesturePostureMLClassifier()
        } catch {
            self.classifier = nil
            print("PresentPro: Failed to initialize GesturePostureClassifier: \(error)")
        }
    }

    func submit(features: [String: Double],
                completion: @escaping @MainActor (Output?) -> Void) {
        queue.async { [weak self] in
            guard let self else { return }
            guard let classifier = self.classifier else {
                Task { @MainActor in completion(nil) }
                return
            }

            guard self.throttler.shouldProcessFrame() else {
                Task { @MainActor in completion(nil) }
                return
            }

            let prediction: GesturePostureMLClassifier.Prediction
            do {
                prediction = try classifier.predict(features: features)
            } catch {
                print("PresentPro: Gesture posture ML prediction failed: \(error)")
                Task { @MainActor in completion(nil) }
                return
            }

            guard let label = GestureLabel(rawValue: prediction.label) else {
                Task { @MainActor in completion(nil) }
                return
            }

            let output = Output(label: label, confidence: prediction.confidence)
            if output.confidence >= self.minFrameConfidence {
                self.window.append(output)
                if self.window.count > self.windowSize {
                    self.window.removeFirst(self.window.count - self.windowSize)
                }
            }

            let stable = self.stableOutput()
            Task { @MainActor in completion(stable) }
        }
    }

    private func stableOutput() -> Output? {
        guard !window.isEmpty else { return nil }

        var weights: [GestureLabel: Double] = [:]
        var totalWeight = 0.0
        for output in window {
            weights[output.label, default: 0] += output.confidence
            totalWeight += output.confidence
        }

        guard totalWeight > 0,
              let (bestLabel, bestWeight) = weights.max(by: { $0.value < $1.value }) else {
            return nil
        }

        let normalizedWeight = bestWeight / totalWeight
        guard normalizedWeight >= stableWindowWeightThreshold else {
            candidate = nil
            candidateCount = 0
            return nil
        }

        let bestConfidence = window
            .filter { $0.label == bestLabel }
            .map(\.confidence)
            .max() ?? 0

        if candidate == bestLabel {
            candidateCount += 1
        } else {
            candidate = bestLabel
            candidateCount = 1
        }

        guard candidateCount >= requiredStablePredictions else { return nil }
        return Output(label: bestLabel, confidence: bestConfidence)
    }
}

