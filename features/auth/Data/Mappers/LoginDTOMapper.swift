import Foundation

public enum LoginDTOMapper {
    public static func map(_ dto: LoginResponseDTO) -> User {
        // Some test responses can return null for Identificacion/Nombre.
        // Map nil -> empty string so the Domain `User` stays non-optional.
        let identificacion = dto.Identificacion ?? ""
        let nombre = dto.Nombre ?? ""

        return User(usuario: dto.Usuario,
                    identificacion: identificacion,
                    nombre: nombre)
    }
}
