import SwiftUI

struct UserShellTopBarHiddenPreferenceKey: PreferenceKey {
    static let defaultValue = false

    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}

extension View {
    func userShellPrefersTopBarHidden(_ hidden: Bool) -> some View {
        preference(key: UserShellTopBarHiddenPreferenceKey.self, value: hidden)
    }
}
