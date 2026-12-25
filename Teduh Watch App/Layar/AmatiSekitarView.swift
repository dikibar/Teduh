import SwiftUI

struct AmatiSekitarView: View {
    @State private var arahan = Arahan.pilihBenda

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                Text(arahan.teks)
                    .font(.title3.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                Button("Arahan lain") { arahan = arahan.berikutnya }
                    .buttonStyle(.plain)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tint)
                    .frame(maxWidth: .infinity, minHeight: 32)
            }
            .padding(.top, 8)
        }
    }
}
