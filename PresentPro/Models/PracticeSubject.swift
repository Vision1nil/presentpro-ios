//
//  PracticeSubject.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import Foundation

enum PracticeSubject: String, CaseIterable, Codable, Identifiable {
    case jobInterviewPrep
    case classPresentation
    case publicSpeaking
    case deca

    var id: String { rawValue }

    var title: String {
        switch self {
        case .jobInterviewPrep:
            return "Job interview prep"
        case .classPresentation:
            return "Class presentation"
        case .publicSpeaking:
            return "Public speaking"
        case .deca:
            return "DECA"
        }
    }
}

