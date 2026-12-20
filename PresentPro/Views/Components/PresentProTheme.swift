//
//  PresentProTheme.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import SwiftUI

enum PresentProTheme {
    enum Colors {
        static let background = Color(red: 0.051, green: 0.051, blue: 0.051) // #0D0D0D
        static let backgroundTop = Color(red: 0.078, green: 0.078, blue: 0.078)
        static let backgroundBottom = background
        static let surface = Color.white.opacity(0.06)
        static let surfaceStrong = Color.white.opacity(0.10)

        static let accent = Color(red: 0.008, green: 0.541, blue: 0.239) // #028A3D
        static let accent2 = Color(red: 0.102, green: 0.580, blue: 0.310) // #1A944F

        static let textPrimary = Color(red: 0.949, green: 0.949, blue: 0.949) // #F2F2F2
        static let textSecondary = Color(red: 0.749, green: 0.749, blue: 0.749) // #BFBFBF
        static let textTertiary = Color(red: 0.400, green: 0.400, blue: 0.400) // #666666

        static let fieldFill = surface
        static let fieldStroke = Color.white.opacity(0.14)
        static let danger = Color(red: 0.98, green: 0.35, blue: 0.38)
        static let success = Color(red: 0.26, green: 0.83, blue: 0.55)
    }

    enum Metrics {
        static let cornerRadius: CGFloat = 18
        static let fieldHeight: CGFloat = 52
        static let horizontalPadding: CGFloat = 20
    }
}
