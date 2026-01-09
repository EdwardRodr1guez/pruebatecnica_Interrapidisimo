import Foundation

public struct Localidad: Identifiable, Codable, Equatable {
    public let id: Int
    public let nombre: String
    public let codigo: String?

    public init(id: Int, nombre: String, codigo: String? = nil) {
        self.id = id
        self.nombre = nombre
        self.codigo = codigo
    }
}
