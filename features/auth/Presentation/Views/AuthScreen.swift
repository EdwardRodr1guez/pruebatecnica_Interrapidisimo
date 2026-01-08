import SwiftUI

/// Wrapper screen for authentication flows. Later this will check session and route accordingly.
public struct AuthScreen: View {
    public init() {}

    @State private var navigateToLogin: Bool = false

    @ViewBuilder
    public var body: some View {
        if #available(iOS 16, *) {
            NavigationStack {
                content
            }
            .onAppear { navigateToLogin = true }
        } else {
            NavigationView {
                content
            }
            .onAppear { navigateToLogin = true }
        }
    }

    private var content: some View {
        VStack(spacing: 20) {
            Text("Auth")
                .font(.largeTitle)
                .bold()

            // Hidden programmatic navigation to Login
            NavigationLink(destination: LoginView(), isActive: $navigateToLogin) { EmptyView() }

            // Visible navigation links for manual testing
            NavigationLink("Ir a Login", destination: LoginView())
            //NavigationLink("Ir a Home (placeholder)", destination: HomeView())

            Spacer()
        }
        .padding()
    }

    // Navigation to Home vs Login is handled globally by `AppSession` in the App entry point.
}

#if DEBUG
struct AuthScreen_Previews: PreviewProvider {
    static var previews: some View {
        AuthScreen()
    }
}
#endif
