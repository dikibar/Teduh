import SwiftUI
import TeduhCore

/// Tidak pernah menghalangi: sesi tetap tersimpan walau tanggapan dilewati.
struct UmpanBalikView: View {
    let kirim: (Respons) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 6) {
                Text("Bagaimana tadi?")
                    .font(.headline)
                    .multilineTextAlignment(.center)
                Button("Membantu") { kirim(.membantu) }
                Button("Kurang cocok") { kirim(.kurangCocok) }
                Button("Lewati") { kirim(.dilewati) }
                    .buttonStyle(.plain)
                    .foregroundStyle(.tint)
                    .frame(maxWidth: .infinity, minHeight: 36)
            }
            .buttonStyle(.bordered)
        }
        .navigationBarBackButtonHidden()
    }
}

#Preview {
    NavigationStack { UmpanBalikView { _ in } }
}
