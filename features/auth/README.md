# Auth Feature

This feature contains the authentication domain, data and presentation layers.

Structure:
- Domain: entities, repositories, use cases
- Data: repository implementations that will use `APINetworkRepository` from the DependencyContainer
- Presentation: SwiftUI views and ViewModels

Next steps:
- Implement `AuthRepository` in `features/auth/Data/Repositories` using `DependencyContainer.shared.apiNetworkRepository`.
- Implement `LoginUseCase` that orchestrates the login flow and persists the `User` via `UserRepository`.
