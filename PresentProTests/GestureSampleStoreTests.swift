//
//  GestureSampleStoreTests.swift
//  PresentProTests
//
//  Created by Harshit Agrawal on 1/1/26.
//

import Testing
@testable import PresentPro

struct GestureSampleStoreTests {
    @Test func storeTracksCounts() {
        let store = GestureSampleStore()
        let features = PoseFeatureEncoder.encode(body: nil, leftHand: nil, rightHand: nil)
        let sample = GestureSample(label: .openPosture, features: features)

        store.append(sample)
        #expect(store.samples.count == 1)
        #expect(store.count(for: .openPosture) == 1)
        #expect(store.count(for: .neutral) == 0)
    }

    @Test func storeClearsCounts() {
        let store = GestureSampleStore()
        let features = PoseFeatureEncoder.encode(body: nil, leftHand: nil, rightHand: nil)
        store.append(GestureSample(label: .neutral, features: features))

        store.clear()
        #expect(store.samples.isEmpty)
        #expect(store.counts.isEmpty)
    }
}
