import Foundation
import Combine

@MainActor
public final class LocalidadesViewModel: ObservableObject {
    @Published public private(set) var localidades: [Localidad] = []
    @Published public private(set) var isLoading: Bool = false
    @Published public private(set) var errorMessage: String? = nil

    private let repo: LocalidadesRepository

    public init(repo: LocalidadesRepository) {
        self.repo = repo
    }

    public func load() async {
        isLoading = true
        errorMessage = nil
        do {
            let items = try await repo.fetchLocalidades()
            localidades = items
        } catch let apiError as APIException {
            // Map domain APIException to friendly message
            switch apiError {
            case .badRequest:
                errorMessage = "Solicitud inválida"
            case .unauthorized:
                errorMessage = "No autorizado"
            case .forbidden:
                errorMessage = "Acceso denegado"
            case .notFound:
                errorMessage = "Recurso no encontrado"
            case .serverError(let code, _):
                errorMessage = "Error del servidor (\(code))"
            case .network(let err):
                errorMessage = "Error de red: \(err.localizedDescription)"
            case .decoding(let err):
                errorMessage = "Error al procesar respuesta: \(err.localizedDescription)"
            case .unknown:
                errorMessage = "Error desconocido"
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
