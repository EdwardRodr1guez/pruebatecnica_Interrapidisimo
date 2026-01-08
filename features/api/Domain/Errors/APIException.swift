import Foundation

/// API-level exceptions for the Domain layer.
/// These represent categorized failures coming from the Data (network) layer
/// but exposed in a domain-friendly shape so UseCases can react accordingly.
public enum APIException: Error, Equatable {
    /// 400 Bad Request - server indicates invalid input
    case badRequest(data: Data?)

    /// 401 Unauthorized - credentials invalid or expired
    case unauthorized(data: Data?)

    /// 403 Forbidden - insufficient permissions
    case forbidden(data: Data?)

    /// 404 Not Found - resource not found
    case notFound

    /// 5xx Server errors
    case serverError(statusCode: Int, data: Data?)

    /// Network layer errors (timeouts, unreachable host, etc.)
    case network(error: Error)

    /// Decoding / parsing errors
    case decoding(error: Error)

    /// Fallback for unknown/unexpected errors
    case unknown

    // Equatable conformance simplificada (no compara Data ni Error contents)
    public static func == (lhs: APIException, rhs: APIException) -> Bool {
        switch (lhs, rhs) {
        case (.badRequest, .badRequest), (.unauthorized, .unauthorized), (.forbidden, .forbidden), (.notFound, .notFound), (.unknown, .unknown):
            return true
        case (let .serverError(s1, _), let .serverError(s2, _)):
            return s1 == s2
        case (.network, .network):
            return true
        case (.decoding, .decoding):
            return true
        default:
            return false
        }
    }
}
