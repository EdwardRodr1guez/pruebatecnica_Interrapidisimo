import Foundation

public final class DependencyContainer {
    public static let shared = DependencyContainer()

    // Instances for now - to be wired up properly
    // Note: we expose the network repository directly; no APIClient or DatabaseManager reference here.

    // Expose the network repository used across features (Auth, API consumers, etc.)
    public lazy var apiNetworkRepository: APINetworkRepository = {
        // Default configuration: shared URLSession, no baseURL (use full URLs), 30s timeout.
        return APINetworkRepositoryImpl(session: .shared, baseURL: nil, timeout: 30)
    }()

    // Auth repository that will use the shared network repo
    public lazy var authRepository: AuthRepository = {
        return AuthRepositoryImpl(api: apiNetworkRepository)
    }()

    // Login use case exposed for ViewModels
    public lazy var loginUseCase: LoginUseCase = {
        return LoginUseCaseImpl(authRepository: authRepository)
    }()

    // Localidades repository (network-backed)
    public lazy var localidadesRepository: LocalidadesRepository = {
        return LocalidadesRepositoryImpl(api: apiNetworkRepository)
    }()

    public init() {}
}
