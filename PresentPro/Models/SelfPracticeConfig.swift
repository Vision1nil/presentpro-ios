//
//  SelfPracticeConfig.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import Foundation

struct SelfPracticeConfig: Equatable, Sendable {
    let subject: PracticeSubject
    let prompt: String
    let durationSeconds: Int
    let decaCluster: DecaCluster?
}
