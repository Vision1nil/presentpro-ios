//
//  PresentProApp.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 12/31/25.
//

import SwiftUI
import SwiftData

@main
struct PresentProApp: App {

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
            TranscriptSession.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            if AppConfig.isConfigured {
                ConfiguredRoot()
            } else {
                ContentUnavailableView("Set up PresentPro", systemImage: "gearshape",
                    description: Text("Add your Supabase URL and publishable key to PresentPro/Config/Secrets.xcconfig, then rebuild the app. See README.md for setup."))
            }
        }
        .modelContainer(sharedModelContainer)
    }
}

private struct ConfiguredRoot: View {
    @StateObject private var session = AppSession()

    var body: some View {
        RootView().environmentObject(session)
    }
}
