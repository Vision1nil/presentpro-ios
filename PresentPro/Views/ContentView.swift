//
//  ContentView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 12/31/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        RootView()
    }
}

#Preview {
    ContentView()
        .environmentObject(AppSession(supabaseService: AuthSupabaseServicePreview()))
}
