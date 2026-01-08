import SwiftUI

public struct FotosView: View {
    public init() {}

    public var body: some View {
        VStack(spacing: 16) {
            Text("Fotos")
                .font(.largeTitle)
                .bold()

            Text("Vista de Fotos — captura, selección y visualización de imágenes.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)

            Spacer()
        }
        .padding()
        .navigationTitle("Fotos")
    }
}

#if DEBUG
struct FotosView_Previews: PreviewProvider {
    static var previews: some View {
        FotosView()
    }
}
#endif
