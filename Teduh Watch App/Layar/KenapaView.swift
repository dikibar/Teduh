import SwiftUI
import TeduhAplikasi
import TeduhCore

/// Dibuka dari notifikasi, jadi angkanya langsung terlihat bersama waktu ukurnya.
struct KenapaView: View {
    @Environment(RuangJam.self) private var ruang
    let ajakan: Ajakan

    /// Jurnal dan relaksasi otot hanya ada di iPhone, jadi di sini diganti yang bisa langsung dimulai.
    private var aktivitas: Aktivitas {
        Aktivitas.diWatch.contains(ajakan.aktivitas) ? ajakan.aktivitas : ruang.saran ?? .amatiSekitar
    }

    var body: some View {
        let terdahulu = ajakan.terdahulu(pada: .now)
        let jam = ajakan.waktuUkur.jam(di: .current)
        ScrollView {
            VStack(spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(ajakan.bpm, format: .number)
                        .font(.largeTitle.bold())
                        .foregroundStyle(terdahulu ? Color(.teksLembut) : Color(.krem))
                    Text("bpm").font(.body).foregroundStyle(Color(.teksLembut))
                }
                .accessibilityElement(children: .combine)
                Text(terdahulu ? "Pengukuran terdahulu, \(jam)" : "Diukur pukul \(jam)")
                    .font(.footnote.weight(.medium))
                Group {
                    if let pola = ajakan.pola {
                        Text("Biasanya saat diam \(pola.rentang) bpm")
                    } else {
                        Text("Pola pribadi belum tersedia")
                    }
                }
                .font(.footnote)
                .foregroundStyle(Color(.teksLembut))
                .padding(.bottom, 6)
                TombolMulaiAjakan(ajakan: ajakan.id, aktivitas: aktivitas)
                NavigationLink("Pilih yang lain", value: Tujuan.daftar).buttonStyle(.gelap)
                NavigationLink("Jeda ajakan", value: Tujuan.jeda).buttonStyle(.gelap)
                Text("Penyebabnya bisa macam-macam. Ini bukan diagnosis.")
                    .font(.footnote)
                    .foregroundStyle(Color(.teksLembut))
                    .padding(.top, 4)
            }
            .multilineTextAlignment(.center)
        }
        .judulJam("Kenapa?")
    }
}
