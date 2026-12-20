//
//  GestureExportTests.swift
//  PresentProTests
//
//  Created by Harshit Agrawal on 1/1/26.
//

import Foundation
import Testing
@testable import PresentPro

struct GestureExportTests {
    @Test func exportWritesCSV() throws {
        let features = PoseFeatureEncoder.encode(body: nil, leftHand: nil, rightHand: nil)
        let sample = GestureSample(label: .neutral, features: features)

        let tempDir = FileManager.default.temporaryDirectory
        let url = try GestureExport.exportCSV(samples: [sample], directory: tempDir)
        let contents = try String(contentsOf: url, encoding: .utf8)

        #expect(contents.contains("label,body_x0"))
        #expect(contents.contains("neutral"))
    }
}
