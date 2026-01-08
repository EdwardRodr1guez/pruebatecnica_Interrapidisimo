import Foundation
import Combine

/// Global application session state. Controls which root screen to show (Auth vs Home).
@MainActor
final class AppSession: ObservableObject {
    static let shared = AppSession()

    @Published public private(set) var isAuthenticated: Bool = false

    private init() {}

    /// Refresh session state by checking whether a stored user exists.
    public func refresh() async {
        do {
            let exists = try await DependencyContainer.shared.authRepository.existUser()
            isAuthenticated = exists
        } catch {
            isAuthenticated = false
        }
    }

    /// Set authentication state (useful after login/logout).
    public func setAuthenticated(_ value: Bool) {
        Task { @MainActor in
            self.isAuthenticated = value
        }
    }
}
