import Combine
import UIKit

@MainActor
final class KeyboardState: ObservableObject {
    @Published private(set) var isVisible = false

    init(center: NotificationCenter = .default) {
        let show = center.publisher(for: UIResponder.keyboardWillShowNotification).map { _ in true }
        let hide = center.publisher(for: UIResponder.keyboardWillHideNotification).map { _ in false }
        show.merge(with: hide)
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .assign(to: &$isVisible)
    }
}
