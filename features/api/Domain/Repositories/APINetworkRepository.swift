import Foundation

/// Protocol that exposes minimal network responsibilities for the Domain layer.
/// Implementations live in the Data layer and should map errors into domain-friendly errors.
public protocol APINetworkRepository {
    /// Perform a GET request to the given path.
    /// - Parameters:
    ///   - path: full URL string or relative path that the implementation understands.
    ///   - headers: optional HTTP headers.
    /// - Returns: raw response `Data` for the caller to decode/map.
    func get(path: String, headers: [String: String]?) async throws -> Data

    /// Perform a POST request to the given path with optional body data.
    /// - Parameters:
    ///   - path: full URL string or relative path.
    ///   - headers: optional HTTP headers.
    ///   - body: optional request body as `Data` (e.g., JSON-encoded).
    /// - Returns: raw response `Data` for the caller to decode/map.
    func post(path: String, headers: [String: String]?, body: Data?) async throws -> Data
}
