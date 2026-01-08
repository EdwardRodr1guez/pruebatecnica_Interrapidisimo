import Foundation

public protocol AuthRepository {
    /// Performs login with provided headers/body and returns a Domain `User` on success.
    func login(headers: [String: String], body: Data) async throws -> User

    /// Persist the minimal user data locally (usuario, identificacion, nombre).
    /// Implementations may use SQLite or another local storage mechanism.
    func saveUserData(_ user: User) async throws

    /// Check whether previously saved user data exists locally.
    func existUser() async throws -> Bool

    /// Retrieve the stored user if any.
    func getStoredUser() async throws -> User?

    /// Delete persisted user data (clear local user storage).
    func deleteUserData() async throws
}
