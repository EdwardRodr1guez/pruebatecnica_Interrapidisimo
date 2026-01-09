import Foundation

/// Concrete implementation of `APINetworkRepository` using `URLSession`.
public final class APINetworkRepositoryImpl: APINetworkRepository {
    private let session: URLSession
    private let baseURL: URL?
    private let timeout: TimeInterval

    public init(session: URLSession = .shared, baseURL: URL? = nil, timeout: TimeInterval = 30) {
        self.session = session
        self.baseURL = baseURL
        self.timeout = timeout
    }

    private func buildURL(from path: String) throws -> URL {
        if let url = URL(string: path), url.scheme != nil {
            return url
        }
        if let base = baseURL {
            guard let url = URL(string: path, relativeTo: base)?.absoluteURL else {
                throw APIException.unknown
            }
            return url
        }
        throw APIException.unknown
    }

    public func get(path: String, headers: [String : String]?) async throws -> Data {
        let url = try buildURL(from: path)
        var request = URLRequest(url: url, timeoutInterval: timeout)
        request.httpMethod = "GET"
        if let headers = headers {
            for (k,v) in headers { request.setValue(v, forHTTPHeaderField: k) }
        }

        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else { throw APIException.unknown }
            // Debug: print response status and body (helpful during local testing)
            if let bodyString = String(data: data, encoding: .utf8) {
                print("[APINetworkRepositoryImpl][GET] \(url.absoluteString) -> status:\(http.statusCode) body:\n\(bodyString)")
            } else {
                print("[APINetworkRepositoryImpl][GET] \(url.absoluteString) -> status:\(http.statusCode) body:<binary>")
            }

            if !(200...299).contains(http.statusCode) {
                switch http.statusCode {
                case 400: throw APIException.badRequest(data: data)
                case 401: throw APIException.unauthorized(data: data)
                case 403: throw APIException.forbidden(data: data)
                case 404: throw APIException.notFound
                case 500...599: throw APIException.serverError(statusCode: http.statusCode, data: data)
                default: throw APIException.unknown
                }
            }
            return data
        } catch {
            // Log network error for debugging (useful during local development)
            print("[APINetworkRepositoryImpl][GET] Network error for URL: \(url.absoluteString) -> \(error.localizedDescription) \(String(describing: error))")
            throw APIException.network(error: error)
        }
    }

    public func post(path: String, headers: [String : String]?, body: Data?) async throws -> Data {
        let url = try buildURL(from: path)
        var request = URLRequest(url: url, timeoutInterval: timeout)
        request.httpMethod = "POST"
        request.httpBody = body
        if let headers = headers {
            for (k,v) in headers { request.setValue(v, forHTTPHeaderField: k) }
        }
        // Default content type if not provided
        if request.value(forHTTPHeaderField: "Content-Type") == nil {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else { throw APIException.unknown }
            // Debug: print response status and body (helpful during local testing)
            if let bodyString = String(data: data, encoding: .utf8) {
                print("[APINetworkRepositoryImpl][POST] \(url.absoluteString) -> status:\(http.statusCode) body:\n\(bodyString)")
            } else {
                print("[APINetworkRepositoryImpl][POST] \(url.absoluteString) -> status:\(http.statusCode) body:<binary>")
            }

            if !(200...299).contains(http.statusCode) {
                switch http.statusCode {
                case 400: throw APIException.badRequest(data: data)
                case 401: throw APIException.unauthorized(data: data)
                case 403: throw APIException.forbidden(data: data)
                case 404: throw APIException.notFound
                case 500...599: throw APIException.serverError(statusCode: http.statusCode, data: data)
                default: throw APIException.unknown
                }
            }
            return data
        } catch {
            // Log network error for debugging (useful during local development)
            print("[APINetworkRepositoryImpl][POST] Network error for URL: \(url.absoluteString) -> \(error.localizedDescription) \(String(describing: error))")
            throw APIException.network(error: error)
        }
    }
}
