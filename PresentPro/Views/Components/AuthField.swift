//
//  AuthField.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import SwiftUI

struct AuthField: View {
    let title: String
    let systemImage: String
    let textContentType: UITextContentType?
    let keyboardType: UIKeyboardType
    let isSecure: Bool
    let showsSecureToggle: Bool
    @Binding var text: String
    @Binding var secureTextVisible: Bool

    init(title: String,
         systemImage: String,
         textContentType: UITextContentType? = nil,
         keyboardType: UIKeyboardType = .default,
         isSecure: Bool = false,
         showsSecureToggle: Bool = false,
         secureTextVisible: Binding<Bool> = .constant(false),
         text: Binding<String>) {
        self.title = title
        self.systemImage = systemImage
        self.textContentType = textContentType
        self.keyboardType = keyboardType
        self.isSecure = isSecure
        self.showsSecureToggle = showsSecureToggle
        _text = text
        _secureTextVisible = secureTextVisible
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)

            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .foregroundStyle(PresentProTheme.Colors.textSecondary)
                    .frame(width: 18)

                AuthTextField(text: $text,
                              isSecure: isSecure && !secureTextVisible,
                              textContentType: textContentType,
                              keyboardType: keyboardType)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)

                if isSecure && showsSecureToggle {
                    Button {
                        secureTextVisible.toggle()
                    } label: {
                        Image(systemName: secureTextVisible ? "eye.slash" : "eye")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(PresentProTheme.Colors.textSecondary)
                            .frame(width: 34, height: 34)
                            .background(PresentProTheme.Colors.background.opacity(0.35))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(secureTextVisible ? "Hide password" : "Show password")
                }
            }
            .padding(.horizontal, 14)
            .frame(height: PresentProTheme.Metrics.fieldHeight)
            .background(PresentProTheme.Colors.fieldFill)
            .clipShape(RoundedRectangle(cornerRadius: PresentProTheme.Metrics.cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: PresentProTheme.Metrics.cornerRadius, style: .continuous)
                    .stroke(PresentProTheme.Colors.fieldStroke, lineWidth: 1)
            )
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        AuthField(title: "Email",
                  systemImage: "envelope",
                  textContentType: .emailAddress,
                  keyboardType: .emailAddress,
                  text: .constant("test@example.com"))
        AuthField(title: "Password",
                  systemImage: "lock",
                  textContentType: .password,
                  isSecure: true,
                  text: .constant("secret"))
    }
    .padding()
    .background(AuthBackgroundView())
}
