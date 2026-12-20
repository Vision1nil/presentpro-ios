//
//  SafeAreaInsetsReader.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import SwiftUI

struct SafeAreaInsetsReader: View {
    let onChange: (EdgeInsets) -> Void

    var body: some View {
        GeometryReader { proxy in
            Color.clear
                .preference(key: SafeAreaInsetsPreferenceKey.self, value: proxy.safeAreaInsets)
        }
        .ignoresSafeArea()
        .onPreferenceChange(SafeAreaInsetsPreferenceKey.self, perform: onChange)
        .accessibilityHidden(true)
    }
}

private struct SafeAreaInsetsPreferenceKey: PreferenceKey {
    static var defaultValue = EdgeInsets()

    static func reduce(value: inout EdgeInsets, nextValue: () -> EdgeInsets) {
        value = nextValue()
    }
}

