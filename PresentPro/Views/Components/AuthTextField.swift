//
//  AuthTextField.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import SwiftUI
import UIKit

struct AuthTextField: UIViewRepresentable {
    @Binding var text: String
    let isSecure: Bool
    let textContentType: UITextContentType?
    let keyboardType: UIKeyboardType

    init(text: Binding<String>,
         isSecure: Bool = false,
         textContentType: UITextContentType? = nil,
         keyboardType: UIKeyboardType = .default) {
        _text = text
        self.isSecure = isSecure
        self.textContentType = textContentType
        self.keyboardType = keyboardType
    }

    func makeUIView(context: Context) -> UITextField {
        let field = UITextField()
        field.text = text
        field.textColor = UIColor(PresentProTheme.Colors.textPrimary)
        field.tintColor = UIColor(PresentProTheme.Colors.accent2)
        field.backgroundColor = .clear
        field.borderStyle = .none
        field.autocapitalizationType = .none
        field.autocorrectionType = .no
        field.spellCheckingType = .no
        field.smartDashesType = .no
        field.smartQuotesType = .no
        field.smartInsertDeleteType = .no
        field.returnKeyType = .done
        field.keyboardType = keyboardType
        field.textContentType = textContentType
        field.isSecureTextEntry = isSecure
        field.delegate = context.coordinator
        field.addTarget(context.coordinator, action: #selector(Coordinator.onEditingChanged), for: .editingChanged)
        return field
    }

    func updateUIView(_ uiView: UITextField, context: Context) {
        if uiView.text != text {
            uiView.text = text
        }

        if uiView.isSecureTextEntry != isSecure {
            uiView.isSecureTextEntry = isSecure
            let existing = uiView.text
            uiView.text = nil
            uiView.text = existing
        }

        if uiView.keyboardType != keyboardType {
            uiView.keyboardType = keyboardType
        }

        if uiView.textContentType != textContentType {
            uiView.textContentType = textContentType
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text)
    }

    final class Coordinator: NSObject, UITextFieldDelegate {
        @Binding var text: String

        init(text: Binding<String>) {
            _text = text
        }

        @objc func onEditingChanged(_ sender: UITextField) {
            text = sender.text ?? ""
        }

        func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            textField.resignFirstResponder()
            return true
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        AuthTextField(text: .constant("test@example.com"),
                      isSecure: false,
                      textContentType: .emailAddress,
                      keyboardType: .emailAddress)
            .frame(height: 44)
            .background(Color.black.opacity(0.2))
            .clipShape(RoundedRectangle(cornerRadius: 12))

        AuthTextField(text: .constant("secret"),
                      isSecure: true,
                      textContentType: .password,
                      keyboardType: .default)
            .frame(height: 44)
            .background(Color.black.opacity(0.2))
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    .padding()
    .background(UserShellBackgroundView())
}

