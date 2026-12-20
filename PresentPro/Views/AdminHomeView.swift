//
//  HomeView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 12/31/25.
//

import SwiftUI

struct AdminHomeView: View {
    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 8) {
                Text("PresentPro")
                    .font(.system(size: 34, weight: .bold))
                Text("AI-powered presentation coach")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.secondary)
            }

            NavigationLink {
                PracticeView()
            } label: {
                Text("Start Practice")
                    .font(.system(size: 17, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal, 32)

            NavigationLink {
                GestureDataCollectionView()
            } label: {
                Text("Data Collection")
                    .font(.system(size: 17, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.bordered)
            .padding(.horizontal, 32)

            Spacer()
        }
        .padding(.top, 80)
        .navigationTitle("Admin")
    }
}

#Preview {
    NavigationStack {
        AdminHomeView()
    }
}
