import Foundation

/// Domain entity representing an authenticated user.
public struct User: Identifiable, Equatable, Codable {
    public let id: Int?
    public let usuario: String
    public let identificacion: String
    public let nombre: String
    public let createdAt: Date

    public init(id: Int? = nil,
                usuario: String,
                identificacion: String,
                nombre: String,
                createdAt: Date = Date()) {
        self.id = id
        self.usuario = usuario
        self.identificacion = identificacion
        self.nombre = nombre
        self.createdAt = createdAt
    }

    private enum CodingKeys: String, CodingKey {
        case usuario = "Usuario"
        case identificacion = "Identificacion"
        case nombre = "Nombre"
        case id
        case createdAt
    }
}
