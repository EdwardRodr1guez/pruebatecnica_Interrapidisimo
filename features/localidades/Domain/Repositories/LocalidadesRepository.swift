import Foundation

public protocol LocalidadesRepository {
    /// Fetch available localidades from remote API.
    func fetchLocalidades() async throws -> [Localidad]
}
