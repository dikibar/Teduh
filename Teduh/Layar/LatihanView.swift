import SwiftUI
import TeduhCore

struct LatihanView: View {
    let mulai: (Aktivitas) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                JudulLayar(judul: "Latihan", keterangan: Text("Pilih yang terasa cocok sekarang."))
                    .padding(.leading, 8)
                    .padding(.bottom, 4)
                DaftarLatihan(mulai: mulai)
                CatatanJedaKecil()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
        .background(Color(.latarTeduh))
    }
}

struct DaftarLatihan: View {
    let mulai: (Aktivitas) -> Void

    var body: some View {
        VStack(spacing: 10) {
            ForEach(Aktivitas.allCases) { aktivitas in
                Button {
                    mulai(aktivitas)
                } label: {
                    BarisBergambar(aktivitas: aktivitas, keterangan: [Text(aktivitas.keterangan)])
                }
                .buttonStyle(.plain)
            }
        }
    }
}

extension Aktivitas {
    fileprivate var keterangan: LocalizedStringResource {
        switch self {
        case .aturNapas: "60 detik"
        case .amatiSekitar: "Satu arahan setiap kali"
        }
    }
}

#Preview {
    LatihanView { _ in }
}
