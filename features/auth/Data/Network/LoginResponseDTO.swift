import Foundation

/// DTO matching the login response from the API.
public struct LoginResponseDTO: Decodable {
    public let Usuario: String
    public let Identificacion: String?
    public let Nombre: String?
    public let MensajeResultado: Int?

    public init(Usuario: String, Identificacion: String? = nil, Nombre: String? = nil, MensajeResultado: Int? = nil) {
        self.Usuario = Usuario
        self.Identificacion = Identificacion
        self.Nombre = Nombre
        self.MensajeResultado = MensajeResultado
    }
}
