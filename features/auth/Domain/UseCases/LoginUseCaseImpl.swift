import Foundation

public final class LoginUseCaseImpl: LoginUseCase {
    private let authRepository: AuthRepository

    public init(authRepository: AuthRepository) {
        self.authRepository = authRepository
    }

    public func execute(headers: [String : String], body: Data) async throws -> User {
        return try await authRepository.login(headers: headers, body: body)
    }
}
