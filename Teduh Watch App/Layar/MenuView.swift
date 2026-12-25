import SwiftUI
import TeduhCore

/// Layar pertama dari ikon maupun pintasan muka jam. Aktivitas harus berjarak satu ketukan (R1).
struct MenuView: View {
    @State private var tujuan: [Tujuan] = []

    var body: some View {
        NavigationStack(path: $tujuan) {
            ScrollView {
                VStack(spacing: 6) {
                    TombolAktivitas(aktivitas: .aturNapas, utama: true) { tujuan = [.sesi(.aturNapas)] }
                    TombolAktivitas(aktivitas: .amatiSekitar, utama: false) {
                        tujuan = [.sesi(.amatiSekitar)]
                    }
                    Button("Tandai momen") { tujuan = [.penanda(.now)] }
                        .buttonStyle(.plain)
                        .foregroundStyle(.tint)
                        .frame(maxWidth: .infinity, minHeight: 36)
                }
            }
            .navigationTitle("Teduh")
            .navigationDestination(for: Tujuan.self) { tujuan in
                switch tujuan {
                case .sesi(let aktivitas): SesiView(aktivitasAwal: aktivitas)
                case .penanda(let waktu): PenandaView(waktu: waktu)
                }
            }
        }
    }
}

enum Tujuan: Hashable {
    case sesi(Aktivitas)
    case penanda(Date)
}

private struct TombolAktivitas: View {
    let aktivitas: Aktivitas
    let utama: Bool
    let aksi: () -> Void

    var body: some View {
        Button(action: aksi) {
            Label {
                Text(aktivitas.nama)
            } icon: {
                Image(systemName: aktivitas.ikon)
                    .foregroundStyle(utama ? Color(.diAtasAksen) : Color(.aprikot))
            }
            .font(.headline)
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(utama ? Color(.diAtasAksen) : .white)
        }
        .buttonStyle(.borderedProminent)
        .tint(utama ? Color.accentColor : Color(white: 0.17))
    }
}

#Preview {
    MenuView()
}
