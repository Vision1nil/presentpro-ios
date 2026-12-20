//
//  GestureSampleStore.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/1/26.
//

import Combine
import Foundation

final class GestureSampleStore: ObservableObject {
    @Published private(set) var samples: [GestureSample] = []
    @Published private(set) var counts: [GestureLabel: Int] = [:]

    func append(_ sample: GestureSample) {
        samples.append(sample)
        counts[sample.label, default: 0] += 1
    }

    func removeLast(_ count: Int) {
        guard count > 0, !samples.isEmpty else { return }
        let removeCount = min(count, samples.count)
        samples.removeLast(removeCount)
        rebuildCounts()
    }

    func count(for label: GestureLabel) -> Int {
        counts[label, default: 0]
    }

    func clear() {
        samples.removeAll()
        counts.removeAll()
    }

    private func rebuildCounts() {
        counts = [:]
        for sample in samples {
            counts[sample.label, default: 0] += 1
        }
    }
}
