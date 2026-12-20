//
//  GestureExport.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/1/26.
//

import Foundation

enum GestureExportError: LocalizedError {
    case noSamples
    case writeFailed

    var errorDescription: String? {
        switch self {
        case .noSamples:
            return "No samples to export yet."
        case .writeFailed:
            return "Unable to write the export file."
        }
    }
}

struct GestureExport {
    static func exportCSV(samples: [GestureSample],
                          directory: URL? = nil) throws -> URL {
        guard !samples.isEmpty else { throw GestureExportError.noSamples }

        let destination = directory ?? FileManager.default.urls(for: .documentDirectory,
                                                                in: .userDomainMask).first
        guard let destination else { throw GestureExportError.writeFailed }

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd_HHmmss"
        let filename = "gesture_samples_\(formatter.string(from: Date())).csv"
        let url = destination.appendingPathComponent(filename)

        var rows: [String] = [PoseFeatureEncoder.csvHeader()]
        rows.reserveCapacity(samples.count + 1)

        for sample in samples {
            let featureStrings = sample.features.map { String($0) }
            let row = ([sample.label.rawValue] + featureStrings).joined(separator: ",")
            rows.append(row)
        }

        let csv = rows.joined(separator: "\n")
        do {
            try csv.write(to: url, atomically: true, encoding: .utf8)
        } catch {
            throw GestureExportError.writeFailed
        }

        return url
    }
}
