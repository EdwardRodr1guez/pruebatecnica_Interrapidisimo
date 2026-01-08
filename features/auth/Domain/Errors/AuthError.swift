import Foundation

/// Domain error types for authentication flows.
public enum AuthError: Error, Equatable {
    /// The login attempt completed but the server returned a non-success result code.
    case loginFailed(code: Int, message: String?)

    /// Generic authentication error fallback.
    case unknown
}
