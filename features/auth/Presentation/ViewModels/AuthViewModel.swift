import Foundation
import Combine

@MainActor
public final class AuthViewModel: ObservableObject {
    @Published public private(set) var isLoading: Bool = false
    @Published public private(set) var user: User?
    @Published public private(set) var errorMessage: String?
    @Published public private(set) var isAuthenticated: Bool = false

    private let loginUseCase: LoginUseCase

    public init(loginUseCase: LoginUseCase) {
        self.loginUseCase = loginUseCase
    }

    /// Convenience initializer that pulls the default `LoginUseCase` from `DependencyContainer`.
    public convenience init() {
        self.init(loginUseCase: DependencyContainer.shared.loginUseCase)
    }

    /// Convenience API for the UI: accepts plain user/password, builds JSON body and standard headers.
    public func login(usuario: String, password: String) async {
        // reset previous state
        errorMessage = nil
        isAuthenticated = false

        // Basic validation
        guard !usuario.isEmpty, !password.isEmpty else {
            errorMessage = "Por favor completa todos los campos"
            return
        }

        // Build headers and body following the test spec provided.
        // If the API requires different names/values, adjust here.
        let username = usuario
        let headers: [String: String] = [
            "Usuario": username,
            "Identificacion": "987204545",
            "Accept": "text/json",
            "IdUsuario": username,
            "IdCentroServicio": "1295",
            "NombreCentroServicio": "PTO/BOGOTA/CUND/COL/OF PRINCIPAL - CRA 30 # 7-45",
            "IdAplicativoOrigen": "9",
            "Content-Type": "application/json"
        ]

        // The spec sends base64-encoded Usuario and Password values with a trailing newline in the JSON.
        let usuarioB64 = Data(username.utf8).base64EncodedString() + "\n"
        let passwordValue = password
        let passwordB64 = Data(passwordValue.utf8).base64EncodedString() + "\n"

        let payload: [String: Any] = [
            "Mac": "",
            "NomAplicacion": "Controller APP",
            "Password": passwordB64,
            "Path": "",
            "Usuario": usuarioB64
        ]

        do {
            let body = try JSONSerialization.data(withJSONObject: payload, options: [])

            isLoading = true
            defer { isLoading = false }

            do {
                let user = try await loginUseCase.execute(headers: headers, body: body)
                self.user = user
                self.isAuthenticated = true
                // Persist locally (usuario, identificacion, nombre) via repository
                do {
                    try await DependencyContainer.shared.authRepository.saveUserData(user)
                } catch {
                    // If persistence fails, log but allow login to proceed
                    print("Failed to save user data: \(error)")
                }
                // Update global session so app root switches to Home (prevents back navigation)
                AppSession.shared.setAuthenticated(true)
            } catch let authError as AuthError {
                switch authError {
                case .loginFailed(let code, _):
                    errorMessage = "Login fallido (código \(code))"
                case .unknown:
                    errorMessage = "Error de autenticación"
                }
            } catch let apiError as APIException {
                switch apiError {
                case .unauthorized:
                    errorMessage = "Credenciales inválidas"
                case .badRequest:
                    errorMessage = "Solicitud inválida"
                case let .serverError(_, _):
                    errorMessage = "Error del servidor"
                case .network:
                    errorMessage = "Error de red. Revisa tu conexión"
                case .decoding:
                    errorMessage = "Respuesta inesperada del servidor"
                default:
                    errorMessage = "Ocurrió un error"
                }
            } catch {
                errorMessage = "Ocurrió un error"
            }
        } catch {
            errorMessage = "Error al construir la petición"
        }
    }
    
        /// Load the stored user (if any) from the repository and set `user`.
        /// Useful for Home screen to retrieve stored username after navigation.
        public func loadStoredUser() async {
            do {
                if let stored = try await DependencyContainer.shared.authRepository.getStoredUser() {
                    self.user = stored
                }
            } catch {
                // ignore errors silently for now; UI can display if needed
                print("AuthViewModel: loadStoredUser failed: \(error)")
            }
        }

    // Local persistence now handled by `AuthRepository.saveUserData(_:)` backed by SQLite.
}
