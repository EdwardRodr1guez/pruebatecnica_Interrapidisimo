import Foundation

/// Concrete implementation of `AuthRepository` using the shared `APINetworkRepository`.
public final class AuthRepositoryImpl: AuthRepository {
    private let api: APINetworkRepository

    public init(api: APINetworkRepository) {
        self.api = api
    }

    /// Performs login by calling the remote API, decoding the response and returning the mapped User.
    /// Persistence is intentionally left to the Auth feature (caller) to keep this implementation simple.
    public func login(headers: [String : String], body: Data) async throws -> User {
        // The endpoint from the spec:
        let url = "https://apitesting.interrapidisimo.co/FtEntregaElectronica/MultiCanales/ApiSeguridadPruebas/api/Seguridad/AuthenticaUsuarioApp"

        let data = try await api.post(path: url, headers: headers, body: body)

        // Decode the DTO
        let dto = try JSONDecoder().decode(LoginResponseDTO.self, from: data)

        // The API uses HTTP 200 even for login failures and returns a MensajeResultado code.
        // Treat MensajeResultado != 0 as a login failure.
        if let resultado = dto.MensajeResultado, resultado != 0 {
            throw AuthError.loginFailed(code: resultado, message: nil)
        }

        // Map to domain entity and return
        let user = LoginDTOMapper.map(dto)
        return user
    }

    public func saveUserData(_ user: User) async throws {
        // Use the simple UserStorage wrapper to persist the 3 required fields.
        do {
            try UserStorage.shared.save(user)
        } catch {
            throw error
        }
    }

    public func existUser() async throws -> Bool {
        do {
            return try UserStorage.shared.hasStoredUser()
        } catch {
            throw error
        }
    }

    public func getStoredUser() async throws -> User? {
        do {
            return try UserStorage.shared.fetchFirst()
        } catch {
            throw error
        }
    }

    public func deleteUserData() async throws {
        do {
            try UserStorage.shared.deleteAllUsers()
        } catch {
            throw error
        }
    }
}
