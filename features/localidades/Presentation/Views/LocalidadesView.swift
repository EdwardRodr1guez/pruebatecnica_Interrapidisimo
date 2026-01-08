import SwiftUI

public struct LocalidadesView: View {
    public init() {}

    public var body: some View {
        VStack(spacing: 16) {
            Text("Localidades")
                .font(.largeTitle)
                .bold()

            Text("Vista de Localidades — listado y gestión de localidades.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)

            Spacer()
        }
        .padding()
        .navigationTitle("Localidades")
    }
}

#if DEBUG
struct LocalidadesView_Previews: PreviewProvider {
    static var previews: some View {
        LocalidadesView()
    }
}
#endif
