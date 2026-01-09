import SwiftUI

public struct LocalidadesView: View {
    @StateObject private var viewModel: LocalidadesViewModel

    @MainActor
    public init(viewModel: LocalidadesViewModel? = nil) {
        if let vm = viewModel {
            _viewModel = StateObject(wrappedValue: vm)
        } else {
            _viewModel = StateObject(wrappedValue: LocalidadesViewModel(repo: DependencyContainer.shared.localidadesRepository))
        }
    }

    public var body: some View {
        VStack(spacing: 12) {
            Text("Localidades")
                .font(.largeTitle)
                .bold()

            if viewModel.isLoading {
                ProgressView()
                    .padding()
            } else if let err = viewModel.errorMessage {
                Text(err)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding()
            } else if viewModel.localidades.isEmpty {
                Text("No se encontraron localidades")
                    .foregroundColor(.secondary)
                    .padding()
            } else {
                List(viewModel.localidades) { loc in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(loc.nombre)
                            .font(.body)
                        if let codigo = loc.codigo {
                            Text("Código: \(codigo)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }

            Spacer()
        }
        .padding()
        .navigationTitle("Localidades")
        .task {
            await viewModel.load()
        }
    }
}

#if DEBUG
struct LocalidadesView_Previews: PreviewProvider {
    static var previews: some View {
        // Provide a fake repo for previews if needed
        LocalidadesView(viewModel: LocalidadesViewModel(repo: LocalidadesRepositoryImpl(api: DependencyContainer.shared.apiNetworkRepository)))
    }
}
#endif
