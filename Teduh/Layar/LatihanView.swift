import SwiftUI
import TeduhAplikasi
import TeduhCore

struct LatihanView: View {
    @Environment(RuangTeduh.self) private var ruang
    let mulai: (Aktivitas) -> Void
    let bukaTitipan: () -> Void
    let bukaBekal: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                JudulLayar(judul: "Latihan", keterangan: Text("Pilih yang paling pas buatmu sekarang."))
                    .padding(.leading, 8)
                HStack(spacing: 11) {
                    Pintasan(
                        tokoh: .titip, judul: "Titip khawatir", keterangan: keteranganTitipan,
                        warna: Color(.mentega), aksi: bukaTitipan)
                    Pintasan(
                        tokoh: .bekal, judul: "Bekal", keterangan: keteranganBekal, warna: Color(.toska),
                        aksi: bukaBekal)
                }
                .fixedSize(horizontal: false, vertical: true)
                JudulBagian(judul: "Lewat badan dan indra").padding(.top, 10)
                petak([.amatiSekitar, .aturNapas, .getaranTenang, .relaksasiOtot])
                JudulBagian(judul: "Lewat suara dan kata").padding(.top, 10)
                petak([.suaraTenang, .pesanDiri, .orangTepercaya, .jurnal])
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
        .diAtasBilahTab()
        .background(Color(.latarTeduh))
    }

    private func petak(_ aktivitas: [Aktivitas]) -> some View {
        PetakLatihan(aktivitas: aktivitas, keterangan: { $0.keterangan(ruang) }, buka: mulai)
    }

    private var keteranganTitipan: Text {
        ruang.titipan.isEmpty ? Text("Buka lagi nanti") : Text("\(ruang.titipan.count) di stoples")
    }

    private var keteranganBekal: Text {
        ruang.bekal.isEmpty ? Text("Rencana kecilmu") : Text("\(ruang.bekal.count) rencana kecil")
    }
}

private struct Pintasan: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let tokoh: Karakter
    let judul: LocalizedStringResource
    let keterangan: Text
    let warna: Color
    let aksi: () -> Void

    var body: some View {
        Button(action: aksi) {
            HStack(spacing: 3) {
                if !ukuranTeks.isAccessibilitySize {
                    TokohHidup(tokoh: tokoh, lebar: 45).accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(judul).font(.body.weight(.semibold)).foregroundStyle(Color(.teksUtama))
                        .lineLimit(1).minimumScaleFactor(0.85)
                    keterangan.font(.footnote.weight(.medium)).foregroundStyle(Color(.teksKedua))
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.leading, 6)
            .padding(.trailing, 8)
            .padding(.vertical, 10)
            .frame(maxHeight: .infinity)
            .background(warna, in: .rect(cornerRadius: Ukuran.radiusKartu))
        }
        .buttonStyle(.tekan)
        .accessibilityElement(children: .combine)
    }
}
