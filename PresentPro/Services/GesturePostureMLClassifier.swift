//
//  GesturePostureMLClassifier.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/27/26.
//

import CoreML
import Foundation

final class GesturePostureMLClassifier {
    struct Prediction: Equatable {
        let label: String
        let confidence: Double
        let probabilities: [String: Double]
    }

    private let model: MLModel
    private let predictedLabelKey: String
    private let predictedProbabilitiesKey: String?

    init() throws {
        let configuration = MLModelConfiguration()
        configuration.computeUnits = .all

        guard let modelURL = Bundle.main.url(forResource: "GesturePostureClassifier", withExtension: "mlmodelc") else {
            throw GesturePostureMLClassifierError.modelNotFound
        }

        let model = try MLModel(contentsOf: modelURL, configuration: configuration)
        self.model = model

        let description = model.modelDescription
        self.predictedLabelKey = description.predictedFeatureName ?? "classLabel"
        self.predictedProbabilitiesKey = description.predictedProbabilitiesName
    }

    func predict(features: [String: Double]) throws -> Prediction {
        var input: [String: MLFeatureValue] = [:]
        input.reserveCapacity(features.count)
        for (key, value) in features {
            input[key] = MLFeatureValue(double: value)
        }

        let provider = try MLDictionaryFeatureProvider(dictionary: input)
        let output = try model.prediction(from: provider)

        guard let labelValue = output.featureValue(for: predictedLabelKey)?.stringValue else {
            throw GesturePostureMLClassifierError.missingLabelOutput
        }

        let probabilities: [String: Double]
        if let predictedProbabilitiesKey,
           let probValue = output.featureValue(for: predictedProbabilitiesKey)?.dictionaryValue {
            var mapped: [String: Double] = [:]
            mapped.reserveCapacity(probValue.count)
            for (key, value) in probValue {
                if let keyString = key as? String {
                    mapped[keyString] = value.doubleValue
                }
            }
            probabilities = mapped
        } else {
            probabilities = [:]
        }

        let confidence = probabilities[labelValue] ?? 0
        return Prediction(label: labelValue, confidence: confidence, probabilities: probabilities)
    }
}

enum GesturePostureMLClassifierError: Error {
    case modelNotFound
    case missingLabelOutput
}

