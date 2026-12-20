//
//  DecaCluster.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/29/26.
//

import Foundation

enum DecaCluster: String, CaseIterable, Codable, Identifiable {
    case marketing
    case finance
    case hospitalityTourism
    case businessManagementAdmin
    case entrepreneurship

    var id: String { rawValue }

    var title: String {
        switch self {
        case .marketing:
            return "Marketing"
        case .finance:
            return "Finance"
        case .hospitalityTourism:
            return "Hospitality & Tourism"
        case .businessManagementAdmin:
            return "Business Mgmt & Admin"
        case .entrepreneurship:
            return "Entrepreneurship"
        }
    }
}

