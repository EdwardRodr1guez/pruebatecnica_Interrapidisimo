import SwiftUI

public struct TablasView: View {
    public init() {}

    public var body: some View {
        VStack(spacing: 16) {
            Text("Tablas")
                .font(.largeTitle)
                .bold()

            Text("Vista de Tablas — aquí irán las tablas sincronizadas y su manejo.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)

            Spacer()
        }
        .padding()
        .navigationTitle("Tablas")
    }
}

#if DEBUG
struct TablasView_Previews: PreviewProvider {
    static var previews: some View {
        TablasView()
    }
}
#endif
