import SwiftUI

public struct LoginView: View {
    @StateObject private var viewModel = AuthViewModel()

    @State private var usuario: String = ""
    @State private var password: String = ""
    @State private var navigateToHome: Bool = false

    public init() {}

    public var body: some View {
        VStack(spacing: 16) {
            Text("Login")
                .font(.largeTitle)
                .bold()

            TextField("Usuario", text: $usuario)
                .textFieldStyle(.roundedBorder)
                .autocapitalization(.none)

            SecureField("Password", text: $password)
                .textFieldStyle(.roundedBorder)

            Button(action: {
                Task { await viewModel.login(usuario: usuario, password: password) }
            }) {
                if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                } else {
                    Text("Iniciar sesión")
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.borderedProminent)

            // Test credential autofill removed — no hardcoded credentials in UI.

            if let message = viewModel.errorMessage {
                Text(message)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding(.top, 8)
            }

            Spacer()
        }
        .padding()
        .background(
            NavigationLink(destination: HomeView(), isActive: $navigateToHome) {
                EmptyView()
            }
            .hidden()
        )
        .onChange(of: viewModel.isAuthenticated) { newValue in
            if newValue {
                navigateToHome = true
            }
        }
    }
}

#if DEBUG
struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
    }
}
#endif
