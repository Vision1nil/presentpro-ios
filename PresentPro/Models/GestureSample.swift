//
//  GestureSample.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/1/26.
//

import Foundation

struct GestureSample: Identifiable {
    let id: UUID
    let label: GestureLabel
    let features: [Float]

    init(label: GestureLabel, features: [Float], id: UUID = UUID()) {
        self.label = label
        self.features = features
        self.id = id
    }
}
