//
//  FramingGuideOverlay.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 12/31/25.
//

import SwiftUI

struct FramingGuideOverlay: View {
    let message: String

    init(message: String) {
        self.message = message
    }

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let guideWidth = size.width * 0.6
            let guideHeight = size.height * 0.7
            let origin = CGPoint(x: (size.width - guideWidth) / 2,
                                 y: (size.height - guideHeight) / 2)

            Path { path in
                path.addRect(CGRect(origin: origin, size: CGSize(width: guideWidth, height: guideHeight)))
            }
            .stroke(style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
            .foregroundStyle(.white.opacity(0.6))

            VStack(spacing: 6) {
                Text("Framing guide")
                    .font(.caption).bold()
                Text(message)
                    .font(.caption2)
                    .multilineTextAlignment(.center)
            }
            .padding(8)
            .background(Color.black.opacity(0.5))
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding(.top, 12)
        }
        .allowsHitTesting(false)
    }
}

#Preview {
    ZStack {
        Color.black
        FramingGuideOverlay(message: "Step back until your shoulders fit inside the box.")
    }
}
