import Foundation

public protocol LoginUseCase {
    func execute(headers: [String: String], body: Data) async throws -> User
}
