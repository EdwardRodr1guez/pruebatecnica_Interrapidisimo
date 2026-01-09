import Foundation

/// Simple network-backed implementation of `LocalidadesRepository`.
public final class LocalidadesRepositoryImpl: LocalidadesRepository {
    private let api: APINetworkRepository

    public init(api: APINetworkRepository) {
        self.api = api
    }

    public func fetchLocalidades() async throws -> [Localidad] {
        // Real endpoint provided by backend
        let url = "https://apitesting.interrapidisimo.co/apicontrollerpruebas/api/ParametrosFramework/ObtenerLocalidadesRecogidas"

        // Request JSON
        let headers = ["Accept": "application/json"]
        let data = try await api.get(path: url, headers: headers)

        // Expecting an array of objects like { "id": 1, "nombre": "...", "codigo": "..." }
        struct DTO: Codable {
            let id: Int
            let nombre: String
            let codigo: String?
        }

        do {
            let dtos = try JSONDecoder().decode([DTO].self, from: data)
            return dtos.map { Localidad(id: $0.id, nombre: $0.nombre, codigo: $0.codigo) }
        } catch {
            // Propagate decoding errors or APIException thrown by network layer
            throw error
        }
    }
}
