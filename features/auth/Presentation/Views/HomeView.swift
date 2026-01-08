import SwiftUI

public struct HomeView: View {
    public init() {}

    @State private var navigateToTablas: Bool = false
    @State private var navigateToLocalidades: Bool = false
    @State private var navigateToFotos: Bool = false
    @State private var storedUser: User? = nil

    @ViewBuilder
    public var body: some View {
        if #available(iOS 16, *) {
            NavigationStack {
                content
            }
        } else {
            NavigationView {
                content
            }
        }
    }

    private var content: some View {
        VStack(spacing: 16) {
            Text("Información del usuario")
                .font(.largeTitle)
                .bold()

            // Mostrar usuario almacenado localmente
            if let user = storedUser {
                VStack(spacing: 6) {
                    Text("Usuario: \(user.usuario)")
                        .font(.headline)
                        .multilineTextAlignment(.center)
                    Text("Identificación: \(user.identificacion)")
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                    Text("Nombre: \(user.nombre)")
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                    Text("Guardado: \(user.createdAt.formatted(.dateTime.year().month().day().hour().minute()))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
            } else {
                Text("No hay usuario guardado")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
            }


            Spacer()

            // Programmatic navigation support (keeps parity with AuthScreen implementation)
            NavigationLink(destination: TablasView(), isActive: $navigateToTablas) { EmptyView() }
            NavigationLink(destination: LocalidadesView(), isActive: $navigateToLocalidades) { EmptyView() }
            NavigationLink(destination: FotosView(), isActive: $navigateToFotos) { EmptyView() }

            Button(action: { navigateToTablas = true }) {
                Text("Tablas")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)

            Button(action: { navigateToLocalidades = true }) {
                Text("Localidades")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)

            Button(action: { navigateToFotos = true }) {
                Text("Fotos")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)

            Divider()

            Button(action: {
                Task {
                    do {
                        try await DependencyContainer.shared.authRepository.deleteUserData()
                        AppSession.shared.setAuthenticated(false)
                    } catch {
                        print("HomeView: logout failed: \(error)")
                    }
                }
            }) {
                Text("Cerrar sesión")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .navigationTitle("Inicio")
        .task {
            await loadStoredUser()
        }
    }

    private func loadStoredUser() async {
        do {
            storedUser = try await DependencyContainer.shared.authRepository.getStoredUser()
        } catch {
            print("HomeView: failed to load stored user: \(error)")
            storedUser = nil
        }
    }
}

#if DEBUG
struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
    }
}
#endif
