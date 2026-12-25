import SwiftUI
import TeduhCore

struct JedaAjakanView: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(\.dismiss) private var tutup
    @State private var lama = LamaJeda.tigaHari

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Jeda ajakan")
                            .font(.title.bold())
                            .foregroundStyle(Color(.teksUtama))
                            .accessibilityAddTraits(.isHeader)
                        Text("Kamu tetap bisa berlatih kapan saja.")
                            .font(.subheadline)
                            .foregroundStyle(Color(.teksKedua))
                    }
                    .padding(.horizontal, 8)
                    .padding(.bottom, 8)
                    ForEach(LamaJeda.allCases) { satu in
                        BarisPilihan(judul: satu.nama, terpilih: satu == lama) { lama = satu }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 32)
            }
            .scrollBounceBehavior(.basedOnSize)
            Button {
                ruang.pengaturanAjakan.jeda(lama, dari: .now)
                tutup()
            } label: {
                Text(lama.tombol)
            }
            .buttonStyle(.pilTinta)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .background(Color(.latarTeduh))
        .presentationDetents([.height(560), .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(36)
    }
}

extension LamaJeda {
    var nama: LocalizedStringResource {
        switch self {
        case .sampaiBesok: "Sampai besok"
        case .tigaHari: "Selama 3 hari"
        case .satuMinggu: "Selama 1 minggu"
        case .sampaiDinyalakan: "Sampai aku nyalakan lagi"
        }
    }

    fileprivate var tombol: LocalizedStringResource {
        switch self {
        case .sampaiBesok: "Jeda sampai besok"
        case .tigaHari: "Jeda selama 3 hari"
        case .satuMinggu: "Jeda selama 1 minggu"
        case .sampaiDinyalakan: "Jeda sampai aku nyalakan lagi"
        }
    }
}

extension PengaturanAjakan {
    func keteranganJeda(pada kini: Date) -> Text {
        guard dijeda(pada: kini) else { return Text("Lagi nggak dijeda") }
        return switch jeda {
        case .sampai(let batas):
            Text("Dijeda sampai \(batas, format: .dateTime.weekday(.wide).day().month(.wide))")
        default: Text("Dijeda sampai kamu nyalakan lagi")
        }
    }
}
